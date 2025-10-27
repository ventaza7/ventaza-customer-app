#!/bin/sh

# Xcode Cloud Pre-Build Script
# This script runs before Xcode starts building

set -e

echo "🔧 Starting pre-build setup..."

# Set environment variables based on branch
if [[ "$CI_BRANCH" == "main" || "$CI_BRANCH" == "master" ]]; then
    export BUILD_ENVIRONMENT="production"
    export XCCONFIG_FILE="production.xcconfig"
    echo "🚀 Building for PRODUCTION environment"
elif [[ "$CI_BRANCH" == "develop" || "$CI_BRANCH" == "beta" ]]; then
    export BUILD_ENVIRONMENT="beta"
    export XCCONFIG_FILE="beta.xcconfig"
    echo "🧪 Building for BETA environment"
else
    export BUILD_ENVIRONMENT="development"
    export XCCONFIG_FILE="beta.xcconfig"
    echo "🛠️ Building for DEVELOPMENT environment"
fi

# Update Flutter build number with CI build number
if [ ! -z "$CI_BUILD_NUMBER" ]; then
    echo "📝 Updating build number to: $CI_BUILD_NUMBER"
    sed -i '' "s/version: \([^+]*\)+.*/version: \1+$CI_BUILD_NUMBER/" pubspec.yaml
fi

# Generate app icons if needed
echo "🎨 Checking app icons..."
if [ -f "assets/images/logo.png" ]; then
    echo "✅ App logo found"
else
    echo "⚠️ App logo not found at assets/images/logo.png"
fi

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean
flutter pub get

# Generate necessary Dart files
echo "🔄 Generating Dart files..."
if [ -f "pubspec.yaml" ] && grep -q "build_runner" pubspec.yaml; then
    flutter packages pub run build_runner build --delete-conflicting-outputs
fi

# Verify iOS setup
echo "📱 Verifying iOS setup..."
cd ios
pod install --repo-update
cd ..

# Set up environment-specific configurations
echo "⚙️ Setting up environment configurations..."
if [ -f ".xcode-cloud/environments/$XCCONFIG_FILE" ]; then
    cp ".xcode-cloud/environments/$XCCONFIG_FILE" "ios/Flutter/Environment.xcconfig"
    echo "✅ Environment configuration applied: $BUILD_ENVIRONMENT"
else
    echo "⚠️ Environment configuration not found: $XCCONFIG_FILE"
fi

echo "✅ Pre-build setup completed successfully!"