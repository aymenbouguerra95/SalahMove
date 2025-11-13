import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:daily_sport_app/features/tasks/domain/models/task.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class TaskListScreen extends StatefulWidget {
  final List<Task> tasks;
  final String title;

  const TaskListScreen({required this.tasks, required this.title, Key? key}) : super(key: key);

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> with SingleTickerProviderStateMixin {
  late Task selectedTask;
  bool isTaskCompleted = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Select random task
    if (widget.tasks.isNotEmpty) {
      final random = Random();
      selectedTask = widget.tasks[random.nextInt(widget.tasks.length)];
    }

    // Setup animations
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    // Start animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${'تمرين'} ${ widget.title}'),
        backgroundColor: _getAppBarColor(widget.title),
        elevation: 0,
      ),
      body: widget.tasks.isEmpty
          ? _buildEmptyState()
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _getAppBarColor(widget.title).withOpacity(0.1),
                    Colors.white,
                  ],
                ),
              ),
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Animated Task Card
                      AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _scaleAnimation.value,
                            child: Opacity(
                              opacity: _fadeAnimation.value,
                              child: _buildTaskCard(),
                            ),
                          );
                        },
                      ),
                      
                      SizedBox(height: 40),
                      
                      // Complete Button
                      AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _fadeAnimation.value,
                            child: _buildCompleteButton(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.list_alt, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'لا توجد مهام متاحة',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'سيتم إضافة المهام قريباً',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard() {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxWidth: 400),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _getAppBarColor(widget.title).withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Task Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _getAppBarColor(widget.title).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.fitness_center,
              color: _getAppBarColor(widget.title),
              size: 40,
            ),
          ),
          
          SizedBox(height: 24),
          
          // Task Title
          Text(
            selectedTask.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: _getAppBarColor(widget.title),
            ),
          ),
          
          SizedBox(height: 16),
          
          // Difficulty Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getAppBarColor(widget.title).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'المستوى: ${widget.title}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _getAppBarColor(widget.title),
              ),
            ),
          ),
          
          SizedBox(height: 24),
          
          // Divider
          Container(
            height: 1,
            color: Colors.grey.shade300,
          ),
          
          SizedBox(height: 24),
          
          // Task Description
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              selectedTask.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteButton() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      width: double.infinity,
      constraints: BoxConstraints(maxWidth: 400),
      child: ElevatedButton(
        onPressed: isTaskCompleted ? null : _completeTask,
        style: ElevatedButton.styleFrom(
          backgroundColor: isTaskCompleted 
              ? Colors.grey 
              : _getAppBarColor(widget.title),
          padding: EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: isTaskCompleted ? 0 : 5,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isTaskCompleted ? Icons.check_circle : Icons.check_circle_outline,
              color: Colors.white,
              size: 24,
            ),
            SizedBox(width: 12),
            Text(
              isTaskCompleted ? 'تم إكمال التمرين ✓' : 'أكملت التمرين',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _completeTask() async {
    setState(() {
      isTaskCompleted = true;
    });

    // Calculate points based on difficulty
    int points = 0;
    switch (widget.title) {
      case 'سهل':
        points = 5;
        break;
      case 'متوسط':
        points = 10;
        break;
      case 'صعب':
        points = 15;
        break;
    }

    // Save completed task to Firebase
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
        await FirebaseFirestore.instance
            .collection('completedTasks')
            .doc(userId)
            .collection('tasks')
            .add({
          'taskId': selectedTask.id,
          'taskTitle': selectedTask.title,
          'difficulty': widget.title,
          'points': points,
          'completedAt': FieldValue.serverTimestamp(),
        });

        // Update user profile points
        final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
        await userDoc.set({
          'totalPoints': FieldValue.increment(points),
          'completedTasks': FieldValue.increment(1),
          'lastActive': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      print('Error saving task completion: $e');
    }

    // Show success animation/dialog
    _showSuccessDialog();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 50,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'أحسنت!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'لقد أكملت التمرين بنجاح',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to home
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'العودة للرئيسية',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getAppBarColor(String title) {
    switch (title) {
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
}