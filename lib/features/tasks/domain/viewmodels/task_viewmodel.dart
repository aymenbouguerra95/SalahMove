import 'package:daily_sport_app/features/tasks/data/services/task_service.dart';
import 'package:daily_sport_app/features/tasks/domain/models/task.dart';
import 'package:flutter/material.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskService _taskService = TaskService();

  List<Task> easyTasks = [];
  List<Task> mediumTasks = [];
  List<Task> hardTasks = [];

  bool isLoading = false;

  Future<void> fetchTasks() async {
    isLoading = true;
    notifyListeners();

    easyTasks = await _taskService.fetchTasksByDifficulty('easy');
    mediumTasks = await _taskService.fetchTasksByDifficulty('medium');
    hardTasks = await _taskService.fetchTasksByDifficulty('hard');

    isLoading = false;
    notifyListeners();
  }
}
