import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'activity_model.dart';
import 'api_service.dart';
import 'storage_service.dart';
import 'camera_service.dart';

class TrackingProvider extends ChangeNotifier {
  final _apiService = ApiService();
  final _storage = StorageService();
  final _cameraService = CameraService();

  double latitude = 0.0;
  double longitude = 0.0;
  List<ActivityModel> recentActivities = [];

  StreamSubscription<Position>? _positionStream;

  Future<void> init() async {
    await _storage.init();
    recentActivities = _storage.getRecentActivities();
    notifyListeners();

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    ).listen((position) {
      latitude = position.latitude;
      longitude = position.longitude;
      notifyListeners();
    });
  }

  Future<void> logActivity() async {
    final imagePath = await _cameraService.captureImage();
    final activity = ActivityModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      latitude: latitude,
      longitude: longitude,
      timestamp: DateTime.now().toIso8601String(),
      imagePath: imagePath ?? '',
    );

    await _storage.saveActivity(activity);
    await _apiService.createActivity(activity);
    recentActivities = _storage.getRecentActivities();
    notifyListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _cameraService.dispose();
    super.dispose();
  }
}
