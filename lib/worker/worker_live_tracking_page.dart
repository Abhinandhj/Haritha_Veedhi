import 'package:flutter/material.dart';
import 'live_location_service.dart';

class WorkerLiveTrackingPage extends StatefulWidget {
  final String requestId;
  final String workerId;

  const WorkerLiveTrackingPage({
    super.key,
    required this.requestId,
    required this.workerId,
  });

  @override
  State<WorkerLiveTrackingPage> createState() => _WorkerLiveTrackingPageState();
}

class _WorkerLiveTrackingPageState extends State<WorkerLiveTrackingPage> {
  final LiveLocationService _locationService = LiveLocationService();

  bool isLive = false;

  void startLive() async {
    try {
      await _locationService.startTracking(
        requestId: widget.requestId,
        workerId: widget.workerId,
      );
      setState(() => isLive = true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void stopLive() async {
    await _locationService.stopTracking(requestId: widget.requestId);
    setState(() => isLive = false);
  }

  @override
  void dispose() {
    _locationService.stopTracking(requestId: widget.requestId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Collection Tracking"),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: isLive ? stopLive : startLive,
          style: ElevatedButton.styleFrom(
            backgroundColor: isLive ? Colors.red : Colors.green,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
          child: Text(
            isLive ? "Stop Sharing Location" : "Share Live Location",
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}
