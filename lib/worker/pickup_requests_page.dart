import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/confirmation_dialog.dart';

class WorkerPickupRequestsPage extends StatefulWidget {
  final String workerId;
  const WorkerPickupRequestsPage({super.key, required this.workerId});

  @override
  State<WorkerPickupRequestsPage> createState() =>
      _WorkerPickupRequestsPageState();
}

class _WorkerPickupRequestsPageState extends State<WorkerPickupRequestsPage> {
  // Cache to store citizen details once fetched
  final Map<String, Map<String, dynamic>> _citizenCache = {};

  Future<Map<String, dynamic>?> _getExtendedData(String citizenId) async {
    if (_citizenCache.containsKey(citizenId)) {
      return _citizenCache[citizenId];
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('citizens')
          .doc(citizenId)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        _citizenCache[citizenId] = data;
        return data;
      }
    } catch (e) {
      debugPrint("Error fetching citizen $citizenId: $e");
    }
    return null;
  }

  Future<void> _updateStatus(String pickupId, String newStatus,
      Map<String, dynamic> requestData) async {
    bool confirm = await showConfirmationDialog(
      context,
      "Update Status",
      "Are you sure you want to mark this as $newStatus?",
    );

    if (!confirm) return;

    try {
      final updateData = {'status': newStatus};
      if (newStatus == "ASSIGNED") {
        updateData['workerId'] = widget.workerId;
      }

      await FirebaseFirestore.instance
          .collection('pickup_requests')
          .doc(pickupId)
          .update(updateData);

      // Store history in pickup_status collection
      await FirebaseFirestore.instance.collection('pickup_status').add({
        'pickupId': pickupId,
        'workerId': widget.workerId,
        'status': newStatus,
        'timestamp': FieldValue.serverTimestamp(),
        'citizenId': requestData['citizenId'],
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Status updated to $newStatus")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  // Sorting logic for house numbers (handles numeric and alphanumeric)
  int _compareHouseNumbers(String? a, String? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;

    // Try to parse as integers for numeric sorting
    int? aNum = int.tryParse(a.replaceAll(RegExp(r'[^0-9]'), ''));
    int? bNum = int.tryParse(b.replaceAll(RegExp(r'[^0-9]'), ''));

    if (aNum != null && bNum != null) {
      if (aNum != bNum) return aNum.compareTo(bNum);
    }
    return a.compareTo(b);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Field Pickup List",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("pickup_requests").where(
            "status",
            whereIn: ["PENDING", "ASSIGNED", "on_the_way"]).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text("No pending or assigned pickups",
                      style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                ],
              ),
            );
          }

          final requests = snapshot.data!.docs;

          // Fetch all citizen details first to allow sorting
          return FutureBuilder<List<Map<String, dynamic>>>(
            future: Future.wait(requests.map((doc) async {
              final data = doc.data() as Map<String, dynamic>;
              final String cId = data['citizenId'] ?? data['citizen_id'] ?? '';
              final citizenData = await _getExtendedData(cId);
              return {
                'id': doc.id,
                'data': data,
                'citizen': citizenData,
              };
            })),
            builder: (context, futureSnapshot) {
              if (!futureSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final fullList = futureSnapshot.data!;

              // Sort by House Number
              fullList.sort((a, b) {
                final hA =
                    (a['citizen'] as Map<String, dynamic>?)?['houseNumber']
                        ?.toString();
                final hB =
                    (b['citizen'] as Map<String, dynamic>?)?['houseNumber']
                        ?.toString();
                return _compareHouseNumbers(hA, hB);
              });

              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: fullList.length,
                itemBuilder: (context, index) {
                  final item = fullList[index];
                  final String requestId = item['id'];
                  final requestData = item['data'] as Map<String, dynamic>;
                  final citizenData = item['citizen'] as Map<String, dynamic>?;

                  final String status = requestData['status'] ?? 'PENDING';
                  final String houseNo = citizenData?['houseNumber'] ?? 'N/A';
                  final String fallbackId = requestData['citizenId'] ??
                      requestData['citizen_id'] ??
                      'N/A';
                  final String phone = citizenData?['phone'] ?? fallbackId;
                  final String day = requestData['pickupDay'] ?? '-';

                  return Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // House Number Section
                          Container(
                            width: 100,
                            decoration: BoxDecoration(
                              color: (status == 'ASSIGNED' ||
                                      status == 'on_the_way')
                                  ? Colors.blue[600]
                                  : Colors.green[600],
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                              ),
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("HOUSE",
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                                FittedBox(
                                  child: Text(
                                    houseNo,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 32,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Details Section
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("📞 $phone",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15)),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: (status == 'PENDING'
                                                  ? Colors.orange
                                                  : Colors.blue)
                                              .withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          status,
                                          style: TextStyle(
                                            color: status == 'PENDING'
                                                ? Colors.orange[800]
                                                : Colors.blue[800],
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text("Day: $day",
                                      style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 13)),
                                  const Spacer(),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed: () => _updateStatus(
                                          requestId,
                                          status == 'PENDING'
                                              ? 'ASSIGNED'
                                              : 'COLLECTED',
                                          requestData),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: status == 'PENDING'
                                            ? Colors.orange[700]
                                            : Colors.green[700],
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        elevation: 0,
                                      ),
                                      child: Text(
                                        status == 'PENDING'
                                            ? "ASSIGN TO ME"
                                            : "MARK COLLECTED",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
