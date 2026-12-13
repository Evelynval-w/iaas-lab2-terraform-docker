variable "project" {
  description = "Project name, used as a prefix and as the project label on every object"
  type        = string
  default     = "notes"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,19}$", var.project))
    error_message = "project must be 2-20 characters: lowercase letters, digits and dashes, starting with a letter."
  }
}

variable "proxy_port" {
  description = "Port published on the docker host for the Nginx proxy"
  type        = number
  default     = 8080

  validation {
    condition     = var.proxy_port >= 1024 && var.proxy_port <= 65535
    error_message = "proxy_port must be between 1024 and 65535 (ports below 1024 are privileged)."
  }
}

variable "frontend_subnet" {
  description = "Subnet of the frontend Docker network"
  type        = string
  default     = "172.30.1.0/24"

  validation {
    condition     = can(cidrhost(var.frontend_subnet, 1))
    error_message = "frontend_subnet must be a valid CIDR such as 172.30.1.0/24."
  }
}

variable "backend_subnet" {
  description = "Subnet of the internal backend Docker network"
  type        = string
  default     = "172.30.2.0/24"

  validation {
    condition     = can(cidrhost(var.backend_subnet, 1))
    error_message = "backend_subnet must be a valid CIDR such as 172.30.2.0/24."
  }
}

variable "docker_host" {
  description = "Docker endpoint: the local socket, or ssh://ubuntu@192.168.56.20"
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "host_ip" {
  description = "Address of the docker host, only used to print the URL"
  type        = string
  default     = "192.168.56.20"
}

variable "postgres_image" {
  description = "PostgreSQL image with a pinned tag"
  type        = string
  default     = "postgres:16-alpine"

  validation {
    condition     = can(regex(":", var.postgres_image)) && !endswith(var.postgres_image, ":latest")
    error_message = "Pin a tag for the PostgreSQL image (no :latest)."
  }
}

variable "nginx_image" {
  description = "Nginx image with a pinned tag"
  type        = string
  default     = "nginx:1.27-alpine"

  validation {
    condition     = can(regex(":", var.nginx_image)) && !endswith(var.nginx_image, ":latest")
    error_message = "Pin a tag for the Nginx image (no :latest)."
  }
}

variable "db_name" {
  description = "Name of the PostgreSQL database"
  type        = string
  default     = "notes"
}

variable "db_user" {
  description = "PostgreSQL user used by the application"
  type        = string
  default     = "notes"
}

variable "container_memory_mb" {
  description = "Memory limit of each container, in MB"
  type        = number
  default     = 256

  validation {
    condition     = var.container_memory_mb >= 64 && var.container_memory_mb <= 2048
    error_message = "container_memory_mb must be between 64 and 2048."
  }
}
