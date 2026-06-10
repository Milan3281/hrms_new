import 'package:flutter/material.dart';
import '../models/leave.dart';
import '../services/api_service.dart';

class LeaveProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<LeaveRequest> _myRequests = [];
  List<LeaveRequest> _approvalRequests = [];
  List<LeaveBalance> _balances = [];
  List<dynamic> _leaveTypes = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<LeaveRequest> get myRequests => _myRequests;
  List<LeaveRequest> get approvalRequests => _approvalRequests;
  List<LeaveBalance> get balances => _balances;
  List<dynamic> get leaveTypes => _leaveTypes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchMyData(int employeeId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _myRequests = await _apiService.getLeaveRequests(employeeId);
      _balances = await _apiService.getLeaveBalances(employeeId);
    } catch (e) {
      _errorMessage = 'Failed to fetch leave data';
      debugPrint('Error fetching leave data: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchApprovals() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _approvalRequests = await _apiService.getLeaveRequests(null);
    } catch (e) {
      _errorMessage = 'Failed to fetch approvals';
      debugPrint('Error fetching approvals: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchLeaveTypes() async {
    _leaveTypes = await _apiService.getLeaveTypes();
    notifyListeners();
  }

  Future<bool> rejectLeave(int leaveId, String reason) async {
    return await _apiService.rejectLeave(leaveId, reason);
  }

  Future<bool> applyLeave(Map<String, dynamic> payload) async {
    return await _apiService.applyLeave(payload);
  }

  Future<bool> approveLeave(int leaveId, String remarks) async {
    return await _apiService.approveLeave(leaveId, remarks);
  }
}
