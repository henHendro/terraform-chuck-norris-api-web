# ============================================================
# Chuck Norris Joke App — Python on Alpine Linux
# Base image: official vanilla alpine from Docker Hub
# ============================================================
FROM alpine:3.19

RUN apk add --no-cache python3 && \
    addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app
COPY app.py .
RUN chown -R appuser:appgroup /app
USER appuser
EXPOSE 8080


HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO- http://localhost:8080/ > /dev/null || exit 1

CMD ["python3", "app.py"]
