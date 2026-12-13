resource "docker_network" "frontend" {
  name   = "${var.project}-frontend"
  driver = "bridge"

  ipam_config {
    subnet = var.frontend_subnet
  }

  dynamic "labels" {
    for_each = var.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# internal = true: containers on this network cannot reach the Internet
resource "docker_network" "backend" {
  name     = "${var.project}-backend"
  driver   = "bridge"
  internal = true

  ipam_config {
    subnet = var.backend_subnet
  }

  dynamic "labels" {
    for_each = var.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}
