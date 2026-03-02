# ============================================================
# Default variable values for the Chuck Norris App
# Copy this file and modify for different environments
# ============================================================

app_name            = "chuck-norris"
app_image_name      = "chuck-norris-app"
app_image_tag       = "1.0.0"
nginx_image_tag     = "1.0.0"
nginx_image_name    = "chuck-norris-nginx"
app_port            = 8080
nginx_host_port     = 80
app_replicas        = 1
docker_network_name = "chuck-norris-network"
app_context_path    = "../app"
nginx_context_path  = "../nginx"
environment         = "dev"
