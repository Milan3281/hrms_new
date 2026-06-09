import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/organization_provider.dart';
import '../../providers/employee_provider.dart';
import '../../utils/app_routes.dart';

class AddEmployeeScreen extends StatefulWidget {
  const AddEmployeeScreen({super.key});

  @override
  State<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends State<AddEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController(text: 'Password@123');

  String _gender = 'male';
  String _employmentType = 'permanent';
  DateTime? _dob;
  DateTime? _joiningDate;
  int? _selectedBranch;
  int? _selectedDept;
  int? _selectedDesignation;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _joiningDate = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrganizationProvider>(context, listen: false).fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Onboard New Talent')),
      body: Consumer<OrganizationProvider>(
        builder: (context, org, _) {
          if (org.isLoading) return const Center(child: CircularProgressIndicator());

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Personal Identity', ext),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _textField(_firstNameController, 'First Name', Icons.person_outline, ext)),
                      const SizedBox(width: 12),
                      Expanded(child: _textField(_lastNameController, 'Last Name', Icons.person_outline, ext)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _textField(_emailController, 'Corporate Email', Icons.alternate_email_rounded, ext, keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 12),
                  _textField(_phoneController, 'Contact Number', Icons.phone_android_rounded, ext, keyboardType: TextInputType.phone),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _datePicker(
                          label: 'Date of Birth',
                          value: _dob,
                          onTap: () => _selectDate(context, isDob: true),
                          icon: Icons.cake_outlined,
                          ext: ext,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _dropdown<String>(
                          label: 'Gender',
                          value: _gender,
                          items: ['male', 'female', 'other'].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
                          onChanged: (v) => setState(() => _gender = v!),
                          icon: Icons.people_outline,
                          ext: ext,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  _sectionTitle('Employment Setup', ext),
                  const SizedBox(height: 16),
                  _textField(_passwordController, 'Portal Password', Icons.lock_open_rounded, ext, obscureText: true),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _datePicker(
                          label: 'Joining Date',
                          value: _joiningDate,
                          onTap: () => _selectDate(context, isDob: false),
                          icon: Icons.calendar_today_rounded,
                          ext: ext,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _dropdown<String>(
                          label: 'Type',
                          value: _employmentType,
                          items: ['permanent', 'contract', 'intern'].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
                          onChanged: (v) => setState(() => _employmentType = v!),
                          icon: Icons.badge_outlined,
                          ext: ext,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _dropdown<int>(
                    label: 'Primary Branch',
                    value: _selectedBranch,
                    items: org.branches.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                    onChanged: (v) => setState(() => _selectedBranch = v),
                    icon: Icons.location_city_rounded,
                    ext: ext,
                  ),
                  const SizedBox(height: 12),

                  _dropdown<int>(
                    label: 'Department',
                    value: _selectedDept,
                    items: org.departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                    onChanged: (v) => setState(() => _selectedDept = v),
                    icon: Icons.account_tree_outlined,
                    ext: ext,
                  ),
                  const SizedBox(height: 12),

                  _dropdown<int>(
                    label: 'Designation',
                    value: _selectedDesignation,
                    items: org.designations.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                    onChanged: (v) => setState(() => _selectedDesignation = v),
                    icon: Icons.work_outline_rounded,
                    ext: ext,
                  ),

                  const SizedBox(height: 40),
                  GradientButton(
                    label: 'Onboard Employee',
                    width: double.infinity,
                    isLoading: _isSaving,
                    onPressed: () => _saveEmployee(ext),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title, AppThemeExtension ext) => Text(title, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w800, color: ext.primary, letterSpacing: 1));

  Widget _textField(TextEditingController ctrl, String label, IconData icon, AppThemeExtension ext, {TextInputType? keyboardType, bool obscureText = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: GoogleFonts.outfit(fontSize: 14, color: ext.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: ext.surface,
      ),
      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
    );
  }

  Widget _datePicker({required String label, required DateTime? value, required VoidCallback onTap, required IconData icon, required AppThemeExtension ext}) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 20), filled: true, fillColor: ext.surface),
        child: Text(value == null ? 'Select' : DateFormat('yyyy-MM-dd').format(value), style: GoogleFonts.outfit(fontSize: 14, color: ext.textPrimary)),
      ),
    );
  }

  Widget _dropdown<T>({required String label, required T? value, required List<DropdownMenuItem<T>> items, required ValueChanged<T?> onChanged, required IconData icon, required AppThemeExtension ext}) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      style: GoogleFonts.outfit(fontSize: 14, color: ext.textPrimary),
      dropdownColor: ext.surface,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 20), filled: true, fillColor: ext.surface),
      validator: (v) => v == null ? 'Required' : null,
    );
  }

  Future<void> _selectDate(BuildContext context, {required bool isDob}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDob ? DateTime(1995) : DateTime.now(),
      firstDate: DateTime(1960),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isDob) _dob = picked;
        else _joiningDate = picked;
      });
    }
  }

  void _saveEmployee(AppThemeExtension ext) async {
    if (!_formKey.currentState!.validate()) return;
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select Date of Birth')));
      return;
    }

    setState(() => _isSaving = true);

    final data = {
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'gender': _gender,
      'dob': DateFormat('yyyy-MM-dd').format(_dob!),
      'joining_date': DateFormat('yyyy-MM-dd').format(_joiningDate!),
      'employment_type': _employmentType,
      'branch_id': _selectedBranch,
      'department_id': _selectedDept,
      'designation_id': _selectedDesignation,
      'password': _passwordController.text,
    };

    final success = await Provider.of<EmployeeProvider>(context, listen: false).addEmployee(data);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Text('Employee ${data['first_name']} Onboarded Successfully!', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white)),
            ],
          ),
          backgroundColor: ext.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );

      Navigator.pushReplacementNamed(context, AppRoutes.employeeList);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to onboard employee. Please verify details.', style: GoogleFonts.outfit(color: Colors.white)),
          backgroundColor: ext.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
