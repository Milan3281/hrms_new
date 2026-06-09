class LeaveRequest {
  final int id;
  final int employeeId;
  final int leaveTypeId;
  final DateTime fromDate;
  final DateTime toDate;
  final double totalDays;
  final String? reason;
  final String status;
  final String? leaveTypeName;

  LeaveRequest({
    required this.id,
    required this.employeeId,
    required this.leaveTypeId,
    required this.fromDate,
    required this.toDate,
    required this.totalDays,
    this.reason,
    required this.status,
    this.leaveTypeName,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    return LeaveRequest(
      id: json['id'] ?? 0,
      employeeId: json['employee_id'] ?? json['employeeId'] ?? 0,
      leaveTypeId: json['leave_type_id'] ?? json['leaveTypeId'] ?? 0,
      fromDate: DateTime.parse(json['from_date'] ?? json['fromDate'] ?? DateTime.now().toIso8601String()),
      toDate: DateTime.parse(json['to_date'] ?? json['toDate'] ?? DateTime.now().toIso8601String()),
      totalDays: double.tryParse(json['total_days']?.toString() ?? json['totalDays']?.toString() ?? '0') ?? 0.0,
      reason: json['reason'],
      status: json['status'] ?? 'pending',
      leaveTypeName: json['leave_type']?['name'] ?? json['leaveTypeName'],
    );
  }
}

class LeaveBalance {
  final String typeName;
  final String code;
  final double entitled;
  final double availed;
  final double carryForward;

  LeaveBalance({
    required this.typeName,
    required this.code,
    required this.entitled,
    required this.availed,
    required this.carryForward,
  });

  double get remaining => entitled + carryForward - availed;

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    return LeaveBalance(
      typeName: json['leave_type']?['name'] ?? 'Unknown',
      code: json['leave_type']?['code'] ?? '',
      entitled: double.tryParse(json['total_entitled']?.toString() ?? '0') ?? 0.0,
      availed: double.tryParse(json['total_availed']?.toString() ?? '0') ?? 0.0,
      carryForward: double.tryParse(json['carry_forward']?.toString() ?? '0') ?? 0.0,
    );
  }
}
