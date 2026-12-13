locals {
  # same labels on every object, like tags in a cloud
  labels = {
    project    = var.project
    managed_by = "terraform"
  }
  app_port = 5000
  app_dir  = "${path.module}/../lab-ch4-docker/app"

  # keep the logs of each container small (rotation)
  log_opts = {
    "max-size" = "10m"
    "max-file" = "3"
  }
}

# The database password is generated, it is never written in the code.
# It does end up in the state file, see the README.
resource "random_password" "db" {
  length  = 20
  special = false
}

module "networks" {
  source = "./modules/networks"

  project         = var.project
  frontend_subnet = var.frontend_subnet
  backend_subnet  = var.backend_subnet
  labels          = local.labels
}

resource "docker_volume" "pgdata" {
  name = "${var.project}-pgdata"

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }

  # the data lives here: Terraform refuses to destroy this volume
  lifecycle {
    prevent_destroy = true
  }
}

# ---- images -------------------------------------------------------------

resource "docker_image" "postgres" {
  name         = var.postgres_image
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = true
}

resource "docker_image" "app" {
  name = "${var.project}-app:1.0"

  build {
    context = local.app_dir
  }

  # rebuild the image when a file of the application changes
  triggers = {
    dir_sha1 = sha1(join("", [for f in sort(fileset(local.app_dir, "*")) : filesha1("${local.app_dir}/${f}")]))
  }

  keep_locally = true
}

# ---- containers ---------------------------------------------------------

resource "docker_container" "db" {
  name    = "${var.project}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  memory     = var.container_memory_mb
  log_driver = "json-file"
  log_opts   = local.log_opts

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  networks_advanced {
    name    = module.networks.backend_name
    aliases = ["db"]
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U ${var.db_user} -d ${var.db_name}"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
  }

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "app" {
  name    = "${var.project}-app"
  image   = docker_image.app.image_id
  restart = "unless-stopped"

  memory     = var.container_memory_mb
  log_driver = "json-file"
  log_opts   = local.log_opts

  env = [
    "DB_HOST=db",
    "DB_NAME=${var.db_name}",
    "DB_USER=${var.db_user}",
    "DB_PASSWORD=${random_password.db.result}",
    "PORT=${local.app_port}",
  ]

  # the app talks to the proxy (frontend) and to the database (backend)
  networks_advanced {
    name = module.networks.frontend_name
  }

  networks_advanced {
    name = module.networks.backend_name
  }

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }

  depends_on = [docker_container.db]
}

resource "docker_container" "proxy" {
  name    = "${var.project}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  memory     = var.container_memory_mb
  log_driver = "json-file"
  log_opts   = local.log_opts

  networks_advanced {
    name = module.networks.frontend_name
  }

  ports {
    internal = 80
    external = var.proxy_port
  }

  # Nginx configuration rendered from a template and copied into the container
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/proxy/default.conf.tftpl", {
      app_name = docker_container.app.name
      app_port = local.app_port
    })
  }

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}
