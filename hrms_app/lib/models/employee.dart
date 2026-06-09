import 'organization.dart';

class Employee {
  final int id;
  final String employeeCode;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String? phone;
  final String? gender;
  final String? profilePhotoUrl;
  final String status;
  final DateTime? joiningDate;
  final String? employmentType;
  final Branch? branch;
  final Department? department;
  final Designation? designation;
  final ReportingManager? reportingManager;

  Employee({
    required this.id,
    required this.employeeCode,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    this.phone,
    this.gender,
    this.profilePhotoUrl,
    required this.status,
    this.joiningDate,
    this.employmentType,
    this.branch,
    this.department,
    this.designation,
    this.reportingManager,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] ?? 0,
      employeeCode: json['employee_code'] ?? json['employeeCode'] ?? '',
      firstName: json['first_name'] ?? json['firstName'] ?? '',
      lastName: json['last_name'] ?? json['lastName'] ?? '',
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      gender: json['gender'],
      profilePhotoUrl: json['profile_photo_url'] ?? json['profilePhotoUrl'],
      status: json['status'] ?? 'active',
      joiningDate: (json['joining_date'] ?? json['joiningDate']) != null ? DateTime.parse(json['joining_date'] ?? json['joiningDate']) : null,
      employmentType: json['employment_type'] ?? json['employmentType'],
      branch: json['branch'] != null ? Branch.fromJson(json['branch']) : null,
      department: json['department'] != null ? Department.fromJson(json['department']) : null,
      designation: json['designation'] != null ? Designation.fromJson(json['designation']) : null,
      reportingManager: (json['reporting_manager'] ?? json['reportingManager']) != null 
          ? ReportingManager.fromJson(json['reporting_manager'] ?? json['reportingManager']) : null,
    );
  }
}

class ReportingManager {
  final int id;
  final String fullName;
  final String employeeCode;
  ReportingManager({required this.id, required this.fullName, required this.employeeCode});
  factory ReportingManager.fromJson(Map<String, dynamic> json) => ReportingManager(
    id: json['id'] ?? 0,
    fullName: json['full_name'] ?? json['fullName'] ?? '',
    employeeCode: json['employee_code'] ?? json['employeeCode'] ?? '',
  );
}
