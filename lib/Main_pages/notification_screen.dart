import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    final uid = user.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      // 👇 FUTUREBUILDER used to detect index error
      body: FutureBuilder(
        future: FirebaseFirestore.instance
            .collection("notifications")
            .where("uid", isEqualTo: uid)
            .orderBy("createdAt", descending: true)
            .get(),
        builder: (context, snapshot) {
          // 🔴 Agar index error aya
          if (snapshot.hasError) {
            String error = snapshot.error.toString();

            if (error.contains("failed-precondition")) {
              return const Center(
                child: Text(
                  "⚠️ Index required!\n\nOpen Firebase Console → Create Index",
                  textAlign: TextAlign.center,
                ),
              );
            }

            return Center(child: Text("Error: $error"));
          }

          // ⏳ Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ✅ Agar sab sahi hai → real-time stream start karo
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("notifications")
                .where("uid", isEqualTo: uid)
                .orderBy("createdAt", descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return const Center(child: Text("No notifications"));
              }

              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;

                  return ListTile(
                    leading: const Icon(
                      Icons.notifications,
                      color: Colors.deepPurple,
                    ),
                    title: Text(data["title"] ?? "No Title"),
                    subtitle: Text(data["message"] ?? "No Message"),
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
