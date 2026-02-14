import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerLiveTrackingPage extends StatefulWidget {
  final String workerId;

  const WorkerLiveTrackingPage({super.key, required this.workerId});

  @override
  State<WorkerLiveTrackingPage> createState() => _WorkerLiveTrackingPageState();
}

class _WorkerLiveTrackingPageState extends State<WorkerLiveTrackingPage> {
  late GoogleMapController mapController;

  String? activeRequestId;
  DateTime? lastUpdateTime;
  StreamSubscription<Position>? positionSubscription;

  LatLng currentLatLng = const LatLng(11.2588, 75.7804); // default Kerala
  bool isTracking = false;

  @override
  void dispose() {
    positionSubscription?.cancel();
    mapController.dispose();
    super.dispose();
  }

  /// 🔥 Find assigned pickup request for this worker
  Future<void> fetchActiveRequest() async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('pickup_requests')
          .where('workerId', isEqualTo: widget.workerId)
          .where('status', whereIn: ['ASSIGNED', 'on_the_way']).get();

      if (query.docs.isEmpty) {
        print("❌ No active request for this worker");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text("No active pickup request found for you.")),
          );
        }
        activeRequestId = null;
        return;
      }

      // 🔥 Client-side sort to avoid Firestore Index requirement
      final docs = query.docs;
      docs.sort((a, b) {
        final aTime =
            (a['requestedOn'] as Timestamp?)?.toDate() ?? DateTime(2000);
        final bTime =
            (b['requestedOn'] as Timestamp?)?.toDate() ?? DateTime(2000);
        return bTime.compareTo(aTime); // Descending
      });

      activeRequestId = docs.first.id;
      print("🔥 ACTIVE REQUEST FOUND: $activeRequestId");
    } catch (e) {
      print("Error fetching request: $e");
    }
  }

  /// 🔥 Update location in live_tracking doc
  Future<void> updateLocation(Position pos) async {
    if (activeRequestId == null) return;

    // Throttle: Only update if 5 seconds have passed
    if (lastUpdateTime != null &&
        DateTime.now().difference(lastUpdateTime!) <
            const Duration(seconds: 5)) {
      return;
    }

    try {
      // 1. Update live_tracking (specific doc for worker)
      await FirebaseFirestore.instance
          .collection('live_tracking')
          .doc(widget.workerId)
          .set({
        // Use set with merge true to create if not exists
        'latitude': pos.latitude,
        'longitude': pos.longitude,
        'heading': pos.heading,
        'timestamp': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(), // 🔥 User requested field
        'workerId': widget.workerId,
        'activeRequestId': activeRequestId,
        'isLive': true,
      }, SetOptions(merge: true));

      // 2. Update pickup_request status if needed (less frequent)
      await FirebaseFirestore.instance
          .collection('pickup_requests')
          .doc(activeRequestId)
          .update({
        'status': 'on_the_way',
        'isLive': true,
      });

      lastUpdateTime = DateTime.now();
      print("📍 Live Tracking Updated: ${pos.latitude}, ${pos.longitude}");
    } catch (e) {
      print("❌ Error updating location: $e");
    }
  }

  /// 🔥 Start tracking
  void startLiveTracking() async {
    // STEP 1: Check permissions first
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enable location services")),
        );
      }
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Location permissions are denied")),
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  "Location permissions are permanently denied, we cannot request permissions.")),
        );
      }
      return;
    }

    // STEP 2: Find request
    await fetchActiveRequest();

    // If still no request, stop
    if (activeRequestId == null) return;

    setState(() => isTracking = true);

    // 🔥 FORCE INITIAL UPDATE
    try {
      Position? currentPos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      if (currentPos != null) {
        // Initial update ignores throttle
        await FirebaseFirestore.instance
            .collection('live_tracking')
            .doc(widget.workerId)
            .set({
          'latitude': currentPos.latitude,
          'longitude': currentPos.longitude,
          'timestamp': FieldValue.serverTimestamp(),
          'workerId': widget.workerId,
          'activeRequestId': activeRequestId,
          'isLive': true
        }, SetOptions(merge: true));

        // Also update pickup request status
        await FirebaseFirestore.instance
            .collection('pickup_requests')
            .doc(activeRequestId)
            .update({'isLive': true, 'status': 'on_the_way'});

        lastUpdateTime = DateTime
            .now(); // Set time so next one is throttled relative to this

        setState(() {
          currentLatLng = LatLng(currentPos.latitude, currentPos.longitude);
        });
        mapController.animateCamera(CameraUpdate.newLatLng(currentLatLng));
      }
    } catch (e) {
      print("Error getting initial location: $e");
    }

    // STEP 3: Start stream
    positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update if moved 10 meters
      ),
    ).listen((Position pos) {
      // 1. Always update LOCAL UI immediately for smoothness
      setState(() {
        currentLatLng = LatLng(pos.latitude, pos.longitude);
      });
      mapController.animateCamera(CameraUpdate.newLatLng(currentLatLng));

      // 2. Throttle the DB update
      updateLocation(pos);
    }, onError: (e) {
      print("Location Stream Error: $e");
    });

    print("🟢 LIVE TRACKING STARTED");
  }

  /// 🔴 Stop tracking
  void stopLiveTracking() async {
    positionSubscription?.cancel();
    setState(() => isTracking = false);

    try {
      // Update live_tracking status
      await FirebaseFirestore.instance
          .collection('live_tracking')
          .doc(widget.workerId)
          .update({'isLive': false});

      if (activeRequestId != null) {
        await FirebaseFirestore.instance
            .collection('pickup_requests')
            .doc(activeRequestId)
            .update({'isLive': false});
      }
    } catch (e) {
      print("Error stopping tracking: $e");
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Live tracking stopped")),
      );
    }
    print("🔴 LIVE TRACKING STOPPED");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Worker Live Tracking")),
      body: Column(
        children: [
          Expanded(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: currentLatLng,
                zoom: 16,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId('worker'),
                  position: currentLatLng,
                  infoWindow: const InfoWindow(title: 'You (Worker)'),
                ),
              },
              onMapCreated: (controller) => mapController = controller,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isTracking ? null : startLiveTracking,
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("Start Live"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isTracking ? stopLiveTracking : null,
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text("Stop Live"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
