import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:daily_sport_app/features/tasks/domain/models/task.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // جلب المهام من المجموعة العامة
  Future<List<Task>> fetchTasksByDifficulty(String type) async {
    try {
      final snapshot = await _firestore
          .collection('tasks')
          .where('type', isEqualTo: type)
          .get();

      print("Found ${snapshot.docs.length} tasks for type $type");

      return snapshot.docs.map((doc) {
        print("Task data: ${doc.data()}"); // للتأكد من البيانات
        return Task.fromMap(doc.data());
      }).toList();
    } catch (e) {
      print("Error fetching tasks: $e");
      return [];
    }
  }

  // جلب المهام الخاصة بالمستخدم
  Future<List<Task>> fetchUserTasksByDifficulty(String type) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('tasks')
          .where('type', isEqualTo: type)
          .get();

      return snapshot.docs.map((doc) => Task.fromMap(doc.data())).toList();
    } catch (e) {
      print("Error fetching user tasks: $e");
      return [];
    }
  }

  Future<void> addTask(Task task) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('tasks')
        .doc(task.id)
        .set(task.toMap());
  }
}