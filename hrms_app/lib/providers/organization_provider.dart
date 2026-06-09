import 'package:flutter/material.dart';
import '../models/organization.dart';
import '../services/api_service.dart';

class OrganizationProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Branch> _branches = [];
  List<Department> _departments = [];
  List<Designation> _designations = [];
  List<AppRole> _roles = [];
  bool _isLoading = false;

  List<Branch> get branches => _branches;
  List<Department> get departments => _departments;
  List<Designation> get designations => _designations;
  List<AppRole> get roles => _roles;
  bool get isLoading => _isLoading;

  Future<void> fetchOrgData() async {
    await fetchAll();
  }

  Future<void> fetchAll() async {
    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.getBranches(),
        _apiService.getDepartments(),
        _apiService.getDesignations(),
        _apiService.getRoles(),
      ]);

      _branches = results[0] as List<Branch>;
      _departments = results[1] as List<Department>;
      _designations = results[2] as List<Designation>;
      _roles = results[3] as List<AppRole>;
    } catch (e) {
      debugPrint('Org Error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Branches
  Future<bool> addBranch(Map<String, dynamic> data) async {
    final success = await _apiService.createBranch(data);
    if (success) await fetchAll();
    return success;
  }

  Future<bool> updateBranch(int id, Map<String, dynamic> data) async {
    final success = await _apiService.updateBranch(id, data);
    if (success) await fetchAll();
    return success;
  }

  Future<bool> deleteBranch(int id) async {
    final success = await _apiService.deleteBranch(id);
    if (success) await fetchAll();
    return success;
  }

  // Departments
  Future<bool> addDepartment(Map<String, dynamic> data) async {
    final success = await _apiService.createDepartment(data);
    if (success) await fetchAll();
    return success;
  }

  Future<bool> updateDepartment(int id, Map<String, dynamic> data) async {
    final success = await _apiService.updateDepartment(id, data);
    if (success) await fetchAll();
    return success;
  }

  Future<bool> deleteDepartment(int id) async {
    final success = await _apiService.deleteDepartment(id);
    if (success) await fetchAll();
    return success;
  }

  // Designations
  Future<bool> addDesignation(Map<String, dynamic> data) async {
    final success = await _apiService.createDesignation(data);
    if (success) await fetchAll();
    return success;
  }

  Future<bool> updateDesignation(int id, Map<String, dynamic> data) async {
    final success = await _apiService.updateDesignation(id, data);
    if (success) await fetchAll();
    return success;
  }

  Future<bool> deleteDesignation(int id) async {
    final success = await _apiService.deleteDesignation(id);
    if (success) await fetchAll();
    return success;
  }

  // Roles
  Future<bool> addRole(Map<String, dynamic> data) async {
    final success = await _apiService.createRole(data);
    if (success) await fetchAll();
    return success;
  }

  Future<bool> updateRole(int id, Map<String, dynamic> data) async {
    final success = await _apiService.updateRole(id, data);
    if (success) await fetchAll();
    return success;
  }

  Future<bool> deleteRole(int id) async {
    final success = await _apiService.deleteRole(id);
    if (success) await fetchAll();
    return success;
  }
}
