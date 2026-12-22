FFROM alpine:latest
RUN apk add --no-cache socat
EXPOSE 25577
CMD ["socat", "TCP-LISTEN:25577,fork,reuseaddr", "TCP:8b9b.falixsrv.me:20070"]
