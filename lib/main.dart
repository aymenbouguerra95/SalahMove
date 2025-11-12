import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:daily_sport_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:daily_sport_app/features/prayer_time/domain/viewmodels/prayer_time_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/domain/viewmodels/auth_viewmodel.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/tasks/domain/viewmodels/task_viewmodel.dart';
import 'features/tasks/presentation/screens/home_screen.dart';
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

      ],
      child: MaterialApp(
        title: 'SalahMove',
        debugShowCheckedModeBanner: false,
        home:  SplashScreen(),
      ),
    );
  }
}
