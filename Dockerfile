FROM alpine:latest
RUN apk add --no-cache socat
EXPOSE 25577
CMD ["socat", "TCP-LISTEN:25577,fork,reuseaddr", "TCP:167.235.93.185:20143"]

