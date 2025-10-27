#!/bin/bash

# Ventaza Customer App - CI/CD Quick Setup Script
# This script helps configure the CI/CD pipeline for iOS deployment

set -e

echo "🚀 Ventaza Customer App - CI/CD Setup"
echo "======================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# Check prerequisites
echo ""
echo "🔍 Checking Prerequisites..."

# Check if Flutter is installed
if command -v flutter &> /dev/null; then
    FLUTTER_VERSION=$(flutter --version | head -n 1)
    print_status "Flutter found: $FLUTTER_VERSION"
else
    print_error "Flutter not found. Please install Flutter first."
    exit 1
fi

# Check if Xcode is installed (macOS only)
if [[ "$OSTYPE" == "darwin"* ]]; then
    if command -v xcodebuild &> /dev/null; then
        XCODE_VERSION=$(xcodebuild -version | head -n 1)
        print_status "Xcode found: $XCODE_VERSION"
    else
        print_error "Xcode not found. Please install Xcode from the App Store."
        exit 1
    fi
fi

# Check if CocoaPods is installed
if command -v pod &> /dev/null; then
    POD_VERSION=$(pod --version)
    print_status "CocoaPods found: $POD_VERSION"
else
    print_warning "CocoaPods not found. Installing..."
    sudo gem install cocoapods
    print_status "CocoaPods installed successfully"
fi

# Check if Git is installed
if command -v git &> /dev/null; then
    print_status "Git found"
else
    print_error "Git not found. Please install Git."
    exit 1
fi

echo ""
echo "📋 Configuration Setup..."

# Get user input for configuration
read -p "Enter your Apple Developer Team ID: " TEAM_ID
read -p "Enter your Apple ID (email): " APPLE_ID
read -p "Enter your app bundle identifier (default: com.ventaza.customer): " BUNDLE_ID
BUNDLE_ID=${BUNDLE_ID:-com.ventaza.customer}

# Update configuration files
echo ""
echo "🔧 Updating Configuration Files..."

# Update beta environment config
if [ -f ".xcode-cloud/environments/beta.xcconfig" ]; then
    sed -i '' "s/YOUR_TEAM_ID_HERE/$TEAM_ID/g" .xcode-cloud/environments/beta.xcconfig
    sed -i '' "s/com.ventaza.customer.beta/$BUNDLE_ID.beta/g" .xcode-cloud/environments/beta.xcconfig
    print_status "Updated beta environment configuration"
fi

# Update production environment config
if [ -f ".xcode-cloud/environments/production.xcconfig" ]; then
    sed -i '' "s/YOUR_TEAM_ID_HERE/$TEAM_ID/g" .xcode-cloud/environments/production.xcconfig
    sed -i '' "s/com.ventaza.customer/$BUNDLE_ID/g" .xcode-cloud/environments/production.xcconfig
    print_status "Updated production environment configuration"
fi

# Update export options
if [ -f "ios/ExportOptions-Beta.plist" ]; then
    sed -i '' "s/com.ventaza.customer/$BUNDLE_ID/g" ios/ExportOptions-Beta.plist
    print_status "Updated beta export options"
fi

if [ -f "ios/ExportOptions-Production.plist" ]; then
    sed -i '' "s/com.ventaza.customer/$BUNDLE_ID/g" ios/ExportOptions-Production.plist
    print_status "Updated production export options"
fi

# Update GitHub Actions workflows
if [ -f ".github/workflows/ios-beta.yml" ]; then
    sed -i '' "s/com.ventaza.customer.beta/$BUNDLE_ID.beta/g" .github/workflows/ios-beta.yml
    print_status "Updated GitHub Actions beta workflow"
fi

if [ -f ".github/workflows/ios-production.yml" ]; then
    sed -i '' "s/com.ventaza.customer/$BUNDLE_ID/g" .github/workflows/ios-production.yml
    print_status "Updated GitHub Actions production workflow"
fi

echo ""
echo "📱 iOS Project Setup..."

# Install Flutter dependencies
print_info "Installing Flutter dependencies..."
flutter pub get
print_status "Flutter dependencies installed"

# Install iOS dependencies
if [ -d "ios" ]; then
    print_info "Installing iOS dependencies..."
    cd ios
    pod install --repo-update
    cd ..
    print_status "iOS dependencies installed"
fi

# Run Flutter doctor
echo ""
print_info "Running Flutter doctor..."
flutter doctor

echo ""
echo "🎉 CI/CD Setup Complete!"
echo "========================"
echo ""
print_info "Next Steps:"
echo "1. 📝 Review and update the configuration files as needed"
echo "2. 🔐 Set up code signing certificates and provisioning profiles"
echo "3. 🔗 Connect your repository to Xcode Cloud or configure GitHub Actions secrets"
echo "4. 🧪 Test the build process locally before pushing to CI/CD"
echo ""
print_info "For detailed instructions, see: CI_CD_SETUP.md"
echo ""
print_warning "Important: Make sure to:"
echo "- Add your certificates and provisioning profiles"
echo "- Configure environment variables in your CI/CD platform"
echo "- Test the deployment process with a beta build first"
echo ""
print_status "Setup completed successfully! 🚀"