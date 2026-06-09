import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../services/api_service.dart';

class EmployeeProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Employee> _employees = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Employee> get employees {
    if (_searchQuery.isEmpty) return _employees;
    return _employees.where((e) => 
      e.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) || 
      e.employeeCode.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchEmployees() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _employees = await _apiService.getEmployees();
    } catch (e) {
      _errorMessage = 'Failed to load employees';
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<Employee?> fetchEmployeeById(int id) async {
    _isLoading = true;
    notifyListeners();
    
    Employee? employee;
    try {
      employee = await _apiService.getEmployeeById(id);
    } catch (e) {
      _errorMessage = 'Failed to fetch employee details';
    }
    
    _isLoading = false;
    notifyListeners();
    return employee;
  }

  Future<bool> addEmployee(Map<String, dynamic> data) async {
    final success = await _apiService.createEmployee(data);
    if (success) await fetchEmployees();
    return success;
  }

  Future<bool> updateEmployee(int id, Map<String, dynamic> data) async {
    final success = await _apiService.updateEmployee(id, data);
    if (success) await fetchEmployees();
    return success;
  }

  Future<bool> deleteEmployee(int id) async {
    final success = await _apiService.deleteEmployee(id);
    if (success) await fetchEmployees();
    return success;
  }

  Future<Map<String, dynamic>?> getAadhaarDetails(int employeeId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _apiService.getAadhaarDetails(employeeId);
      _isLoading = false;
      notifyListeners();
      return res;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> saveAadhaarDetails(int employeeId, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      final success = await _apiService.saveAadhaarDetails(employeeId, data);
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> getBankDetails(int employeeId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _apiService.getBankDetails(employeeId);
      _isLoading = false;
      notifyListeners();
      return res;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> saveBankDetails(int employeeId, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      final success = await _apiService.saveBankDetails(employeeId, data);
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
