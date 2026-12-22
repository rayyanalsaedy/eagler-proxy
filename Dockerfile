FROM alpine:latest
RUN apk add --no-cache socat
CMD ["sh", "-c", "socat TCP-LISTEN:${PORT:-10000},fork,reuseaddr TCP:167.235.93.185:20143"]
