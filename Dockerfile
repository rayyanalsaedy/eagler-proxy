FROM alpine:latest
RUN apk add --no-cache socat
CMD ["sh", "-c", "socat TCP-LISTEN:${PORT:-10000},fork,reuseaddr TCP:157.90.205.61:20278"]
