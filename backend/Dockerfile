FROM eclipse-temurin:17-jdk-jammy AS build
WORKDIR /src
COPY gradlew gradlew.bat build.gradle settings.gradle gradle.properties ./
COPY gradle ./gradle
RUN chmod +x gradlew
COPY src ./src
RUN ./gradlew --no-daemon bootJar
FROM eclipse-temurin:17-jre-jammy
RUN groupadd -r conecta && useradd -r -g conecta conecta
WORKDIR /app
COPY --from=build /src/build/libs/conecta-plus-api-0.1.0.jar app.jar
USER conecta
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --start-period=90s --retries=10 CMD curl -fsS http://localhost:8080/api/health || exit 1
ENTRYPOINT ["java","-Xms64m","-Xmx384m","-jar","app.jar"]
