output "frontend_name" {
  description = "Name of the frontend network"
  value       = docker_network.frontend.name
}

output "backend_name" {
  description = "Name of the backend network"
  value       = docker_network.backend.name
}
