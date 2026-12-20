FROM eclipse-temurin:21-jre-alpine
WORKDIR /proxy
RUN apk add --no-cache curl jq
RUN H="api.papermc.io/v2/projects/velocity" && \
    V=$(curl -s "https://$H" | jq -r '.versions[-1]') && \
    B=$(curl -s "https://$H/versions/$V" | jq -r '.builds[-1]') && \
    curl -sSL "https://$H/versions/$V/builds/$B/downloads/velocity-$V-$B.jar" -o velocity.jar
COPY plugins /proxy/plugins
COPY velocity.toml /proxy/velocity.toml
EXPOSE 8081
CMD ["java", "-Xmx350M", "-jar", "velocity.jar"]
