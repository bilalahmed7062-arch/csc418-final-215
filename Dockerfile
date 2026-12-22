# Stage 1: Build with Maven on JDK 17
FROM maven:3.9.9-eclipse-temurin-17 AS builder
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

# Stage 2: Lightweight Java 17 runtime
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
ENV REG_NO=FA23-BSE-215
COPY --from=builder /build/target/shopcalc.jar /app/shopcalc.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shopcalc.jar"]
