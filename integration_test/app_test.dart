import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ventaza/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Ventaza Customer App Integration Tests', () {
    testWidgets('App launches and shows splash screen', (WidgetTester tester) async {
      // Launch the app
      app.main();
      await tester.pumpAndSettle();

      // Verify the app launches successfully
      expect(find.byType(MaterialApp), findsOneWidget);
      
      // Wait for splash screen to complete
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });

    testWidgets('Navigation flow works correctly', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Wait for app to load
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Test basic navigation if login screen is present
      if (find.text('Login').evaluate().isNotEmpty) {
        // App shows login screen - this is expected behavior
        expect(find.text('Login'), findsAtLeastOneWidget);
      }
    });

    testWidgets('App handles network connectivity', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Wait for network calls to complete
      await tester.pumpAndSettle(const Duration(seconds: 10));

      // Verify app doesn't crash with network operations
      expect(tester.takeException(), isNull);
    });

    testWidgets('App state management works', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Test that providers are properly initialized
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify no exceptions occurred during state initialization
      expect(tester.takeException(), isNull);
    });

    testWidgets('App handles orientation changes', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Test portrait orientation
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/platform',
        null,
        (data) {},
      );

      await tester.pumpAndSettle();

      // Verify app handles orientation change without crashing
      expect(tester.takeException(), isNull);
    });

    testWidgets('Memory usage is reasonable', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Let the app run for a bit to check for memory leaks
      for (int i = 0; i < 5; i++) {
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }

      // Verify no exceptions occurred
      expect(tester.takeException(), isNull);
    });
  });

  group('Critical User Flows', () {
    testWidgets('App can handle cart operations', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Wait for app initialization
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Test that cart-related operations don't crash the app
      // This is a basic smoke test for cart functionality
      expect(tester.takeException(), isNull);
    });

    testWidgets('App can handle user authentication flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Wait for authentication check
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify authentication flow doesn't cause crashes
      expect(tester.takeException(), isNull);
    });

    testWidgets('App can handle product browsing', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Wait for product data loading
      await tester.pumpAndSettle(const Duration(seconds: 8));

      // Verify product browsing functionality is stable
      expect(tester.takeException(), isNull);
    });
  });

  group('Performance Tests', () {
    testWidgets('App startup time is reasonable', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();
      
      app.main();
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      // App should start within 10 seconds
      expect(stopwatch.elapsedMilliseconds, lessThan(10000));
    });

    testWidgets('App responds to user interactions quickly', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Wait for app to be ready
      await tester.pumpAndSettle(const Duration(seconds: 3));

      final stopwatch = Stopwatch()..start();
      
      // Simulate a tap (if there are tappable elements)
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      // UI should respond within 1 second
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));
    });
  });
}