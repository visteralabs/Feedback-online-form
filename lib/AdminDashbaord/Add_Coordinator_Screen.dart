import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddCoordinatorScreen extends StatefulWidget {
  const AddCoordinatorScreen({super.key});

  @override
  State<AddCoordinatorScreen> createState() => _AddCoordinatorScreenState();
}

class _AddCoordinatorScreenState extends State<AddCoordinatorScreen> {
  final TextEditingController nameController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;

  /// ✅ ADD COORDINATOR (WITHOUT FACULTY)
  Future<void> addCoordinator() async {
    String name = nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter coordinator name")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await _firestore.collection("coordinators").add({
        "name": name,
        "createdAt": Timestamp.now(),
      });

      nameController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Coordinator Added Successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  /// ✅ DELETE
  Future<void> deleteCoordinator(String id) async {
    await _firestore.collection("coordinators").doc(id).delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Coordinator Deleted")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Coordinator"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔹 NAME FIELD
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Coordinator Name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// 🔹 ADD BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : addCoordinator,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white, // ✅ Button background white
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Add Coordinator"),
              ),
            ),

            const SizedBox(height: 20),

            /// 🔹 TITLE
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "All Coordinators",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            /// 🔹 LIST
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection("coordinators")
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  var coordinators = snapshot.data!.docs;

                  if (coordinators.isEmpty) {
                    return const Center(child: Text("No Coordinator Added"));
                  }

                  return ListView.builder(
                    itemCount: coordinators.length,
                    itemBuilder: (context, index) {
                      var data =
                          coordinators[index].data() as Map<String, dynamic>;
                      String id = coordinators[index].id;

                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.person,
                            color: Colors.deepPurple,
                          ),
                          title: Text(data['name']),

                          /// 🔥 DELETE
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => showDeleteDialog(id),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ CONFIRM DELETE
  void showDeleteDialog(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Coordinator"),
        content:
            const Text("Are you sure you want to delete this coordinator?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteCoordinator(id);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
