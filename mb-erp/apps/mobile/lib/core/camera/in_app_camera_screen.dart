import 'dart:io';
import 'package:camera/camera.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../app/theme.dart';
import '../db/app_database.dart';
import 'proof_camera_service.dart';

class CapturedProofResult {
  const CapturedProofResult({
    required this.mediaId,
    required this.localPath,
    required this.sha256,
    required this.facesDetected,
    this.lat,
    this.lng,
    this.accuracyM,
  });

  final String mediaId;
  final String localPath;
  final String sha256;
  final int facesDetected;
  final double? lat;
  final double? lng;
  final double? accuracyM;
}

class InAppCameraScreen extends ConsumerStatefulWidget {
  const InAppCameraScreen({
    super.key,
    required this.kind,
    this.placeName = 'BALIKUDA-04',
    this.detectFaces = false,
    this.placeLat = 20.1725,
    this.placeLng = 86.2981,
  });

  final String kind;
  final String placeName;
  final bool detectFaces;
  final double placeLat;
  final double placeLng;

  @override
  ConsumerState<InAppCameraScreen> createState() => _InAppCameraScreenState();
}

class _InAppCameraScreenState extends ConsumerState<InAppCameraScreen> {
  CameraController? _controller;
  Position? _position;
  GeoCheckResult? _geoCheck;
  bool _capturing = false;
  bool _flashOn = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    _initCameraAndLocation();
  }

  Future<void> _initCameraAndLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (serviceEnabled && (perm == LocationPermission.always || perm == LocationPermission.whileInUse)) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        final distance = Geolocator.distanceBetween(pos.latitude, pos.longitude, widget.placeLat, widget.placeLng);
        _position = pos;
        _geoCheck = ProofCameraService.validateCaptureLocation(
          locationEnabled: true,
          accuracyMeters: pos.accuracy,
          isMocked: pos.isMocked,
          distanceToPlaceMeters: distance,
        );
      } else {
        _geoCheck = ProofCameraService.validateCaptureLocation(
          locationEnabled: false,
          accuracyMeters: 999,
          isMocked: false,
          distanceToPlaceMeters: 999,
        );
      }

      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        final ctrl = CameraController(cameras.first, ResolutionPreset.high, enableAudio: false);
        await ctrl.initialize();
        if (mounted) setState(() => _controller = ctrl);
      } else {
        if (mounted) setState(() => _initError = 'No camera available on this device.');
      }
    } catch (e) {
      if (mounted) setState(() => _initError = e.toString());
    }
  }

  Future<void> _capture() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized || _capturing) return;
    if (_geoCheck != null && !_geoCheck!.allowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_geoCheck!.message ?? 'GPS check failed')),
      );
      return;
    }

    setState(() => _capturing = true);
    try {
      final rawXFile = await ctrl.takePicture();
      var facesDetected = 0;

      if (widget.detectFaces) {
        final detector = FaceDetector(options: FaceDetectorOptions(performanceMode: FaceDetectorMode.fast));
        try {
          final inputImage = InputImage.fromFilePath(rawXFile.path);
          final faces = await detector.processImage(inputImage);
          facesDetected = faces.length;
        } finally {
          await detector.close();
        }
      }

      final rawBytes = await File(rawXFile.path).readAsBytes();
      final decoded = img.decodeImage(rawBytes);
      final mediaId = const Uuid().v4();
      final docsDir = await getApplicationDocumentsDirectory();
      final mediaDir = Directory(p.join(docsDir.path, 'media'));
      if (!mediaDir.existsSync()) mediaDir.createSync(recursive: true);

      final outPath = p.join(mediaDir.path, '$mediaId.jpg');
      List<int> finalBytes = rawBytes;

      if (decoded != null) {
        final resized = decoded.width > decoded.height
            ? img.copyResize(decoded, width: decoded.width > 1600 ? 1600 : decoded.width)
            : img.copyResize(decoded, height: decoded.height > 1600 ? 1600 : decoded.height);

        final stamp =
            '${widget.placeName} | ${_position?.latitude.toStringAsFixed(4) ?? '0'},${_position?.longitude.toStringAsFixed(4) ?? '0'} | ${DateTime.now().toIso8601String()}';
        img.drawString(resized, stamp, font: img.arial24, x: 20, y: resized.height - 44);
        finalBytes = img.encodeJpg(resized, quality: 80);
      }

      await File(outPath).writeAsBytes(finalBytes);
      final digest = sha256.convert(finalBytes).toString();

      await ref.read(appDatabaseProvider).insertLocalMedia(
            LocalMediaCompanion.insert(
              id: mediaId,
              localPath: outPath,
              kind: widget.kind,
              sha256: digest,
              lat: Value(_position?.latitude),
              lng: Value(_position?.longitude),
              accuracyM: Value(_position?.accuracy),
              isMock: Value(_position?.isMocked ?? false),
              capturedAt: DateTime.now().toUtc(),
            ),
          );

      if (mounted) {
        Navigator.of(context).pop(
          CapturedProofResult(
            mediaId: mediaId,
            localPath: outPath,
            sha256: digest,
            facesDetected: facesDetected,
            lat: _position?.latitude,
            lng: _position?.longitude,
            accuracyM: _position?.accuracy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Capture failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accText = _position != null ? 'GPS ±${_position!.accuracy.round()} m' : 'Locating GPS...';
    final gpsOk = _geoCheck?.allowed ?? false;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${widget.kind} Camera'),
        actions: [
          IconButton(
            onPressed: () async {
              final next = !_flashOn;
              await _controller?.setFlashMode(next ? FlashMode.torch : FlashMode.off);
              setState(() => _flashOn = next);
            },
            icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off),
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_controller != null && _controller!.value.isInitialized)
            Center(child: CameraPreview(_controller!))
          else
            Center(
              child: Text(
                _initError ?? 'Initializing camera...',
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: gpsOk ? Colors.green.withValues(alpha: 0.85) : Colors.red.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${widget.placeName} · $accText',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Positioned(
            bottom: 28,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingActionButton.large(
                backgroundColor: AppTheme.primaryOrange,
                foregroundColor: Colors.white,
                onPressed: _capturing ? null : _capture,
                child: _capturing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.camera_alt, size: 34),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
