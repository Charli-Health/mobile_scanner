import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MobileScannerController controller;
  late MethodChannel mockChannel;

  setUp(() {
    mockChannel = const MethodChannel('dev.steenbakker.mobile_scanner/scanner');

    // Set up the mock method channel handler with default responses
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(mockChannel, (MethodCall methodCall) async {
          switch (methodCall.method) {
            case 'state':
              return {
                'availableCameras': 0,
                'cameraDirection': 2, // unknown
                'isInitialized': false,
                'isRunning': false,
                'size': {'width': 0.0, 'height': 0.0},
                'torchState': 0, // unavailable
                'zoomScale': 1.0,
              };
            default:
              return null;
          }
        });

    // Create controller with autoStart disabled to prevent state calls during initialization
    controller = MobileScannerController(autoStart: false);
  });

  tearDown(() {
    controller.dispose();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(mockChannel, null);
  });

  group('getAvailableCameras', () {
    test('should return cameras correctly', () async {
      // Mock the platform channel response for getAvailableCameras
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mockChannel, (MethodCall methodCall) async {
            switch (methodCall.method) {
              case 'getAvailableCameras':
                return [
                  {
                    'deviceId': 'camera1',
                    'label': 'Front Camera',
                    'facing': 0, // front
                  },
                  {
                    'deviceId': 'camera2',
                    'label': 'Back Camera',
                    'facing': 1, // back
                  },
                ];
              case 'state':
                return {
                  'availableCameras': 0,
                  'cameraDirection': 2,
                  'isInitialized': false,
                  'isRunning': false,
                  'size': {'width': 0.0, 'height': 0.0},
                  'torchState': 0,
                  'zoomScale': 1.0,
                };
              default:
                return null;
            }
          });

      final List<CameraDevice> cameras = await controller.getAvailableCameras();

      expect(cameras, hasLength(2));
      expect(cameras[0].deviceId, 'camera1');
      expect(cameras[0].label, 'Front Camera');
      expect(cameras[0].facing, CameraFacing.front);
      expect(cameras[1].deviceId, 'camera2');
      expect(cameras[1].label, 'Back Camera');
      expect(cameras[1].facing, CameraFacing.back);
    });

    test('should return empty list when no cameras available', () async {
      // Mock the platform channel response
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mockChannel, (MethodCall methodCall) async {
            switch (methodCall.method) {
              case 'getAvailableCameras':
                return <Map<String, Object>>[];
              case 'state':
                return {
                  'availableCameras': 0,
                  'cameraDirection': 2,
                  'isInitialized': false,
                  'isRunning': false,
                  'size': {'width': 0.0, 'height': 0.0},
                  'torchState': 0,
                  'zoomScale': 1.0,
                };
              default:
                return null;
            }
          });

      final List<CameraDevice> cameras = await controller.getAvailableCameras();

      expect(cameras, isEmpty);
    });

    test('should handle unknown camera facing', () async {
      // Mock the platform channel response
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mockChannel, (MethodCall methodCall) async {
            switch (methodCall.method) {
              case 'getAvailableCameras':
                return [
                  {
                    'deviceId': 'camera1',
                    'label': 'Unknown Camera',
                    'facing': -1, // unknown
                  },
                ];
              case 'state':
                return {
                  'availableCameras': 0,
                  'cameraDirection': 2,
                  'isInitialized': false,
                  'isRunning': false,
                  'size': {'width': 0.0, 'height': 0.0},
                  'torchState': 0,
                  'zoomScale': 1.0,
                };
              default:
                return null;
            }
          });

      final List<CameraDevice> cameras = await controller.getAvailableCameras();

      expect(cameras, hasLength(1));
      expect(cameras[0].facing, CameraFacing.unknown);
    });

    test('should handle errors correctly', () async {
      // Mock the platform channel response
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mockChannel, (MethodCall methodCall) async {
            switch (methodCall.method) {
              case 'getAvailableCameras':
                throw PlatformException(
                  code: 'PERMISSION_DENIED',
                  message: 'Camera permission denied',
                );
              case 'state':
                return {
                  'availableCameras': 0,
                  'cameraDirection': 2,
                  'isInitialized': false,
                  'isRunning': false,
                  'size': {'width': 0.0, 'height': 0.0},
                  'torchState': 0,
                  'zoomScale': 1.0,
                };
              default:
                return null;
            }
          });

      expect(
        () => controller.getAvailableCameras(),
        throwsA(isA<MobileScannerException>()),
      );
    });
  });

  group('Permissions', () {
    test('should check permission correctly', () async {
      // Mock the platform channel response
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mockChannel, (MethodCall methodCall) async {
            switch (methodCall.method) {
              case 'checkPermission':
                return 1; // authorized
              case 'state':
                return {
                  'availableCameras': 0,
                  'cameraDirection': 2,
                  'isInitialized': false,
                  'isRunning': false,
                  'size': {'width': 0.0, 'height': 0.0},
                  'torchState': 0,
                  'zoomScale': 1.0,
                };
              default:
                return null;
            }
          });

      final MobileScannerAuthorizationState result =
          await controller.checkPermission();

      expect(result, MobileScannerAuthorizationState.authorized);
    });

    test('should request permission correctly', () async {
      // Mock the platform channel response
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mockChannel, (MethodCall methodCall) async {
            switch (methodCall.method) {
              case 'requestPermission':
                return true;
              case 'state':
                return {
                  'availableCameras': 0,
                  'cameraDirection': 2,
                  'isInitialized': false,
                  'isRunning': false,
                  'size': {'width': 0.0, 'height': 0.0},
                  'torchState': 0,
                  'zoomScale': 1.0,
                };
              default:
                return null;
            }
          });

      final bool result = await controller.requestPermission();

      expect(result, true);
    });

    test('should handle permission denied correctly', () async {
      // Mock the platform channel response
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mockChannel, (MethodCall methodCall) async {
            switch (methodCall.method) {
              case 'checkPermission':
                return 2; // denied
              case 'requestPermission':
                return false;
              case 'state':
                return {
                  'availableCameras': 0,
                  'cameraDirection': 2,
                  'isInitialized': false,
                  'isRunning': false,
                  'size': {'width': 0.0, 'height': 0.0},
                  'torchState': 0,
                  'zoomScale': 1.0,
                };
              default:
                return null;
            }
          });

      final MobileScannerAuthorizationState checkResult =
          await controller.checkPermission();
      expect(checkResult, MobileScannerAuthorizationState.denied);

      final bool requestResult = await controller.requestPermission();
      expect(requestResult, false);
    });

    test('should handle undetermined permission correctly', () async {
      // Mock the platform channel response
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mockChannel, (MethodCall methodCall) async {
            switch (methodCall.method) {
              case 'checkPermission':
                return 0; // undetermined
              case 'state':
                return {
                  'availableCameras': 0,
                  'cameraDirection': 2,
                  'isInitialized': false,
                  'isRunning': false,
                  'size': {'width': 0.0, 'height': 0.0},
                  'torchState': 0,
                  'zoomScale': 1.0,
                };
              default:
                return null;
            }
          });

      final MobileScannerAuthorizationState result =
          await controller.checkPermission();

      expect(result, MobileScannerAuthorizationState.undetermined);
    });
  });
}
