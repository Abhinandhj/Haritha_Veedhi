import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LiveWorkerTrackingPage extends StatelessWidget {
  final String requestId; // track by requestId

  const LiveWorkerTrackingPage({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Worker Tracking"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('worker_live_location')
            .doc(requestId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Waiting for worker location..."));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final LatLng workerPos = LatLng(data['lat'], data['lng']);

          return GoogleMap(
            initialCameraPosition: CameraPosition(
              target: workerPos,
              zoom: 16,
            ),
            markers: {
              Marker(
                markerId: const MarkerId("worker"),
                position: workerPos,
                infoWindow: InfoWindow(
                  title: data['isLive'] == true
                      ? "Worker is live"
                      : "Worker offline",
                ),
              ),
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          );
        },
      ),
    );
  }
}
