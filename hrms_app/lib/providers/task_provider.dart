import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';

class TaskProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Task> _tasks = [];
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;

  Future<void> fetchTasks() async {
    _isLoading = true;
    notifyListeners();
    _tasks = await _apiService.getTasks();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTask(Map<String, dynamic> data) async {
    final success = await _apiService.createTask(data);
    if (success) await fetchTasks();
    return success;
  }

  Future<bool> updateTask(int id, Map<String, dynamic> data) async {
    final success = await _apiService.updateTask(id, data);
    if (success) await fetchTasks();
    return success;
  }

  Future<bool> deleteTask(int id) async {
    final success = await _apiService.deleteTask(id);
    if (success) await fetchTasks();
    return success;
  }

  Future<bool> changeTaskStatus(int id, String status) async {
    final success = await _apiService.updateTaskStatus(id, status);
    if (success) await fetchTasks();
    return success;
  }
}
