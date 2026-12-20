FROM eclipse-temurin:21-jre-alpine
WORKDIR /proxy
COPY velocity.jar /proxy/velocity.jar
COPY plugins /proxy/plugins
COPY velocity.toml /proxy/velocity.toml
EXPOSE 8081
CMD ["java", "-Xmx350M", "-jar", "velocity.jar"]
