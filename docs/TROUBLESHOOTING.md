# Troubleshooting Guide

This document provides solutions to common issues encountered while developing, building, or running the Ventaza Customer app.

## Table of Contents

- [Development Issues](#development-issues)
- [Build Issues](#build-issues)
- [Runtime Issues](#runtime-issues)
- [API Issues](#api-issues)
- [Platform-Specific Issues](#platform-specific-issues)
- [Performance Issues](#performance-issues)
- [CI/CD Issues](#cicd-issues)
- [FAQ](#faq)

## Development Issues

### Flutter Doctor Issues

#### Issue: Flutter doctor shows issues
```bash
Doctor summary (to see all details, run flutter doctor -v):
[✗] Flutter (Channel stable, 3.16.0, on macOS 14.0, locale en-US)
[✗] Android toolchain - develop for Android devices
[✗] Xcode - develop for iOS and macOS
```

**Solution:**
```bash
# Update Flutter
flutter upgrade

# Accept Android licenses
flutter doctor --android-licenses

# Install/update Xcode from App Store
# Install Xcode command line tools
sudo xcode-select --install

# Verify installation
flutter doctor -v
```

#### Issue: Dart SDK version conflicts
```
Error: The current Dart SDK version is 3.0.0.
Because ventaza requires SDK version >=3.1.0 <4.0.0, version solving failed.
```

**Solution:**
```bash
# Update Flutter (includes Dart SDK)
flutter upgrade

# Or specify Flutter channel
flutter channel stable
flutter upgrade

# Verify Dart version
dart --version
```

### Dependency Issues

#### Issue: Package version conflicts
```
Because ventaza depends on package_a >=1.0.0 and package_b >=2.0.0 which depends on package_a >=0.5.0 <1.0.0, version solving failed.
```

**Solution:**
```bash
# Clean dependencies
flutter clean
flutter pub deps clean

# Update dependencies
flutter pub upgrade

# If conflicts persist, check pubspec.yaml for version constraints
# Consider using dependency_overrides (use sparingly)
dependency_overrides:
  package_a: ^1.0.0
```

#### Issue: Pod installation fails (iOS)
```
[!] CocoaPods could not find compatible versions for pod "Firebase/Auth"
```

**Solution:**
```bash
# Navigate to iOS directory
cd ios

# Update CocoaPods
sudo gem install cocoapods
pod repo update

# Clean and reinstall
rm -rf Pods
rm Podfile.lock
pod install

# If issues persist, update iOS deployment target in Podfile
platform :ios, '12.0'
```

### Code Generation Issues

#### Issue: Build runner fails
```
[SEVERE] Failed to generate build script
```

**Solution:**
```bash
# Clean generated files
flutter packages pub run build_runner clean

# Regenerate files
flutter packages pub run build_runner build --delete-conflicting-outputs

# For watch mode during development
flutter packages pub run build_runner watch
```

## Build Issues

### Android Build Issues

#### Issue: Gradle build fails
```
FAILURE: Build failed with an exception.
* What went wrong:
Execution failed for task ':app:processDebugResources'.
```

**Solution:**
```bash
# Clean project
flutter clean
cd android
./gradlew clean
cd ..

# Update Gradle wrapper
cd android
./gradlew wrapper --gradle-version=8.0
cd ..

# Rebuild
flutter build apk
```

#### Issue: Multidex issues
```
Cannot fit requested classes in a single dex file
```

**Solution:**
Add to `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        multiDexEnabled true
    }
}

dependencies {
    implementation 'androidx.multidex:multidex:2.0.1'
}
```

#### Issue: Keystore issues
```
Keystore file not found
```

**Solution:**
```bash
# Generate new keystore
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Update android/key.properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=upload
storeFile=/path/to/upload-keystore.jks
```

### iOS Build Issues

#### Issue: Code signing errors
```
error: No profiles for 'com.ventaza.customer' were found
```

**Solution:**
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner target
3. Go to Signing & Capabilities
4. Select correct Team and Bundle Identifier
5. Ensure provisioning profile is valid

#### Issue: iOS deployment target issues
```
The iOS deployment target 'IPHONEOS_DEPLOYMENT_TARGET' is set to 8.0, but the range of supported deployment target versions is 11.0 to 17.0.99.
```

**Solution:**
Update `ios/Flutter/AppFrameworkInfo.plist`:
```xml
<key>MinimumOSVersion</key>
<string>12.0</string>
```

Update `ios/Podfile`:
```ruby
platform :ios, '12.0'
```

## Runtime Issues

### App Crashes

#### Issue: App crashes on startup
```
Fatal Exception: NSInvalidArgumentException
```

**Solution:**
1. Check console logs for detailed error
2. Verify all required permissions in Info.plist
3. Check for missing native dependencies
4. Test on different devices/simulators

#### Issue: Memory leaks
```
Warning: Memory usage is high
```

**Solution:**
```dart
// Dispose controllers and streams
@override
void dispose() {
  _controller.dispose();
  _subscription.cancel();
  super.dispose();
}

// Use weak references for callbacks
WeakReference<MyWidget> weakRef = WeakReference(this);

// Optimize image loading
CachedNetworkImage(
  memCacheWidth: 300,
  memCacheHeight: 300,
)
```

### State Management Issues

#### Issue: Provider not updating UI
```dart
// Problem: Direct state modification
provider._items.add(newItem); // Won't trigger rebuild

// Solution: Use proper state update methods
provider.addItem(newItem); // Calls notifyListeners()
```

#### Issue: Multiple providers of same type
```
Error: Could not find the correct Provider<UserProvider> above this Widget
```

**Solution:**
```dart
// Use different provider types or keys
MultiProvider(
  providers: [
    ChangeNotifierProvider<UserProvider>(create: (_) => UserProvider()),
    ChangeNotifierProvider<ProductProvider>(create: (_) => ProductProvider()),
  ],
  child: MyApp(),
)
```

## API Issues

### Network Connectivity

#### Issue: API calls failing
```
SocketException: Failed host lookup
```

**Solution:**
```dart
// Add network connectivity check
Future<bool> hasNetworkConnection() async {
  try {
    final result = await InternetAddress.lookup('google.com');
    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } catch (_) {
    return false;
  }
}

// Implement retry logic
Future<T> retryRequest<T>(Future<T> Function() request, {int maxRetries = 3}) async {
  for (int i = 0; i < maxRetries; i++) {
    try {
      return await request();
    } catch (e) {
      if (i == maxRetries - 1) rethrow;
      await Future.delayed(Duration(seconds: pow(2, i).toInt()));
    }
  }
  throw Exception('Max retries exceeded');
}
```

### Authentication Issues

#### Issue: Token expiration
```
401 Unauthorized
```

**Solution:**
```dart
class ApiInterceptor {
  Future<http.Response> request(http.Request request) async {
    // Add auth token
    request.headers['Authorization'] = 'Bearer ${await getToken()}';
    
    final response = await request.send();
    
    if (response.statusCode == 401) {
      // Refresh token
      await refreshToken();
      
      // Retry request
      request.headers['Authorization'] = 'Bearer ${await getToken()}';
      return await request.send();
    }
    
    return response;
  }
}
```

### API Response Issues

#### Issue: JSON parsing errors
```
FormatException: Unexpected character
```

**Solution:**
```dart
// Add proper error handling
try {
  final data = json.decode(response.body);
  return MyModel.fromJson(data);
} catch (e) {
  print('JSON parsing error: $e');
  print('Response body: ${response.body}');
  throw ApiException('Invalid response format');
}

// Validate response structure
Map<String, dynamic> validateResponse(Map<String, dynamic> json) {
  if (!json.containsKey('data')) {
    throw ApiException('Missing data field');
  }
  return json;
}
```

## Platform-Specific Issues

### iOS Issues

#### Issue: App Store rejection
```
Your app uses or references the following non-public APIs: setMinimumBackgroundFetchInterval
```

**Solution:**
1. Remove deprecated API usage
2. Update to latest plugin versions
3. Check for non-public API usage in dependencies

#### Issue: iOS permissions not working
```
This app has crashed because it attempted to access privacy-sensitive data without a usage description.
```

**Solution:**
Add to `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to scan QR codes</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access to find nearby stores</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs photo library access to select profile pictures</string>
```

### Android Issues

#### Issue: Android permissions not working
```
java.lang.SecurityException: Permission denied
```

**Solution:**
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

For runtime permissions:
```dart
import 'package:permission_handler/permission_handler.dart';

Future<bool> requestPermission(Permission permission) async {
  final status = await permission.request();
  return status == PermissionStatus.granted;
}
```

## Performance Issues

### Slow App Startup

#### Issue: App takes too long to start
**Solution:**
```dart
// Optimize main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize critical services only
  await Firebase.initializeApp();
  
  runApp(MyApp());
}

// Lazy load non-critical services
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initializeApp(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SplashScreen();
        }
        return MainApp();
      },
    );
  }
}
```

### Memory Issues

#### Issue: High memory usage
**Solution:**
```dart
// Optimize image loading
Image.network(
  imageUrl,
  cacheWidth: 300,
  cacheHeight: 300,
)

// Use ListView.builder for large lists
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemWidget(items[index]),
)

// Dispose resources properly
@override
void dispose() {
  _animationController.dispose();
  _streamSubscription.cancel();
  super.dispose();
}
```

### UI Performance

#### Issue: Janky animations
**Solution:**
```dart
// Use RepaintBoundary for complex widgets
RepaintBoundary(
  child: ComplexWidget(),
)

// Optimize build methods
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MyProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Text(provider.dynamicData),
            child!, // Static child won't rebuild
          ],
        );
      },
      child: const ExpensiveStaticWidget(),
    );
  }
}
```

## CI/CD Issues

### GitHub Actions Issues

#### Issue: Build fails in CI
```
Error: Could not find a file named "pubspec.yaml"
```

**Solution:**
```yaml
# Ensure correct working directory
- name: Get dependencies
  working-directory: ./
  run: flutter pub get

# Check file structure
- name: List files
  run: ls -la
```

#### Issue: Code signing fails in CI
```
error: No signing certificate "iOS Distribution" found
```

**Solution:**
```yaml
# Add certificates to GitHub Secrets
- name: Import Code-Signing Certificates
  uses: Apple-Actions/import-codesign-certs@v1
  with:
    p12-file-base64: ${{ secrets.CERTIFICATES_P12 }}
    p12-password: ${{ secrets.CERTIFICATES_P12_PASSWORD }}

# Install provisioning profile
- name: Install Provisioning Profile
  uses: Apple-Actions/download-provisioning-profiles@v1
  with:
    bundle-id: com.ventaza.customer
    issuer-id: ${{ secrets.APPSTORE_ISSUER_ID }}
    api-key-id: ${{ secrets.APPSTORE_KEY_ID }}
    api-private-key: ${{ secrets.APPSTORE_PRIVATE_KEY }}
```

### Xcode Cloud Issues

#### Issue: Xcode Cloud build fails
```
Command PhaseScriptExecution failed with a nonzero exit code
```

**Solution:**
1. Check Xcode Cloud logs for detailed error
2. Verify all dependencies are properly configured
3. Ensure environment variables are set correctly
4. Check for platform-specific build settings

## FAQ

### General Questions

**Q: How do I update Flutter version?**
A: Run `flutter upgrade` to update to the latest stable version, or `flutter channel beta && flutter upgrade` for beta channel.

**Q: How do I add a new dependency?**
A: Add it to `pubspec.yaml` under `dependencies:` and run `flutter pub get`.

**Q: How do I generate app icons?**
A: Use the `flutter_launcher_icons` package:
```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_icons:
  android: true
  ios: true
  image_path: "assets/icon/icon.png"
```
Then run: `flutter pub run flutter_launcher_icons:main`

**Q: How do I handle different screen sizes?**
A: Use responsive design principles:
```dart
// Use MediaQuery for screen dimensions
final screenWidth = MediaQuery.of(context).size.width;

// Use Flexible and Expanded widgets
Flexible(child: MyWidget())

// Use LayoutBuilder for responsive layouts
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 600) {
      return DesktopLayout();
    } else {
      return MobileLayout();
    }
  },
)
```

### Development Questions

**Q: How do I debug network requests?**
A: Use Flutter Inspector and add logging:
```dart
// Add HTTP logging
import 'package:http/http.dart' as http;

class LoggingClient extends http.BaseClient {
  final http.Client _client = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    print('Request: ${request.method} ${request.url}');
    final response = await _client.send(request);
    print('Response: ${response.statusCode}');
    return response;
  }
}
```

**Q: How do I handle app state persistence?**
A: Use SharedPreferences or secure storage:
```dart
// Save data
final prefs = await SharedPreferences.getInstance();
await prefs.setString('user_data', jsonEncode(userData));

// Load data
final userData = prefs.getString('user_data');
if (userData != null) {
  final user = User.fromJson(jsonDecode(userData));
}
```

**Q: How do I implement deep linking?**
A: Configure URL schemes and handle routes:
```dart
// Configure in main.dart
MaterialApp(
  onGenerateRoute: (settings) {
    final uri = Uri.parse(settings.name!);
    if (uri.pathSegments.first == 'product') {
      final productId = uri.pathSegments[1];
      return MaterialPageRoute(
        builder: (_) => ProductDetailScreen(productId: productId),
      );
    }
    return null;
  },
)
```

### Deployment Questions

**Q: How do I prepare for App Store submission?**
A: Follow these steps:
1. Update version in `pubspec.yaml`
2. Build release version: `flutter build ios --release`
3. Open Xcode and archive the app
4. Upload to App Store Connect
5. Fill out app metadata and submit for review

**Q: How do I enable ProGuard for Android?**
A: Add to `android/app/build.gradle`:
```gradle
buildTypes {
    release {
        signingConfig signingConfigs.release
        minifyEnabled true
        useProguard true
        proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
    }
}
```

**Q: How do I handle app updates?**
A: Implement version checking:
```dart
Future<bool> isUpdateAvailable() async {
  final packageInfo = await PackageInfo.fromPlatform();
  final currentVersion = packageInfo.version;
  
  // Check against server version
  final latestVersion = await getLatestVersionFromServer();
  
  return isVersionNewer(latestVersion, currentVersion);
}
```

### Troubleshooting Commands

```bash
# Clean everything
flutter clean
flutter pub get
cd ios && pod install && cd ..

# Reset Flutter
flutter doctor
flutter channel stable
flutter upgrade

# Clear caches
flutter pub cache repair
dart pub cache clean

# Rebuild iOS
cd ios
rm -rf Pods
rm Podfile.lock
pod install
cd ..

# Rebuild Android
cd android
./gradlew clean
cd ..
flutter build apk
```

---

**Need More Help?**

- Check [Flutter Documentation](https://docs.flutter.dev/)
- Visit [Flutter Community](https://flutter.dev/community)
- Search [Stack Overflow](https://stackoverflow.com/questions/tagged/flutter)
- Join [Flutter Discord](https://discord.gg/flutter)

**Last Updated**: $(date)
**Version**: 1.0.0