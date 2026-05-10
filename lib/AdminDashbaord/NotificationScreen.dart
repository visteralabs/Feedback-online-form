import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:techloypics_flutter_app/AdminDashbaord/FeedbackListScreen.dart';

class AdminNotificationScreen extends StatelessWidget {
  const AdminNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Notifications"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("notifications")
            .where("uid", isEqualTo: "admin") // 👈 ADMIN FILTER
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // ❌ Error
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          // ⏳ Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          // 📭 Empty
          if (docs.isEmpty) {
            return const Center(child: Text("No notifications yet"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;

              String title = data["title"] ?? "No Title";
              String message = data["message"] ?? "No Message";
              String batchCode = data["batchCode"] ?? "Unknown";

              Timestamp? time = data["createdAt"];
              String formattedTime = time != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                          time.millisecondsSinceEpoch)
                      .toString()
                  : "";

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading:
                      const Icon(Icons.notifications, color: Colors.deepPurple),

                  title: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(message),
                      const SizedBox(height: 4),
                      Text("Batch: $batchCode",
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(formattedTime,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey)),
                    ],
                  ),

                  // 👉 CLICK ACTION
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FeedbackListScreen(
                          selectedBatchCode: batchCode, // 👈 PASS DATA
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
