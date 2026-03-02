# ============================================================
# NGINX Reverse Proxy — built on Alpine Linux
# Base image: official vanilla alpine from Docker Hub
# ============================================================
FROM alpine:3.19

RUN apk add --no-cache nginx && \
    rm -f /etc/nginx/http.d/default.conf

COPY default.conf /etc/nginx/http.d/default.conf

RUN mkdir -p /var/log/nginx /var/cache/nginx /run/nginx && \
    chown -R nginx:nginx /var/log/nginx /var/cache/nginx /run/nginx

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO- http://localhost/health > /dev/null || exit 1

CMD ["nginx", "-g", "daemon off;"]
