import 'package:mobile_scanner/src/enums/camera_facing.dart';

/// Represents an available camera device.
class CameraDevice {
  /// Constructs a [CameraDevice] instance.
  const CameraDevice({
    required this.deviceId,
    required this.label,
    required this.facing,
  });

  /// The unique identifier for this camera device.
  final String deviceId;

  /// The human-readable label for this camera device.
  final String label;

  /// The facing direction of this camera device.
  final CameraFacing facing;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CameraDevice &&
        other.deviceId == deviceId &&
        other.label == label &&
        other.facing == facing;
  }

  @override
  int get hashCode => Object.hash(deviceId, label, facing);

  @override
  String toString() {
    return 'CameraDevice(deviceId: $deviceId, label: $label, facing: $facing)';
  }
}
