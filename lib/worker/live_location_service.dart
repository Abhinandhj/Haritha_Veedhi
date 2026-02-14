import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LiveLocationService {
  final String requestId; // pickup_request document ID

  LiveLocationService({required this.requestId});

  /// Update Firestore with the position passed from the stream
  Future<void> updateLocation(Position pos) async {
    try {
      await FirebaseFirestore.instance
          .collection('pickup_request')
          .doc(requestId)
          .update({
        'worker_location': {
          'latitude': pos.latitude,
          'longitude': pos.longitude,
          'timestamp': FieldValue.serverTimestamp(),
        },
        'status': 'on_the_way', // optional
      });
    } catch (e) {
      print("Error updating location: $e");
    }
  }

  /// Stream worker location in real-time
  Stream<Position> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // updates every 5 meters
      ),
    );
  }
}
