FROM eclipse-temurin:21-jre-alpine
WORKDIR /proxy
RUN apk add --no-cache curl && mkdir -p plugins/eaglerxserver && \
    curl -fL "https://papermc.io" -o velocity.jar && \
    curl -fL "https://github.com" -o plugins/EaglerXServer.jar && \
    curl -fL "https://modrinth.com" -o plugins/ViaVersion.jar && \
    curl -fL "https://modrinth.com" -o plugins/ViaBackwards.jar
COPY velocity.toml .
COPY listeners.yml plugins/eaglerxserver/listeners.yml
CMD ["java", "-Xms256M", "-Xmx384M", "-jar", "velocity.jar"]
