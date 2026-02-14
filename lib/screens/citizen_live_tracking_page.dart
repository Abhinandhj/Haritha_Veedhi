import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CitizenLiveTrackingPage extends StatefulWidget {
  final String requestId;

  const CitizenLiveTrackingPage({super.key, required this.requestId});

  @override
  State<CitizenLiveTrackingPage> createState() =>
      _CitizenLiveTrackingPageState();
}

class _CitizenLiveTrackingPageState extends State<CitizenLiveTrackingPage>
    with SingleTickerProviderStateMixin {
  // Added Mixin

  late GoogleMapController mapController;
  BitmapDescriptor? workerIcon;

  // Animation state
  late AnimationController _animController;
  LatLng? _currentMarkerPosition;
  LatLng? _startPosition;
  LatLng? _endPosition;

  @override
  void initState() {
    super.initState();
    _loadMarkerIcon();

    // Initialize Animation Controller
    _animController = AnimationController(
        vsync: this,
        duration: const Duration(
            milliseconds:
                2000) // Lower than 5000ms update interval to ensure it completes
        )
      ..addListener(() {
        setState(() {
          // Update marker position based on animation value (0.0 to 1.0)
          if (_startPosition != null && _endPosition != null) {
            _currentMarkerPosition = LatLng(
              _startPosition!.latitude +
                  (_endPosition!.latitude - _startPosition!.latitude) *
                      _animController.value,
              _startPosition!.longitude +
                  (_endPosition!.longitude - _startPosition!.longitude) *
                      _animController.value,
            );
          }
        });
      });
  }

  @override
  void dispose() {
    _animController.dispose();
//  mapController.dispose(); // Removing mapController.dispose() as it sometimes causes issues if map is not ready
    super.dispose();
  }

  void _loadMarkerIcon() async {
    // You can load a custom icon here if you have one asset
    // workerIcon = await BitmapDescriptor.fromAssetImage(...);
  }

  void _updateMarkerPosition(LatLng newPos) {
    if (_currentMarkerPosition == null) {
      // First update
      _currentMarkerPosition = newPos;
      _endPosition = newPos;
      // Optionally center map on first load
      if (mounted) {
        mapController.animateCamera(CameraUpdate.newLatLng(newPos));
      }
    } else {
      // Setup animation from current animated pos to new real pos
      _startPosition = _currentMarkerPosition;
      _endPosition = newPos;
      _animController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Track Worker"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('pickup_requests')
            .doc(widget.requestId)
            .snapshots(),
        builder: (context, requestSnapshot) {
          if (!requestSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!requestSnapshot.data!.exists) {
            return const Center(child: Text("Request not found"));
          }

          final requestData =
              requestSnapshot.data!.data() as Map<String, dynamic>;
          final workerId = requestData['workerId'] as String?;

          if (workerId == null) {
            return const Center(
                child: Text("Waiting for worker assignment..."));
          }

          // Now listen to the worker's live_tracking doc
          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('live_tracking')
                .doc(workerId)
                .snapshots(),
            builder: (context, locationSnapshot) {
              if (locationSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!locationSnapshot.hasData || !locationSnapshot.data!.exists) {
                return const Center(
                  child: Text("Worker hasn't started tracking yet"),
                );
              }

              final locData =
                  locationSnapshot.data!.data() as Map<String, dynamic>;

              // Check if live tracking is active
              bool isLive = locData['isLive'] == true;

              if (!isLive) {
                return const Center(child: Text("Worker has stopped tracking"));
              }

              double lat = locData['latitude'] ?? 0.0;
              double lng = locData['longitude'] ?? 0.0;
              LatLng newRealPos = LatLng(lat, lng);

              // Trigger animation update if position changed significantly
              if (_endPosition == null ||
                  (_endPosition!.latitude != newRealPos.latitude ||
                      _endPosition!.longitude != newRealPos.longitude)) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _updateMarkerPosition(newRealPos);
                });
              }

              final displayPos = _currentMarkerPosition ?? newRealPos;

              return GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: displayPos,
                  zoom: 15,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('worker'),
                    position: displayPos,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueGreen),
                    infoWindow: const InfoWindow(title: "Worker Live Location"),
                  ),
                },
                onMapCreated: (controller) {
                  mapController = controller;
                },
              );
            },
          );
        },
      ),
    );
  }
}
