import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';

class FirebaseService {
  // Your Firebase project URL - replace with your own
  final String _baseUrl =
      'https://todoproject-f7e83-default-rtdb.firebaseio.com';

  // Get all tasks for a specific user
  Future<List<TaskModel>> fetchTasks(String userId, String token) async {
    List<TaskModel> taskList = [];

    try {
      final url = Uri.parse(
        '$_baseUrl/tasks/$userId.json?auth=$token',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data != null) {
          // Firebase returns a map, so we loop through all keys
          data.forEach((taskId, taskData) {
            TaskModel task = TaskModel.fromJson(
              taskId,
              Map<String, dynamic>.from(taskData),
            );
            taskList.add(task);
          });
        }
      }
    } catch (error) {
      print('Error fetching tasks: $error');
    }

    return taskList;
  }

  // Add a new task
  Future<String?> addTask(
    String userId,
    String token,
    TaskModel task,
  ) async {
    try {
      final url = Uri.parse('$_baseUrl/tasks/$userId.json?auth=$token');

      final response = await http.post(
        url,
        body: json.encode(task.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Firebase returns the new task ID after posting
        return data['name'];
      }
    } catch (error) {
      print('Error adding task: $error');
    }

    return null;
  }

  // Update an existing task
  Future<bool> updateTask(
    String userId,
    String token,
    TaskModel task,
  ) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/tasks/$userId/${task.id}.json?auth=$token',
      );

      final response = await http.patch(
        url,
        body: json.encode(task.toJson()),
      );

      if (response.statusCode == 200) {
        return true;
      }
    } catch (error) {
      print('Error updating task: $error');
    }

    return false;
  }

  // Delete a task
  Future<bool> deleteTask(
    String userId,
    String token,
    String taskId,
  ) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/tasks/$userId/$taskId.json?auth=$token',
      );

      final response = await http.delete(url);

      if (response.statusCode == 200) {
        return true;
      }
    } catch (error) {
      print('Error deleting task: $error');
    }

    return false;
  }
}
