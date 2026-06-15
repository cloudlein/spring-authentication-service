# --------------------------------------------------------------
#  Build stage – compile the Spring Boot application
# --------------------------------------------------------------
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /app

# Cache Maven dependencies first (if you use Maven)
COPY pom.xml ./
RUN ./mvnw -q dependency:go-offline

# Copy source and build the JAR
COPY src ./src
RUN ./mvnw -q package -DskipTests

# --------------------------------------------------------------
#  Runtime stage – thin, non‑root image
# --------------------------------------------------------------
FROM eclipse-temurin:21-jre-alpine AS runtime

# Create a non‑root user (UID/GID 1000 is safe on most hosts)
RUN addgroup -g 1000 -S appgroup && \
    adduser -S appuser -G appgroup -u 1000

WORKDIR /app
COPY --from=build /app/target/*.jar app.jar

# Drop privileges
USER 1000

# Expose the default Spring Boot port (change if you configure another)
EXPOSE 8080

# Spring Boot’s default health endpoint is /actuator/health
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD wget -qO- http://localhost:8080/actuator/health | grep -q '"status":"UP"' || exit 1

ENTRYPOINT ["java","-jar","app.jar"]
