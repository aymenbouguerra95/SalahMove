// features/profile/data/services/profile_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'dart:convert';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user profile data
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      
      if (doc.exists) {
        return {...doc.data()!, 'id': doc.id};
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  // Create initial user profile
  Future<void> createUserProfile(String userId, String email) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'email': email,
        'displayName': 'مستخدم جديد',
        'photoUrl': null,
        'totalPoints': 0,
        'completedTasks': 0,
        'currentStreak': 0,
        'longestStreak': 0,
        'level': 1,
        'joinedDate': FieldValue.serverTimestamp(),
        'lastActive': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error creating user profile: $e');
      rethrow;
    }
  }

  // Update user profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update(data);
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  // Upload profile photo as base64 in Firestore
  Future<String?> uploadProfilePhoto(String userId, File imageFile) async {
    try {
      print('🔄 Converting image to base64...');
      
      // Check if file exists
      if (!await imageFile.exists()) {
        print('❌ File does not exist: ${imageFile.path}');
        return null;
      }

      // Convert image to base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      print('📁 Image converted to base64: ${base64Image.length} characters');
      
      // Create data URL
      final dataUrl = 'data:image/jpeg;base64,$base64Image';
      
      // Update user profile with the data URL
      await updateUserProfile(userId, {
        'photoUrl': dataUrl,
        'lastActive': FieldValue.serverTimestamp(),
      });
      
      print('✅ Profile photo updated successfully in Firestore!');
      
      return dataUrl;
    } catch (e) {
      print('❌ Error uploading profile photo: $e');
      return null;
    }
  }

  // Get user's completed tasks count
  Future<int> getCompletedTasksCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('completedTasks')
          .doc(userId)
          .collection('tasks')
          .get();
      
      return snapshot.docs.length;
    } catch (e) {
      print('Error getting completed tasks count: $e');
      return 0;
    }
  }

  // Get user's recent activities
  Future<List<Map<String, dynamic>>> getRecentActivities(String userId, {int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('completedTasks')
          .doc(userId)
          .collection('tasks')
          .orderBy('completedAt', descending: true)
          .limit(limit)
          .get();
      
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error getting recent activities: $e');
      return [];
    }
  }

  // Stream user profile (real-time updates)
  Stream<Map<String, dynamic>?> streamUserProfile(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? {...doc.data()!, 'id': doc.id} : null);
  }
}