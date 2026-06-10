import 'package:flutter/material.dart';
import '../models/payroll.dart';
import '../services/api_service.dart';

class PayrollProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<PayrollRecord> _history = [];
  List<PayrollRecord> _payslipHistory = [];
  PayrollRecord? _currentRecord;
  Map<String, dynamic>? _payrollSummary;
  bool _isLoading = false;
  String? _errorMessage;

  List<PayrollRecord> get history => _history;
  List<PayrollRecord> get payslipHistory => _payslipHistory;
  PayrollRecord? get currentRecord => _currentRecord;
  Map<String, dynamic>? get payrollSummary => _payrollSummary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchEmployeePayroll(int employeeId, int month, int year) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _apiService.getEmployeePayroll(employeeId, month, year);
      if (data.isNotEmpty) {
        _currentRecord = PayrollRecord.fromJson(data);
      } else {
        _currentRecord = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch payroll';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchPayslipHistory(int employeeId, int numMonths) async {
    _isLoading = true;
    _payslipHistory = [];
    notifyListeners();
    
    DateTime current = DateTime.now();
    for (int i = 0; i < numMonths; i++) {
      int month = current.month;
      int year = current.year;
      
      try {
        final payslip = await _apiService.getPayslip(employeeId, month, year);
        if (payslip != null) {
          _payslipHistory.add(PayrollRecord.fromJson(payslip));
        }
      } catch (e) {
        // Just skip if error (e.g. 404 for month)
      }
      
      // Move to previous month
      current = DateTime(current.year, current.month - 1);
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchPayrollSummary(int month, int year) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _payrollSummary = await _apiService.getPayrollSummary(month, year);
    } catch (e) {
      _errorMessage = 'Failed to fetch payroll summary';
    }
    
    _isLoading = false;
    notifyListeners();
  }
}
