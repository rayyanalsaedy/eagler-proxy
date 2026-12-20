FROM eclipse-temurin:25-jre-alpine
WORKDIR /proxy
RUN apk add --no-cache curl jq
RUN H="fill.papermc.io/v3/projects/velocity" && \
    V=$(curl -s "https://$H" | jq -r '.versions | to_entries[0].value[0]') && \
    URL=$(curl -s "https://$H/versions/$V/builds/latest" | jq -r '.downloads."server:default".url') && \
    curl -sSL "$URL" -o velocity.jar
COPY plugins /proxy/plugins
COPY velocity.toml /proxy/velocity.toml
ENV PORT=25577
EXPOSE 25577
CMD ["java", "-Xmx350M", "-jar", "velocity.jar"]
