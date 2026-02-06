import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class CitizenLiveTrackingPage extends StatefulWidget {
  final String requestId;

  const CitizenLiveTrackingPage({super.key, required this.requestId});

  @override
  _CitizenLiveTrackingPageState createState() =>
      _CitizenLiveTrackingPageState();
}

class _CitizenLiveTrackingPageState extends State<CitizenLiveTrackingPage> {
  GoogleMapController? _mapController;
  Marker? _workerMarker;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Worker Tracking')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('active_collections')
            .doc(widget.requestId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: Text('Waiting for worker...'));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data == null || data['workerLocation'] == null) {
            return const Center(child: Text('Waiting for worker...'));
          }

          // Safely parse workerLocation
          final workerLoc = Map<String, dynamic>.from(data['workerLocation']);
          final workerLatLng = LatLng(
            (workerLoc['lat'] as num).toDouble(),
            (workerLoc['lng'] as num).toDouble(),
          );

          // Update marker
          _workerMarker = Marker(
            markerId: const MarkerId('worker'),
            position: workerLatLng,
            infoWindow: const InfoWindow(title: 'Worker'),
            icon:
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          );

          // Animate camera to follow worker
          _mapController?.animateCamera(CameraUpdate.newLatLng(workerLatLng));

          return GoogleMap(
            initialCameraPosition: CameraPosition(
              target: workerLatLng,
              zoom: 16,
            ),
            markers: _workerMarker != null ? {_workerMarker!} : {},
            onMapCreated: (controller) {
              _mapController = controller;
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          );
        },
      ),
    );
  }
}
