import 'dart:ui';

// import 'package:mobile_scanner/mobile_scanner.dart';  // Temporarily disabled for iOS build
import 'package:ventaza/helper/utils/generalImports.dart';

class OverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderRadius;
  final double borderLength;
  final double borderWidth;
  final double cutOutSize;
  final double cutOutHeight;
  final double cutOutWidth;
  final Color overlayColor;

  const OverlayShape({
    this.borderColor = Colors.white,
    this.borderRadius = 0,
    this.borderLength = 30,
    this.borderWidth = 5,
    this.cutOutSize = 0.8,
    this.cutOutHeight = 300,
    this.cutOutWidth = 300,
    this.overlayColor = const Color.fromRGBO(0, 0, 0, 80),
  });

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(0);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    Path path = Path();
    
    // Calculate the center position for the cutout
    double centerX = rect.center.dx;
    double centerY = rect.center.dy;
    
    // Create the cutout rectangle
    Rect cutOutRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: cutOutWidth,
      height: cutOutHeight,
    );
    
    // Add the full screen rectangle
    path.addRect(rect);
    
    // Subtract the cutout area
    path.addRRect(RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)));
    path.fillType = PathFillType.evenOdd;
    
    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    // Paint the overlay
    Paint overlayPaint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;
    
    canvas.drawPath(getOuterPath(rect), overlayPaint);
    
    // Calculate the center position for the cutout
    double centerX = rect.center.dx;
    double centerY = rect.center.dy;
    
    // Create the cutout rectangle
    Rect cutOutRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: cutOutWidth,
      height: cutOutHeight,
    );
    
    // Paint the border corners
    Paint borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    
    // Top-left corner
    canvas.drawLine(
      Offset(cutOutRect.left, cutOutRect.top + borderLength),
      Offset(cutOutRect.left, cutOutRect.top + borderRadius),
      borderPaint,
    );
    canvas.drawLine(
      Offset(cutOutRect.left + borderRadius, cutOutRect.top),
      Offset(cutOutRect.left + borderLength, cutOutRect.top),
      borderPaint,
    );
    
    // Top-right corner
    canvas.drawLine(
      Offset(cutOutRect.right - borderLength, cutOutRect.top),
      Offset(cutOutRect.right - borderRadius, cutOutRect.top),
      borderPaint,
    );
    canvas.drawLine(
      Offset(cutOutRect.right, cutOutRect.top + borderRadius),
      Offset(cutOutRect.right, cutOutRect.top + borderLength),
      borderPaint,
    );
    
    // Bottom-left corner
    canvas.drawLine(
      Offset(cutOutRect.left, cutOutRect.bottom - borderLength),
      Offset(cutOutRect.left, cutOutRect.bottom - borderRadius),
      borderPaint,
    );
    canvas.drawLine(
      Offset(cutOutRect.left + borderRadius, cutOutRect.bottom),
      Offset(cutOutRect.left + borderLength, cutOutRect.bottom),
      borderPaint,
    );
    
    // Bottom-right corner
    canvas.drawLine(
      Offset(cutOutRect.right - borderLength, cutOutRect.bottom),
      Offset(cutOutRect.right - borderRadius, cutOutRect.bottom),
      borderPaint,
    );
    canvas.drawLine(
      Offset(cutOutRect.right, cutOutRect.bottom - borderRadius),
      Offset(cutOutRect.right, cutOutRect.bottom - borderLength),
      borderPaint,
    );
  }

  @override
  ShapeBorder scale(double t) => OverlayShape(
        borderColor: borderColor,
        borderRadius: borderRadius,
        borderLength: borderLength,
        borderWidth: borderWidth,
        cutOutSize: cutOutSize,
        cutOutHeight: cutOutHeight,
        cutOutWidth: cutOutWidth,
        overlayColor: overlayColor,
      );
}

class BarCodeScanner extends StatefulWidget {
  const BarCodeScanner({
    super.key,
  });

  @override
  State<BarCodeScanner> createState() => _QrCodeScannerState();
}

