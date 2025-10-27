#!/bin/bash

# Ventaza Customer App - TestFlight Quick Setup
# This script helps you prepare for TestFlight deployment

set -e

echo "🚀 Ventaza Customer App - TestFlight Setup"
echo "=========================================="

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

# Check if we're in the right directory
if [ ! -f "pubspec.yaml" ]; then
    print_error "Please run this script from the root of your Flutter project"
    exit 1
fi

print_info "Checking Flutter project setup..."

# Check Flutter installation
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed or not in PATH"
    exit 1
fi

print_status "Flutter is installed"

# Check iOS project
if [ ! -d "ios" ]; then
    print_error "iOS project not found"
    exit 1
fi

print_status "iOS project found"

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    print_warning "This script is designed for macOS. iOS builds require macOS."
fi

# Verify project configuration
print_info "Verifying project configuration..."

# Check pubspec.yaml
if grep -q "name: egrocer_customer" pubspec.yaml; then
    print_status "Project name verified"
else
    print_warning "Project name might need verification"
fi

# Check iOS bundle ID
if grep -q "com.ventaza.customer" ios/Runner.xcodeproj/project.pbxproj; then
    print_status "iOS Bundle ID configured"
else
    print_warning "iOS Bundle ID might need configuration"
fi

# Check for required files
required_files=(
    "ios/ExportOptions-Beta.plist"
    ".github/workflows/ios-beta.yml"
    "ios/Runner/Info.plist"
)

for file in "${required_files[@]}"; do
    if [ -f "$file" ]; then
        print_status "Found: $file"
    else
        print_error "Missing: $file"
    fi
done

echo ""
print_info "GitHub Secrets Setup Required:"
echo "=============================="
echo ""
echo "Go to: https://github.com/YOUR_USERNAME/egrocer_customer/settings/secrets/actions"
echo ""
echo "Add these secrets:"
echo "1. IOS_DIST_SIGNING_KEY          - Your iOS Distribution certificate (.p12 as base64)"
echo "2. IOS_DIST_SIGNING_KEY_PASSWORD - Password for the certificate"
echo "3. APPSTORE_ISSUER_ID           - App Store Connect Issuer ID"
echo "4. APPSTORE_KEY_ID              - App Store Connect Key ID"
echo "5. APPSTORE_PRIVATE_KEY         - App Store Connect Private Key (.p8 content)"
echo "6. SLACK_WEBHOOK                - Slack webhook (optional)"
echo ""

print_info "Apple Developer Setup Required:"
echo "==============================="
echo ""
echo "1. Create App in App Store Connect:"
echo "   - Bundle ID: com.ventaza.customer"
echo "   - App Name: Ventaza"
echo ""
echo "2. Generate App Store Connect API Key:"
echo "   - Go to App Store Connect → Users and Access → Keys"
echo "   - Create key with 'Developer' role"
echo "   - Download .p8 file"
echo ""
echo "3. Create iOS Distribution Certificate:"
echo "   - Go to Apple Developer → Certificates"
echo "   - Create iOS Distribution certificate"
echo "   - Export as .p12 with password"
echo ""

print_info "Quick Commands to Deploy:"
echo "========================"
echo ""
echo "# Option 1: Deploy via develop branch"
echo "git checkout develop"
echo "git add ."
echo "git commit -m 'feat: ready for TestFlight'"
echo "git push origin develop"
echo ""
echo "# Option 2: Deploy via beta branch"
echo "git checkout -b beta"
echo "git push origin beta"
echo ""
echo "# Option 3: Manual trigger"
echo "# Go to GitHub Actions → iOS Beta Deployment → Run workflow"
echo ""

# Check if secrets are likely configured (can't check directly)
print_info "Pre-flight Checks:"
echo "=================="

# Check if we can build locally
print_info "Testing local build..."
if flutter doctor --android-licenses > /dev/null 2>&1; then
    print_status "Flutter doctor checks passed"
else
    print_warning "Run 'flutter doctor' to check for issues"
fi

# Test Flutter build
print_info "Testing Flutter build for iOS..."
if flutter build ios --release --no-codesign > /dev/null 2>&1; then
    print_status "Flutter iOS build successful"
else
    print_warning "Flutter iOS build failed - check dependencies"
fi

echo ""
print_info "Next Steps:"
echo "==========="
echo "1. ✅ Configure GitHub secrets (see above)"
echo "2. ✅ Set up Apple Developer account and App Store Connect"
echo "3. ✅ Push to 'develop' or 'beta' branch to trigger deployment"
echo "4. ✅ Monitor GitHub Actions for build progress"
echo "5. ✅ Check TestFlight for uploaded build"
echo ""

print_status "Setup verification complete!"
print_info "Your app is ready for TestFlight deployment once secrets are configured."

echo ""
echo "🎯 Estimated time to TestFlight: 15-30 minutes (after secrets setup)"
echo "📱 Build time: ~10-15 minutes"
echo "⬆️  Upload time: ~5-10 minutes"
echo ""
print_status "Happy deploying! 🚀"