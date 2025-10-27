# =============================================================================
# Dockerfile for Ventaza Customer Flutter App
# =============================================================================
# This Dockerfile creates a containerized environment for building and running
# the Ventaza Customer Flutter application with support for both development
# and production environments.
# =============================================================================

# -----------------------------------------------------------------------------
# Stage 1: Flutter Build Environment
# -----------------------------------------------------------------------------
# Use the official Flutter image as the base for building the application
FROM cirrusci/flutter:3.16.0 AS flutter-build

# Set build arguments for environment configuration
ARG BUILD_ENV=production
ARG FLUTTER_CHANNEL=stable

# Set environment variables
ENV FLUTTER_ROOT=/opt/flutter
ENV PATH="$FLUTTER_ROOT/bin:$PATH"
ENV DEBIAN_FRONTEND=noninteractive

# Set working directory
WORKDIR /app

# Update system packages and install dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    openjdk-11-jdk \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Set JAVA_HOME for Android builds
ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64

# Install Android SDK (required for Flutter Android builds)
ENV ANDROID_SDK_ROOT=/opt/android-sdk
RUN mkdir -p ${ANDROID_SDK_ROOT}/cmdline-tools && \
    wget -q https://dl.google.com/android/repository/commandlinetools-linux-8512546_latest.zip && \
    unzip commandlinetools-linux-8512546_latest.zip -d ${ANDROID_SDK_ROOT}/cmdline-tools && \
    mv ${ANDROID_SDK_ROOT}/cmdline-tools/cmdline-tools ${ANDROID_SDK_ROOT}/cmdline-tools/latest && \
    rm commandlinetools-linux-8512546_latest.zip

# Add Android SDK to PATH
ENV PATH="${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin:${ANDROID_SDK_ROOT}/platform-tools:${PATH}"

# Accept Android SDK licenses and install required components
RUN yes | sdkmanager --licenses && \
    sdkmanager "platform-tools" "platforms;android-33" "build-tools;33.0.0"

# Verify Flutter installation and accept licenses
RUN flutter doctor --android-licenses
RUN flutter doctor -v

# Copy pubspec files first for better Docker layer caching
COPY pubspec.yaml pubspec.lock ./

# Get Flutter dependencies
RUN flutter pub get

# Copy the entire application source code
COPY . .

# Clean any previous builds
RUN flutter clean

# Generate code if needed (for build_runner, etc.)
RUN flutter pub run build_runner build --delete-conflicting-outputs || true

# Build the Flutter web application
RUN flutter build web --release --dart-define=FLUTTER_WEB_USE_SKIA=true

# Build Android APK (optional, can be enabled based on needs)
# RUN flutter build apk --release --split-per-abi

# -----------------------------------------------------------------------------
# Stage 2: Web Server for Flutter Web App
# -----------------------------------------------------------------------------
# Use nginx to serve the Flutter web application
FROM nginx:alpine AS web-server

# Install additional tools
RUN apk add --no-cache \
    curl \
    bash

# Copy the built Flutter web app from the previous stage
COPY --from=flutter-build /app/build/web /usr/share/nginx/html

# Copy custom nginx configuration
COPY docker_config/nginx.conf /etc/nginx/nginx.conf

# Create nginx user and set permissions
RUN addgroup -g 1001 -S nginx-user && \
    adduser -S -D -H -u 1001 -h /var/cache/nginx -s /sbin/nologin -G nginx-user -g nginx-user nginx-user && \
    chown -R nginx-user:nginx-user /usr/share/nginx/html && \
    chown -R nginx-user:nginx-user /var/cache/nginx && \
    chown -R nginx-user:nginx-user /var/log/nginx && \
    chown -R nginx-user:nginx-user /etc/nginx/conf.d

# Switch to non-root user
USER nginx-user

# Expose port 80
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/ || exit 1

# Start nginx
CMD ["nginx", "-g", "daemon off;"]

# -----------------------------------------------------------------------------
# Stage 3: Development Environment (Optional)
# -----------------------------------------------------------------------------
FROM flutter-build AS development

# Install additional development tools
RUN apt-get update && apt-get install -y \
    vim \
    nano \
    htop \
    tree \
    && rm -rf /var/lib/apt/lists/*

# Set development environment variables
ENV FLUTTER_ENV=development
ENV DEBUG=true

# Expose Flutter development server port
EXPOSE 3000

# Create a volume for source code (for development hot reload)
VOLUME ["/app"]

# Default command for development
CMD ["flutter", "run", "-d", "web-server", "--web-port", "3000", "--web-hostname", "0.0.0.0"]

# -----------------------------------------------------------------------------
# Stage 4: Production Environment
# -----------------------------------------------------------------------------
FROM web-server AS production

# Set production environment variables
ENV NODE_ENV=production
ENV FLUTTER_ENV=production

# Remove unnecessary files and optimize for production
RUN rm -rf /usr/share/nginx/html/assets/fonts/*.ttf.bak || true && \
    rm -rf /usr/share/nginx/html/assets/images/*.bak || true

# Add production-specific nginx configuration
COPY docker_config/nginx-prod.conf /etc/nginx/conf.d/default.conf

# Production health check with more strict requirements
HEALTHCHECK --interval=15s --timeout=2s --start-period=10s --retries=5 \
    CMD curl -f http://localhost/ || exit 1

# Labels for better container management
LABEL maintainer="Ventaza Development Team"
LABEL version="1.0.0"
LABEL description="Ventaza Customer Flutter Web Application"
LABEL environment="production"

# -----------------------------------------------------------------------------
# Build Instructions:
# -----------------------------------------------------------------------------
# Development build:
#   docker build --target development -t ventaza-customer:dev .
#
# Production build:
#   docker build --target production -t ventaza-customer:prod .
#
# Web server only:
#   docker build --target web-server -t ventaza-customer:web .
#
# Custom build with environment:
#   docker build --build-arg BUILD_ENV=staging -t ventaza-customer:staging .
# -----------------------------------------------------------------------------