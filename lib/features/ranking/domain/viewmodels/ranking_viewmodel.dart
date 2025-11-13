import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/services/ranking_service.dart';

class RankingViewModel extends ChangeNotifier {
  final RankingService _rankingService = RankingService();

  List<Map<String, dynamic>> topUsers = [];
  int myRank = 0;
  bool isLoading = false;
  String? error;

  String? get userId => FirebaseAuth.instance.currentUser?.uid;

  // Load rankings
  Future<void> loadRankings() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      topUsers = await _rankingService.getTopUsers(limit: 100);
      
      if (userId != null) {
        myRank = await _rankingService.getUserRank(userId!);
      }
    } catch (e) {
      error = 'فشل تحميل الترتيب: $e';
      print(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Get my position in top users list
  Map<String, dynamic>? get myProfile {
    if (userId == null) return null;
    try {
      return topUsers.firstWhere((user) => user['id'] == userId);
    } catch (e) {
      return null;
    }
  }

  // Stream rankings (real-time)
  Stream<List<Map<String, dynamic>>> streamRankings() {
    return _rankingService.streamTopUsers(limit: 100);
  }
}