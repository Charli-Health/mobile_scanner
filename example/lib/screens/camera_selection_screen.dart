import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
// Conditional import for web
import 'package:mobile_scanner/src/mobile_scanner_platform_interface.dart';
import 'package:mobile_scanner/src/web/mobile_scanner_web.dart'
    if (dart.library.io) 'package:mobile_scanner/src/method_channel/mobile_scanner_method_channel.dart';

/// Example demonstrating camera selection functionality
class CameraSelectionScreen extends StatefulWidget {
  const CameraSelectionScreen({super.key});

  @override
  State<CameraSelectionScreen> createState() => _CameraSelectionScreenState();
}

class _CameraSelectionScreenState extends State<CameraSelectionScreen>
    with WidgetsBindingObserver {
  MobileScannerController controller = MobileScannerController();
  List<CameraDevice> availableCameras = [];
  CameraDevice? selectedCamera;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadAvailableCameras();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // When app comes back to foreground, retry camera enumeration
    // This handles the case where user granted permission in settings
    if (state == AppLifecycleState.resumed && availableCameras.isEmpty) {
      _loadAvailableCameras();
    }
  }

  Future<void> _loadAvailableCameras() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      debugPrint('[CameraSelection] Platform: ${kIsWeb ? "Web" : "Mobile"}');
      debugPrint('[CameraSelection] Loading available cameras...');

      final cameras = await controller.getAvailableCameras();
      debugPrint('[CameraSelection] Found ${cameras.length} cameras');

      if (!mounted) return;

      setState(() {
        availableCameras = cameras;
        selectedCamera = cameras.isNotEmpty ? cameras.first : null;
        isLoading = false;
        errorMessage = null;
      });

      // If we have cameras and one is selected, start it
      if (selectedCamera != null) {
        await _startWithSelectedCamera();
      }
    } catch (e, stackTrace) {
      debugPrint('[CameraSelection] Error loading cameras: $e');
      debugPrint('[CameraSelection] Stack trace: $stackTrace');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            kIsWeb
                ? 'Unable to access cameras. Please allow camera access in your browser and refresh the page.'
                : e.toString();
      });
    }
  }

  Future<void> _startWithSelectedCamera() async {
    if (selectedCamera == null) return;

    try {
      await controller.stop();

      // Handle unknown camera facing by only passing cameraDirection if it's not unknown
      if (selectedCamera!.facing == CameraFacing.unknown) {
        await controller.startWithDevice(deviceId: selectedCamera!.deviceId);
      } else {
        await controller.startWithDevice(
          deviceId: selectedCamera!.deviceId,
          cameraDirection: selectedCamera!.facing,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to start camera: $e')));
      }
    }
  }

  Widget _buildCameraSelector() {
    if (isLoading) {
      return const Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading cameras...'),
        ],
      );
    }

    if (errorMessage != null) {
      return Column(
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            'Failed to load cameras',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage!,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Only show permission button on mobile platforms
              if (!kIsWeb)
                ElevatedButton.icon(
                  onPressed: _requestPermissionDirectly,
                  icon: const Icon(Icons.security),
                  label: const Text('Request Permission'),
                ),
              ElevatedButton.icon(
                onPressed: _loadAvailableCameras,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ],
      );
    }

    if (availableCameras.isEmpty) {
      return Column(
        children: [
          Icon(Icons.camera_alt_outlined, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No cameras available',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            kIsWeb
                ? 'Please allow camera access when prompted by your browser.'
                : 'Please check camera permissions and try again.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Only show permission button on mobile platforms
              if (!kIsWeb)
                ElevatedButton.icon(
                  onPressed: _requestPermissionDirectly,
                  icon: const Icon(Icons.security),
                  label: const Text('Request Permission'),
                ),
              ElevatedButton.icon(
                onPressed: _loadAvailableCameras,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Camera:',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButton<CameraDevice>(
          value: selectedCamera,
          isExpanded: true,
          items:
              availableCameras.map((camera) {
                return DropdownMenuItem<CameraDevice>(
                  value: camera,
                  child: Text('${camera.label} (${camera.facing.name})'),
                );
              }).toList(),
          onChanged: (CameraDevice? camera) {
            setState(() {
              selectedCamera = camera;
            });
            if (camera != null) {
              _startWithSelectedCamera();
            }
          },
        ),
      ],
    );
  }

  /// Example of requesting camera permission directly
  /// Note: Permission checking is not supported on web platforms
  Future<void> _requestPermissionDirectly() async {
    // Skip permission checking on web platforms
    if (kIsWeb) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'On web, camera permission is handled by your browser. Please allow camera access when prompted.',
            ),
          ),
        );
      }
      // Just try to load cameras, which will trigger browser permission prompt
      await _loadAvailableCameras();
      return;
    }

    try {
      // First check the current permission state
      final permissionState = await controller.checkPermission();
      debugPrint('Current permission state: $permissionState');

      if (permissionState == MobileScannerAuthorizationState.authorized) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Camera permission already granted!')),
          );
        }
        // Try loading cameras again since permission is already granted
        await _loadAvailableCameras();
        return;
      }

      // Request permission
      final bool granted = await controller.requestPermission();

      if (mounted) {
        if (granted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Camera permission granted!')),
          );
          // Load cameras now that permission is granted
          await _loadAvailableCameras();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Camera permission denied. Please grant permission in settings.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Handle the case where permission checking is not supported
      if (e.toString().contains('Unsupported operation') ||
          e.toString().contains('Permission checking is not supported')) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Permission checking is not supported on this platform. Trying to load cameras directly.',
              ),
            ),
          );
        }
        // Try to load cameras directly, which might trigger permission request
        await _loadAvailableCameras();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error requesting permission: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera Selection Example'),
        actions: [
          IconButton(
            onPressed: _loadAvailableCameras,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh cameras',
          ),
        ],
      ),
      body: Column(
        children: [
          // Camera selection dropdown
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildCameraSelector(),
          ),

          // Camera preview
          Expanded(
            child:
                selectedCamera != null
                    ? MobileScanner(
                      controller: controller,
                      onDetect: (BarcodeCapture capture) {
                        final List<Barcode> barcodes = capture.barcodes;
                        for (final barcode in barcodes) {
                          debugPrint('Barcode found! ${barcode.rawValue}');
                        }
                      },
                    )
                    : const Center(
                      child: Text(
                        'Please select a camera',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
          ),

          // Camera info
          if (selectedCamera != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              color: Colors.grey[100],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selected Camera: ${selectedCamera!.label}'),
                  Text('Device ID: ${selectedCamera!.deviceId}'),
                  Text('Facing: ${selectedCamera!.facing.name}'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
