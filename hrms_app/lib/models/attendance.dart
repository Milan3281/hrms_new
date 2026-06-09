import 'package:intl/intl.dart';

class AttendanceRecord {
  final int id;
  final int employeeId;
  final DateTime date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String status;
  final int workedMinutes;
  final String? checkInLocation;
  final String? checkOutLocation;
  final List<AttendanceBreak> breaks;

  AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    required this.workedMinutes,
    this.checkInLocation,
    this.checkOutLocation,
    this.breaks = const [],
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    final dateStr = json['attendance_date'] ?? json['date'];
    final parsedDate = dateStr != null
        ? DateTime.parse(dateStr)
        : (json['checkInTime'] != null ? DateTime.parse(json['checkInTime']) : DateTime.now());

    DateTime? checkIn;
    if (json['check_in_time'] != null) {
      checkIn = DateTime.parse(json['check_in_time']);
    } else if (json['checkInTime'] != null) {
      checkIn = DateTime.parse(json['checkInTime']);
    } else if (json['check_in'] != null && dateStr != null) {
      checkIn = DateTime.parse('${dateStr}T${json['check_in']}');
    }

    DateTime? checkOut;
    if (json['check_out_time'] != null) {
      checkOut = DateTime.parse(json['check_out_time']);
    } else if (json['checkOutTime'] != null) {
      checkOut = DateTime.parse(json['checkOutTime']);
    } else if (json['check_out'] != null && dateStr != null) {
      checkOut = DateTime.parse('${dateStr}T${json['check_out']}');
    }

    final hoursWorked = json['net_hours_worked'] ?? json['hoursWorked'];
    int minutes = json['worked_minutes'] ?? json['workedMinutes'] ?? 0;
    if (minutes == 0 && hoursWorked != null) {
      if (hoursWorked is num) {
        minutes = (hoursWorked * 60).toInt();
      } else if (hoursWorked is String) {
        minutes = ((double.tryParse(hoursWorked) ?? 0.0) * 60).toInt();
      }
    }

    return AttendanceRecord(
      id: json['id'] ?? 0,
      employeeId: json['employee_id'] ?? json['employeeId'] ?? 0,
      date: parsedDate,
      checkInTime: checkIn,
      checkOutTime: checkOut,
      status: json['status'] ?? 'unknown',
      workedMinutes: minutes,
      checkInLocation: json['check_in_location'] ?? json['location'],
      checkOutLocation: json['check_out_location'],
      breaks: json['breaks'] != null
          ? (json['breaks'] as List).map((b) => AttendanceBreak.fromJson(b)).toList()
          : [],
    );
  }

  String get formattedCheckIn => checkInTime != null ? DateFormat.jm().format(checkInTime!.toLocal()) : '--:--';
  String get formattedCheckOut => checkOutTime != null ? DateFormat.jm().format(checkOutTime!.toLocal()) : '--:--';
}

class AttendanceBreak {
  final int id;
  final String breakType;
  final DateTime breakStart;
  final DateTime? breakEnd;
  final int? breakMinutes;

  AttendanceBreak({
    required this.id,
    required this.breakType,
    required this.breakStart,
    this.breakEnd,
    this.breakMinutes,
  });

  factory AttendanceBreak.fromJson(Map<String, dynamic> json) {
    return AttendanceBreak(
      id: json['id'] ?? 0,
      breakType: json['break_type'] ?? json['breakType'] ?? 'lunch',
      breakStart: DateTime.parse(json['break_start'] ?? json['breakStart']),
      breakEnd: (json['break_end'] ?? json['breakEnd']) != null ? DateTime.parse(json['break_end'] ?? json['breakEnd']) : null,
      breakMinutes: json['break_minutes'] ?? json['breakMinutes'],
    );
  }
}
