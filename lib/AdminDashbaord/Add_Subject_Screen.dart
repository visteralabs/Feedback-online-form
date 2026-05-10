import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  final TextEditingController subjectController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;

  /// ✅ ADD SUBJECT (WITHOUT FACULTY)
  Future<void> addSubject() async {
    String subject = subjectController.text.trim();

    if (subject.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter subject name")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await _firestore.collection("subjects").add({
        "name": subject,
        "createdAt": Timestamp.now(),
      });

      subjectController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Subject Added Successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  /// ✅ DELETE SUBJECT
  Future<void> deleteSubject(String id) async {
    await _firestore.collection("subjects").doc(id).delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Subject Deleted")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Subject"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔹 SUBJECT FIELD
            TextField(
              controller: subjectController,
              decoration: InputDecoration(
                labelText: "Subject Name",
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
                onPressed: isLoading ? null : addSubject,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white, // ✅ Button background white
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Add Subject"),
                    
              ),
            ),

            const SizedBox(height: 20),

            /// 🔹 TITLE
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "All Subjects",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            /// 🔹 SUBJECT LIST
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection("subjects")
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  var subjects = snapshot.data!.docs;

                  if (subjects.isEmpty) {
                    return const Center(child: Text("No Subject Added"));
                  }

                  return ListView.builder(
                    itemCount: subjects.length,
                    itemBuilder: (context, index) {
                      var data = subjects[index].data() as Map<String, dynamic>;
                      String id = subjects[index].id;

                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          leading:
                              const Icon(Icons.book, color: Colors.deepPurple),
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
        title: const Text("Delete Subject"),
        content: const Text("Are you sure you want to delete this subject?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteSubject(id);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
