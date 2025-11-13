import 'package:daily_sport_app/features/tasks/data/services/task_service.dart';
import 'package:daily_sport_app/features/tasks/domain/models/task.dart';
import 'package:flutter/material.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskService _taskService = TaskService();

  List<Task> easyTasks = [];
  List<Task> mediumTasks = [];
  List<Task> hardTasks = [];

  bool isLoading = false;
  String? error;

  Future<void> fetchTasks() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      easyTasks = await _taskService.fetchTasksByDifficulty('easy');
      mediumTasks = await _taskService.fetchTasksByDifficulty('medium');
      hardTasks = await _taskService.fetchTasksByDifficulty('hard');

      print('Fetched tasks - Easy: ${easyTasks.length}, Medium: ${mediumTasks.length}, Hard: ${hardTasks.length}');
      
      // طباعة تفاصيل المهام للتأكد
      for (var task in easyTasks) {
        print('Easy Task: ${task.title} - ${task.description}');
      }
      for (var task in mediumTasks) {
        print('Medium Task: ${task.title} - ${task.description}');
      }
      for (var task in hardTasks) {
        print('Hard Task: ${task.title} - ${task.description}');
      }

    } catch (e) {
      error = 'Failed to fetch tasks: $e';
      print(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}