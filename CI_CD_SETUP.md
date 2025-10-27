# Ventaza Customer App - CI/CD Setup Guide

This document provides a comprehensive guide for setting up Continuous Integration and Continuous Deployment (CI/CD) for the Ventaza Customer iOS app using both Xcode Cloud and GitHub Actions.

## 🚀 Overview

The CI/CD pipeline supports two deployment environments:
- **Beta**: Automatic deployment to TestFlight for internal testing
- **Production**: Deployment to App Store for public release

## 📁 Project Structure

```
.xcode-cloud/
├── workflows/
│   ├── beta-deployment.yml
│   └── production-deployment.yml
├── environments/
│   ├── beta.xcconfig
│   └── production.xcconfig
├── ci_post_clone.sh
├── ci_pre_xcodebuild.sh
└── xcode-cloud.yml

.github/workflows/
├── ios-beta.yml
└── ios-production.yml

ios/
├── ExportOptions-Beta.plist
└── ExportOptions-Production.plist
```

## 🔧 Setup Instructions

### 1. Xcode Cloud Setup

#### Prerequisites
- Apple Developer Account with Xcode Cloud access
- App Store Connect access
- Repository connected to Xcode Cloud

#### Configuration Steps

1. **Connect Repository to Xcode Cloud**
   - Open Xcode
   - Go to Product → Xcode Cloud → Create Workflow
   - Connect your Git repository

2. **Configure Environment Variables**
   Set the following environment variables in Xcode Cloud:
   ```
   APPLE_ID=your-apple-id@example.com
   APP_SPECIFIC_PASSWORD=your-app-specific-password
   DEVELOPMENT_TEAM=YOUR_TEAM_ID
   ```

3. **Set up Code Signing**
   - Create distribution certificates
   - Create provisioning profiles:
     - `Ventaza Customer Beta` (for beta builds)
     - `Ventaza Customer Production` (for production builds)

### 2. GitHub Actions Setup (Alternative)

#### Prerequisites
- GitHub repository
- Apple Developer Account
- App Store Connect API Key

#### Required Secrets

Add the following secrets to your GitHub repository:

```
IOS_DIST_SIGNING_KEY=<base64-encoded-p12-certificate>
IOS_DIST_SIGNING_KEY_PASSWORD=<certificate-password>
APPSTORE_ISSUER_ID=<app-store-connect-issuer-id>
APPSTORE_KEY_ID=<app-store-connect-key-id>
APPSTORE_PRIVATE_KEY=<app-store-connect-private-key>
SLACK_WEBHOOK=<slack-webhook-url> (optional)
```

## 🔄 Workflow Triggers

### Beta Deployment
- **Automatic**: Push to `develop` or `beta` branches
- **Manual**: Create pull request to `main`/`master`
- **Destination**: TestFlight

### Production Deployment
- **Automatic**: Push to `main`/`master` branches
- **Tag-based**: Push tags starting with `v` (e.g., `v1.0.0`)
- **Manual**: Workflow dispatch with version input
- **Destination**: App Store

## 🏗️ Build Process

### 1. Environment Setup
- Install Flutter SDK
- Configure Flutter for iOS
- Install CocoaPods dependencies

### 2. Testing
- Run unit tests: `flutter test`
- Run integration tests: `flutter test integration_test/`

### 3. Building
- Clean previous builds
- Generate necessary files
- Build iOS archive
- Export IPA with appropriate provisioning

### 4. Deployment
- Upload to TestFlight (beta) or App Store (production)
- Send notifications to team

## 📱 Environment Configurations

### Beta Environment
- **Bundle ID**: `com.ventaza.customer.beta`
- **Display Name**: `Ventaza Beta`
- **API Environment**: `beta`
- **TestFlight**: Internal testing only

### Production Environment
- **Bundle ID**: `com.ventaza.customer`
- **Display Name**: `Ventaza`
- **API Environment**: `production`
- **App Store**: Public release

## 🔐 Code Signing

### Automatic Signing (Recommended)
- Uses Xcode's automatic code signing
- Requires proper team configuration
- Handles certificate and profile management

### Manual Signing
- Requires manual certificate and profile setup
- More control over signing process
- Useful for complex enterprise setups

## 📊 Monitoring and Notifications

### Build Status
- Email notifications to development team
- Slack integration for real-time updates
- Build artifacts retention (30 days)

### Logs and Debugging
- Comprehensive build logs
- Flutter-specific debugging information
- Archive and IPA artifacts

## 🚨 Troubleshooting

### Common Issues

1. **Code Signing Failures**
   - Verify certificates are valid
   - Check provisioning profiles
   - Ensure bundle IDs match

2. **Flutter Build Errors**
   - Check Flutter version compatibility
   - Verify dependencies in `pubspec.yaml`
   - Clear Flutter cache: `flutter clean`

3. **Xcode Cloud Timeouts**
   - Optimize build scripts
   - Reduce dependency installation time
   - Use caching where possible

### Debug Commands

```bash
# Check Flutter installation
flutter doctor -v

# Clean and rebuild
flutter clean
flutter pub get
cd ios && pod install

# Test locally
flutter build ios --release --no-codesign
```

## 📈 Performance Optimization

### Build Time Optimization
- Use dependency caching
- Parallel build execution
- Incremental builds where possible

### Resource Management
- Optimize image assets
- Minimize app size
- Use appropriate compression

## 🔄 Version Management

### Semantic Versioning
- Format: `MAJOR.MINOR.PATCH+BUILD`
- Example: `1.2.3+42`
- Automatic build number increment

### Release Process
1. Update version in `pubspec.yaml`
2. Create release tag: `git tag v1.2.3`
3. Push tag: `git push origin v1.2.3`
4. CI/CD automatically builds and deploys

## 📋 Checklist

### Before First Deployment
- [ ] Apple Developer Account setup
- [ ] App Store Connect app created
- [ ] Certificates and profiles configured
- [ ] Repository connected to CI/CD platform
- [ ] Environment variables configured
- [ ] Test the build process locally

### Regular Maintenance
- [ ] Monitor build success rates
- [ ] Update certificates before expiration
- [ ] Review and update dependencies
- [ ] Test deployment process regularly

## 🆘 Support

For issues with the CI/CD setup:
1. Check build logs for specific errors
2. Verify all prerequisites are met
3. Test the build process locally
4. Contact the development team

## 📚 Additional Resources

- [Xcode Cloud Documentation](https://developer.apple.com/xcode-cloud/)
- [GitHub Actions for iOS](https://docs.github.com/en/actions)
- [Flutter iOS Deployment](https://docs.flutter.dev/deployment/ios)
- [App Store Connect API](https://developer.apple.com/app-store-connect/api/)

---

**Last Updated**: $(date)
**Version**: 1.0.0