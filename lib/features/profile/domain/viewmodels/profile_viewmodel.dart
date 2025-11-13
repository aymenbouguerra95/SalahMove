// features/profile/domain/viewmodels/profile_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/services/profile_service.dart';
import 'dart:io';

class ProfileViewModel extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();
  
  Map<String, dynamic>? userProfile;
  List<Map<String, dynamic>> recentActivities = [];
  bool isLoading = false;
  String? error;

  // Get current user ID
  String? get userId => FirebaseAuth.instance.currentUser?.uid;

  // Load user profile
  Future<void> loadUserProfile() async {
    if (userId == null) return;
    
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      userProfile = await _profileService.getUserProfile(userId!);
      
      // If profile doesn't exist, create it
      if (userProfile == null) {
        final email = FirebaseAuth.instance.currentUser?.email ?? '';
        await _profileService.createUserProfile(userId!, email);
        userProfile = await _profileService.getUserProfile(userId!);
      }

      // Load recent activities
      recentActivities = await _profileService.getRecentActivities(userId!);
      
    } catch (e) {
      error = 'فشل تحميل الملف الشخصي: $e';
      print(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Update display name
  Future<bool> updateDisplayName(String newName) async {
    if (userId == null) return false;
    
    try {
      await _profileService.updateUserProfile(userId!, {'displayName': newName});
      if (userProfile != null) {
        userProfile!['displayName'] = newName;
        notifyListeners();
      }
      return true;
    } catch (e) {
      error = 'فشل تحديث الاسم: $e';
      notifyListeners();
      return false;
    }
  }

  // Upload profile photo using base64 method
  Future<bool> uploadProfilePhoto(File imageFile) async {
    if (userId == null) return false;
    
    try {
      print('🔄 Starting image upload using base64 method...');
      
      final url = await _profileService.uploadProfilePhoto(userId!, imageFile);
      
      if (url != null && userProfile != null) {
        userProfile!['photoUrl'] = url;
        notifyListeners();
        print('✅ Profile photo updated successfully!');
        return true;
      } else {
        error = 'فشل رفع الصورة';
        notifyListeners();
        return false;
      }
    } catch (e) {
      error = 'فشل رفع الصورة: $e';
      print('❌ Upload error: $e');
      notifyListeners();
      return false;
    }
  }

  // Calculate level based on points
  int get userLevel {
    if (userProfile == null) return 1;
    final points = userProfile!['totalPoints'] ?? 0;
    return (points / 100).floor() + 1;
  }

  // Calculate progress to next level
  double get levelProgress {
    if (userProfile == null) return 0.0;
    final points = userProfile!['totalPoints'] ?? 0;
    final level = userLevel;
    final currentLevelPoints = (level - 1) * 100;
    final nextLevelPoints = level * 100;
    final progress = (points - currentLevelPoints) / (nextLevelPoints - currentLevelPoints);
    return progress.clamp(0.0, 1.0);
  }

  // Get user title based on level
  String get userTitle {
    final level = userLevel;
    if (level < 5) return 'مبتدئ';
    if (level < 10) return 'متقدم';
    if (level < 20) return 'خبير';
    if (level < 30) return 'أسطورة';
    return 'بطل';
  }

  // Get points to next level
  int get pointsToNextLevel {
    if (userProfile == null) return 100;
    final points = userProfile!['totalPoints'] ?? 0;
    final level = userLevel;
    final nextLevelPoints = level * 100;
    return (nextLevelPoints - points).toInt();
  }

  // Stream user profile (for real-time updates)
  Stream<Map<String, dynamic>?> streamUserProfile() {
    if (userId == null) return Stream.value(null);
    return _profileService.streamUserProfile(userId!);
  }
}