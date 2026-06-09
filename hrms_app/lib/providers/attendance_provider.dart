import 'package:flutter/material.dart';
import '../models/attendance.dart';
import '../services/api_service.dart';

class AttendanceProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<AttendanceRecord> _history = [];
  AttendanceRecord? _todayRecord;
  bool _isLoading = false;

  List<AttendanceRecord> get history => _history;
  AttendanceRecord? get todayRecord => _todayRecord;
  bool get isLoading => _isLoading;

  Future<void> fetchTodayStatus(int employeeId) async {
    _isLoading = true;
    notifyListeners();

    final data = await _apiService.getTodayAttendance(employeeId);
    if (data.isNotEmpty) {
      _todayRecord = AttendanceRecord.fromJson(data);
    } else {
      _todayRecord = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchHistory(int employeeId, int month, int year) async {
    _isLoading = true;
    notifyListeners();

    _history = await _apiService.getAttendanceHistory(employeeId, month, year);

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> checkIn(int employeeId, String location) async {
    final success = await _apiService.checkIn({
      'employeeId': employeeId,
      'location': location,
      'checkInTime': DateTime.now().toUtc().toIso8601String(),
    });
    if (success) {
      await fetchTodayStatus(employeeId);
    }
    return success;
  }

  Future<bool> checkOut(int employeeId, String location) async {
    final success = await _apiService.checkOut({
      'employeeId': employeeId,
      'location': location,
      'checkOutTime': DateTime.now().toUtc().toIso8601String(),
    });
    if (success) {
      await fetchTodayStatus(employeeId);
    }
    return success;
  }

  Future<bool> startBreak(int employeeId, String type) async {
    final success = await _apiService.startBreak({
      'employeeId': employeeId,
      'breakType': type,
      'breakStart': DateTime.now().toUtc().toIso8601String(),
    });
    if (success) {
      await fetchTodayStatus(employeeId);
    }
    return success;
  }

  Future<bool> endBreak(int employeeId) async {
    final success = await _apiService.endBreak({
      'employeeId': employeeId,
      'breakEnd': DateTime.now().toUtc().toIso8601String(),
    });
    if (success) {
      await fetchTodayStatus(employeeId);
    }
    return success;
  }
}
