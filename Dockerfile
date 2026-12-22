# Stage 1: Build JAR once on the native runner platform
FROM --platform=$BUILDPLATFORM maven:3.9.9-eclipse-temurin-17 AS builder
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn -B clean package -DskipTests

# Stage 2: Lightweight Java 17 runtime (built for both amd64 & arm64)
FROM eclipse-temurin:17-jre
WORKDIR /app
ENV REG_NO=FA23-BSE-215
COPY --from=builder /build/target/shopcalc.jar /app/shopcalc.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shopcalc.jar"]
