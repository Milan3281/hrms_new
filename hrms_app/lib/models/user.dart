import 'dart:convert';

class AuthUser {
  final int userId;
  final int companyId;
  final int employeeId;
  final String email;
  final int roleId;
  final bool isActive;
  final String roleSlug; // e.g. "super-admin", "admin", "hr", "employee"
  final String roleName; // e.g. "Super Admin"

  AuthUser({
    required this.userId,
    required this.companyId,
    required this.employeeId,
    required this.email,
    required this.roleId,
    required this.isActive,
    required this.roleSlug,
    required this.roleName,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    // Role can be a String (like "ROLE_ADMIN") or an Object
    String slug = '';
    String name = '';
    
    final roleData = json['role'];
    if (roleData is String) {
      slug = roleData.toLowerCase().replaceAll('role_', '').replaceAll('_', '-');
      name = roleData;
    } else if (roleData is Map<String, dynamic>) {
      slug = roleData['slug'] ?? '';
      name = roleData['name'] ?? '';
    }

    return AuthUser(
      userId: _toInt(json['userId'] ?? json['user_id']),
      companyId: _toInt(json['companyId'] ?? json['company_id']),
      employeeId: _toInt(json['employeeId'] ?? json['employee_id'] ?? json['userId'] ?? json['user_id']),
      email: json['email'] ?? '',
      roleId: _toInt(json['roleId'] ?? json['role_id']),
      isActive: json['isActive'] == true || json['is_active'] == true || json['is_active'] == 1,
      roleSlug: slug,
      roleName: name,
    );
  }

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'companyId': companyId,
    'employeeId': employeeId,
    'email': email,
    'roleId': roleId,
    'isActive': isActive,
    'roleSlug': roleSlug,
    'roleName': roleName,
  };

  // Convenience getters
  bool get isSuperAdmin => roleSlug == 'super-admin' || roleName == 'ROLE_SUPER_ADMIN' || roleName == 'SUPER_ADMIN';
  bool get isAdmin => roleSlug == 'admin' || roleName == 'ROLE_ADMIN' || isSuperAdmin;
  bool get isHR => roleSlug == 'hr' || roleName == 'ROLE_HR';
  bool get isEmployee => roleSlug == 'employee' || roleName == 'ROLE_EMPLOYEE';
}

// ─── Login Response Wrapper ───────────────────────────────────────────────────

class LoginResponse {
  final bool success;
  final String message;
  final LoginData? data;

  LoginResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
    );
  }
}

class LoginData {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final AuthUser user;

  LoginData({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.user,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      accessToken: json['accessToken'] ?? json['access_token'] ?? '',
      refreshToken: json['refreshToken'] ?? json['refresh_token'] ?? '',
      tokenType: json['tokenType'] ?? json['token_type'] ?? 'Bearer',
      user: AuthUser.fromJson(json['user'] ?? {}),
    );
  }
}
