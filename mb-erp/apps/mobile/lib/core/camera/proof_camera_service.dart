import '../config/app_config.dart';

class GeoCheckResult {
  const GeoCheckResult({
    required this.allowed,
    required this.withinGeofence,
    this.errorCode,
    this.message,
  });

  final bool allowed;
  final bool withinGeofence;
  final String? errorCode;
  final String? message;
}

class ProofCameraService {
  /// Validates GPS rules per 06-mobile-app-spec.md §4.3:
  /// - Block capture if mock location is enabled or GPS accuracy > 50m.
  /// - Warn (do not block) if outside site geofence (server will flag PHOTO_OFF_SITE).
  static GeoCheckResult validateCaptureLocation({
    required bool locationEnabled,
    required double accuracyMeters,
    required bool isMocked,
    required double distanceToPlaceMeters,
    int geofenceRadiusMeters = AppConfig.defaultGeofenceMeters,
  }) {
    if (!locationEnabled) {
      return const GeoCheckResult(
        allowed: false,
        withinGeofence: false,
        errorCode: 'GPS_DISABLED',
        message: 'Turn on location to capture site proof.',
      );
    }
    if (isMocked) {
      return const GeoCheckResult(
        allowed: false,
        withinGeofence: false,
        errorCode: 'MOCK_LOCATION',
        message: 'Mock GPS detected. Disable mock location apps.',
      );
    }
    if (accuracyMeters > AppConfig.maxGpsAccuracyMeters) {
      return const GeoCheckResult(
        allowed: false,
        withinGeofence: false,
        errorCode: 'GPS_INACCURATE',
        message: 'GPS accuracy must be ≤ 50 m. Move to open sky.',
      );
    }

    final inside = distanceToPlaceMeters <= geofenceRadiusMeters;
    return GeoCheckResult(
      allowed: true,
      withinGeofence: inside,
      message: inside ? null : 'Outside site geofence — photo will be flagged.',
    );
  }
}
