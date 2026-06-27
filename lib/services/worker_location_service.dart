import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_database/firebase_database.dart';

class WorkerLocationService {
  StreamSubscription<Position>? _positionStreamSubscription;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  String? _currentWorkerId;

  /// Start tracking lokasi worker dan kirim ke Firebase setiap 30 detik
  Future<void> startLocationTracking(String workerId) async {
    _currentWorkerId = workerId;

    // Cek permission
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    // Start streaming position dengan interval 30 detik
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Update jika bergerak minimal 10 meter
      timeLimit: Duration(seconds: 30),
    );

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      (Position position) {
        _updateLocationToFirebase(position);
      },
      onError: (error) {
        print('Error getting location: $error');
      },
    );

    // Kirim lokasi pertama kali
    try {
      final position = await Geolocator.getCurrentPosition();
      _updateLocationToFirebase(position);
    } catch (e) {
      print('Error getting initial position: $e');
    }
  }

  /// Update lokasi ke Firebase
  void _updateLocationToFirebase(Position position) {
    if (_currentWorkerId == null) return;

    _database.child('workers/$_currentWorkerId/location').set({
      'lat': position.latitude,
      'lng': position.longitude,
      'updated_at': DateTime.now().toIso8601String(),
      'accuracy': position.accuracy,
      'speed': position.speed,
    }).catchError((error) {
      print('Error updating location to Firebase: $error');
    });
  }

  /// Stop tracking lokasi
  Future<void> stopLocationTracking() async {
    await _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;

    // Hapus lokasi dari Firebase atau set status offline
    if (_currentWorkerId != null) {
      await _database.child('workers/$_currentWorkerId/location').update({
        'updated_at': DateTime.now().toIso8601String(),
        'status': 'offline',
      });
    }
    _currentWorkerId = null;
  }

  /// Get current position sekali
  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition();
  }

  /// Cek apakah sedang tracking
  bool get isTracking => _positionStreamSubscription != null;
}
