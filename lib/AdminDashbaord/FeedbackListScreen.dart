import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FeedbackListScreen extends StatelessWidget {
  const FeedbackListScreen({super.key, required String selectedBatchCode});

  // 🗑️ Delete function
  void deleteFeedback(String id) async {
    await FirebaseFirestore.instance.collection("feedbacks").doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Feedbacks"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("feedbacks")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text("Error: ${snapshot.error}"),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No Feedbacks Found"),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔥 TOP ROW (name + delete)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            data["studentName"] ?? "No Name",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              deleteFeedback(doc.id);
                            },
                          )
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text("📦 Batch: ${data["batchCode"] ?? "-"}"),
                      Text("👨‍🏫 Faculty: ${data["faculty"] ?? "-"}"),
                      Text("👨‍💼 Coordinator: ${data["coordinator"] ?? "-"}"),
                      Text("📆 Days: ${data["days"] ?? "-"}"),
                      Text("⏰ Time: ${data["time"] ?? "-"}"),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
