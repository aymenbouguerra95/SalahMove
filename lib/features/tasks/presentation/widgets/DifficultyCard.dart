import 'package:daily_sport_app/features/tasks/domain/models/task.dart';
import 'package:daily_sport_app/features/tasks/presentation/screens/taskListScreen.dart';

import 'package:flutter/material.dart';

class DifficultyCard extends StatelessWidget {
  final int nb;
  final Color colors;
  final String title;
  final List<Task> tasks;
  final VoidCallback? onTap; // ← أضف هذا

  const DifficultyCard({
    required this.nb,
    required this.title,
    required this.tasks,
    required this.colors,
    this.onTap, // ← أضف هذا
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(   // ← استخدم GestureDetector
      onTap: onTap,          // ← نفذ الـ callback
      child: SizedBox(
        width: double.infinity,
        child: Card(
          color: colors,
          elevation: 5,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$nb ',
                      style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.bold),
                    ),
                    const Icon(Icons.star, color: Colors.yellow),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

