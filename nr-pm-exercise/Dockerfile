# Multi-stage Docker build for New Relic PM Exercise Application
FROM openjdk:17-jdk-slim as builder

# Set working directory
WORKDIR /app

# Copy Maven files
COPY pom.xml .
COPY .mvn .mvn
COPY mvnw .

# Download dependencies
RUN ./mvnw dependency:go-offline -B

# Copy source code
COPY src src

# Build the application
RUN ./mvnw clean package -DskipTests

# Runtime stage
FROM openjdk:17-jre-slim

# Install New Relic agent
RUN apt-get update && apt-get install -y wget && rm -rf /var/lib/apt/lists/*

# Download New Relic Java agent
RUN wget -O /opt/newrelic.jar https://download.newrelic.com/newrelic/java-agent/newrelic-agent/current/newrelic.jar

# Set working directory
WORKDIR /app

# Copy the built JAR file
COPY --from=builder /app/target/*.jar app.jar

# Copy New Relic configuration
COPY newrelic.yml .

# Create logs directory
RUN mkdir -p logs

# Set environment variables
ENV JAVA_OPTS="-javaagent:/opt/newrelic.jar -Dnewrelic.config.file=/app/newrelic.yml"
ENV NEW_RELIC_APP_NAME="NR-PM-Exercise"
ENV NEW_RELIC_LOG_LEVEL="info"

# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:8080/actuator/health || exit 1

# Run the application
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
