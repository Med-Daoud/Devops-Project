# ===== Stage 1: Build with Maven & JDK 21 =====
FROM maven:3.9.9-eclipse-temurin-21-alpine AS builder
WORKDIR /build

COPY pom.xml .
RUN mvn -B -q dependency:go-offline

COPY checkstyle.xml spotbugs-security-include.xml spotbugs-security-exclude.xml ./
COPY src ./src
RUN mvn -B package -DskipTests

# ===== Stage 2: Minimal Non-Root Runtime =====
FROM eclipse-temurin:21-jre-alpine AS runtime
WORKDIR /app

RUN apk add --no-cache curl \
    && addgroup -S -g 10001 appgroup \
    && adduser -S -u 10001 -G appgroup -h /app -s /sbin/nologin appuser

COPY --from=builder --chown=appuser:appgroup /build/target/task-api.jar /app/task-api.jar

ENV SERVER_PORT=8080 \
    JAVA_OPTS="-XX:MaxRAMPercentage=75.0 -XX:+ExitOnOutOfMemoryError"

USER 10001:10001
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=25s --retries=3 \
    CMD curl -fsS "http://127.0.0.1:${SERVER_PORT}/health" || exit 1

ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar /app/task-api.jar"]
