import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserManagementScreen extends StatelessWidget {
  UserManagementScreen({super.key});

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ DELETE FUNCTION
  Future<void> deleteUser(String uid) async {
    await _firestore.collection("users").doc(uid).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Management"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection("users").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          if (users.isEmpty) {
            return const Center(child: Text("No Users Found"));
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              var data = users[index].data() as Map<String, dynamic>;
              String uid = users[index].id;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    child: Text(
                      data['name'] != null
                          ? data['name'][0].toUpperCase()
                          : "U",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),

                  // ✅ NAME
                  title: Text(data['name'] ?? "No Name"),

                  // ✅ DETAILS
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Email: ${data['email'] ?? "N/A"}"),
                      Text("Role: ${data['role'] ?? "Student"}"),
                      Text("Batch: ${data['batchCode'] ?? "N/A"}"),
                    ],
                  ),

                  // ✅ DELETE BUTTON
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      showDeleteDialog(context, uid);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ✅ CONFIRM DELETE DIALOG
  void showDeleteDialog(BuildContext context, String uid) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete User"),
        content: const Text("Are you sure you want to delete this user?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await deleteUser(uid);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("User Deleted Successfully")),
              );
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
