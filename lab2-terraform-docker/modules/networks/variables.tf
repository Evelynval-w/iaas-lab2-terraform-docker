variable "project" {
  description = "Project name, used as a prefix"
  type        = string
}

variable "frontend_subnet" {
  description = "Subnet of the frontend network"
  type        = string
}

variable "backend_subnet" {
  description = "Subnet of the backend network"
  type        = string
}

variable "labels" {
  description = "Labels added to every network"
  type        = map(string)
  default     = {}
}
