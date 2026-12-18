import 'package:flutter_test/flutter_test.dart';
import 'package:mb_erp_mobile/core/camera/proof_camera_service.dart';
import 'package:mb_erp_mobile/core/sync/sync_engine.dart';
import 'package:mb_erp_mobile/core/utils/money_format.dart';

void main() {
  test('Indian currency formatting', () {
    expect(MoneyFormat.formatPaise(10000000), '₹1,00,000');
    expect(MoneyFormat.formatPaise(360000), '₹3,600');
    expect(MoneyFormat.rupeesToPaise(540), 54000);
  });

  test('SyncEngine exponential backoff schedule', () {
    expect(SyncEngine.backoffForAttempt(1), const Duration(seconds: 30));
    expect(SyncEngine.backoffForAttempt(2), const Duration(minutes: 2));
    expect(SyncEngine.backoffForAttempt(3), const Duration(minutes: 10));
    expect(SyncEngine.backoffForAttempt(4), const Duration(hours: 1));
    expect(SyncEngine.shouldGiveUp(20), true);
  });

  test('ProofCameraService blocks mock GPS and inaccurate GPS > 50m', () {
    final mockRes = ProofCameraService.validateCaptureLocation(
      locationEnabled: true,
      accuracyMeters: 10,
      isMocked: true,
      distanceToPlaceMeters: 20,
    );
    expect(mockRes.allowed, false);
    expect(mockRes.errorCode, 'MOCK_LOCATION');

    final offSite = ProofCameraService.validateCaptureLocation(
      locationEnabled: true,
      accuracyMeters: 15,
      isMocked: false,
      distanceToPlaceMeters: 350,
    );
    expect(offSite.allowed, true);
    expect(offSite.withinGeofence, false);
  });
}
