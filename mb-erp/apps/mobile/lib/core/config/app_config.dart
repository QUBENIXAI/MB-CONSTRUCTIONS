enum AppFlavor { dev, staging, prod }

class AppConfig {
  static const AppFlavor flavor = AppFlavor.dev;

  static String get apiBaseUrl {
    switch (flavor) {
      case AppFlavor.dev:
        return 'http://10.0.2.2:4000/api/v1';
      case AppFlavor.staging:
        return 'https://api-staging.mbconstructions.in/api/v1';
      case AppFlavor.prod:
        return 'https://api.mbconstructions.in/api/v1';
    }
  }

  static const int maxGpsAccuracyMeters = 50;
  static const int defaultGeofenceMeters = 200;
  static const int syncBatchSize = 50;
  static const int maxSyncAttempts = 20;
}
