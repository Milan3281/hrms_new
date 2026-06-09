import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/employee_provider.dart';

class EmployeeBankScreen extends StatefulWidget {
  final int employeeId;
  const EmployeeBankScreen({super.key, required this.employeeId});

  @override
  State<EmployeeBankScreen> createState() => _EmployeeBankScreenState();
}

class _EmployeeBankScreenState extends State<EmployeeBankScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ifscCodeController = TextEditingController();
  final _accountHolderController = TextEditingController();
  
  bool _isLoading = true;
  bool _isSaving = false;
  Map<String, dynamic>? _bankData;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final provider = Provider.of<EmployeeProvider>(context, listen: false);
    final data = await provider.getBankDetails(widget.employeeId);
    
    if (data != null) {
      _bankData = data;
      _bankNameController.text = data['bank_name'] ?? '';
      _accountNumberController.text = data['account_number'] ?? '';
      _ifscCodeController.text = data['ifsc_code'] ?? '';
      _accountHolderController.text = data['account_holder_name'] ?? '';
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
      'bank_name': _bankNameController.text.trim(),
      'account_number': _accountNumberController.text.trim(),
      'ifsc_code': _ifscCodeController.text.trim().toUpperCase(),
      'account_holder_name': _accountHolderController.text.trim(),
    };
    
    final success = await provider.saveBankDetails(widget.employeeId, data);
    
    if (!mounted) return;
    setState(() => _isSaving = false);
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text('Bank Details Saved', style: GoogleFonts.outfit(color: Colors.white)),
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
      appBar: AppBar(title: const Text('Salary Account Details')),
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
                        const Icon(Icons.account_balance_rounded, color: Colors.white, size: 40),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Payroll Bank Account', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                              const SizedBox(height: 4),
                              Text('These details will be used for monthly salary processing.', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  Text('BANK INFORMATION', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: ext.textTertiary, letterSpacing: 1)),
                  const SizedBox(height: 16),
                  
                  TextFormField(
                    controller: _accountHolderController,
                    style: GoogleFonts.outfit(fontSize: 15, color: ext.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Account Holder Name',
                      prefixIcon: const Icon(Icons.person_outline, size: 20),
                      filled: true,
                      fillColor: ext.surface,
                    ),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  TextFormField(
                    controller: _bankNameController,
                    style: GoogleFonts.outfit(fontSize: 15, color: ext.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Bank Name',
                      prefixIcon: const Icon(Icons.business_outlined, size: 20),
                      filled: true,
                      fillColor: ext.surface,
                    ),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  TextFormField(
                    controller: _accountNumberController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.outfit(fontSize: 15, letterSpacing: 1, color: ext.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Account Number',
                      prefixIcon: const Icon(Icons.numbers_rounded, size: 20),
                      filled: true,
                      fillColor: ext.surface,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (v.length < 8) return 'Invalid Account Number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  TextFormField(
                    controller: _ifscCodeController,
                    textCapitalization: TextCapitalization.characters,
                    style: GoogleFonts.outfit(fontSize: 15, letterSpacing: 1, color: ext.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'IFSC Code',
                      prefixIcon: const Icon(Icons.qr_code_rounded, size: 20),
                      filled: true,
                      fillColor: ext.surface,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (v.length != 11) return 'IFSC Code must be 11 characters';
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 40),
                  
                  if (_bankData != null && _bankData!['is_verified'] == true)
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
                          Expanded(child: Text('This bank account has been verified successfully (Penny Drop Test Passed).', style: GoogleFonts.outfit(color: ext.success, fontWeight: FontWeight.w600))),
                        ],
                      ),
                    )
                  else
                    GradientButton(
                      label: 'Save Bank Details',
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
