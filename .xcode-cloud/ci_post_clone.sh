#!/bin/sh

# Xcode Cloud Post-Clone Script
# This script runs after the repository is cloned but before the build starts

set -e

echo "🚀 Starting Xcode Cloud post-clone setup..."

# Install Flutter if not available
if ! command -v flutter &> /dev/null; then
    echo "📱 Installing Flutter..."
    git clone https://github.com/flutter/flutter.git -b stable --depth 1 $HOME/flutter
    export PATH="$HOME/flutter/bin:$PATH"
    echo 'export PATH="$HOME/flutter/bin:$PATH"' >> $HOME/.bash_profile
fi

# Verify Flutter installation
echo "🔍 Flutter version:"
flutter --version

# Enable Flutter for iOS
flutter config --enable-ios

# Get Flutter dependencies
echo "📦 Getting Flutter dependencies..."
flutter pub get

# Generate necessary files
echo "🔧 Generating Flutter files..."
flutter packages pub run build_runner build --delete-conflicting-outputs

# Clean and prepare iOS build
echo "🧹 Cleaning iOS build..."
cd ios
rm -rf build/
rm -rf Pods/
rm -rf .symlinks/
rm -rf Flutter/Flutter.framework
rm -rf Flutter/Flutter.podspec

# Install CocoaPods dependencies
echo "🍫 Installing CocoaPods dependencies..."
pod install --repo-update

# Return to root directory
cd ..

# Verify project structure
echo "📁 Project structure verification:"
ls -la

echo "✅ Post-clone setup completed successfully!"