class _QrCodeScannerState extends State<BarCodeScanner>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  /// Scanner controller
  // late MobileScannerController controller;  // Temporarily disabled for iOS build
  bool loading = false;
  bool isCameraHidden = false;
  bool isFirstTimeError =
      true; //if false the error won't redirect to settings screen
  ValueNotifier<String?> lastScannedErrorBarcode = ValueNotifier(null);
  late AnimationController animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      reverseDuration: const Duration(seconds: 1));

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Temporarily disabled for iOS build
    /*
    // If the controller is not ready, do not try to start or stop it.
    // Permission dialogs can trigger lifecycle changes before the controller is ready.
    if (!controller.value.isInitialized) {
      return;
    }

    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        // Restart the scanner when the app is resumed.
        // Don't forget to resume listening to the barcode events.
        unawaited(controller.start());
      case AppLifecycleState.inactive:
        // Stop the scanner when the app is paused.
        // Also stop the barcode events subscription.
        unawaited(controller.stop());
    }
    */
  }

  @override
  void initState() {
    // Start listening to lifecycle changes.
    WidgetsBinding.instance.addObserver(this);

    // Temporarily disabled for iOS build
    /*
    // Finally, start the scanner itself.
    controller = MobileScannerController(autoStart: false);

    controller.stop().then((_) {
      controller.start();
    });
    */
    animationController.forward();
    animationController.addStatusListener(
      (status) {
        if (status == AnimationStatus.completed) {
          animationController.reverse();
        } else if (status == AnimationStatus.dismissed) {
          animationController.forward();
        }
      },
    );

    super.initState();
  }

  @override
  void dispose() async {
    // Stop listening to lifecycle changes.
    WidgetsBinding.instance.removeObserver(this);
    lastScannedErrorBarcode.dispose();
    animationController.dispose();
    // Dispose the widget itself.
    super.dispose();
    // Temporarily disabled for iOS build
    /*
    // Finally, dispose of the controller.
    await controller.dispose();
    */
  }

  Future<void> checkForForeverDeniedPermissionAndRedirectToSettings() async {
    final permissionStatus = await Permission.camera.status;
    if (!(permissionStatus == PermissionStatus.granted)) {
      final afterAskStatus = await Permission.camera.request();
      if (!(afterAskStatus == PermissionStatus.granted)) {
        openAppSettings();
        showMessage(
            context,
            getTranslatedValue(
                context, "please_allow_camera_permission_to_scan_qr_code"),
            MessageType.error);
        await Future.delayed(const Duration(seconds: 2));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        Navigator.pop(context, "-1");
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: getAppBar(
            context: context,
            title: CustomTextLabel(
              jsonKey: "search_product",
            ),
          ),
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              isCameraHidden
                  ? const SizedBox()
                  : Container(
                      // Temporarily disabled MobileScanner for iOS build
                      child: Center(
                        child: Text(
                          'QR Scanner temporarily disabled',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                      /*
                  MobileScanner(
                      controller: controller,
                      key: UniqueKey(),
                      errorBuilder: (p0, p1, p2) {
                        if (isFirstTimeError) {
                          Future.delayed(const Duration(seconds: 2), () {
                            if (context.mounted) {
                              checkForForeverDeniedPermissionAndRedirectToSettings();
                            }
                          });
                          isFirstTimeError = false;
                        }
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 100),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.error,
                                  size: 30,
                                  color: Colors.red,
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                Text(
                                  getTranslatedValue(
                                      context, 'unable_to_open_camera'),
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      onDetect: (BarcodeCapture barcode) async {
                        await HapticFeedback.vibrate();
                        Navigator.pop(context, barcode.barcodes.first.rawValue);

                        //!Do not remove it
                        animationController.dispose();
                        await controller.dispose();
                      },
                    ),
                    */
              ValueListenableBuilder(
                valueListenable: lastScannedErrorBarcode,
                builder: (context, value, _) {
                  return Stack(
                    children: [
                      Container(
                        decoration: ShapeDecoration(
                          shape: OverlayShape(
                            borderColor:
                                value != null ? Colors.red : Colors.white,
                            borderRadius: 16,
                            borderLength: 30,
                            borderWidth: 10,
                            cutOutSize: 0.0,
                            cutOutHeight: 300,
                            cutOutWidth: 300,
                            overlayColor: const Color.fromRGBO(0, 0, 0, 80),
                          ),
                        ),
                      ),
                      AnimatedBuilder(
                        animation: animationController,
                        builder: (context, child) {
                          return Center(
                            child: Container(
                              width: 290,
                              height: 300,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16)),
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: lerpDouble(
                                        0, 292, animationController.value),
                                    child: Container(
                                      width: 300,
                                      height: 8,
                                      color: ColorsRes.appColor,
                                    ),
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}