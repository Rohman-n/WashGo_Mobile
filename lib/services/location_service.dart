import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:firebase_database/firebase_database.dart';

class LocationService {
  static const String _locationUpdateInterval = '30'; // seconds

  static Stream<Position>? _positionStream;
  static bool _isTracking = false;
  static String? _currentWorkerId;

  /// Request location permissions
  static Future<bool> requestLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        final result = await Geolocator.requestPermission();
        return result == LocationPermission.whileInUse ||
            result == LocationPermission.always;
      } else if (permission == LocationPermission.deniedForever) {
        // Open app settings if permissions denied forever
        await Geolocator.openLocationSettings();
        return false;
      } else {
        return true;
      }
    } catch (e) {
      print('Error requesting location permission: $e');
      return false;
    }
  }

  /// Start tracking worker location
  /// Called when worker becomes available (switches to "Siap Menerima Pesanan")
  static Future<bool> startLocationTracking(String workerId) async {
    try {
      _currentWorkerId = workerId;

      // Check if location services are enabled
      final isLocationServiceEnabled =
          await Geolocator.isLocationServiceEnabled();
      if (!isLocationServiceEnabled) {
        return false;
      }

      // Request permission if needed
      final hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        return false;
      }

      // Start position stream
      _positionStream = Geolocator.getPositionStream(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 0, // Update on every position change
          timeLimit: Duration(seconds: int.parse(_locationUpdateInterval)),
        ),
      );

      // Listen to position updates and send to Firebase
      _positionStream?.listen(
        (Position position) async {
          await _sendLocationToFirebase(
            workerId,
            position.latitude,
            position.longitude,
          );
        },
        onError: (error) {
          print('Position stream error: $error');
        },
      );

      _isTracking = true;
      return true;
    } catch (e) {
      print('Error starting location tracking: $e');
      return false;
    }
  }

  /// Stop tracking worker location
  /// Called when worker becomes unavailable (switches to "Tidak Tersedia")
  static Future<void> stopLocationTracking() async {
    try {
      _isTracking = false;
      _currentWorkerId = null;
      // Position stream will automatically close
      // if needed, explicitly close with:
      // await _positionStream?.asCancellableFuture().cancel();
    } catch (e) {
      print('Error stopping location tracking: $e');
    }
  }

  /// Send location to Firebase Realtime Database
  /// Path: workers/{worker_id}/location
  /// Data: { lat, lng, updated_at (timestamp) }
  static Future<void> _sendLocationToFirebase(
    String workerId,
    double latitude,
    double longitude,
  ) async {
    try {
      final database = FirebaseDatabase.instance.ref();
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      await database.child('workers/$workerId/location').set({
        'lat': latitude,
        'lng': longitude,
        'updated_at': timestamp,
      });

      print('Location updated: $latitude, $longitude');
    } catch (e) {
      print('Error sending location to Firebase: $e');
    }
  }

  /// Get current worker position
  /// Useful for immediate location query without streaming
  static Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
      return position;
    } catch (e) {
      print('Error getting current position: $e');
      return null;
    }
  }

  /// Check if currently tracking
  static bool get isTracking => _isTracking;

  /// Get current worker ID
  static String? get currentWorkerId => _currentWorkerId;

  /// Reverse geocode coordinates to get address
  /// Returns formatted address string or empty string on error
  static Future<String> reverseGeocode(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      
      if (placemarks.isEmpty) {
        return 'Lokasi tidak dikenal';
      }

      final place = placemarks.first;
      
      // Build address from placemark components
      final addressParts = <String>[];
      
      if (place.street != null && place.street!.isNotEmpty) {
        addressParts.add(place.street!);
      }
      if (place.locality != null && place.locality!.isNotEmpty) {
        addressParts.add(place.locality!);
      }
      if (place.postalCode != null && place.postalCode!.isNotEmpty) {
        addressParts.add(place.postalCode!);
      }
      if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
        addressParts.add(place.administrativeArea!);
      }
      
      // Return formatted address
      return addressParts.isNotEmpty 
          ? addressParts.join(', ')
          : 'Lokasi tidak dikenal';
    } catch (e) {
      print('Error reverse geocoding: $e');
      return 'Gagal memuat alamat';
    }
  }

  /// Get current device location with permission check
  /// Used for location picker initialization and "Gunakan Lokasi Saat Ini"
  static Future<Position?> getDeviceLocation() async {
    try {
      // Check if location services are enabled
      final isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isLocationServiceEnabled) {
        print('Location services are disabled');
        return null;
      }

      // Request permission
      final hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        return null;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return position;
    } catch (e) {
      print('Error getting device location: $e');
      return null;
    }
  }
}
