# GbAdminPanel: build the React frontend, bundle it into the Spring Boot jar as static
# resources, then run the jar on a JRE. One container serves both the UI and /api on 8080.

FROM node:22-bookworm-slim AS frontend
WORKDIR /app
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

FROM maven:3-eclipse-temurin-21 AS backend
WORKDIR /app
COPY backend/pom.xml ./
RUN mvn -B -q dependency:go-offline
COPY backend/src ./src
COPY --from=frontend /app/dist ./src/main/resources/static
RUN mvn -B -q package -DskipTests && cp target/gb-admin-panel-*.jar app.jar

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN addgroup -S gbadmin && adduser -S -G gbadmin gbadmin
COPY --from=backend /app/app.jar ./app.jar
USER gbadmin
ENV GRAPHBUFF_URI=bolt://host.docker.internal:7687 \
    JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75"
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=20s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/api/session >/dev/null || exit 1
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
