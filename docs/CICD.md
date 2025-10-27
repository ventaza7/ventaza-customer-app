# CI/CD Pipeline Documentation

This document provides detailed information about the Continuous Integration and Continuous Deployment (CI/CD) pipeline for the Ventaza Customer app.

## Table of Contents

- [Overview](#overview)
- [Pipeline Architecture](#pipeline-architecture)
- [Xcode Cloud Setup](#xcode-cloud-setup)
- [GitHub Actions Setup](#github-actions-setup)
- [Environment Management](#environment-management)
- [Deployment Strategies](#deployment-strategies)
- [Security & Code Signing](#security--code-signing)
- [Monitoring & Notifications](#monitoring--notifications)
- [Troubleshooting](#troubleshooting)
- [Best Practices](#best-practices)

## Overview

The Ventaza Customer app uses a dual CI/CD approach:

1. **Xcode Cloud** - Apple's native CI/CD solution for iOS
2. **GitHub Actions** - Cross-platform CI/CD for both iOS and Android

### Key Features

- ✅ Automated testing on every commit
- ✅ Environment-specific builds (dev, beta, production)
- ✅ Automatic code signing and provisioning
- ✅ TestFlight and App Store deployment
- ✅ Slack notifications for build status
- ✅ Artifact management and retention
- ✅ Performance monitoring and reporting

## Pipeline Architecture

```mermaid
graph TD
    A[Code Push] --> B{Branch?}
    B -->|develop/beta| C[Beta Pipeline]
    B -->|main/master| D[Production Pipeline]
    B -->|feature/*| E[Feature Pipeline]
    
    C --> F[Flutter Tests]
    D --> F
    E --> F
    
    F --> G[Build iOS]
    F --> H[Build Android]
    
    G --> I[Code Signing]
    H --> J[APK/AAB Generation]
    
    I --> K[TestFlight Upload]
    I --> L[App Store Upload]
    
    J --> M[Play Store Upload]
    
    K --> N[Slack Notification]
    L --> N
    M --> N
```

## Xcode Cloud Setup

### Configuration Files

#### 1. Pre-build Script (`.xcode-cloud/ci_pre_xcodebuild.sh`)

```bash
#!/bin/bash
set -e

echo "🚀 Starting Xcode Cloud pre-build script"

# Environment detection
if [[ "$CI_BRANCH" == "main" || "$CI_BRANCH" == "master" ]]; then
    ENVIRONMENT="production"
elif [[ "$CI_BRANCH" == "develop" || "$CI_BRANCH" == "beta" ]]; then
    ENVIRONMENT="beta"
else
    ENVIRONMENT="development"
fi

echo "📱 Building for environment: $ENVIRONMENT"

# Set environment variables
export ENVIRONMENT=$ENVIRONMENT
export BUILD_NUMBER=$CI_BUILD_NUMBER

# Flutter setup
echo "🔧 Setting up Flutter environment"
export PATH="$PATH:$HOME/flutter/bin"

# Update build number
echo "📝 Updating build number to $CI_BUILD_NUMBER"
sed -i '' "s/version: .*/version: 1.0.0+$CI_BUILD_NUMBER/" pubspec.yaml

# Install dependencies
echo "📦 Installing Flutter dependencies"
flutter pub get

# Generate code
echo "🔨 Generating Dart code"
flutter packages pub run build_runner build --delete-conflicting-outputs

# iOS setup
echo "🍎 Setting up iOS dependencies"
cd ios
pod install --repo-update
cd ..

# Environment configuration
echo "⚙️ Applying environment configuration"
cp "ios/Config/$ENVIRONMENT.xcconfig" "ios/Flutter/Environment.xcconfig"

echo "✅ Pre-build script completed successfully"
```

#### 2. Workflow Configuration (`xcode-cloud.yml`)

```yaml
version: 1

workflows:
  beta-deployment:
    name: "Beta Deployment"
    description: "Build and deploy beta version to TestFlight"
    
    trigger:
      branches:
        - develop
        - beta
    
    environment:
      flutter: stable
      xcode: latest
      
    steps:
      - name: "Environment Setup"
        script: |
          echo "Setting up environment for beta deployment"
          
      - name: "Pre-build"
        script: ".xcode-cloud/ci_pre_xcodebuild.sh"
        
      - name: "Test"
        action: test
        scheme: Runner
        destination: platform=iOS Simulator,name=iPhone 14
        
      - name: "Archive"
        action: archive
        scheme: Runner
        destination: generic/platform=iOS
        
      - name: "Export IPA"
        action: export
        options: "ios/ExportOptions-Beta.plist"
        
      - name: "Upload to TestFlight"
        action: upload
        destination: testflight
        
    notifications:
      slack:
        webhook: $SLACK_WEBHOOK_URL
        channel: "#ios-builds"
        
  production-deployment:
    name: "Production Deployment"
    description: "Build and deploy production version to App Store"
    
    trigger:
      branches:
        - main
        - master
      tags:
        - "v*"
    
    environment:
      flutter: stable
      xcode: latest
      
    steps:
      - name: "Environment Setup"
        script: |
          echo "Setting up environment for production deployment"
          
      - name: "Pre-build"
        script: ".xcode-cloud/ci_pre_xcodebuild.sh"
        
      - name: "Test"
        action: test
        scheme: Runner
        destination: platform=iOS Simulator,name=iPhone 14
        
      - name: "Archive"
        action: archive
        scheme: Runner
        destination: generic/platform=iOS
        
      - name: "Export IPA"
        action: export
        options: "ios/ExportOptions-Production.plist"
        
      - name: "Upload to App Store"
        action: upload
        destination: appstore
        
    notifications:
      slack:
        webhook: $SLACK_WEBHOOK_URL
        channel: "#ios-builds"

settings:
  code_signing:
    automatic: true
    team_id: $APPLE_TEAM_ID
    
  build_settings:
    FLUTTER_BUILD_MODE: release
    ENABLE_BITCODE: false
    
  environment_variables:
    FLUTTER_ROOT: $FLUTTER_ROOT
    CI_BUILD_NUMBER: $CI_BUILD_NUMBER
    
  artifacts:
    retention_days: 30
    
  notifications:
    email:
      - developer@ventaza.com
    slack:
      webhook: $SLACK_WEBHOOK_URL
```

## GitHub Actions Setup

### Workflow Files

#### 1. Beta Deployment (`.github/workflows/ios-beta.yml`)

```yaml
name: iOS Beta Deployment

on:
  push:
    branches: [develop, beta]
  pull_request:
    branches: [develop, beta]

env:
  FLUTTER_VERSION: '3.16.0'
  XCODE_VERSION: '15.0'

jobs:
  test:
    name: Run Tests
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          
      - name: Install dependencies
        run: flutter pub get
        
      - name: Run tests
        run: flutter test
        
      - name: Upload test results
        uses: actions/upload-artifact@v3
        if: always()
        with:
          name: test-results
          path: test-results.xml

  build-ios:
    name: Build iOS Beta
    runs-on: macos-latest
    needs: test
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          
      - name: Setup Xcode
        uses: maxim-lobanov/setup-xcode@v1
        with:
          xcode-version: ${{ env.XCODE_VERSION }}
          
      - name: Install dependencies
        run: |
          flutter pub get
          cd ios && pod install && cd ..
          
      - name: Generate code
        run: flutter packages pub run build_runner build --delete-conflicting-outputs
        
      - name: Configure environment
        run: |
          cp ios/Config/beta.xcconfig ios/Flutter/Environment.xcconfig
          
      - name: Import Code Signing Certificates
        uses: apple-actions/import-codesign-certs@v2
        with:
          p12-file-base64: ${{ secrets.IOS_DISTRIBUTION_CERTIFICATE }}
          p12-password: ${{ secrets.IOS_CERTIFICATE_PASSWORD }}
          
      - name: Download Provisioning Profile
        uses: apple-actions/download-provisioning-profiles@v1
        with:
          bundle-id: com.ventaza.customer.beta
          profile-type: IOS_APP_STORE
          issuer-id: ${{ secrets.APPSTORE_ISSUER_ID }}
          api-key-id: ${{ secrets.APPSTORE_KEY_ID }}
          api-private-key: ${{ secrets.APPSTORE_PRIVATE_KEY }}
          
      - name: Build iOS
        run: |
          flutter build ios --release --no-codesign
          
      - name: Archive iOS
        run: |
          xcodebuild -workspace ios/Runner.xcworkspace \
                     -scheme Runner \
                     -configuration Release \
                     -destination generic/platform=iOS \
                     -archivePath build/ios/Runner.xcarchive \
                     archive
                     
      - name: Export IPA
        run: |
          xcodebuild -exportArchive \
                     -archivePath build/ios/Runner.xcarchive \
                     -exportPath build/ios/ipa \
                     -exportOptionsPlist ios/ExportOptions-Beta.plist
                     
      - name: Upload to TestFlight
        uses: apple-actions/upload-testflight-build@v1
        with:
          app-path: build/ios/ipa/Runner.ipa
          issuer-id: ${{ secrets.APPSTORE_ISSUER_ID }}
          api-key-id: ${{ secrets.APPSTORE_KEY_ID }}
          api-private-key: ${{ secrets.APPSTORE_PRIVATE_KEY }}
          
      - name: Notify Slack
        uses: 8398a7/action-slack@v3
        if: always()
        with:
          status: ${{ job.status }}
          channel: '#ios-builds'
          webhook_url: ${{ secrets.SLACK_WEBHOOK_URL }}
```

#### 2. Production Deployment (`.github/workflows/ios-production.yml`)

```yaml
name: iOS Production Deployment

on:
  push:
    branches: [main, master]
    tags: ['v*']

env:
  FLUTTER_VERSION: '3.16.0'
  XCODE_VERSION: '15.0'

jobs:
  test:
    name: Run Tests
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          
      - name: Install dependencies
        run: flutter pub get
        
      - name: Run tests
        run: flutter test
        
      - name: Run integration tests
        run: flutter test integration_test/

  build-ios:
    name: Build iOS Production
    runs-on: macos-latest
    needs: test
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          
      - name: Setup Xcode
        uses: maxim-lobanov/setup-xcode@v1
        with:
          xcode-version: ${{ env.XCODE_VERSION }}
          
      - name: Install dependencies
        run: |
          flutter pub get
          cd ios && pod install && cd ..
          
      - name: Generate code
        run: flutter packages pub run build_runner build --delete-conflicting-outputs
        
      - name: Configure environment
        run: |
          cp ios/Config/production.xcconfig ios/Flutter/Environment.xcconfig
          
      - name: Import Code Signing Certificates
        uses: apple-actions/import-codesign-certs@v2
        with:
          p12-file-base64: ${{ secrets.IOS_DISTRIBUTION_CERTIFICATE }}
          p12-password: ${{ secrets.IOS_CERTIFICATE_PASSWORD }}
          
      - name: Download Provisioning Profile
        uses: apple-actions/download-provisioning-profiles@v1
        with:
          bundle-id: com.ventaza.customer
          profile-type: IOS_APP_STORE
          issuer-id: ${{ secrets.APPSTORE_ISSUER_ID }}
          api-key-id: ${{ secrets.APPSTORE_KEY_ID }}
          api-private-key: ${{ secrets.APPSTORE_PRIVATE_KEY }}
          
      - name: Build iOS
        run: |
          flutter build ios --release --no-codesign
          
      - name: Archive iOS
        run: |
          xcodebuild -workspace ios/Runner.xcworkspace \
                     -scheme Runner \
                     -configuration Release \
                     -destination generic/platform=iOS \
                     -archivePath build/ios/Runner.xcarchive \
                     archive
                     
      - name: Export IPA
        run: |
          xcodebuild -exportArchive \
                     -archivePath build/ios/Runner.xcarchive \
                     -exportPath build/ios/ipa \
                     -exportOptionsPlist ios/ExportOptions-Production.plist
                     
      - name: Upload to App Store
        uses: apple-actions/upload-testflight-build@v1
        with:
          app-path: build/ios/ipa/Runner.ipa
          issuer-id: ${{ secrets.APPSTORE_ISSUER_ID }}
          api-key-id: ${{ secrets.APPSTORE_KEY_ID }}
          api-private-key: ${{ secrets.APPSTORE_PRIVATE_KEY }}
          
      - name: Notify Slack
        uses: 8398a7/action-slack@v3
        if: always()
        with:
          status: ${{ job.status }}
          channel: '#ios-builds'
          webhook_url: ${{ secrets.SLACK_WEBHOOK_URL }}
```

## Environment Management

### Environment Configuration Files

#### Development (`ios/Config/development.xcconfig`)
```
BUNDLE_ID = com.ventaza.customer.dev
DISPLAY_NAME = Ventaza Dev
API_BASE_URL = https://dev-api.ventaza.com
ENVIRONMENT = development
```

#### Beta (`ios/Config/beta.xcconfig`)
```
BUNDLE_ID = com.ventaza.customer.beta
DISPLAY_NAME = Ventaza Beta
API_BASE_URL = https://beta-api.ventaza.com
ENVIRONMENT = beta
```

#### Production (`ios/Config/production.xcconfig`)
```
BUNDLE_ID = com.ventaza.customer
DISPLAY_NAME = Ventaza
API_BASE_URL = https://api.ventaza.com
ENVIRONMENT = production
```

### Export Options

#### Beta Export (`ios/ExportOptions-Beta.plist`)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>app-store</string>
    <key>teamID</key>
    <string>YOUR_TEAM_ID</string>
    <key>uploadBitcode</key>
    <false/>
    <key>uploadSymbols</key>
    <true/>
    <key>compileBitcode</key>
    <false/>
    <key>destination</key>
    <string>upload</string>
    <key>signingStyle</key>
    <string>automatic</string>
</dict>
</plist>
```

## Deployment Strategies

### 1. Feature Branch Deployment

```yaml
# Triggered on feature branch push
on:
  push:
    branches: ['feature/*']

# Runs tests only, no deployment
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - name: Run tests
        run: flutter test
```

### 2. Beta Deployment

```yaml
# Triggered on develop/beta branch
on:
  push:
    branches: [develop, beta]

# Deploys to TestFlight for internal testing
jobs:
  deploy-beta:
    runs-on: macos-latest
    steps:
      - name: Deploy to TestFlight
        # ... deployment steps
```

### 3. Production Deployment

```yaml
# Triggered on main branch or version tags
on:
  push:
    branches: [main, master]
    tags: ['v*']

# Deploys to App Store for public release
jobs:
  deploy-production:
    runs-on: macos-latest
    steps:
      - name: Deploy to App Store
        # ... deployment steps
```

### 4. Hotfix Deployment

```yaml
# Triggered on hotfix branches
on:
  push:
    branches: ['hotfix/*']

# Fast-track deployment for critical fixes
jobs:
  hotfix-deploy:
    runs-on: macos-latest
    steps:
      - name: Emergency deployment
        # ... deployment steps
```

## Security & Code Signing

### Required Secrets

#### GitHub Secrets
```
IOS_DISTRIBUTION_CERTIFICATE     # Base64 encoded P12 certificate
IOS_CERTIFICATE_PASSWORD         # Certificate password
APPSTORE_ISSUER_ID               # App Store Connect API issuer ID
APPSTORE_KEY_ID                  # App Store Connect API key ID
APPSTORE_PRIVATE_KEY             # App Store Connect API private key
SLACK_WEBHOOK_URL                # Slack notification webhook
APPLE_TEAM_ID                    # Apple Developer Team ID
```

#### Xcode Cloud Environment Variables
```
APPLE_TEAM_ID                    # Apple Developer Team ID
SLACK_WEBHOOK_URL                # Slack notification webhook
FLUTTER_ROOT                     # Flutter SDK path
CI_BUILD_NUMBER                  # Build number from CI
```

### Certificate Management

#### 1. Distribution Certificate
```bash
# Generate certificate signing request
openssl req -new -key private.key -out certificate.csr

# Download certificate from Apple Developer Portal
# Convert to P12 format
openssl pkcs12 -export -out certificate.p12 -inkey private.key -in certificate.crt

# Encode for GitHub Secrets
base64 certificate.p12 | pbcopy
```

#### 2. Provisioning Profiles
- Create App Store provisioning profiles for each environment
- Download and configure in Xcode
- Automatic provisioning recommended for CI/CD

### App Store Connect API

#### Setup Steps
1. Create API key in App Store Connect
2. Download private key file
3. Note Issuer ID and Key ID
4. Configure in CI/CD secrets

## Monitoring & Notifications

### Slack Integration

#### Webhook Configuration
```yaml
- name: Notify Slack
  uses: 8398a7/action-slack@v3
  if: always()
  with:
    status: ${{ job.status }}
    channel: '#ios-builds'
    webhook_url: ${{ secrets.SLACK_WEBHOOK_URL }}
    fields: repo,message,commit,author,action,eventName,ref,workflow
```

#### Custom Notifications
```yaml
- name: Custom Slack Notification
  run: |
    curl -X POST -H 'Content-type: application/json' \
    --data '{"text":"🚀 iOS build completed for ${{ github.ref }}"}' \
    ${{ secrets.SLACK_WEBHOOK_URL }}
```

### Email Notifications

#### Xcode Cloud
```yaml
notifications:
  email:
    - developer@ventaza.com
    - team@ventaza.com
```

#### GitHub Actions
```yaml
- name: Send Email
  uses: dawidd6/action-send-mail@v3
  with:
    server_address: smtp.gmail.com
    server_port: 465
    username: ${{ secrets.EMAIL_USERNAME }}
    password: ${{ secrets.EMAIL_PASSWORD }}
    subject: Build Status - ${{ job.status }}
    body: Build completed with status ${{ job.status }}
    to: developer@ventaza.com
```

## Troubleshooting

### Common Issues

#### 1. Code Signing Failures
```bash
# Check certificate validity
security find-identity -v -p codesigning

# Verify provisioning profile
security cms -D -i profile.mobileprovision
```

#### 2. Build Timeouts
```yaml
# Increase timeout
jobs:
  build:
    timeout-minutes: 60  # Default is 360 minutes
```

#### 3. Flutter Version Issues
```yaml
# Pin Flutter version
- name: Setup Flutter
  uses: subosito/flutter-action@v2
  with:
    flutter-version: '3.16.0'
    cache: true
```

#### 4. CocoaPods Issues
```bash
# Clean and reinstall
cd ios
rm -rf Pods Podfile.lock
pod install --repo-update
cd ..
```

### Debug Commands

```bash
# Check Xcode Cloud logs
xcrun xccov view --report build/logs/

# Validate archive
xcrun altool --validate-app -f app.ipa -t ios

# Check provisioning
security cms -D -i profile.mobileprovision | grep -A 1 -B 1 TeamIdentifier
```

## Best Practices

### 1. Version Management
- Use semantic versioning (MAJOR.MINOR.PATCH)
- Increment build numbers automatically
- Tag releases in Git

### 2. Branch Strategy
- `main/master`: Production releases
- `develop`: Beta releases
- `feature/*`: Feature development
- `hotfix/*`: Emergency fixes

### 3. Testing Strategy
- Unit tests on every commit
- Integration tests before deployment
- UI tests for critical flows
- Performance tests for releases

### 4. Security
- Rotate certificates annually
- Use least privilege access
- Encrypt sensitive data
- Regular security audits

### 5. Performance
- Optimize build times with caching
- Parallel job execution
- Incremental builds when possible
- Monitor resource usage

### 6. Documentation
- Document all configuration changes
- Maintain runbooks for common issues
- Keep secrets documentation updated
- Regular process reviews

---

**Last Updated**: $(date)
**Version**: 1.0.0