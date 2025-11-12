import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../firebase_options.dart'; // هذا الملف يجب أن يكون موجود بعد flutterfire configure

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // مهم إذا كنت داخل Flutter app
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // بيانات المهام
  List<Map<String, dynamic>> tasks = [
    {
      "id": "1",
      "title": "30 دقيقة مشي",
      "description": "حافظ على نشاطك اليومي",
      "type": "easy",
      "isDone": false
    },
    {
      "id": "2",
      "title": "10 Push-ups",
      "description": "تقوية عضلات الذراعين",
      "type": "medium",
      "isDone": false
    },
    {
      "id": "3",
      "title": "Stretching",
      "description": "تمدد الجسم بعد التمارين",
      "type": "hard",
      "isDone": false
    },
  ];

  for (var task in tasks) {
    await firestore.collection('tasks').doc(task['id']).set(task);
    print("Task ${task['title']} added!");
  }

  print("All tasks added!");
}
