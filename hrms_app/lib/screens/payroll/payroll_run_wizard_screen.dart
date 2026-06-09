import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class PayrollRunWizardScreen extends StatefulWidget {
  const PayrollRunWizardScreen({super.key});
  @override
  State<PayrollRunWizardScreen> createState() => _PayrollRunWizardScreenState();
}

class _PayrollRunWizardScreenState extends State<PayrollRunWizardScreen> {
  int _step = 0;
  final _steps = ['Select Period', 'Review Attendance', 'Calculate', 'Verify', 'Approve & Disburse'];

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Payroll Run Wizard')),
      body: Column(children: [
        // Stepper
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Row(children: List.generate(_steps.length, (i) {
              final done = i < _step; final cur = i == _step;
              return Expanded(child: Row(children: [
                Column(children: [
                  Container(width: 28, height: 28,
                      decoration: BoxDecoration(color: done ? ext.success : cur ? ext.primary : ext.surfaceVariant, shape: BoxShape.circle),
                      child: Center(child: done
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                          : Text('${i + 1}', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: cur ? Colors.white : ext.textTertiary)))),
                  const SizedBox(height: 4),
                  SizedBox(width: 60, child: Text(_steps[i], textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(fontSize: 9, color: cur ? ext.primary : ext.textTertiary, fontWeight: cur ? FontWeight.w700 : FontWeight.w400))),
                ]),
                if (i < _steps.length - 1) Expanded(child: Container(height: 2, color: done ? ext.success : ext.border, margin: const EdgeInsets.only(bottom: 20))),
              ]));
            })),
          ]),
        ),

        Expanded(child: _buildStepContent(ext)),

        // Nav buttons
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            if (_step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => _step--), child: const Text('Back'))),
            if (_step > 0) const SizedBox(width: 12),
            Expanded(flex: 2, child: ElevatedButton(
              onPressed: () { if (_step < _steps.length - 1) setState(() => _step++); else Navigator.pop(context); },
              child: Text(_step == _steps.length - 1 ? '🚀 Disburse Salaries' : 'Continue →'),
            )),
          ]),
        ),
      ]),
    );
  }

  Widget _buildStepContent(AppThemeExtension ext) {
    switch (_step) {
      case 0: return _payrollStep0(ext);
      case 1: return _payrollStep1(ext);
      case 2: return _payrollStep2(ext);
      case 3: return _payrollStep3(ext);
      default: return _payrollStep4(ext);
    }
  }

  Widget _payrollStep0(AppThemeExtension ext) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
    DropdownButtonFormField<String>(value: 'May 2026',
        items: ['May 2026', 'April 2026'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
        dropdownColor: ext.surface,
        onChanged: (_) {}, decoration: InputDecoration(labelText: 'Payroll Period', prefixIcon: Icon(Icons.calendar_month_outlined, color: ext.primary))),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(value: 'All Employees',
        items: ['All Employees', 'Permanent Only', 'Contract Only'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
        dropdownColor: ext.surface,
        onChanged: (_) {}, decoration: InputDecoration(labelText: 'Employee Scope', prefixIcon: Icon(Icons.people_outline, color: ext.primary))),
    const SizedBox(height: 16),
    _infoCard('4,528 employees will be included in this payroll run.', ext.primary, ext),
  ]));

  Widget _payrollStep1(AppThemeExtension ext) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
    _summaryRow('Total Working Days', '22', ext),
    _summaryRow('Avg Days Worked', '21.2', ext),
    _summaryRow('Employees with LOP', '34', ext),
    _summaryRow('Pending Regularizations', '12', ext),
    const SizedBox(height: 12),
    _infoCard('12 attendance regularizations are pending. Resolve or proceed with current data.', ext.warning, ext),
    const SizedBox(height: 12),
    OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.download_outlined), label: const Text('Export Attendance Summary'),
        style: OutlinedButton.styleFrom(foregroundColor: ext.primary, minimumSize: const Size(double.infinity, 44))),
  ]));

  Widget _payrollStep2(AppThemeExtension ext) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
    _infoCard('Calculating earnings for 4,528 employees using Rule Engine...', ext.primary, ext),
    const SizedBox(height: 16),
    _summaryRow('Total Gross', '₹4,08,34,500', ext),
    _summaryRow('Total PF', '₹23,50,140', ext),
    _summaryRow('Total ESI', '₹5,82,220', ext),
    _summaryRow('Total TDS', '₹38,72,000', ext),
    _summaryRow('Total Net Pay', '₹3,40,30,140', ext),
    const SizedBox(height: 12),
    Container(padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: ext.error.withOpacity(0.07), borderRadius: BorderRadius.circular(10), border: Border.all(color: ext.error.withOpacity(0.2))),
        child: Row(children: [
          Icon(Icons.warning_amber_rounded, color: ext.error, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text('3 anomalies detected — salary variance > 20% for EMP0042, EMP0055, EMP0091.',
              style: GoogleFonts.outfit(fontSize: 12, color: ext.error))),
          TextButton(onPressed: () {}, child: Text('Review', style: GoogleFonts.outfit(color: ext.error, fontSize: 12, fontWeight: FontWeight.w700))),
        ])),
  ]));

  Widget _payrollStep3(AppThemeExtension ext) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
    _infoCard('Please verify the payroll summary before approval. This action is irreversible.', ext.warning, ext),
    const SizedBox(height: 12),
    Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
        child: Column(children: [
          _summaryRow('Period', 'May 2026', ext),
          _summaryRow('Employees', '4,528', ext),
          _summaryRow('Gross Payroll', '₹4,08,34,500', ext),
          _summaryRow('Net Payroll', '₹3,40,30,140', ext),
          _summaryRow('Bank File', 'NEFT format · Ready', ext),
          _summaryRow('Payslips', '4,528 PDFs · Signed', ext),
        ])),
    const SizedBox(height: 12),
    Row(children: [
      Icon(Icons.verified_user_outlined, color: ext.success, size: 16),
      const SizedBox(width: 8),
      Text('Verified by Meena Iyer (HR Manager)', style: GoogleFonts.outfit(fontSize: 12, color: ext.success)),
    ]),
  ]));

  Widget _payrollStep4(AppThemeExtension ext) => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: ext.success.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(Icons.check_circle_rounded, color: ext.success, size: 64)),
      const SizedBox(height: 20),
      Text('Payroll Disbursed! 🎉', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: ext.textPrimary)),
      const SizedBox(height: 8),
      Text('May 2026 payroll for 4,528 employees has been processed and bank transfer file submitted.',
          textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 14, color: ext.textSecondary, height: 1.5)),
      const SizedBox(height: 24),
      _summaryRow('Total Disbursed', '₹3,40,30,140', ext),
      _summaryRow('Payslips Sent', '4,528 emails', ext),
      _summaryRow('Bank File', 'NEFT submitted', ext),
    ]),
  ));

  Widget _summaryRow(String label, String value, AppThemeExtension ext) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Text(label, style: GoogleFonts.outfit(fontSize: 13, color: ext.textSecondary)),
      const Spacer(),
      Text(value, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: ext.textPrimary)),
    ]),
  );

  Widget _infoCard(String msg, Color color, AppThemeExtension ext) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: color.withOpacity(0.07), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.2))),
    child: Row(children: [
      Icon(Icons.info_outline, color: color, size: 16),
      const SizedBox(width: 8),
      Expanded(child: Text(msg, style: GoogleFonts.outfit(fontSize: 12, color: color, height: 1.4))),
    ]),
  );
}
