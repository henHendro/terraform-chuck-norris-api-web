# ============================================================
# Variables — modify these to deploy different modules
# ============================================================

variable "app_name" {
  description = "Name of the application (used as prefix for all resources)"
  type        = string
  default     = "chuck-norris"
}

variable "app_image_name" {
  description = "Docker image name for the Python application"
  type        = string
  default     = "chuck-norris-app"
}

variable "app_image_tag" {
  description = "Docker image tag for the Python application"
  type        = string
  default     = "latest"
}

variable "nginx_image_name" {
  description = "Docker image name for the NGINX proxy"
  type        = string
  default     = "chuck-norris-nginx"
}

variable "nginx_image_tag" {
  description = "Docker image tag for the NGINX proxy"
  type        = string
  default     = "latest"
}

variable "app_port" {
  description = "Internal port the Python application listens on"
  type        = number
  default     = 8080
}

variable "nginx_host_port" {
  description = "Host port exposed by NGINX (the public-facing port)"
  type        = number
  default     = 80
}

variable "app_replicas" {
  description = "Number of application container replicas"
  type        = number
  default     = 1
}

variable "docker_network_name" {
  description = "Name of the Docker network to create"
  type        = string
  default     = "chuck-norris-network"
}

variable "app_context_path" {
  description = "Relative path to the app Docker build context (from terraform directory)"
  type        = string
  default     = "../app"
}

variable "nginx_context_path" {
  description = "Relative path to the nginx Docker build context (from terraform directory)"
  type        = string
  default     = "../nginx"
}

variable "environment" {
  description = "Environment label (dev, staging, prod)"
  type        = string
  default     = "dev"
}
