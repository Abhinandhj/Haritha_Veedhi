import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class LiveLocationService {
  StreamSubscription<Position>? _positionSubscription;

  // START LIVE TRACKING
  Future<void> startTracking({
    required String requestId,
    required String workerId,
  }) async {
    // Permission check
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      throw Exception("Location permission not granted");
    }

    // Listen to location changes
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // update every 5 meters
      ),
    ).listen((position) async {
      try {
        await FirebaseFirestore.instance
            .collection('worker_live_location')
            .doc(requestId) // document ID is requestId
            .set({
          'requestId': requestId,
          'workerId': workerId,
          'lat': position.latitude,
          'lng': position.longitude,
          'isLive': true,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        print("Error updating location: $e");
      }
    });
  }

  // STOP LIVE TRACKING
  Future<void> stopTracking({required String requestId}) async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;

    if (requestId.isNotEmpty) {
      try {
        await FirebaseFirestore.instance
            .collection('worker_live_location')
            .doc(requestId)
            .set({
          'isLive': false,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        print("Error stopping tracking: $e");
      }
    }
  }
}
