import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/firebase_service.dart';

class TaskProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  // List to store all tasks
  List<TaskModel> _tasks = [];

  // Loading state for showing spinner
  bool _isLoading = false;

  // Getters
  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;

  // Count how many tasks are still pending
  int get pendingCount => _tasks.where((t) => !t.isDone).length;

  // Count how many tasks are done
  int get completedCount => _tasks.where((t) => t.isDone).length;

  // Load all tasks from Firebase for the current user
  Future<void> loadTasks(String userId, String token) async {
    _isLoading = true;
    notifyListeners();

    _tasks = await _firebaseService.fetchTasks(userId, token);

    _isLoading = false;
    notifyListeners();
  }

  // Add a new task
  Future<void> addTask(
    String userId,
    String token,
    String title,
    String description,
  ) async {
    // Create a temporary task object
    TaskModel newTask = TaskModel(
      id: '',
      title: title,
      description: description,
      isDone: false,
      createdAt: DateTime.now().toIso8601String(),
    );

    // Save to Firebase and get the real ID back
    String? newId = await _firebaseService.addTask(userId, token, newTask);

    if (newId != null) {
      newTask.id = newId;
      _tasks.insert(0, newTask); // Add to top of list
      notifyListeners();
    }
  }

  // Edit an existing task
  Future<void> editTask(
    String userId,
    String token,
    String taskId,
    String newTitle,
    String newDescription,
  ) async {
    // Find which task we are editing
    int index = _tasks.indexWhere((t) => t.id == taskId);

    if (index != -1) {
      _tasks[index].title = newTitle;
      _tasks[index].description = newDescription;

      await _firebaseService.updateTask(userId, token, _tasks[index]);
      notifyListeners();
    }
  }

  // Toggle task between done and not done
  Future<void> toggleTaskStatus(
    String userId,
    String token,
    String taskId,
  ) async {
    int index = _tasks.indexWhere((t) => t.id == taskId);

    if (index != -1) {
      _tasks[index].isDone = !_tasks[index].isDone;
      await _firebaseService.updateTask(userId, token, _tasks[index]);
      notifyListeners();
    }
  }

  // Delete a task
  Future<void> deleteTask(
    String userId,
    String token,
    String taskId,
  ) async {
    bool success = await _firebaseService.deleteTask(userId, token, taskId);

    if (success) {
      _tasks.removeWhere((t) => t.id == taskId);
      notifyListeners();
    }
  }

  // Clear tasks when user logs out
  void clearTasks() {
    _tasks = [];
    notifyListeners();
  }
}
