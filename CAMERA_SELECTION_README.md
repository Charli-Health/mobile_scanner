# Camera Selection Extension for Mobile Scanner

This extension adds camera selection functionality to the mobile_scanner library, allowing you to:

1. **List available cameras** - Get a list of all available camera devices
2. **Select a specific camera** - Choose which camera to use for scanning
3. **Check and request permissions** - Manage camera permissions properly

## New Features

### 1. CameraDevice Object

A new `CameraDevice` class represents an available camera:

```dart
class CameraDevice {
  final String deviceId;     // Unique identifier for the camera
  final String label;        // Human-readable camera name
  final CameraFacing facing; // Camera direction (front/back/external/unknown)
}
```

### 2. Permission Management

Check and request camera permissions before accessing cameras. These methods are static, so you don't need a controller instance to use them:

```dart
// Check current permission state (no controller needed)
final MobileScannerAuthorizationState permission = await MobileScannerController.checkPermission();

// Request permission if needed (no controller needed)
if (permission != MobileScannerAuthorizationState.authorized) {
  final bool granted = await MobileScannerController.requestPermission();
  if (!granted) {
    // Handle permission denied
    return;
  }
}
```

### 3. Get Available Cameras

Use the `getAvailableCameras()` method to retrieve all available cameras:

```dart
// Ensure permissions are granted first (no controller needed)
final bool hasPermission = await MobileScannerController.requestPermission();
if (!hasPermission) {
  throw Exception('Camera permission denied');
}

final controller = MobileScannerController();
final List<CameraDevice> cameras = await controller.getAvailableCameras();

for (final camera in cameras) {
  print('Camera: ${camera.label} (${camera.facing.name})');
  print('Device ID: ${camera.deviceId}');
}
```

### 4. Start with Specific Camera

Use the `startWithDevice()` method to start scanning with a specific camera:

```dart
// Start with a specific camera device
await controller.startWithDevice(
  deviceId: selectedCamera.deviceId,
  cameraDirection: selectedCamera.facing,
);
```

### 5. Enhanced StartOptions

The `StartOptions` class now includes an optional `deviceId` parameter:

```dart
final options = StartOptions(
  cameraDirection: CameraFacing.back,
  deviceId: 'specific-camera-device-id', // Optional
  // ... other options
);
```

## Usage Example

Here's a complete example showing how to implement camera selection with proper permission handling:

```dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class CameraSelectionExample extends StatefulWidget {
  @override
  State<CameraSelectionExample> createState() => _CameraSelectionExampleState();
}

class _CameraSelectionExampleState extends State<CameraSelectionExample> {
  MobileScannerController controller = MobileScannerController();
  List<CameraDevice> availableCameras = [];
  CameraDevice? selectedCamera;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      // First, request permission (no controller needed)
      final bool hasPermission = await MobileScannerController.requestPermission();
      if (!hasPermission) {
        setState(() {
          errorMessage = 'Camera permission denied';
          isLoading = false;
        });
        return;
      }

      // Then load available cameras
      await _loadAvailableCameras();
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to initialize camera: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _loadAvailableCameras() async {
    try {
      final cameras = await controller.getAvailableCameras();
      setState(() {
        availableCameras = cameras;
        selectedCamera = cameras.isNotEmpty ? cameras.first : null;
        isLoading = false;
      });
    } on UnsupportedError {
      setState(() {
        errorMessage = 'Camera enumeration not supported on this platform';
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load cameras: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _switchCamera(CameraDevice camera) async {
    try {
      await controller.stop();
      await controller.startWithDevice(
        deviceId: camera.deviceId,
        cameraDirection: camera.facing,
      );
      setState(() {
        selectedCamera = camera;
      });
    } catch (e) {
      print('Failed to switch camera: $e');
      // Optionally show error to user
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Camera Selection')),
      body: Column(
        children: [
          // Loading/Error state
          if (isLoading)
            Center(child: CircularProgressIndicator())
          else if (errorMessage != null)
            Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  errorMessage!,
                  style: TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else ...[
            // Camera selection dropdown
            if (availableCameras.isNotEmpty)
              Padding(
                padding: EdgeInsets.all(16),
                child: DropdownButton<CameraDevice>(
                  isExpanded: true,
                  value: selectedCamera,
                  items: availableCameras.map((camera) {
                    return DropdownMenuItem(
                      value: camera,
                      child: Text('${camera.label} (${camera.facing.name})'),
                    );
                  }).toList(),
                  onChanged: (camera) {
                    if (camera != null) _switchCamera(camera);
                  },
                ),
              ),

            // Camera preview
            Expanded(
              child: MobileScanner(
                controller: controller,
                onDetect: (capture) {
                  // Handle barcode detection
                  print('Barcode detected: ${capture.barcodes}');
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
```

## Permission States

The `MobileScannerAuthorizationState` enum provides three states:

- `authorized` - Permission is granted
- `denied` - Permission is denied
- `undetermined` - Permission has not been requested yet

## Platform Support

### Web

- ✅ Full support for camera enumeration
- ✅ Device ID selection
- ✅ Automatic camera facing detection from device labels
- ✅ Permission checking and requesting

### Mobile (iOS/Android)

