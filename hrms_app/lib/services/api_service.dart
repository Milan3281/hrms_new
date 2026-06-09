import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../models/user.dart';
import '../models/employee.dart';
import '../models/attendance.dart';
import '../models/leave.dart';
import '../models/task.dart';
import '../models/organization.dart';
import '../models/support.dart';
import '../models/notification.dart';
import '../models/payroll.dart';
import '../core/api/dio_client.dart';

class ApiService {
  static const String baseUrl = 'http://hrms-backend-siddh65-dev.apps.rm3.7wse.p1.openshiftapps.com/api/v1';

  // ─── AUTH ──────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await DioClient().dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      
      final body = response.data;
      if (response.statusCode == 200 && body['success'] == true) {
        final data = body['data'];
        final accessToken = data['accessToken'] ?? '';
        final refreshToken = data['refreshToken'] ?? '';
        
        // Extract employee_id from JWT payload
        final jwtData = _decodeJwt(accessToken);
        final employeeId = jwtData['employee_id'] ?? 0;
        
        final userMap = Map<String, dynamic>.from(data['user'] ?? {});
        if (employeeId != 0) {
          userMap['employee_id'] = employeeId;
          userMap['employeeId'] = employeeId;
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', accessToken);
        await prefs.setString('refresh_token', refreshToken);
        await prefs.setString('auth_user', jsonEncode(userMap));
        return {'success': true, 'user': AuthUser.fromJson(userMap)};
      }
      return {'success': false, 'message': body['message'] ?? 'Login failed'};
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data['message'] ?? 'Network error'};
    } catch (e) {
      return {'success': false, 'message': 'Network error'};
    }
  }

  Future<bool> forgotPassword(String email) async {
    try {
      final response = await DioClient().dio.post(
        '/auth/forgot-password',
        data: {'email': email},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      final response = await DioClient().dio.put(
        '/auth/change-password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> logout() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      await DioClient().dio.post('/auth/logout');
    } catch (e) {
      // Ignore API failure, we must clear locally
      if (kDebugMode) print('Logout API Error: $e');
    }
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('auth_user');
    return true;
  }

  // ─── ORGANIZATION ──────────────────────────────────────────────────────────

  Future<List<AppRole>> getRoles() async {
    try {
      final res = await DioClient().dio.get('/roles');
      if (res.statusCode == 200) {
        final List data = res.data['data'] ?? [];
        return data.map((e) => AppRole.fromJson(e)).toList();
      }
    } catch (e) {
      if (kDebugMode) print('getRoles Error: $e');
    }
    return [];
  }

  Future<bool> createRole(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/roles', data: data);
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateRole(int id, Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.put('/roles/$id', data: data);
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteRole(int id) async {
    try {
      final res = await DioClient().dio.delete('/roles/$id');
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (e) { return false; }
  }

  Future<List<Branch>> getBranches() async {
    try {
      final res = await DioClient().dio.get('/branches');
      if (res.statusCode == 200) {
        final List data = res.data['data'] ?? [];
        return data.map((e) => Branch.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<bool> createBranch(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/branches', data: data);
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> updateBranch(int id, Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.put('/branches/$id', data: data);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> deleteBranch(int id) async {
    try {
      final res = await DioClient().dio.delete('/branches/$id');
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (e) { return false; }
  }

  Future<List<Department>> getDepartments() async {
    try {
      final res = await DioClient().dio.get('/departments');
      if (res.statusCode == 200) {
        final List data = res.data['data'] ?? [];
        return data.map((e) => Department.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<bool> createDepartment(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/departments', data: data);
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> updateDepartment(int id, Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.put('/departments/$id', data: data);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> deleteDepartment(int id) async {
    try {
      final res = await DioClient().dio.delete('/departments/$id');
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (e) { return false; }
  }

  Future<List<Designation>> getDesignations() async {
    try {
      final res = await DioClient().dio.get('/designations');
      if (res.statusCode == 200) {
        final List data = res.data['data'] ?? [];
        return data.map((e) => Designation.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<bool> createDesignation(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/designations', data: data);
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> updateDesignation(int id, Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.put('/designations/$id', data: data);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> deleteDesignation(int id) async {
    try {
      final res = await DioClient().dio.delete('/designations/$id');
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (e) { return false; }
  }

  // ─── EMPLOYEES ─────────────────────────────────────────────────────────────

  Future<List<Employee>> getEmployees() async {
    try {
      final res = await DioClient().dio.get('/employees');
      if (res.statusCode == 200) {
        final List data = res.data['data'] ?? [];
        return data.map((e) => Employee.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<Employee?> getEmployeeById(int id) async {
    try {
      final res = await DioClient().dio.get('/employees/$id');
      if (res.statusCode == 200) {
        final data = res.data['data'];
        if (data != null) {
          return Employee.fromJson(data);
        }
      }
    } catch (e) {}
    return null;
  }

  Future<bool> createEmployee(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/employees', data: data);
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> updateEmployee(int id, Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.put('/employees/$id', data: data);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> deleteEmployee(int id) async {
    try {
      final res = await DioClient().dio.delete('/employees/$id');
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (e) { return false; }
  }

  // Aadhaar
  Future<Map<String, dynamic>?> getAadhaarDetails(int empId) async {
    try {
      final res = await DioClient().dio.get('/employees/$empId/aadhaar');
      if (res.statusCode == 200) return res.data['data'];
    } catch (e) {}
    return null;
  }

  Future<bool> saveAadhaarDetails(int empId, Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/employees/$empId/aadhaar', data: data);
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) { return false; }
  }

  // Bank
  Future<Map<String, dynamic>?> getBankDetails(int empId) async {
    try {
      final res = await DioClient().dio.get('/employees/$empId/bank');
      if (res.statusCode == 200) return res.data['data'];
    } catch (e) {}
    return null;
  }

  Future<bool> saveBankDetails(int empId, Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/employees/$empId/bank', data: data);
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) { return false; }
  }

  // ─── ATTENDANCE ────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getTodayAttendance(int employeeId) async {
    try {
      final res = await DioClient().dio.get('/attendance/today', queryParameters: {'employee_id': employeeId});
      if (res.statusCode == 200) {
        final data = res.data['data'];
        if (data != null && data['data'] is List && (data['data'] as List).isNotEmpty) {
          return data['data'][0];
        }
      }
    } catch (e) {}
    return {};
  }

  Future<List<AttendanceRecord>> getAttendanceHistory(int employeeId, int month, int year) async {
    try {
      final res = await DioClient().dio.get(
        '/attendance/monthly',
        queryParameters: {'employeeId': employeeId, 'month': month, 'year': year},
      );
      if (res.statusCode == 200) {
        final List data = res.data['data']?['records'] ?? [];
        return data.map((e) => AttendanceRecord.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<bool> checkIn(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/attendance/check-in', data: data);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> checkOut(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/attendance/check-out', data: data);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> startBreak(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/attendance/break/start', data: data);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> endBreak(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/attendance/break/end', data: data);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  // ─── LEAVES ────────────────────────────────────────────────────────────────

  Future<List<LeaveRequest>> getLeaveRequests(int? employeeId) async {
    try {
      final queryParams = employeeId != null ? {'employee_id': employeeId} : null;
      final res = await DioClient().dio.get('/leaves', queryParameters: queryParams);
      if (res.statusCode == 200) {
        final List data = res.data['data'] ?? [];
        return data.map((e) => LeaveRequest.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<List<LeaveBalance>> getLeaveBalances(int employeeId) async {
    try {
      final res = await DioClient().dio.get('/leaves/balance/$employeeId');
      if (res.statusCode == 200) {
        final List data = res.data['data']?['balances'] ?? [];
        return data.map((e) => LeaveBalance.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<bool> applyLeave(Map<String, dynamic> leaveData) async {
    try {
      final res = await DioClient().dio.post('/leaves/apply', data: leaveData);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> approveLeave(int leaveId, String remarks) async {
    try {
      final res = await DioClient().dio.put('/leaves/$leaveId/approve', data: {'remarks': remarks});
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> rejectLeave(int leaveId, String reason) async {
    try {
      final res = await DioClient().dio.put('/leaves/$leaveId/reject', data: {'rejection_reason': reason});
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<List<dynamic>> getLeaveTypes() async {
    try {
      final res = await DioClient().dio.get('/leave-types');
      if (res.statusCode == 200) {
        return res.data['data'] ?? [];
      }
    } catch (e) {}
    return [];
  }

  Future<bool> createLeaveType(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/leave-types', data: data);
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) { return false; }
  }

  // ─── PAYROLL ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getEmployeePayroll(int employeeId, int month, int year) async {
    try {
      final res = await DioClient().dio.get('/payroll/employee/$employeeId/$month/$year');
      if (res.statusCode == 200) return res.data['data'] ?? {};
    } catch (e) {}
    return {};
  }

  Future<Map<String, dynamic>?> getPayslip(int employeeId, int month, int year) async {
    try {
      final res = await DioClient().dio.get('/payroll/employee/$employeeId/$month/$year/payslip');
      if (res.statusCode == 200) return res.data['data'];
    } catch (e) {}
    return null;
  }

  Future<Map<String, dynamic>?> getPayrollSummary(int month, int year) async {
    try {
      final res = await DioClient().dio.get('/payroll/$month/$year');
      if (res.statusCode == 200) return res.data['data'];
    } catch (e) {}
    return null;
  }

  Future<bool> runPayroll(int employeeId, int month, int year) async {
    try {
      final res = await DioClient().dio.post('/payroll/run', data: {'employeeId': employeeId, 'month': month, 'year': year});
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  // ─── TASKS ─────────────────────────────────────────────────────────────────

  Future<List<Task>> getTasks() async {
    try {
      final res = await DioClient().dio.get('/tasks');
      if (res.statusCode == 200) {
        final List data = res.data['data'] ?? [];
        return data.map((e) => Task.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<bool> createTask(Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.post('/tasks', data: data);
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> updateTask(int id, Map<String, dynamic> data) async {
    try {
      final res = await DioClient().dio.put('/tasks/$id', data: data);
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> deleteTask(int id) async {
    try {
      final res = await DioClient().dio.delete('/tasks/$id');
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (e) { return false; }
  }

  Future<bool> updateTaskStatus(int id, String status) async {
    try {
      final res = await DioClient().dio.put('/tasks/$id/status', data: {'status': status});
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  // ─── NOTIFICATIONS ─────────────────────────────────────────────────────────

  Future<List<AppNotification>> getNotifications() async {
    try {
      final res = await DioClient().dio.get('/notifications');
      if (res.statusCode == 200) {
        final List data = res.data['data'] ?? [];
        return data.map((e) => AppNotification.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<bool> markNotificationRead(int id) async {
    try {
      final res = await DioClient().dio.put('/notifications/$id/read');
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> markAllNotificationsRead() async {
    try {
      final res = await DioClient().dio.put('/notifications/read-all');
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  // ─── SUPPORT ───────────────────────────────────────────────────────────────

  Future<List<SupportTicket>> getSupportTickets() async {
    try {
      final res = await DioClient().dio.get('/support/tickets');
      if (res.statusCode == 200) {
        final List data = res.data['data'] ?? [];
        return data.map((e) => SupportTicket.fromJson(e)).toList();
      }
    } catch (e) {}
    return [];
  }

  Future<bool> createSupportTicket(Map<String, dynamic> ticketData) async {
    try {
      final res = await DioClient().dio.post('/support/tickets', data: ticketData);
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) { return false; }
  }

  // ─── CONVERSATIONS ─────────────────────────────────────────────────────────

  Future<List<dynamic>> getConversations() async {
    try {
      final res = await DioClient().dio.get('/conversations');
      if (res.statusCode == 200) {
        return res.data['data'] ?? [];
      }
    } catch (e) {}
    return [];
  }

  Future<List<dynamic>> getMessages(int conversationId) async {
    try {
      final res = await DioClient().dio.get('/conversations/$conversationId/messages');
      if (res.statusCode == 200) {
        return res.data['data'] ?? [];
      }
    } catch (e) {}
    return [];
  }

  Future<bool> sendMessage(int conversationId, String message) async {
    try {
      final res = await DioClient().dio.post('/conversations/$conversationId/messages', data: {'message': message});
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) { return false; }
  }

  Future<bool> markMessagesRead(int conversationId) async {
    try {
      final res = await DioClient().dio.put('/conversations/$conversationId/messages/read');
      return res.statusCode == 200;
    } catch (e) { return false; }
  }
}

Map<String, dynamic> _decodeJwt(String token) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return {};
    final payload = parts[1];
    var normalized = base64Url.normalize(payload);
    final resp = utf8.decode(base64Url.decode(normalized));
    return jsonDecode(resp) as Map<String, dynamic>;
  } catch (e) {
    return {};
  }
}
