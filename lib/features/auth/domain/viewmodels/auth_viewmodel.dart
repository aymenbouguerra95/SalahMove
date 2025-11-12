import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_sport_app/features/tasks/presentation/screens/home_screen.dart';
import 'package:daily_sport_app/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import '../../data/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? user;
  bool isLoading = false;
  String? errorMessage;

  // تسجيل مستخدم جديد
  Future<void> register(String email, String password, BuildContext context) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email, password: password);

      // ✅ نحفظ أنه تم الدخول
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      print("✅ Registration successful, isLoggedIn saved");

      isLoading = false;
      notifyListeners();

      // بعد التسجيل، انتقل مباشرة إلى HomeScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      
      if (e.code == 'weak-password') {
        errorMessage = 'كلمة المرور ضعيفة جداً';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'البريد الإلكتروني مستخدم بالفعل';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'البريد الإلكتروني غير صحيح';
      } else {
        errorMessage = 'حدث خطأ: ${e.message}';
      }
      
      notifyListeners();
      print("❌ Registration error: ${e.code} - ${e.message}");
    } catch (e) {
      isLoading = false;
      errorMessage = 'حدث خطأ غير متوقع';
      notifyListeners();
      print("❌ Unexpected error: $e");
    }
  }

  // تسجيل دخول
  Future<void> login(String email, String password, BuildContext context) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email, password: password);

      // ✅ نحفظ حالة الدخول
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      print("✅ Login successful, isLoggedIn saved = ${prefs.getBool('isLoggedIn')}");

      isLoading = false;
      notifyListeners();

      // بعد تسجيل الدخول بنجاح، انتقل إلى HomeScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      
      if (e.code == 'user-not-found') {
        errorMessage = 'لا يوجد مستخدم بهذا البريد الإلكتروني';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'كلمة المرور غير صحيحة';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'البريد الإلكتروني غير صحيح';
      } else if (e.code == 'user-disabled') {
        errorMessage = 'هذا الحساب معطل';
      } else {
        errorMessage = 'حدث خطأ: ${e.message}';
      }
      
      notifyListeners();
      print("❌ Login error: ${e.code} - ${e.message}");
    } catch (e) {
      isLoading = false;
      errorMessage = 'حدث خطأ غير متوقع';
      notifyListeners();
      print("❌ Unexpected error: $e");
    }
  }

  // تسجيل خروج
  Future<void> signOut(BuildContext context) async {
    try {
      // ❌ نحذف بيانات الدخول من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('isLoggedIn');
      await prefs.clear(); // نمسح كل البيانات المحفوظة
      print("✅ Logout: isLoggedIn removed from SharedPreferences");

      // تسجيل الخروج من Firebase
      await _authService.signOut();
      user = null;
      print("✅ Logout: Firebase signOut successful");

      notifyListeners();

      // نرجع إلى شاشة تسجيل الدخول
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
        (route) => false, // يحذف كل الصفحات السابقة
      );
      print("✅ Logout: Navigated to LoginScreen");
    } catch (e) {
      print("❌ Logout error: $e");
      errorMessage = 'حدث خطأ أثناء تسجيل الخروج';
      notifyListeners();
    }
  }

  // دالة للتحقق من حالة تسجيل الدخول
  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    print("🔍 Checking login status: $isLoggedIn");
    return isLoggedIn;
  }
}