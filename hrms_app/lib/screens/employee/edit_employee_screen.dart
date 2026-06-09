import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/organization_provider.dart';
import '../../providers/employee_provider.dart';
import '../../models/employee.dart';

class EditEmployeeScreen extends StatefulWidget {
  final Employee employee;
  const EditEmployeeScreen({super.key, required this.employee});

  @override
  State<EditEmployeeScreen> createState() => _EditEmployeeScreenState();
}

class _EditEmployeeScreenState extends State<EditEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  
  String? _status;
  int? _selectedBranch;
  int? _selectedDept;
  int? _selectedDesignation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.employee.firstName);
    _lastNameController = TextEditingController(text: widget.employee.lastName);
    _phoneController = TextEditingController(text: widget.employee.phone);
    _status = widget.employee.status;
    _selectedBranch = widget.employee.branch?.id;
    _selectedDept = widget.employee.department?.id;
    _selectedDesignation = widget.employee.designation?.id;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrganizationProvider>(context, listen: false).fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: Text('Edit ${widget.employee.fullName}')),
      body: Consumer<OrganizationProvider>(
        builder: (context, org, _) {
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _textField(_firstNameController, 'First Name', Icons.person_outline, ext),
                  const SizedBox(height: 12),
                  _textField(_lastNameController, 'Last Name', Icons.person_outline, ext),
                  const SizedBox(height: 12),
                  _textField(_phoneController, 'Phone', Icons.phone_android_outlined, ext),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _status,
                    items: ['active', 'probation', 'notice', 'exited'].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
                    onChanged: (v) => setState(() => _status = v),
                    dropdownColor: ext.surface,
                    style: TextStyle(color: ext.textPrimary),
                    decoration: InputDecoration(labelText: 'Status', prefixIcon: Icon(Icons.info_outline, size: 20), filled: true, fillColor: ext.surface),
                  ),
                  const SizedBox(height: 12),
                  _dropdown<int>(
                    label: 'Branch',
                    value: _selectedBranch,
                    items: org.branches.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                    onChanged: (v) => setState(() => _selectedBranch = v),
                    icon: Icons.location_city_outlined,
                    ext: ext,
                  ),
                  const SizedBox(height: 12),
                  _dropdown<int>(
                    label: 'Department',
                    value: _selectedDept,
                    items: org.departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                    onChanged: (v) => setState(() => _selectedDept = v),
                    icon: Icons.business_outlined,
                    ext: ext,
                  ),
                  const SizedBox(height: 12),
                  _dropdown<int>(
                    label: 'Designation',
                    value: _selectedDesignation,
                    items: org.designations.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                    onChanged: (v) => setState(() => _selectedDesignation = v),
                    icon: Icons.work_outline,
                    ext: ext,
                  ),
                  const SizedBox(height: 24),
                  GradientButton(
                    label: 'Update Profile',
                    width: double.infinity,
                    isLoading: _isLoading,
                    onPressed: _updateEmployee,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _textField(TextEditingController ctrl, String label, IconData icon, AppThemeExtension ext) {
    return TextFormField(
      controller: ctrl,
      style: TextStyle(color: ext.textPrimary),
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 20), filled: true, fillColor: ext.surface),
    );
  }

  Widget _dropdown<T>({required String label, required T? value, required List<DropdownMenuItem<T>> items, required ValueChanged<T?> onChanged, required IconData icon, required AppThemeExtension ext}) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      dropdownColor: ext.surface,
      style: TextStyle(color: ext.textPrimary),
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 20), filled: true, fillColor: ext.surface),
    );
  }

  void _updateEmployee() async {
    setState(() => _isLoading = true);
    final data = {
      'first_name': _firstNameController.text,
      'last_name': _lastNameController.text,
      'phone': _phoneController.text,
      'status': _status,
      'branch_id': _selectedBranch,
      'department_id': _selectedDept,
      'designation_id': _selectedDesignation,
    };
    final success = await Provider.of<EmployeeProvider>(context, listen: false).updateEmployee(widget.employee.id, data);
    setState(() => _isLoading = false);
    if (success) {
      if(mounted) Navigator.pop(context);
    }
  }
}
