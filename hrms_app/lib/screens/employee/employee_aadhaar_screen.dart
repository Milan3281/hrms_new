import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/employee_provider.dart';

class EmployeeAadhaarScreen extends StatefulWidget {
  final int employeeId;
  const EmployeeAadhaarScreen({super.key, required this.employeeId});

  @override
  State<EmployeeAadhaarScreen> createState() => _EmployeeAadhaarScreenState();
}

class _EmployeeAadhaarScreenState extends State<EmployeeAadhaarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _aadhaarController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  Map<String, dynamic>? _aadhaarData;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final provider = Provider.of<EmployeeProvider>(context, listen: false);
    final data = await provider.getAadhaarDetails(widget.employeeId);

    if (data != null) {
      _aadhaarData = data;
      _aadhaarController.text = data['aadhaar_number'] ?? '';
      _nameController.text = data['name_on_aadhaar'] ?? '';
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveData(AppThemeExtension ext) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final provider = Provider.of<EmployeeProvider>(context, listen: false);
    final data = {
      'aadhaar_number': _aadhaarController.text.replaceAll(' ', ''),
      'name_on_aadhaar': _nameController.text,
    };

    final success = await provider.saveAadhaarDetails(widget.employeeId, data);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text('Aadhaar Details Saved', style: GoogleFonts.outfit(color: Colors.white)),
            ],
          ),
          backgroundColor: ext.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save details', style: GoogleFonts.outfit(color: Colors.white)),
          backgroundColor: ext.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Aadhaar Verification')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: ext.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.security_rounded, color: Colors.white, size: 40),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Identity Verification', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('Aadhaar details are securely stored and encrypted.', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              Text('AADHAAR INFORMATION', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: ext.textTertiary, letterSpacing: 1)),
              const SizedBox(height: 16),

              TextFormField(
                controller: _aadhaarController,
                keyboardType: TextInputType.number,
                maxLength: 14, // 12 digits + 2 spaces
                style: GoogleFonts.outfit(fontSize: 15, letterSpacing: 2, color: ext.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Aadhaar Number',
                  hintText: '0000 0000 0000',
                  prefixIcon: const Icon(Icons.fingerprint_rounded, size: 20),
                  filled: true,
                  fillColor: ext.surface,
                  counterText: '',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  final num = v.replaceAll(' ', '');
                  if (num.length != 12) return 'Must be 12 digits';
                  return null;
                },
                onChanged: (v) {
                  // Basic formatter for XXXX XXXX XXXX
                  String text = v.replaceAll(' ', '');
                  if (text.length > 4) {
                    text = '${text.substring(0, 4)} ${text.substring(4)}';
                  }
                  if (text.length > 9) {
                    text = '${text.substring(0, 9)} ${text.substring(9)}';
                  }

                  if (text != v) {
                    _aadhaarController.value = TextEditingValue(
                      text: text,
                      selection: TextSelection.collapsed(offset: text.length),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                style: GoogleFonts.outfit(fontSize: 15, color: ext.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Name as per Aadhaar',
                  prefixIcon: const Icon(Icons.person_outline, size: 20),
                  filled: true,
                  fillColor: ext.surface,
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),

              const SizedBox(height: 40),

              if (_aadhaarData != null && _aadhaarData!['is_verified'] == true)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ext.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ext.success.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.verified, color: ext.success),
                      const SizedBox(width: 12),
                      Expanded(child: Text('This Aadhaar has been verified successfully via eKYC.', style: GoogleFonts.outfit(color: ext.success, fontWeight: FontWeight.w600))),
                    ],
                  ),
                )
              else
                GradientButton(
                  label: 'Save & Verify',
                  width: double.infinity,
                  isLoading: _isSaving,
                  onPressed: () => _saveData(ext),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
