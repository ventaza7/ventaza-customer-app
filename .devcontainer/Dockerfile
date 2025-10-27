# Use Ubuntu as base image
ARG VARIANT="ubuntu-22.04"
FROM mcr.microsoft.com/vscode/devcontainers/base:${VARIANT}

# Arguments
ARG FLUTTER_VERSION="3.16.0"
ARG NODE_VERSION="18"
ARG ANDROID_SDK_VERSION="34"
ARG ANDROID_BUILD_TOOLS_VERSION="34.0.0"

# Set environment variables
ENV FLUTTER_ROOT="/usr/local/flutter"
ENV FLUTTER_HOME="/usr/local/flutter"
ENV PUB_CACHE="/home/vscode/.pub-cache"
ENV ANDROID_HOME="/usr/local/android-sdk"
ENV ANDROID_SDK_ROOT="/usr/local/android-sdk"
ENV PATH="$FLUTTER_ROOT/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
ENV CHROME_EXECUTABLE="/usr/bin/google-chrome-stable"

# Install system dependencies
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get -y install --no-install-recommends \
        curl \
        git \
        unzip \
        xz-utils \
        zip \
        libglu1-mesa \
        openjdk-11-jdk \
        wget \
        gnupg \
        software-properties-common \
        apt-transport-https \
        ca-certificates \
        lsb-release \
        build-essential \
        python3 \
        python3-pip \
        ruby \
        ruby-dev \
        lcov \
        clang \
        cmake \
        ninja-build \
        pkg-config \
        libgtk-3-dev \
        liblzma-dev \
        libstdc++-12-dev \
    && rm -rf /var/lib/apt/lists/*

# Install Google Chrome for Flutter web testing
RUN wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | apt-key add - \
    && echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list \
    && apt-get update \
    && apt-get -y install google-chrome-stable \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js and npm
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - \
    && apt-get install -y nodejs

# Install Docker CLI
RUN curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg \
    && echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null \
    && apt-get update \
    && apt-get install -y docker-ce-cli \
    && rm -rf /var/lib/apt/lists/*

# Install kubectl
RUN curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl" \
    && install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Install Helm
RUN curl https://baltocdn.com/helm/signing.asc | gpg --dearmor | tee /usr/share/keyrings/helm.gpg > /dev/null \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/helm.gpg] https://baltocdn.com/helm/stable/debian/ all main" | tee /etc/apt/sources.list.d/helm-stable-debian.list \
    && apt-get update \
    && apt-get install helm \
    && rm -rf /var/lib/apt/lists/*

# Install ArgoCD CLI
RUN curl -sSL -o argocd-linux-amd64 https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64 \
    && install -m 555 argocd-linux-amd64 /usr/local/bin/argocd \
    && rm argocd-linux-amd64

# Install GitHub CLI
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
    && apt-get update \
    && apt-get install gh -y \
    && rm -rf /var/lib/apt/lists/*

# Install SonarScanner CLI
RUN wget https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-4.8.0.2856-linux.zip \
    && unzip sonar-scanner-cli-4.8.0.2856-linux.zip -d /opt/ \
    && mv /opt/sonar-scanner-4.8.0.2856-linux /opt/sonar-scanner \
    && ln -s /opt/sonar-scanner/bin/sonar-scanner /usr/local/bin/sonar-scanner \
    && rm sonar-scanner-cli-4.8.0.2856-linux.zip

# Install AI/ML tools
RUN pip3 install --no-cache-dir \
        pre-commit \
        black \
        flake8 \
        mypy \
        bandit \
        safety \
        semgrep \
        gitpython \
        requests \
        pyyaml

# Install Ruby gems for Fastlane
RUN gem install fastlane bundler

# Install Flutter
RUN git clone https://github.com/flutter/flutter.git -b stable --depth 1 $FLUTTER_ROOT \
    && chown -R vscode:vscode $FLUTTER_ROOT

# Install Android SDK
RUN mkdir -p $ANDROID_HOME/cmdline-tools \
    && wget https://dl.google.com/android/repository/commandlinetools-linux-9477386_latest.zip \
    && unzip commandlinetools-linux-9477386_latest.zip -d $ANDROID_HOME/cmdline-tools \
    && mv $ANDROID_HOME/cmdline-tools/cmdline-tools $ANDROID_HOME/cmdline-tools/latest \
    && rm commandlinetools-linux-9477386_latest.zip \
    && chown -R vscode:vscode $ANDROID_HOME

# Switch to vscode user
USER vscode

# Create necessary directories
RUN mkdir -p $PUB_CACHE \
    && mkdir -p /home/vscode/.android \
    && mkdir -p /home/vscode/.gradle \
    && mkdir -p /home/vscode/workspace

# Accept Android licenses and install SDK components
RUN yes | sdkmanager --licenses \
    && sdkmanager "platform-tools" "platforms;android-${ANDROID_SDK_VERSION}" "build-tools;${ANDROID_BUILD_TOOLS_VERSION}" \
    && sdkmanager "extras;android;m2repository" "extras;google;m2repository" \
    && sdkmanager "system-images;android-${ANDROID_SDK_VERSION};google_apis;x86_64"

# Configure Flutter
RUN flutter config --no-analytics \
    && flutter config --enable-web \
    && flutter config --enable-linux-desktop \
    && flutter config --enable-macos-desktop \
    && flutter config --enable-windows-desktop \
    && flutter precache

# Install global Dart/Flutter packages
RUN dart pub global activate devtools \
    && dart pub global activate flutter_gen \
    && dart pub global activate very_good_cli \
    && dart pub global activate mason_cli \
    && dart pub global activate fvm \
    && dart pub global activate coverage \
    && dart pub global activate dart_code_metrics

# Install Node.js global packages for AI tools
RUN npm install -g \
        @angular/cli \
        @vue/cli \
        create-react-app \
        typescript \
        eslint \
        prettier \
        @commitlint/cli \
        @commitlint/config-conventional \
        husky \
        lint-staged \
        semantic-release \
        @semantic-release/changelog \
        @semantic-release/git \
        lighthouse \
        @lhci/cli \
        webpack-bundle-analyzer \
        source-map-explorer

# Create development scripts directory
RUN mkdir -p /home/vscode/.local/bin

# Set working directory
WORKDIR /workspace

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD flutter doctor --version || exit 1

# Default command
CMD ["sleep", "infinity"]