- ⚠️ Limited support for camera enumeration - depends on platform implementation
- ✅ Permission checking and requesting
- May throw `UnsupportedError` on platforms that don't support camera enumeration

## Error Handling

The camera selection methods may throw different types of exceptions:

```dart
try {
  // Check permission first (no controller needed)
  final permission = await MobileScannerController.checkPermission();
  if (permission != MobileScannerAuthorizationState.authorized) {
    final granted = await MobileScannerController.requestPermission();
    if (!granted) {
      throw Exception('Permission denied');
    }
  }

  // Create controller and get available cameras
  final controller = MobileScannerController();
  final cameras = await controller.getAvailableCameras();

  // Start with specific camera
  await controller.startWithDevice(
    deviceId: cameras.first.deviceId,
    cameraDirection: cameras.first.facing,
  );
} on UnsupportedError {
  // Platform doesn't support camera enumeration or permission requests
  print('Feature not supported on this platform');
} on MobileScannerException catch (e) {
  // Scanner-specific errors (permissions, initialization, etc.)
  print('Scanner error: ${e.errorDetails.message}');
} catch (e) {
  // Other errors
  print('Error: $e');
}
```

## Static Permission Methods

Permission methods (`checkPermission` and `requestPermission`) are static, providing several advantages:

- **No controller needed** - Check permissions during app startup or in settings screens
- **Early permission flow** - Request permissions before creating any scanner widgets
- **Cleaner architecture** - Separate permission logic from scanner control
- **Better UX** - Handle permission denial gracefully before showing camera UI

Example use cases:

```dart
// App startup permission check
class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool? hasCameraPermission;

  @override
  void initState() {
    super.initState();
    _checkInitialPermission();
  }

  Future<void> _checkInitialPermission() async {
    final permission = await MobileScannerController.checkPermission();
    setState(() {
      hasCameraPermission = permission == MobileScannerAuthorizationState.authorized;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: hasCameraPermission == null
          ? LoadingScreen()
          : hasCameraPermission!
              ? ScannerScreen()
              : PermissionDeniedScreen(),
    );
  }
}
```

## Best Practices

### 1. Always Check Permissions First

Before attempting to get available cameras or start scanning, always check and request permissions:

```dart
// Check permission state (no controller needed)
final permission = await MobileScannerController.checkPermission();

if (permission == MobileScannerAuthorizationState.denied) {
  // Handle permanently denied permission
  // Show settings dialog or disable camera features
} else if (permission != MobileScannerAuthorizationState.authorized) {
  // Request permission (no controller needed)
  final granted = await MobileScannerController.requestPermission();
  if (!granted) {
    // Handle denied permission
  }
}
```

### 2. Handle Platform Differences

Camera enumeration support varies by platform:

```dart
Future<List<CameraDevice>> getSafeCameraList() async {
  try {
    return await controller.getAvailableCameras();
  } on UnsupportedError {
    // Fallback to default camera selection
    return [];
  }
}
```

### 3. Graceful Fallbacks

Provide fallbacks when camera selection is not available:

```dart
if (cameras.isEmpty) {
  // Use traditional camera facing selection
  await controller.start(cameraDirection: CameraFacing.back);
} else {
  // Use device-specific camera selection
  await controller.startWithDevice(deviceId: selectedCamera.deviceId);
}
```

## Implementation Details

### Web Implementation

- Uses `navigator.mediaDevices.enumerateDevices()` to list cameras
- Supports device ID constraints in `getUserMedia()`
- Automatically detects camera facing from device labels
- Handles common camera naming patterns (FaceTime, USB, etc.)
- Supports permission checking via `navigator.permissions.query()`

### Camera Facing Detection

The web implementation automatically detects camera facing based on device labels:

- **Front**: Contains "front", "user", "facetime", "selfie"
- **Back**: Contains "back", "rear", "environment"
- **External**: Contains "usb", "external", "webcam"
- **Unknown**: Default fallback

## Migration Guide

### Existing Code

Your existing code will continue to work without changes:

```dart
// This still works as before
final controller = MobileScannerController(facing: CameraFacing.back);
await controller.start();
```

### New Camera Selection with Permissions

To use the new camera selection features with proper permission handling:

```dart
// 1. Check and request permissions (no controller needed)
final permission = await MobileScannerController.checkPermission();
if (permission != MobileScannerAuthorizationState.authorized) {
  final granted = await MobileScannerController.requestPermission();
  if (!granted) {
    // Handle permission denied
    return;
  }
}

// 2. Create controller and get available cameras
final controller = MobileScannerController();
final cameras = await controller.getAvailableCameras();

// 3. Let user select a camera
final selectedCamera = cameras.first;

// 4. Start with selected camera
await controller.startWithDevice(
  deviceId: selectedCamera.deviceId,
  cameraDirection: selectedCamera.facing,
);
```

## Notes

- Camera enumeration requires camera permissions to be granted first
- Always call `requestPermission()` before `getAvailableCameras()` for best results
- Device IDs are unique per browser session on web
- Camera labels may be empty if permissions are not granted
- The implementation gracefully falls back to direction-based selection if device ID is not supported
- Permission states are consistent across platforms where supported
