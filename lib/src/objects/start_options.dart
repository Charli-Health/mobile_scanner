import 'dart:ui' show Size;

import '../enums/barcode_format.dart';
import '../enums/camera_facing.dart';
import '../enums/detection_speed.dart';

/// This class defines the different start options for the mobile scanner.
class StartOptions {
  /// Construct a new [StartOptions] instance.
  const StartOptions({
    required this.cameraDirection,
    required this.cameraResolution,
    required this.detectionSpeed,
    required this.detectionTimeoutMs,
    required this.formats,
    required this.returnImage,
    required this.torchEnabled,
    required this.invertImage,
    required this.autoZoom,
    this.deviceId,
  });

  /// The direction for the camera.
  final CameraFacing cameraDirection;

  /// The desired camera resolution for the scanner.
  final Size? cameraResolution;

  /// Invert image colors for analyzer to support white-on-black barcodes, which
  /// are not supported by MLKit.
  final bool invertImage;

  /// The detection speed for the scanner.
  final DetectionSpeed detectionSpeed;

  /// The detection timeout for the scanner, in milliseconds.
  final int detectionTimeoutMs;

  /// The barcode formats to detect.
  final List<BarcodeFormat> formats;

  /// Whether the detected barcodes should provide their image data.
  final bool returnImage;

  /// Whether the torch should be turned on when the scanner starts.
  final bool torchEnabled;

  /// Whether the camera should auto zoom if the detected code is to far from
  /// the camera.
  ///
  /// This option is only supported on Android. Other platforms will ignore this
  /// option.
  final bool autoZoom;

  /// The specific device ID to use for the camera.
  ///
  /// If null, the system will select an appropriate camera based on [cameraDirection].
  /// This is primarily useful for web platforms where multiple cameras of the same type may be available.
  final String? deviceId;

  /// Converts this object to a map.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (cameraResolution != null)
        'cameraResolution': <int>[
          cameraResolution!.width.toInt(),
          cameraResolution!.height.toInt(),
        ],
      'facing': cameraDirection.rawValue,
      if (formats.isNotEmpty)
        'formats': formats.map((f) => f.rawValue).toList(),
      'returnImage': returnImage,
      'speed': detectionSpeed.rawValue,
      'timeout': detectionTimeoutMs,
      'torch': torchEnabled,
      'invertImage': invertImage,
      'autoZoom': autoZoom,
      if (deviceId != null) 'deviceId': deviceId!,
    };
  }
}
