import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart'; // Assuming this exists

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print("--- DEBUGGING CITIZEN AMMU ---");

  // 1. Find Citizen Ammu
  final citizenSnap = await FirebaseFirestore.instance
      .collection('citizens')
      .where('name',
          isEqualTo: 'Ammu') // Note: might be case sensitive or partial
      .get();

  if (citizenSnap.docs.isEmpty) {
    print("❌ No citizen found with name 'Ammu'");
    // Try listing all to see names
    /*
    final all = await FirebaseFirestore.instance.collection('citizens').limit(5).get();
    for (var d in all.docs) print("Found: ${d['name']}");
    */
  } else {
    for (var doc in citizenSnap.docs) {
      final data = doc.data();
      print("✅ Found Citizen: ${data['name']}");
      print("   > Start Ward: '${data['ward']}'");
      print("   > Start Area: '${data['area']}'");

      // 2. Check Schedule for this Ward & Area
      final ward = data['ward'];
      final area = data['area'];

      final scheduleSnap = await FirebaseFirestore.instance
          .collection('pickup_schedules')
          .where('ward', isEqualTo: ward)
          .get();

      print("   > Found ${scheduleSnap.docs.length} schedules in Ward '$ward'");

      bool matchFound = false;
      for (var sDoc in scheduleSnap.docs) {
        final sData = sDoc.data();
        print(
            "     - Schedule: Area='${sData['area']}', Day='${sData['day']}'");

        if (sData['area'].toString().trim().toLowerCase() ==
            area.toString().trim().toLowerCase()) {
          print("     ✅ MATCH FOUND! Day should be: ${sData['day']}");
          matchFound = true;
        }
      }

      if (!matchFound) {
        print("   ❌ NO MATCHING SCHEDULE FOUND for Area '$area'");
      }
    }
  }
  print("--- END DEBUG ---");
}
