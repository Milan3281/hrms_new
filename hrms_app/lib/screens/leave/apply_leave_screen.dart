import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/leave_provider.dart';

class ApplyLeaveScreen extends StatefulWidget {
  const ApplyLeaveScreen({super.key});

  @override
  State<ApplyLeaveScreen> createState() => _ApplyLeaveScreenState();
}

class _ApplyLeaveScreenState extends State<ApplyLeaveScreen> {
  String? _selectedType;
  DateTime? _fromDate;
  DateTime? _toDate;
  final _reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LeaveProvider>(context, listen: false).fetchLeaveTypes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Apply for Leave')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Leave balance summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ext.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ext.primary.withOpacity(0.15)),
              ),
              child: Row(
                children: [
                  Expanded(child: _balanceItem('CL', '9 days', ext.primary, ext)),
                  Expanded(child: _balanceItem('EL', '14 days', ext.success, ext)),
                  Expanded(child: _balanceItem('SL', '7 days', ext.warning, ext)),
                  Expanded(child: _balanceItem('CO', '2 days', ext.accent, ext)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _formLabel('Leave Type *', ext),
            const SizedBox(height: 8),
            Consumer<LeaveProvider>(
              builder: (ctx, leaveProv, _) {
                final types = leaveProv.leaveTypes;
                if (types.isEmpty) {
                  return const LinearProgressIndicator();
                }
                
                // Ensure selected type is in the list
                final selectedTypeName = types.any((t) => t['name'] == _selectedType) 
                    ? _selectedType 
                    : (types.isNotEmpty ? types.first['name'] as String? : null);
                    
                // Use a local variable to update dropdown without extra setState if it just loaded
                if (_selectedType == null && selectedTypeName != null) {
                  _selectedType = selectedTypeName;
                }

                return DropdownButtonFormField<String>(
                  value: selectedTypeName,
                  items: types
                      .map((t) => DropdownMenuItem<String>(
                            value: t['name'] as String,
                            child: Text(t['name'] as String),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedType = v),
                  dropdownColor: ext.surface,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.event_note_outlined, color: ext.primary),
                    filled: true,
                    fillColor: ext.surface,
                  ),
                  style: GoogleFonts.outfit(
                      fontSize: 14, color: ext.textPrimary),
                );
              }
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _formLabel('From Date *', ext),
                      const SizedBox(height: 8),
                      _datePickerField(
                        _fromDate?.toString().split(' ').first ?? 'Select Date',
                        ext,
                        () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (d != null) setState(() => _fromDate = d);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _formLabel('To Date *', ext),
                      const SizedBox(height: 8),
                      _datePickerField(
                        _toDate?.toString().split(' ').first ?? 'Select Date',
                        ext,
                        () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: _fromDate ?? DateTime.now(),
                            firstDate: _fromDate ?? DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (d != null) setState(() => _toDate = d);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Duration display
            if (_fromDate != null && _toDate != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ext.info.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ext.info.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: ext.info, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Duration: ${_toDate!.difference(_fromDate!).inDays + 1} working day(s)',
                      style: GoogleFonts.outfit(
                          fontSize: 13, color: ext.info),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),



            _formLabel('Reason *', ext),
            const SizedBox(height: 8),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              style: TextStyle(color: ext.textPrimary),
              decoration: InputDecoration(
                hintText: 'Please describe your reason for leave...',
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(bottom: 50),
                  child: Icon(Icons.edit_note_outlined, color: ext.primary),
                ),
                filled: true,
                fillColor: ext.surface,
              ),
            ),
            const SizedBox(height: 16),

            // Attachment
            _formLabel('Attachment (Optional)', ext),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ext.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: ext.primary.withOpacity(0.2),
                      style: BorderStyle.solid),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.attach_file_rounded,
                        color: ext.primary, size: 20),
                    const SizedBox(width: 8),
                    Text('Upload Medical Certificate / Document',
                        style: GoogleFonts.outfit(
                            fontSize: 13, color: ext.primary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Approval chain
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ext.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ext.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Approval Chain',
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: ext.textPrimary)),
                  const SizedBox(height: 10),
                  _approvalStep('Level 1', 'Ravi Sharma (Manager)', true, ext),
                  _approvalStep('Level 2', 'HR Manager', false, ext),
                ],
              ),
            ),
            const SizedBox(height: 24),

            GradientButton(
              label: 'Submit Leave Request',
              width: double.infinity,
              icon: Icons.send_rounded,
              onPressed: () async {
                if (_fromDate == null || _toDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select From and To dates')));
                  return;
                }
                
                if (_selectedType == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a leave type')));
                  return;
                }
                
                final authProv = Provider.of<AuthProvider>(context, listen: false);
                final leaveProv = Provider.of<LeaveProvider>(context, listen: false);
                
                // Find ID from name
                final typeData = leaveProv.leaveTypes.firstWhere(
                  (t) => t['name'] == _selectedType, 
                  orElse: () => {'id': 1}
                );
                final typeId = typeData['id'] as int;
                
                final payload = {
                  'employeeId': authProv.user?.employeeId ?? 0,
                  'leaveTypeId': typeId,
                  'fromDate': _fromDate!.toIso8601String().split('T')[0],
                  'toDate': _toDate!.toIso8601String().split('T')[0],
                  'reason': _reasonController.text,
                };
                
                final success = await leaveProv.applyLeave(payload);
                if (!mounted) return;
                
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Leave applied successfully')));
                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to apply leave')));
                }
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _balanceItem(String code, String days, Color color, AppThemeExtension ext) {
    return Column(
      children: [
        Text(days,
            style: GoogleFonts.outfit(
                fontSize: 14, fontWeight: FontWeight.w700, color: color)),
        Text(code,
            style: GoogleFonts.outfit(
                fontSize: 10, color: ext.textTertiary)),
      ],
    );
  }

  Widget _formLabel(String label, AppThemeExtension ext) {
    return Text(
      label,
      style: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: ext.textSecondary),
    );
  }

  Widget _datePickerField(String value, AppThemeExtension ext, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: ext.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ext.border),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 16, color: ext.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(value,
                  style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: value == 'Select Date'
                          ? ext.textTertiary
                          : ext.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _approvalStep(String level, String approver, bool isFirst, AppThemeExtension ext) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: ext.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: ext.primary.withOpacity(0.3)),
                ),
                child: Center(
                  child: Icon(Icons.person_outline,
                      size: 14, color: ext.primary),
                ),
              ),
              if (!isFirst)
                Container(
                  width: 1,
                  height: 20,
                  color: ext.primary.withOpacity(0.2),
                ),
            ],
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(level,
                  style: GoogleFonts.outfit(
                      fontSize: 10, color: ext.textTertiary)),
              Text(approver,
                  style: GoogleFonts.outfit(
                      fontSize: 13, color: ext.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }
}
