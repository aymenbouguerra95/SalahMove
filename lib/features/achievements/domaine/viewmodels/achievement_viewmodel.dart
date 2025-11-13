import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AchievementViewModel extends ChangeNotifier {
  List<Map<String, dynamic>> achievements = [];
  bool isLoading = false;
  String? error;

  String? get userId => FirebaseAuth.instance.currentUser?.uid;

  int get totalCount => achievements.length;
  int get unlockedCount =>
      achievements.where((a) => a['isUnlocked'] == true).length;
  double get progress => totalCount > 0 ? unlockedCount / totalCount : 0.0;

  Future<void> loadAchievements() async {
    if (userId == null) return;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      // Get user profile
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId!)
          .get();

      final userPoints = userDoc.data()?['totalPoints'] ?? 0;
      final userTasks = userDoc.data()?['completedTasks'] ?? 0;
      final userStreak = userDoc.data()?['currentStreak'] ?? 0;

      // Define achievements
      achievements = _getDefaultAchievements();

      // Check which achievements are unlocked
      for (var achievement in achievements) {
        final reqPoints = achievement['requiredPoints'] ?? 0;
        final reqTasks = achievement['requiredTasks'] ?? 0;
        final reqStreak = achievement['requiredStreak'] ?? 0;

        achievement['isUnlocked'] = (reqPoints == 0 || userPoints >= reqPoints) &&
            (reqTasks == 0 || userTasks >= reqTasks) &&
            (reqStreak == 0 || userStreak >= reqStreak);
      }
    } catch (e) {
      error = 'فشل تحميل الإنجازات: $e';
      print(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> _getDefaultAchievements() {
    return [
      {
        'id': 'first_task',
        'title': 'البداية',
        'description': 'أكمل أول تمرين',
        'icon': '🌟',
        'requiredTasks': 1,
        'isUnlocked': false,
      },
      {
        'id': 'ten_tasks',
        'title': 'مثابر',
        'description': 'أكمل 10 تمارين',
        'icon': '💪',
        'requiredTasks': 10,
        'isUnlocked': false,
      },
      {
        'id': 'fifty_tasks',
        'title': 'محترف',
        'description': 'أكمل 50 تمرين',
        'icon': '🔥',
        'requiredTasks': 50,
        'isUnlocked': false,
      },
      {
        'id': 'hundred_tasks',
        'title': 'أسطورة',
        'description': 'أكمل 100 تمرين',
        'icon': '👑',
        'requiredTasks': 100,
        'isUnlocked': false,
      },
      {
        'id': 'week_streak',
        'title': 'أسبوع متواصل',
        'description': 'حافظ على نشاطك 7 أيام',
        'icon': '📅',
        'requiredStreak': 7,
        'isUnlocked': false,
      },
      {
        'id': 'month_streak',
        'title': 'شهر متواصل',
        'description': 'حافظ على نشاطك 30 يوم',
        'icon': '🎯',
        'requiredStreak': 30,
        'isUnlocked': false,
      },
      {
        'id': 'hundred_points',
        'title': 'جامع النقاط',
        'description': 'اجمع 100 نقطة',
        'icon': '💎',
        'requiredPoints': 100,
        'isUnlocked': false,
      },
      {
        'id': 'thousand_points',
        'title': 'ملك النقاط',
        'description': 'اجمع 1000 نقطة',
        'icon': '💰',
        'requiredPoints': 1000,
        'isUnlocked': false,
      },
    ];
  }
}