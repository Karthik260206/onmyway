import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:location/location.dart';

class LiveLocationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Location location = Location();
  StreamSubscription<LocationData>? _locationSubscription;
  String? _currentUserId;

  LiveLocationService();

  Future<void> startLiveLocation(String userId) async {
    _currentUserId = userId;
    bool _serviceEnabled;
    PermissionStatus _permissionGranted;

    // Check if location services are enabled
    _serviceEnabled = await location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await location.requestService();
      if (!_serviceEnabled) {
        throw Exception('Location services are not enabled.');
      }
    }

    // Check and request location permissions
    _permissionGranted = await location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      _permissionGranted = await location.requestPermission();
      if (_permissionGranted != PermissionStatus.granted) {
        throw Exception('Location permissions are denied.');
      }
    }

    // Configure location updates for efficiency
    await location.changeSettings(
      accuracy: LocationAccuracy.high,
      interval: 5000, // update every 5 seconds
      distanceFilter: 5, // update if moved at least 5 meters
    );

    // Cancel existing subscription if any, to prevent duplicate listeners
    await _locationSubscription?.cancel();

    // Set up location updates
    _locationSubscription = location.onLocationChanged.listen((LocationData currentLocation) {
      if (_currentUserId != null && currentLocation.latitude != null && currentLocation.longitude != null) {
        // Update Firestore with the new location
        _firestore.collection('live_locations').doc(_currentUserId).set({
          'latitude': currentLocation.latitude,
          'longitude': currentLocation.longitude,
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    });
  }

  void stopLiveLocation() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _currentUserId = null;
  }
}