import 'package:daily_sport_app/features/tasks/domain/models/task.dart';
import 'package:flutter/material.dart';

class DifficultyCard extends StatelessWidget {
  final int nb;
  final Color colors;
  final String title;
  final List<Task> tasks;

  const DifficultyCard({
    required this.nb,
    required this.title,
    required this.tasks,
    required this.colors,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, // 👈 يملأ كل عرض الشاشة داخل الـ Column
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
                    style: const TextStyle(fontSize: 16, color: Colors.white70,fontWeight: FontWeight.bold),
                  ),
                  Icon(Icons.star, color: Colors.yellow),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
