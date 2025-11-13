import 'package:cloud_firestore/cloud_firestore.dart';

class RankingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get top users by points
  Future<List<Map<String, dynamic>>> getTopUsers({int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('totalPoints', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.asMap().entries.map((entry) {
        final data = entry.value.data();
        return {
          ...data,
          'id': entry.value.id,
          'rank': entry.key + 1,
        };
      }).toList();
    } catch (e) {
      print('Error getting top users: $e');
      return [];
    }
  }

  // Get user rank
  Future<int> getUserRank(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return 0;

      final userPoints = userDoc.data()?['totalPoints'] ?? 0;

      final higherRankedUsers = await _firestore
          .collection('users')
          .where('totalPoints', isGreaterThan: userPoints)
          .get();

      return higherRankedUsers.docs.length + 1;
    } catch (e) {
      print('Error getting user rank: $e');
      return 0;
    }
  }

  // Stream rankings (real-time)
  Stream<List<Map<String, dynamic>>> streamTopUsers({int limit = 50}) {
    return _firestore
        .collection('users')
        .orderBy('totalPoints', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.asMap().entries.map((entry) {
        final data = entry.value.data();
        return {
          ...data,
          'id': entry.value.id,
          'rank': entry.key + 1,
        };
      }).toList();
    });
  }
}