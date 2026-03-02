# ============================================================
# Main Terraform Configuration
# Provider: kreuzwerker/docker
# ============================================================

terraform {
  required_version = ">= 1.3.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  # Connects to the local Docker daemon by default.
  # To use a remote daemon, set:
  #   host = "tcp://<remote-ip>:2376"
}

# ── Network ── 
resource "docker_network" "app_network" {
  name   = var.docker_network_name
  driver = "bridge"

  labels {
    label = "app"
    value = var.app_name
  }
  labels {
    label = "environment"
    value = var.environment
  }
}

# ── Build: Python App Image ──
resource "docker_image" "app" {
  name = "${var.app_image_name}:${var.app_image_tag}"

  build {
    context    = var.app_context_path
    dockerfile = "Dockerfile"

    label = {
      "app"         = var.app_name
      "component"   = "backend"
      "environment" = var.environment
    }
  }

  triggers = {
    dir_sha = sha1(join("", [
      filesha1("${var.app_context_path}/Dockerfile"),
      filesha1("${var.app_context_path}/app.py"),
    ]))
  }
}

# ── Build: NGINX Image ──
resource "docker_image" "nginx" {
  name = "${var.nginx_image_name}:${var.nginx_image_tag}"

  build {
    context    = var.nginx_context_path
    dockerfile = "Dockerfile"

    label = {
      "app"         = var.app_name
      "component"   = "proxy"
      "environment" = var.environment
    }
  }

  triggers = {
    dir_sha = sha1(join("", [
      filesha1("${var.nginx_context_path}/Dockerfile"),
      filesha1("${var.nginx_context_path}/default.conf"),
    ]))
  }
}

# ── Container: Python App ──
resource "docker_container" "app" {
  count = var.app_replicas
  name  = count.index == 0 ? "${var.app_name}-app" : "${var.app_name}-app-${count.index}"
  image = docker_image.app.image_id

  restart = "unless-stopped"

  networks_advanced {
    name    = docker_network.app_network.name
    # The NGINX config uses "app" as the upstream hostname
    aliases = ["app"]
  }

  # The app is NOT exposed directly on the host — only via NGINX
  ports {
    internal = var.app_port
    # No external port mapping: traffic flows only through NGINX
  }

  env = [
    "ENV=${var.environment}",
    "APP_PORT=${var.app_port}",
  ]

  labels {
    label = "app"
    value = var.app_name
  }
  labels {
    label = "component"
    value = "backend"
  }

  # Wait for network to be ready
  depends_on = [docker_network.app_network]
}

# ── Container: NGINX Proxy ──
resource "docker_container" "nginx" {
  name  = "${var.app_name}-nginx"
  image = docker_image.nginx.image_id

  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.app_network.name
  }

  ports {
    internal = 80
    external = var.nginx_host_port
  }

  labels {
    label = "app"
    value = var.app_name
  }
  labels {
    label = "component"
    value = "proxy"
  }

  depends_on = [docker_container.app]
}
