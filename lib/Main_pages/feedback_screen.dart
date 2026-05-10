import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:techloypics_flutter_app/App_pages/login_screen.dart';
import 'package:techloypics_flutter_app/Main_pages/notification_screen.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController feedbackController = TextEditingController();

  bool isLoading = false;
  bool isBlocked = false;

  String? selectedFaculty;
  String? selectedTeacher;
  String? selectedCoordinator;
  String? selectedSubject;

  String studentName = "Student";
  String batchCode = "";

  int courseQuality = 0;
  int learningMaterial = 0;
  int teachingSkills = 0;
  int conceptClarity = 0;
  int responsiveness = 0;

  List<String> facultyList = [];
  List<String> teacherList = [];
  List<String> coordinatorList = [];
  List<String> subjectList = [];

  final List<String> titleList = ["Sir", "Miss"];
  final List<String> daysList = ["TTS", "MWF"];
  final List<String> timeSlots = [
    "9 to 11",
    "11 to 3",
    "3 to 5",
    "5 to 7",
    "7 to 9"
  ];

  String selectedTitle = "Sir";
  String selectedDays = "TTS";
  String selectedTime = "9 to 11";

  @override
  void initState() {
    super.initState();
    getUserData();
    checkFeedbackStatus();
    loadFaculties();
  }

  // ---------------- USER ----------------
  Future<void> getUserData() async {
    String uid = _auth.currentUser!.uid;

    DocumentSnapshot doc = await _firestore.collection("users").doc(uid).get();

    if (doc.exists) {
      setState(() {
        studentName = doc['name'] ?? "Student";
        batchCode = doc['batchCode'] ?? "";
      });
    }
  }

  Future<void> checkMonthlyReminder() async {
    String uid = _auth.currentUser!.uid;

    QuerySnapshot snap = await _firestore
        .collection("feedbacks")
        .where("uid", isEqualTo: uid)
        .orderBy("createdAt", descending: true)
        .limit(1)
        .get();

    if (snap.docs.isNotEmpty) {
      var lastDate = snap.docs.first["createdAt"].toDate();

      if (DateTime.now().difference(lastDate).inDays >= 30) {
        await _firestore.collection("notifications").add({
          "uid": uid,
          "title": "You can submit feedback again",
          "message":
              "1 month completed, you are now eligible to submit new feedback.",
          "createdAt": Timestamp.now(),
          "isRead": false,
        });
      }
    }
  }

  // ---------------- FACULTIES ----------------
  Future<void> loadFaculties() async {
    QuerySnapshot snap = await _firestore.collection("faculties").get();

    facultyList = snap.docs.map((e) => e['name'].toString()).toList();

    if (facultyList.isNotEmpty) {
      selectedFaculty = facultyList.first;
      await loadAllData();
    }

    setState(() {});
  }

  // ---------------- MASTER LOADER ----------------
  Future<void> loadAllData() async {
    await loadCoordinators();
    await loadSubjects();
  }

  // ---------------- COORDINATORS ----------------
  Future<void> loadCoordinators() async {
    QuerySnapshot snap = await _firestore.collection("coordinators").get();

    coordinatorList = snap.docs.map((e) => e['name'].toString()).toList();

    selectedCoordinator =
        coordinatorList.isNotEmpty ? coordinatorList.first : null;

    setState(() {});
  }

  // ---------------- SUBJECTS ----------------
  Future<void> loadSubjects() async {
    QuerySnapshot snap = await _firestore.collection("subjects").get();

    subjectList = snap.docs.map((e) => e['name'].toString()).toList();

    selectedSubject = subjectList.isNotEmpty ? subjectList.first : null;

    setState(() {});
  }

  // ---------------- MONTH CHECK ----------------
  Future<bool> hasSubmittedThisMonth() async {
    String uid = _auth.currentUser!.uid;
    DateTime now = DateTime.now();

    QuerySnapshot snap = await _firestore
        .collection("feedbacks")
        .where("uid", isEqualTo: uid)
        .where("month", isEqualTo: now.month)
        .where("year", isEqualTo: now.year)
        .get();

    return snap.docs.isNotEmpty;
  }

  Future<void> checkFeedbackStatus() async {
    bool submitted = await hasSubmittedThisMonth();
    setState(() => isBlocked = submitted);
  }

  // ---------------- SUBMIT ----------------
  Future<void> submitFeedback() async {
    if (await hasSubmittedThisMonth()) {
      Fluttertoast.showToast(
        msg: "Already submitted this month ❌",
        backgroundColor: Colors.red,
      );
      return;
    }

    if (courseQuality == 0 ||
        learningMaterial == 0 ||
        teachingSkills == 0 ||
        conceptClarity == 0 ||
        responsiveness == 0) {
      Fluttertoast.showToast(
        msg: "Please give all ratings ⭐",
        backgroundColor: Colors.red,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await _firestore.collection("feedbacks").add({
        "uid": _auth.currentUser!.uid,
        "studentName": studentName,
        "batchCode": batchCode,
        "faculty": selectedFaculty,
        "coordinator": selectedCoordinator,
        "subject": selectedSubject,
        "title": selectedTitle,
        "days": selectedDays,
        "time": selectedTime,
        "courseQuality": courseQuality,
        "learningMaterial": learningMaterial,
        "teachingSkills": teachingSkills,
        "conceptClarity": conceptClarity,
        "responsiveness": responsiveness,
        "comment": feedbackController.text.trim(),
        "createdAt": Timestamp.now(),
        "month": DateTime.now().month,
        "year": DateTime.now().year,

        // ✅ THIS LINE ADD HERE
        "nextAllowedDate": DateTime.now().add(const Duration(days: 30)),
      });

      feedbackController.clear();

      setState(() {
        courseQuality = 0;
        learningMaterial = 0;
        teachingSkills = 0;
        conceptClarity = 0;
        responsiveness = 0;
        isBlocked = true;
      });

      Fluttertoast.showToast(
        msg: "Feedback Submitted 🎉",
        backgroundColor: Colors.green,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: e.toString(),
        backgroundColor: Colors.red,
      );
    }

    setState(() => isLoading = false);

    await _firestore.collection("notifications").add({
      "uid": _auth.currentUser!.uid,
      "title": "Feedback Submitted",
      "message": "You submitted feedback successfully on ${DateTime.now()}",
      "createdAt": Timestamp.now(),
      "isRead": false,
    });
  }

  // ---------------- STAR WIDGET ----------------
  Widget buildStar(String title, int value, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: List.generate(5, (i) {
            return IconButton(
              icon: Icon(
                i < value ? Icons.star : Icons.star_border,
                color: Colors.amber,
              ),
              onPressed: () => onChanged(i + 1),
            );
          }),
        ),
      ],
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text(
          "$studentName ($batchCode)",
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme:
            const IconThemeData(color: Colors.white), // logout icon bhi white
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _auth.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ---------------- FACULTY ----------------
            DropdownButtonFormField(
              value: selectedFaculty,
              items: facultyList
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) async {
                selectedFaculty = val.toString();
                await loadAllData();
              },
              decoration: const InputDecoration(labelText: "Faculty"),
            ),

            // ---------------- COORDINATOR ----------------
            DropdownButtonFormField(
              value: selectedCoordinator,
              items: coordinatorList
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                setState(() => selectedCoordinator = val.toString());
              },
              decoration: const InputDecoration(labelText: "Coordinator"),
            ),

            // ---------------- TEACHER ----------------

            // ---------------- SUBJECT ----------------
            DropdownButtonFormField(
              value: selectedSubject,
              items: subjectList
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                setState(() => selectedSubject = val.toString());
              },
              decoration: const InputDecoration(labelText: "Subject"),
            ),

            const SizedBox(height: 10),

            buildStar("Course Quality", courseQuality,
                (v) => setState(() => courseQuality = v)),
            buildStar("Learning Material", learningMaterial,
                (v) => setState(() => learningMaterial = v)),
            buildStar("Teaching Skills", teachingSkills,
                (v) => setState(() => teachingSkills = v)),
            buildStar("Concept Clarity", conceptClarity,
                (v) => setState(() => conceptClarity = v)),
            buildStar("Responsiveness", responsiveness,
                (v) => setState(() => responsiveness = v)),

            TextField(
              controller: feedbackController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: "Write comment...",
              ),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: isBlocked ? null : submitFeedback,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      isBlocked
                          ? "Already Submitted This Month"
                          : "Submit Feedback",
                    ),
            )
          ],
        ),
      ),
    );
  }
}
