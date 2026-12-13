output "url" {
  description = "Address of the application from the host"
  value       = "http://${var.host_ip}:${var.proxy_port}"
}

output "containers" {
  description = "Names of the three containers"
  value = {
    proxy = docker_container.proxy.name
    app   = docker_container.app.name
    db    = docker_container.db.name
  }
}

output "db_password" {
  description = "Generated PostgreSQL password (hidden in the CLI, but present in the state)"
  value       = random_password.db.result
  sensitive   = true
}
