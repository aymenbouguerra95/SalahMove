import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:daily_sport_app/features/tasks/domain/models/task.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Task>> fetchTasksByDifficulty(String difficulty) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('tasks')
      .where('difficulty', isEqualTo: difficulty)
      .get();

  return snapshot.docs.map((doc) => Task.fromMap(doc.data())).toList();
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
