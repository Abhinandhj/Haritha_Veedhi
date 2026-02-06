import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WardCitizensPage extends StatelessWidget {
  final String workerId;
  const WardCitizensPage({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("My Ward Citizens"), backgroundColor: Colors.green),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('workers')
            .doc(workerId)
            .get(),
        builder: (c, wSnap) {
          if (!wSnap.hasData)
            return const Center(child: CircularProgressIndicator());

          final ward = wSnap.data!['ward'];

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('citizens')
                .where('ward', isEqualTo: ward)
                .snapshots(),
            builder: (c, snap) {
              if (!snap.hasData)
                return const Center(child: CircularProgressIndicator());

              return ListView.builder(
                itemCount: snap.data!.docs.length,
                itemBuilder: (c, i) {
                  final d = snap.data!.docs[i];
                  return ListTile(
                    title: Text(d['name']),
                    subtitle: Text(d['phone']),
                    leading: const Icon(Icons.person),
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
