# Build multi-stage para otimização
FROM quay.io/quarkus/ubi-quarkus-mandrel-builder-image:jdk-17 AS build
COPY --chown=quarkus:quarkus mvnw /code/mvnw
COPY --chown=quarkus:quarkus .mvn /code/.mvn
COPY --chown=quarkus:quarkus pom.xml /code/
USER quarkus
WORKDIR /code
RUN ./mvnw -B org.apache.maven.plugins:maven-dependency-plugin:3.1.2:go-offline
COPY src /code/src
RUN ./mvnw package

FROM openjdk:17-jdk-slim
WORKDIR /work/
COPY --from=build /code/target/quarkus-app/ /work/
RUN chown 1001 /work
EXPOSE 8080
USER 1001
CMD ["java", "-jar", "/work/quarkus-run.jar"]
