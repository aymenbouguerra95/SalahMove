// features/profile/presentation/screens/profile_screen.dart
import 'package:daily_sport_app/features/ads/presentation/widgets/banner_ad_widget.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../../domain/viewmodels/profile_viewmodel.dart';
import 'package:daily_sport_app/features/auth/domain/viewmodels/auth_viewmodel.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProfileViewModel>(context, listen: false).loadUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileVM = Provider.of<ProfileViewModel>(context);
    final authVM = Provider.of<AuthViewModel>(context, listen: false);

    // Debug info
    print('👤 User Profile: ${profileVM.userProfile}');
    print('📸 Photo URL: ${profileVM.userProfile?['photoUrl']}');

    if (profileVM.isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final profile = profileVM.userProfile;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2E7D32),
              const Color.fromARGB(255, 123, 220, 154),
            ],
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header with logout
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.logout, color: Colors.white),
                        onPressed: () => _showLogoutDialog(context, authVM),
                      ),
                      Text(
                        'الملف الشخصي',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 48), // Balance
                    ],
                  ),
                ),
                
                SizedBox(height: 20),
                
                // Profile Photo
                Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _buildProfileImage(profile),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => _pickAndUploadImage(profileVM),
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Color(0xFF2E7D32),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: BannerAdWidget(
                  adSize: AdSize.banner,
                  showBackground: true,
                ),
              ),
                SizedBox(height: 16),
                
                // Display Name
                GestureDetector(
                  onTap: () => _showEditNameDialog(context, profileVM),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        profile?['displayName'] ?? 'مستخدم',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.edit, color: Colors.white, size: 20),
                    ],
                  ),
                ),
                
                SizedBox(height: 8),
                
                // User Title
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    profileVM.userTitle,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                
                SizedBox(height: 30),
                
                // Stats Container
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      
                      // Level Progress
                      _buildLevelProgress(profileVM),
                      
                      SizedBox(height: 24),
                      
                      // Stats Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            icon: Icons.star,
                            value: '${profile?['totalPoints'] ?? 0}',
                            label: 'النقاط',
                            color: Colors.amber,
                          ),
                          _buildStatItem(
                            icon: Icons.check_circle,
                            value: '${profile?['completedTasks'] ?? 0}',
                            label: 'التمارين',
                            color: Colors.green,
                          ),
                          _buildStatItem(
                            icon: Icons.local_fire_department,
                            value: '${profile?['currentStreak'] ?? 0}',
                            label: 'الأيام',
                            color: Colors.orange,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 24),
                
                // Recent Activities
                if (profileVM.recentActivities.isNotEmpty)
                  _buildRecentActivities(profileVM.recentActivities),
                
                SizedBox(height: 24),
                
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage(Map<String, dynamic>? profile) {
    final photoUrl = profile?['photoUrl'];
    
    if (photoUrl == null || photoUrl == 'null') {
      return Container(
        color: Colors.grey.shade300,
        child: Icon(Icons.person, size: 60, color: Colors.grey.shade600),
      );
    }
    
    if (photoUrl.startsWith('data:image')) {
      // Handle base64 image
      try {
        final base64String = photoUrl.split(',').last;
        final bytes = base64.decode(base64String);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            print('❌ Error decoding base64 image: $error');
            return Container(
              color: Colors.grey.shade300,
              child: Icon(Icons.person, size: 60, color: Colors.grey.shade600),
            );
          },
        );
      } catch (e) {
        print('❌ Error decoding base64 image: $e');
        return Container(
          color: Colors.grey.shade300,
          child: Icon(Icons.person, size: 60, color: Colors.grey.shade600),
        );
      }
    } else {
      // Handle regular URL image
      return CachedNetworkImage(
        imageUrl: photoUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => CircularProgressIndicator(),
        errorWidget: (context, url, error) => Container(
          color: Colors.grey.shade300,
          child: Icon(Icons.person, size: 60, color: Colors.grey.shade600),
        ),
      );
    }
  }

  Widget _buildLevelProgress(ProfileViewModel profileVM) {
    final level = profileVM.userLevel;
    final progress = profileVM.levelProgress;
    final pointsToNext = profileVM.pointsToNextLevel;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'المستوى $level',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            Text(
              'باقي $pointsToNext نقطة',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2E7D32)),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivities(List<Map<String, dynamic>> activities) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'آخر النشاطات',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
            ),
          ),
          SizedBox(height: 16),
          ...activities.take(5).map((activity) {
            return Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: _getDifficultyColor(activity['difficulty']),
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      activity['taskTitle'] ?? '',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                  Text(
                    '+${activity['points']} 💎',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade700,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Color _getDifficultyColor(String? difficulty) {
    switch (difficulty) {
      case 'سهل':
        return Colors.green;
      case 'متوسط':
        return Colors.orange;
      case 'صعب':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  Future<void> _pickAndUploadImage(ProfileViewModel profileVM) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      
      if (image != null) {
        print('📸 Image selected: ${image.path}');
        final file = File(image.path);
        
        // Show loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('جاري رفع الصورة...')),
        );
        
        final success = await profileVM.uploadProfilePhoto(file);
        
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تم تحديث الصورة بنجاح ✅')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل تحديث الصورة ❌ ${profileVM.error}')),
          );
        }
      }
    } catch (e) {
      print('❌ Error in image picker: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في اختيار الصورة: $e')),
      );
    }
  }

  void _showEditNameDialog(BuildContext context, ProfileViewModel profileVM) {
    final controller = TextEditingController(
      text: profileVM.userProfile?['displayName'] ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('تعديل الاسم'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'أدخل اسمك',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await profileVM.updateDisplayName(controller.text);
              Navigator.pop(context);
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم تحديث الاسم بنجاح')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF2E7D32),
            ),
            child: Text('حفظ', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthViewModel authVM) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('تسجيل الخروج'),
        content: Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              authVM.signOut(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('تسجيل الخروج', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}