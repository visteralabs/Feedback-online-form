import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:techloypics_flutter_app/AdminDashbaord/Add_Coordinator_Screen.dart';
import 'package:techloypics_flutter_app/AdminDashbaord/Add_Faculty_Screen.dart';
import 'package:techloypics_flutter_app/AdminDashbaord/Add_Subject_Screen.dart';
import 'package:techloypics_flutter_app/AdminDashbaord/FeedbackListScreen.dart';
import 'package:techloypics_flutter_app/AdminDashbaord/UserManagementScreen.dart';
import 'package:techloypics_flutter_app/App_pages/login_screen.dart';

class AdminScreen extends StatelessWidget {
  AdminScreen({super.key});

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ================= LOGOUT =================
  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
      (route) => false,
    );
  }

  // ================= STREAMS =================
  Stream<QuerySnapshot> get facultyStream =>
      _firestore.collection("faculties").snapshots();

  Stream<QuerySnapshot> get subjectStream =>
      _firestore.collection("subjects").snapshots();

  Stream<QuerySnapshot> get coordinatorStream =>
      _firestore.collection("coordinators").snapshots();

  Stream<QuerySnapshot> get feedbackStream =>
      _firestore.collection("feedbacks").snapshots();

  Stream<QuerySnapshot> get usersStream =>
      _firestore.collection("users").snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ================= DRAWER =================
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.deepPurple),
              child: Text("Admin Panel",
                  style: TextStyle(color: Colors.white, fontSize: 18)),
            ),
            ListTile(
              leading: Icon(Icons.people),
              title: Text("User Management"),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => UserManagementScreen())),
            ),
            ListTile(
              leading: Icon(Icons.school),
              title: Text("Add Faculty"),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => AddFacultyScreen())),
            ),
            ListTile(
              leading: Icon(Icons.supervisor_account),
              title: Text("Add Coordinator"),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => AddCoordinatorScreen())),
            ),
            ListTile(
              leading: Icon(Icons.book),
              title: Text("Add Subject"),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => AddSubjectScreen())),
            ),
            ListTile(
              leading: Icon(Icons.feedback),
              title: Text("Feedback View"),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => FeedbackListScreen(
                            selectedBatchCode: '',
                          ))),
            ),
          ],
        ),
      ),

      backgroundColor: Colors.grey[100],

      // ================= APP BAR =================
      appBar: AppBar(
        title: const Text("Admin Dashboard",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              showLogoutDialog(context);
            },
          ),
        ],
      ),

      // ================= BODY =================
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: [
              _buildStreamCard(usersStream, "Users", Icons.people, Colors.blue),
              _buildStreamCard(
                  feedbackStream, "Feedback", Icons.feedback, Colors.green),
              _buildStreamCard(
                  facultyStream, "Faculties", Icons.school, Colors.orange),
              _buildStreamCard(
                  subjectStream, "Subjects", Icons.book, Colors.teal),
              _buildStreamCard(coordinatorStream, "Coordinators",
                  Icons.supervisor_account, Colors.red),
            ],
          ),
        ),
      ),
    );
  }

  // ================= STREAM CARD =================
  Widget _buildStreamCard(
    Stream<QuerySnapshot> stream,
    String title,
    IconData icon,
    Color color,
  ) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        int count = snapshot.data?.docs.length ?? 0;

        return _buildDashboardCard(
          title: title,
          count: count,
          icon: icon,
          color: color,
        );
      },
    );
  }

  // ================= DASHBOARD CARD =================
  Widget _buildDashboardCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.8),
            color,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ICON
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),

          // COUNT + TITLE
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$count",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= LOGOUT DIALOG =================
  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await logout(context);
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }
}
