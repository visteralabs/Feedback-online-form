import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddFacultyScreen extends StatelessWidget {
  final TextEditingController controller = TextEditingController();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Faculty")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// TEXT FIELD
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: "Faculty Name",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 10),

            /// ADD BUTTON
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Please enter faculty name")),
                  );
                  return;
                }

                await firestore.collection("faculties").add({
                  "name": controller.text.trim(),
                });

                controller.clear();
              },
              child: Text("Add"),
            ),

            SizedBox(height: 10),

            /// LIST
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firestore.collection("faculties").snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(child: Text("No Faculties Added"));
                  }

                  var docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      var data = docs[i];
                      var docId = data.id;

                      return Card(
                        child: ListTile(
                          title: Text(data['name']),

                          /// DELETE BUTTON
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await firestore
                                  .collection("faculties")
                                  .doc(docId)
                                  .delete();
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
