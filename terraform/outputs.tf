output "app_url" {
  description = "URL to access the Chuck Norris Joke application"
  value       = "http://localhost:${var.nginx_host_port}"
}

output "docker_network" {
  description = "Docker network name"
  value       = docker_network.app_network.name
}

output "app_container_names" {
  description = "Name(s) of the application container(s)"
  value       = docker_container.app[*].name
}

output "nginx_container_name" {
  description = "Name of the NGINX container"
  value       = docker_container.nginx.name
}

output "app_image_id" {
  description = "Built Docker image ID for the Python app"
  value       = docker_image.app.image_id
}

output "nginx_image_id" {
  description = "Built Docker image ID for NGINX"
  value       = docker_image.nginx.image_id
}
