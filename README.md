# Ventaza Customer App 🛒

[![Flutter](https://img.shields.io/badge/Flutter-3.3.3+-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)](https://dart.dev/)
[![iOS](https://img.shields.io/badge/iOS-12.0+-lightgrey.svg)](https://developer.apple.com/ios/)
[![Android](https://img.shields.io/badge/Android-21+-green.svg)](https://developer.android.com/)

Ventaza is a modern, feature-rich grocery delivery application built with Flutter. It provides customers with a seamless shopping experience, allowing them to browse products, manage their cart, place orders, and track deliveries in real-time.

## 📱 Features

### Core Features
- **User Authentication** - Login/Register with email, phone, Google, and Apple Sign-In
- **Product Catalog** - Browse products by categories, brands, and sellers
- **Smart Search** - Voice-to-text search and advanced filtering
- **Shopping Cart** - Add/remove items with quantity management
- **Wishlist** - Save favorite products for later
- **Order Management** - Place orders with multiple payment options
- **Real-time Tracking** - Live order tracking with GPS integration
- **Multiple Addresses** - Manage delivery addresses
- **Payment Integration** - Multiple payment gateways (Stripe, Razorpay, PayPal, etc.)
- **Notifications** - Push notifications for order updates
- **Multi-language Support** - Localization support
- **Dark/Light Theme** - Theme switching capability

### Advanced Features
- **Geolocation Services** - Location-based delivery
- **Barcode Scanner** - Quick product search
- **Offline Support** - Basic functionality without internet
- **Voice Search** - Speech-to-text product search
- **Rating & Reviews** - Product and order rating system
- **Promo Codes** - Discount and coupon management
- **Wallet Integration** - Digital wallet for payments
- **Refer & Earn** - Referral program

## 🏗️ Architecture

The app follows a clean architecture pattern with the following structure:

```
lib/
├── main.dart                 # App entry point
├── firebase_options.dart     # Firebase configuration
├── helper/                   # Utility classes and widgets
│   ├── generalWidgets/       # Reusable UI components
│   ├── sessionManager.dart   # Session management
│   ├── styles/              # App themes and styling
│   └── utils/               # Utility functions
├── models/                  # Data models
├── provider/                # State management (Provider pattern)
├── repositories/            # API layer and data sources
└── screens/                 # UI screens and pages
```

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (3.3.3 or higher)
- Dart SDK (3.0 or higher)
- Xcode (for iOS development)
- Android Studio (for Android development)
- CocoaPods (for iOS dependencies)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd egrocer_customer
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Add `google-services.json` to `android/app/`
   - Add `GoogleService-Info.plist` to `ios/Runner/`

4. **Install iOS dependencies**
   ```bash
   cd ios
   pod install
   cd ..
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

## 🔧 Development Setup

### Environment Configuration
The app supports multiple environments:
- **Development** - Local development with debug features
- **Beta** - Testing environment for internal testing
- **Production** - Live production environment

### API Configuration
Update the API endpoints in `lib/helper/utils/apiAndParams.dart`:
```dart
static String baseUrl = "YOUR_API_BASE_URL";
```

### Firebase Setup
1. Create a Firebase project
2. Enable Authentication, Firestore, and Cloud Messaging
3. Download configuration files
4. Update `lib/firebase_options.dart`

## 📱 Building the App

### Android

#### Debug Build
```bash
flutter build apk --debug
```

#### Release Build
```bash
flutter build apk --release
mv build/app/outputs/flutter-apk/app-release.apk build/app/outputs/flutter-apk/Ventaza-Customer.apk
```

#### App Bundle (for Play Store)
```bash
flutter build appbundle --release
```

### iOS

#### Debug Build
```bash
flutter build ios --debug
```

#### Release Build
```bash
flutter build ios --release
cd ios
xed .  # Opens Xcode for archiving
```

## 🔐 Code Signing & Certificates

### Android Keystore Generation
```bash
cd android/
keytool -genkey -v -keystore keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### iOS Certificates
- Configure signing certificates in Xcode
- Set up provisioning profiles for distribution
- Update bundle identifiers for different environments

## 🚀 CI/CD Pipeline

The project includes comprehensive CI/CD setup with:
- **Xcode Cloud** - Official Apple CI/CD solution
- **GitHub Actions** - Alternative CI/CD platform

### Automated Workflows
- **Beta Deployment** - Automatic TestFlight deployment
- **Production Deployment** - App Store deployment
- **Testing** - Automated unit and integration tests
- **Code Quality** - Linting and static analysis

For detailed CI/CD setup, see [CI_CD_SETUP.md](CI_CD_SETUP.md)

## 🧪 Testing

### Run Tests
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/
```

### Test Coverage
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## 📚 Documentation

- [Development Guide](docs/DEVELOPMENT.md)
- [API Documentation](docs/API.md)
- [Architecture Guide](docs/ARCHITECTURE.md)
- [CI/CD Setup](CI_CD_SETUP.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)

## 🛠️ Maintenance Commands

### Clean Project
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData
flutter clean
flutter pub get
```

### Reset iOS Dependencies
```bash
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
```

### Obtain SHA Keys (for Firebase)
```bash
cd android
./gradlew signingReport
```

### Clean Cache
```bash
flutter pub cache clean
flutter clean
flutter pub get
```

## 🔧 Troubleshooting

### Common Issues

#### iOS Build Issues
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData
flutter clean
cd ios
pod deintegrate
pod install
cd ..
flutter build ios
```

#### Android Build Issues
```bash
flutter clean
cd android
./gradlew clean
cd ..
flutter pub get
flutter build apk
```

#### Firebase Issues
- Verify configuration files are in correct locations
- Check bundle identifiers match Firebase project
- Ensure all required Firebase services are enabled

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new features
5. Submit a pull request

## 📞 Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the troubleshooting guide

## 🔄 Version History

- **v2.0.8** - Current version with enhanced features
- **v2.0.7** - Bug fixes and performance improvements
- **v2.0.6** - New payment integrations
- **v2.0.5** - UI/UX improvements

---

**Built with ❤️ using Flutter**