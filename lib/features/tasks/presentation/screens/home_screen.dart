import 'package:daily_sport_app/features/ads/presentation/widgets/banner_ad_widget.dart';
import 'package:daily_sport_app/features/auth/domain/viewmodels/auth_viewmodel.dart';
import 'package:daily_sport_app/features/prayer_time/domain/viewmodels/prayer_time_viewmodel.dart';
import 'package:daily_sport_app/features/tasks/domain/viewmodels/task_viewmodel.dart';
import 'package:daily_sport_app/features/tasks/presentation/screens/taskListScreen.dart';
import 'package:daily_sport_app/features/tasks/presentation/widgets/DifficultyCard.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final prayerVM = Provider.of<PrayerTimeViewModel>(context, listen: false);
    final taskVM = Provider.of<TaskViewModel>(context, listen: false);
    
    prayerVM.loadPrayerTimes();
    taskVM.fetchTasks(); // ← هذا مهم
  });
}

  @override
  Widget build(BuildContext context) {
    final taskVM = Provider.of<TaskViewModel>(context);
    print("Easy tasks: ${taskVM.easyTasks.length}");
print("Medium tasks: ${taskVM.mediumTasks.length}");
print("Hard tasks: ${taskVM.hardTasks.length}");
    final prayerVM = Provider.of<PrayerTimeViewModel>(context);
    final authVM = Provider.of<AuthViewModel>(context, listen: false);

    if (taskVM.isLoading || prayerVM.isLoading) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1B5E20),
                Color(0xFF2E7D32),
                Color(0xFF43A047),
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
                const SizedBox(height: 20),
                Text(
                  'جاري تحميل أوقات الصلاة...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                
              ],
              
            ),
          ),
        ),
      );
    }

    final now = DateTime.now();
    final currentPrayerIndex = _getCurrentPrayerIndex(prayerVM, now);
    final nextPrayer = _getNextPrayer(prayerVM, now);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1B5E20),
              Color(0xFF2E7D32),
              Color(0xFF43A047),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with Logout Button
              _buildHeader(context, authVM),
              
              // Next Prayer Card
              if (nextPrayer != null)
                _buildNextPrayerCard(nextPrayer['name']!, nextPrayer['time']!),
              
              // Prayer Times List
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 60,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'أوقات الصلاة اليوم',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (prayerVM.fajr != null)
                          _buildPrayerTile('الفجر', prayerVM.fajr!, taskVM, now, 0, currentPrayerIndex, Icons.nightlight_round),
                        const SizedBox(height: 12),
                        if (prayerVM.dhuhr != null)
                          _buildPrayerTile('الظهر', prayerVM.dhuhr!, taskVM, now, 1, currentPrayerIndex, Icons.wb_sunny),
                        const SizedBox(height: 12),
                        if (prayerVM.asr != null)
                          _buildPrayerTile('العصر', prayerVM.asr!, taskVM, now, 2, currentPrayerIndex, Icons.wb_twilight),
                        const SizedBox(height: 12),
                        if (prayerVM.maghrib != null)
                          _buildPrayerTile('المغرب', prayerVM.maghrib!, taskVM, now, 3, currentPrayerIndex, Icons.nights_stay),
                        const SizedBox(height: 12),
                        if (prayerVM.isha != null)
                          _buildPrayerTile('العشاء', prayerVM.isha!, taskVM, now, 4, currentPrayerIndex, Icons.bedtime),
                        const SizedBox(height: 20),
                         // ✅ ADD AD HERE - Best placement!
                      BannerAdWidget(
                        adSize: AdSize.banner,
                        showBackground: true,
                      ),
                      ],
                      
                      
                     
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthViewModel authVM) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logout Button
          /*Material(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                _showLogoutDialog(context, authVM);
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  Icons.logout,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),*/
          
          // Test Notification Button (for testing only)
          Material(
            color: Colors.orange.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                final prayerVM = Provider.of<PrayerTimeViewModel>(context, listen: false);
                prayerVM.testNotification();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم إرسال إشعار تجريبي!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  Icons.notifications_active,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          
          // App Title
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'SalahMove',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'حافظ على صلاتك وصحتك',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNextPrayerCard(String name, DateTime time) {
    final now = DateTime.now();
    final difference = time.difference(now);
    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(
            'الصلاة القادمة',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mosque, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Text(
                name,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'بعد $hours ساعة و $minutes دقيقة',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          
        ],
      ),
      
    );
  }

  int _getCurrentPrayerIndex(PrayerTimeViewModel prayerVM, DateTime now) {
    final prayers = [
      prayerVM.fajr,
      prayerVM.dhuhr,
      prayerVM.asr,
      prayerVM.maghrib,
      prayerVM.isha,
    ];

    for (int i = prayers.length - 1; i >= 0; i--) {
      if (prayers[i] != null && now.isAfter(prayers[i]!)) {
        return i;
      }
    }
    
    return -1;
  }

  Map<String, dynamic>? _getNextPrayer(PrayerTimeViewModel prayerVM, DateTime now) {
    final prayers = [
      {'name': 'الفجر', 'time': prayerVM.fajr},
      {'name': 'الظهر', 'time': prayerVM.dhuhr},
      {'name': 'العصر', 'time': prayerVM.asr},
      {'name': 'المغرب', 'time': prayerVM.maghrib},
      {'name': 'العشاء', 'time': prayerVM.isha},
    ];

    for (var prayer in prayers) {
      if (prayer['time'] != null && (prayer['time'] as DateTime).isAfter(now)) {
        return prayer;
      }
    }
    
    return null;
  }

  Widget _buildPrayerTile(
    String name,
    DateTime prayerTime,
    TaskViewModel taskVM,
    DateTime now,
    int prayerIndex,
    int currentPrayerIndex,
    IconData icon,
  ) {
    final isCurrentPrayer = prayerIndex == currentPrayerIndex;
    final isPassed = prayerIndex < currentPrayerIndex;

    Color cardColor;
    Color accentColor;
    String status;
    
    if (isCurrentPrayer) {
      cardColor = Color(0xFFC8E6C9);
      accentColor = Color(0xFF2E7D32);
      status = 'حان الوقت الآن';
    } else if (isPassed) {
      cardColor = Colors.grey.shade100;
      accentColor = Colors.grey.shade600;
      status = 'انتهى الوقت';
    } else {
      cardColor = Colors.blue.shade50;
      accentColor = Colors.blue.shade700;
      status = 'قادم';
    }

    return GestureDetector(
      onTap: isCurrentPrayer
          ? () {
              _showDifficultyCards(context, taskVM);
            }
          : null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: cardColor,
          boxShadow: isCurrentPrayer
              ? [
                  BoxShadow(
                    color: accentColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
          border: isCurrentPrayer
              ? Border.all(color: accentColor, width: 2)
              : null,
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: accentColor,
                size: 28,
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Prayer Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 14,
                      color: accentColor.withOpacity(0.7),
                    ),
                  ),
                  if (isCurrentPrayer)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'اضغط لاختيار التمرين',
                        style: TextStyle(
                          fontSize: 12,
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Time
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${prayerTime.hour}:${prayerTime.minute.toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDifficultyCards(BuildContext context, TaskViewModel taskVM) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF2E7D32),
                Color(0xFF43A047),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.fitness_center, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'اختر مستوى الصعوبة',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DifficultyCard(
  title: 'سهل',
  tasks: taskVM.easyTasks,
  colors: Colors.green.shade400,
  nb: 1,
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskListScreen(
          tasks: taskVM.easyTasks,
          title: 'سهل',
        ),
      ),
    );
  },
),

            const SizedBox(height: 12),
            DifficultyCard(
  title: 'متوسط',
  tasks: taskVM.mediumTasks,
  colors: Colors.orange.shade400,
  nb: 2,
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskListScreen(
          tasks: taskVM.mediumTasks,
          title: 'متوسط',
        ),
      ),
    );
  },
),
const SizedBox(height: 12),
DifficultyCard(
  title: 'صعب',
  tasks: taskVM.hardTasks,
  colors: Colors.red.shade400,
  nb: 3,
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskListScreen(
          tasks: taskVM.hardTasks,
          title: 'صعب',
        ),
      ),
    );
  },
),

            
            
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              backgroundColor: Colors.grey.shade200,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'إغلاق',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthViewModel authVM) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Text(
              'تسجيل الخروج',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Text(
          'هل أنت متأكد من تسجيل الخروج؟',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(
              'إلغاء',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              authVM.signOut(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'تسجيل الخروج',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}