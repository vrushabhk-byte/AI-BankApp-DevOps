# Build stage
FROM eclipse-temurin:21-jdk-alpine AS build

WORKDIR /app

COPY . .

RUN chmod +x mvnw && ./mvnw clean package -DskipTests -B


# Runtime stage
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Use an alternate Alpine mirror for reliable package downloads
RUN sed -i 's|https://dl-cdn.alpinelinux.org/alpine|https://mirror.leaseweb.com/alpine|g' /etc/apk/repositories \
    && apk update --no-progress \
    && apk upgrade --no-cache \
    && rm -rf /var/cache/apk/*

# Create a non-root user
RUN addgroup -S devsecops \
    && adduser -S -G devsecops devsecops

USER devsecops

# Copy application artifact
COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
