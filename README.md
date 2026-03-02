# 🤜 Chuck Norris Joke App — IaC Deployment with Terraform

A fully containerized web application that fetches and displays Chuck Norris jokes from [api.chucknorris.io](https://api.chucknorris.io/), deployed via **Terraform** using the **Docker provider**.

---

## Architecture Overview

```
User Browser
     │
     ▼  port 80
┌─────────────┐
│   NGINX     │  ← Reverse Proxy (Alpine + NGINX)
│  Container  │
└──────┬──────┘
       │  port 8080 (internal, Docker network only)
       ▼
┌─────────────┐
│  Python App │  ← HTTP Server (Alpine + Python 3, stdlib only)
│  Container  │     fetches jokes from api.chucknorris.io
└─────────────┘
       │
       ▼
Docker Bridge Network ("chuck-norris-network")
```

**Key design decisions:**
- Both images are built from `alpine:3.19` (official vanilla Alpine Linux) — no pre-built app images.
- The Python app uses **only the standard library** — no pip, no external packages.
- NGINX acts as a reverse proxy and is the only container with a host port binding.
- The app container is reachable only inside the Docker network (via the `app` alias).

---

## Project Structure

```
chuck-norris-app/
├── app/
│   ├── app.py              # Python HTTP server (fetches & renders jokes)
│   └── Dockerfile          # Builds app image from alpine:3.19
├── nginx/
│   ├── Dockerfile          # Builds NGINX image from alpine:3.19
│   ├── nginx.conf          # Main NGINX config
│   └── default.conf        # Virtual host / proxy config
├── terraform/
│   ├── main.tf             # Core resources: network, images, containers
│   ├── variables.tf        # All input variables (documented)
│   ├── outputs.tf          # Useful outputs after apply
│   ├── terraform.tfvars               # Default values
│   └── terraform.tfvars.prod.example  # Production override example
├── docker-compose.yml      # For run terraform command
└── README.md               # This file
```

---

## Prerequisites

| Tool      | Version   | Install                              |
|-----------|-----------|--------------------------------------|
| Docker    | ≥ 24.0    | https://docs.docker.com/get-docker/  |

Verify your setup:
```bash
docker --version
```

---

## Quick Start — Terraform Deployment

### 1. Clone / enter the project
```bash
cd chuck-norris-app/terraform
```

### 2. Initialize Terraform
Downloads the `kreuzwerker/docker` provider:
```bash
docker compose run --rm terraform init
```

### 3. Review the plan
```bash
docker compose run --rm terraform plan
```

### 4. Deploy
```bash
docker compose run --rm terraform apply
```
Type `yes` when prompted. Terraform will:
1. Create a Docker bridge network
2. Build the Python app image from `../app`
3. Build the NGINX image from `../nginx`
4. Start the app container (internal only)
5. Start the NGINX container (port 80 → host)

### 5. Access the app
```
http://localhost
```
Refresh the page to get a new joke each time!

### 6. Destroy / teardown
```bash
docker compose run --rm terraform destroy
```
---

## Configuration — Variables Reference

All variables are defined in `terraform/variables.tf` and can be overridden in `terraform.tfvars`.

| Variable             | Default                  | Description                                      |
|----------------------|--------------------------|--------------------------------------------------|
| `app_name`           | `chuck-norris`           | Prefix for all Docker resource names             |
| `app_image_name`     | `chuck-norris-app`       | Docker image name for the Python app             |
| `app_image_tag`      | `latest`                 | Docker image tag for the Python app              |
| `nginx_image_name`   | `chuck-norris-nginx`     | Docker image name for NGINX                      |
| `nginx_image_tag`    | `latest`                 | Docker image tag for NGINX                       |
| `app_port`           | `8080`                   | Port the Python app listens on (internal)        |
| `nginx_host_port`    | `80`                     | Host port exposed by NGINX                       |
| `app_replicas`       | `1`                      | Number of app container replicas                 |
| `docker_network_name`| `chuck-norris-network`   | Docker bridge network name                       |
| `app_context_path`   | `../app`                 | Path to app Dockerfile directory                 |
| `nginx_context_path` | `../nginx`               | Path to nginx Dockerfile directory               |
| `environment`        | `dev`                    | Environment label (`dev`, `staging`, `prod`)     |

---

## How It Works

### Python App (`app/app.py`)
- Uses Python's built-in `http.server` and `urllib` modules — **zero external dependencies**.
- On each `GET /` request, it calls `https://api.chucknorris.io/jokes/random`.
- Renders a styled HTML page with the joke inline (server-side rendering).
- Handles API timeouts gracefully with a fallback error message.

### NGINX (`nginx/`)
- Listens on port 80 and proxies all requests to the `app` container on port 8080.
- Provides a `/health` endpoint for container health checks.
- Sets proper `X-Forwarded-*` headers.

### Terraform (`terraform/`)
- Uses the [`kreuzwerker/docker`](https://registry.terraform.io/providers/kreuzwerker/docker/latest) provider.
- `docker_image` resources **build** images from local Dockerfiles (no pre-built images pulled).
- `triggers` on `docker_image` resources ensure images are **rebuilt** when source files change.
- All resource names are derived from `var.app_name`, making the code **fully reusable**.

---

## Reusability Guide for Colleagues

This project is designed to be a **reusable template**. To deploy a different module:

1. **Swap the application**: Replace files in `app/` with your own service.
2. **Swap the NGINX**: Update `nginx/` configs, or set `nginx_host_port` to a different port.
3. **Scale**: Set `app_replicas = 2` (or more) in `terraform.tfvars`.
4. **Remote Docker host**: Set `host` in the `provider "docker"` block in `main.tf`.

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Port 80 already in use | Change `nginx_host_port = 8080` in `terraform.tfvars` |
