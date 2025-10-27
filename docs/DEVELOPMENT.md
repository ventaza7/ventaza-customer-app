# Development Guide

This guide provides comprehensive instructions for setting up the development environment and working with the Ventaza Customer app.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Environment Setup](#environment-setup)
- [Project Structure](#project-structure)
- [Development Workflow](#development-workflow)
- [Environment Configuration](#environment-configuration)
- [Code Style & Standards](#code-style--standards)
- [Testing](#testing)
- [Debugging](#debugging)
- [Performance Optimization](#performance-optimization)
- [Common Issues](#common-issues)

## Prerequisites

### Required Software

1. **Flutter SDK** (Latest stable version)
   ```bash
   # Install Flutter using FVM (recommended)
   dart pub global activate fvm
   fvm install stable
   fvm use stable
   ```

2. **Dart SDK** (Included with Flutter)

3. **Android Studio** or **VS Code**
   - Android Studio: For Android development and emulator
   - VS Code: Lightweight editor with Flutter extensions

4. **Xcode** (macOS only)
   - Required for iOS development
   - Install from Mac App Store

5. **Git**
   ```bash
   # macOS
   brew install git
   
   # Verify installation
   git --version
   ```

6. **CocoaPods** (for iOS dependencies)
   ```bash
   sudo gem install cocoapods
   pod --version
   ```

### Development Tools

1. **Android SDK & Tools**
   - Install through Android Studio
   - Configure Android SDK path in Flutter

2. **iOS Simulator** (macOS only)
   - Included with Xcode

3. **Physical Devices** (Optional but recommended)
   - Android device with USB debugging enabled
   - iOS device with developer profile

## Environment Setup

### 1. Clone Repository

```bash
git clone <repository-url>
cd egrocer_customer
```

### 2. Flutter Setup

```bash
# Check Flutter installation
flutter doctor

# Get dependencies
flutter pub get

# Generate necessary files
flutter packages pub run build_runner build
```

### 3. Firebase Configuration

#### Android Setup
1. Create Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Add Android app with package name: `com.ventaza.customer`
3. Download `google-services.json`
4. Place in `android/app/` directory

#### iOS Setup
1. Add iOS app to Firebase project
2. Download `GoogleService-Info.plist`
3. Add to `ios/Runner/` directory through Xcode

### 4. Environment Variables

Create environment-specific configuration files:

#### Development Environment
```bash
# Create .env.development
API_BASE_URL=https://dev-api.ventaza.com
ENVIRONMENT=development
DEBUG_MODE=true
```

#### Beta Environment
```bash
# Create .env.beta
API_BASE_URL=https://beta-api.ventaza.com
ENVIRONMENT=beta
DEBUG_MODE=false
```

#### Production Environment
```bash
# Create .env.production
API_BASE_URL=https://api.ventaza.com
ENVIRONMENT=production
DEBUG_MODE=false
```

### 5. IDE Configuration

#### VS Code Extensions
```json
{
  "recommendations": [
    "dart-code.flutter",
    "dart-code.dart-code",
    "ms-vscode.vscode-json",
    "bradlc.vscode-tailwindcss",
    "usernamehw.errorlens"
  ]
}
```

#### VS Code Settings
```json
{
  "dart.flutterSdkPath": "path/to/flutter",
  "dart.lineLength": 80,
  "editor.formatOnSave": true,
  "editor.codeActionsOnSave": {
    "source.fixAll": true
  }
}
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── firebase_options.dart     # Firebase configuration
├── helper/                   # Utility classes and widgets
│   ├── generalWidgets/       # Reusable UI components
│   ├── sessionManager.dart   # Session management
│   ├── styles/              # App styling and themes
│   └── utils/               # Utility functions
├── models/                  # Data models
├── provider/                # State management (Provider pattern)
├── repositories/            # API layer
└── screens/                 # UI screens and widgets
```

### Key Directories

- **`helper/`**: Contains utility functions, widgets, and configurations
- **`models/`**: Data models for API responses and app state
- **`provider/`**: State management using Provider pattern
- **`repositories/`**: API calls and data fetching logic
- **`screens/`**: UI screens organized by feature

## Development Workflow

### 1. Feature Development

```bash
# Create feature branch
git checkout -b feature/new-feature-name

# Make changes and commit
git add .
git commit -m "feat: add new feature description"

# Push and create PR
git push origin feature/new-feature-name
```

### 2. Code Generation

```bash
# Generate code for models, routes, etc.
flutter packages pub run build_runner build

# Watch for changes during development
flutter packages pub run build_runner watch
```

### 3. Running the App

#### Development Mode
```bash
# Run on connected device/emulator
flutter run

# Run with specific flavor
flutter run --flavor development

# Hot reload (r) and hot restart (R) available
```

#### Debug Mode
```bash
# Run with debug information
flutter run --debug

# Profile mode for performance testing
flutter run --profile

# Release mode
flutter run --release
```

### 4. Building the App

#### Android
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle for Play Store
flutter build appbundle --release
```

#### iOS
```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release
```

## Environment Configuration

### API Configuration

Update API endpoints in `lib/helper/utils/apiAndParams.dart`:

```dart
class ApiAndParams {
  // Base URL configuration
  static String baseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dev-api.ventaza.com',
  );
  
  // API endpoints
  static String apiLogin = "${baseUrl}/api/login";
  static String apiRegister = "${baseUrl}/api/register";
  // ... other endpoints
}
```

### Build Flavors

#### Android Flavors (`android/app/build.gradle`)
```gradle
android {
    flavorDimensions "default"
    productFlavors {
        development {
            dimension "default"
            applicationIdSuffix ".dev"
            versionNameSuffix "-dev"
            resValue "string", "app_name", "Ventaza Dev"
        }
        beta {
            dimension "default"
            applicationIdSuffix ".beta"
            versionNameSuffix "-beta"
            resValue "string", "app_name", "Ventaza Beta"
        }
        production {
            dimension "default"
            resValue "string", "app_name", "Ventaza"
        }
    }
}
```

#### iOS Schemes
Configure different schemes in Xcode for each environment:
- **Ventaza-Dev**: Development configuration
- **Ventaza-Beta**: Beta testing configuration
- **Ventaza-Prod**: Production configuration

## Code Style & Standards

### Dart Code Style

Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style):

```dart
// Good: Use lowerCamelCase for variables and functions
String userName = 'john_doe';
void getUserData() {}

// Good: Use UpperCamelCase for classes
class UserProfile {}

// Good: Use descriptive names
List<Product> availableProducts = [];

// Good: Use const for compile-time constants
const String appName = 'Ventaza';
```

### File Organization

```dart
// Import order:
// 1. Dart core libraries
import 'dart:async';
import 'dart:convert';

// 2. Flutter libraries
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// 3. Third-party packages
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

// 4. Local imports
import 'package:ventaza/helper/utils/generalImports.dart';
import 'package:ventaza/models/user.dart';
```

### Widget Structure

```dart
class MyWidget extends StatefulWidget {
  // Constructor parameters
  const MyWidget({
    Key? key,
    required this.title,
    this.subtitle,
  }) : super(key: key);

  // Properties
  final String title;
  final String? subtitle;

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  // State variables
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialization code
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Widget tree
    );
  }

  // Helper methods
  void _handleAction() {
    // Implementation
  }
}
```

## Testing

### Unit Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/unit/user_test.dart

# Run with coverage
flutter test --coverage
```

### Integration Tests

```bash
# Run integration tests
flutter test integration_test/

# Run on specific device
flutter test integration_test/ -d <device-id>
```

### Widget Tests

```dart
// Example widget test
testWidgets('Login form validation', (WidgetTester tester) async {
  await tester.pumpWidget(MyApp());
  
  // Find widgets
  final emailField = find.byKey(Key('email_field'));
  final passwordField = find.byKey(Key('password_field'));
  final loginButton = find.byKey(Key('login_button'));
  
  // Interact with widgets
  await tester.enterText(emailField, 'test@example.com');
  await tester.enterText(passwordField, 'password123');
  await tester.tap(loginButton);
  await tester.pump();
  
  // Verify results
  expect(find.text('Login Successful'), findsOneWidget);
});
```

## Debugging

### Flutter Inspector

```bash
# Launch with inspector
flutter run --debug

# Open DevTools
flutter pub global activate devtools
flutter pub global run devtools
```

### Logging

```dart
// Use proper logging
import 'dart:developer' as developer;

void logInfo(String message) {
  developer.log(message, name: 'Ventaza');
}

void logError(String message, [Object? error]) {
  developer.log(
    message,
    name: 'Ventaza',
    error: error,
    level: 1000, // Error level
  );
}
```

### Debug Tools

```dart
// Debug prints (remove in production)
debugPrint('Debug message');

// Assert statements
assert(user != null, 'User should not be null');

// Conditional debugging
if (kDebugMode) {
  print('Debug information');
}
```

## Performance Optimization

### Build Optimization

```dart
// Use const constructors
const Text('Static text');

// Avoid rebuilding widgets unnecessarily
class MyWidget extends StatelessWidget {
  const MyWidget({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Consumer<MyProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Text(provider.dynamicText),
            child!, // Reuse static child
          ],
        );
      },
      child: const StaticWidget(), // Won't rebuild
    );
  }
}
```

### Memory Management

```dart
// Dispose controllers and streams
class _MyWidgetState extends State<MyWidget> {
  late TextEditingController _controller;
  late StreamSubscription _subscription;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _subscription = stream.listen(handleData);
  }

  @override
  void dispose() {
    _controller.dispose();
    _subscription.cancel();
    super.dispose();
  }
}
```

### Image Optimization

```dart
// Use appropriate image widgets
Image.network(
  imageUrl,
  loadingBuilder: (context, child, loadingProgress) {
    if (loadingProgress == null) return child;
    return CircularProgressIndicator();
  },
  errorBuilder: (context, error, stackTrace) {
    return Icon(Icons.error);
  },
);

// Cache network images
CachedNetworkImage(
  imageUrl: imageUrl,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
);
```

## Common Issues

### 1. Build Issues

#### Android Build Fails
```bash
# Clean and rebuild
flutter clean
cd android
./gradlew clean
cd ..
flutter pub get
flutter build apk
```

#### iOS Build Fails
```bash
# Clean derived data
rm -rf ~/Library/Developer/Xcode/DerivedData
flutter clean
cd ios
pod deintegrate
pod install
cd ..
flutter build ios
```

### 2. Dependency Issues

```bash
# Update dependencies
flutter pub upgrade

# Fix dependency conflicts
flutter pub deps
flutter pub cache repair
```

### 3. Hot Reload Issues

```bash
# Restart app
flutter run --hot

# Full restart if hot reload fails
# Press 'R' in terminal or restart debug session
```

### 4. Emulator Issues

```bash
# List available devices
flutter devices

# Create new Android emulator
flutter emulators --create

# Launch specific emulator
flutter emulators --launch <emulator-id>
```

### 5. Firebase Issues

- Verify `google-services.json` and `GoogleService-Info.plist` are correctly placed
- Check bundle identifiers match Firebase project
- Ensure Firebase services are enabled in console

### 6. State Management Issues

```dart
// Avoid calling setState during build
class _MyWidgetState extends State<MyWidget> {
  @override
  Widget build(BuildContext context) {
    // Wrong: Don't call setState here
    // setState(() {});
    
    return Consumer<MyProvider>(
      builder: (context, provider, child) {
        // Use provider for state updates
        return Text(provider.data);
      },
    );
  }
}
```

## Development Best Practices

1. **Use meaningful commit messages** following conventional commits
2. **Write tests** for critical functionality
3. **Handle errors gracefully** with proper user feedback
4. **Optimize for performance** from the start
5. **Follow accessibility guidelines**
6. **Use proper state management** patterns
7. **Keep widgets small and focused**
8. **Document complex logic** with comments
9. **Use type safety** and null safety features
10. **Regular code reviews** and refactoring

## Useful Commands

```bash
# Flutter commands
flutter doctor -v              # Detailed system info
flutter clean                  # Clean build files
flutter pub get               # Get dependencies
flutter pub upgrade           # Upgrade dependencies
flutter analyze              # Static analysis
flutter format .             # Format code

# Build commands
flutter build apk --split-per-abi  # Smaller APKs
flutter build ios --no-codesign    # iOS without signing

# Development tools
flutter pub global run devtools    # Launch DevTools
flutter drive --target=test_driver/app.dart  # Integration tests
```

---

**Last Updated**: $(date)
**Version**: 1.0.0