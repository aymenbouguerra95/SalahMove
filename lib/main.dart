import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:daily_sport_app/features/achievements/domaine/viewmodels/achievement_viewmodel.dart';
import 'package:daily_sport_app/features/ads/data/datasources/ad_datasource.dart';
import 'package:daily_sport_app/features/ads/data/repositories/ad_repository_impl.dart';
import 'package:daily_sport_app/features/ads/presentation/viewmodels/ad_viewmodel.dart';
import 'package:daily_sport_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:daily_sport_app/features/prayer_time/domain/viewmodels/prayer_time_viewmodel.dart';
import 'package:daily_sport_app/features/profile/domain/viewmodels/profile_viewmodel.dart';
import 'package:daily_sport_app/features/ranking/domain/viewmodels/ranking_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/domain/viewmodels/auth_viewmodel.dart';
import 'features/tasks/domain/viewmodels/task_viewmodel.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AndroidAlarmManager.initialize();
    final prayerTimeViewModel = PrayerTimeViewModel();
  await prayerTimeViewModel.loadPrayerTimes();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SalahMoveApp());
}

class SalahMoveApp extends StatelessWidget {
  const SalahMoveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(

      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => TaskViewModel()),
        ChangeNotifierProvider(create: (_) => PrayerTimeViewModel()),
        // Profile
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        
        // Ranking
        ChangeNotifierProvider(create: (_) => RankingViewModel()),
        
        // Achievements
        ChangeNotifierProvider(create: (_) => AchievementViewModel()),
        ChangeNotifierProvider<AdViewModel>(
      create: (_) => AdViewModel(
        adRepository: AdRepositoryImpl(
          dataSource: AdDataSourceImpl(),
        ),
      ),
    ),

      ],
      child: MaterialApp(
        title: 'SalahMove',
        debugShowCheckedModeBanner: false,
        home:  SplashScreen(),
      ),
    );
  }
}
