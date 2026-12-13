resource "docker_network" "frontend" {
  name   = "${var.project}-frontend"
  driver = "bridge"

  # gateway and aux_address are set explicitly: Docker fills them in anyway, and
  # without them Terraform sees a difference at every plan and wants to rebuild the network
  ipam_config {
    subnet      = var.frontend_subnet
    gateway     = cidrhost(var.frontend_subnet, 1)
    aux_address = {}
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
    subnet      = var.backend_subnet
    gateway     = cidrhost(var.backend_subnet, 1)
    aux_address = {}
  }

  dynamic "labels" {
    for_each = var.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}
