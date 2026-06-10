import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/payroll_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/employee_provider.dart';
import '../../models/payroll.dart';
import '../../services/api_service.dart';

class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _showRunPayrollDialog(BuildContext context, AppThemeExtension ext) {
    final empProvider = Provider.of<EmployeeProvider>(context, listen: false);
    final month = DateTime.now().month;
    final year = DateTime.now().year;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ext.surface,
        title: Text('Run Company Payroll', style: TextStyle(color: ext.textPrimary)),
        content: Text('Execute payroll processing for all active employees for ${DateFormat('MMMM yyyy').format(DateTime.now())}?', style: TextStyle(color: ext.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              // Note: In real app, we'd have a 'Run All' endpoint or iterate.
              // Based on Postman, it takes employeeId.
              bool allSuccess = true;
              for (var emp in empProvider.employees) {
                final success = await ApiService().runPayroll(emp.id, month, year);
                if (!success) allSuccess = false;
              }
              if (mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(allSuccess ? 'Payroll executed for all staff' : 'Some payroll tasks failed')),
                );
              }
            },
            child: const Text('Execute'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isAdmin = auth.user?.isAdmin ?? false;
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Payroll & Salary'),
        actions: [
          if (isAdmin)
            IconButton(
              icon: Icon(Icons.play_circle_fill_rounded, color: ext.success), 
              onPressed: () => _showRunPayrollDialog(context, ext),
              tooltip: 'Run Company Payroll',
            ),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: ext.primary,
          unselectedLabelColor: ext.textSecondary,
          indicatorColor: ext.primary,
          labelStyle:
              GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Payslips'),
            Tab(text: 'Salary Details'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          _PayslipsTab(),
          _SalaryDetailsTab(),
        ],
      ),
    );
  }
}

class _PayslipsTab extends StatefulWidget {
  const _PayslipsTab();

  @override
  State<_PayslipsTab> createState() => _PayslipsTabState();
}

class _PayslipsTabState extends State<_PayslipsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.user != null) {
        final now = DateTime.now();
        final provider = Provider.of<PayrollProvider>(context, listen: false);
        provider.fetchEmployeePayroll(auth.user!.employeeId, now.month, now.year);
        provider.fetchPayslipHistory(auth.user!.employeeId, 6);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Consumer<PayrollProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final current = provider.currentRecord;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current month highlight
              if (current != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF059669), Color(0xFF10B981)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: ext.success.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${DateFormat('MMMM yyyy').format(DateTime(current.year, current.month))} Payroll',
                              style: GoogleFonts.outfit(
                                  color: Colors.white70, fontSize: 13)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(current.status.toUpperCase(),
                                style: GoogleFonts.outfit(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('₹${NumberFormat('#,##,###').format(current.netSalary)}',
                          style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Net pay | Disbursed status: ${current.status}',
                          style: GoogleFonts.outfit(
                              color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _payCard('Gross', '₹${NumberFormat('#,##,###').format(current.grossEarnings)}', Colors.white),
                          const SizedBox(width: 8),
                          _payCard('Deductions', '₹${NumberFormat('#,##,###').format(current.totalDeductions)}', Colors.white),
                          const SizedBox(width: 8),
                          _payCard('Net', '₹${NumberFormat('#,##,###').format(current.netSalary)}', Colors.white),
                        ],
                      ),
                    ],
                  ),
                )
              else
                const Center(child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text('No payroll record for this month'),
                )),

              const SizedBox(height: 20),

              const SectionHeader(title: 'Payslip History'),
              const SizedBox(height: 12),
              if (provider.payslipHistory.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(20.0), child: Text('No payslip history')))
              else
                ...provider.payslipHistory.map((p) => GestureDetector(
                      onTap: () => Navigator.of(context)
                          .pushNamed(AppRoutes.payslip, arguments: p),
                      child: _PayrollRecordCard(record: p, ext: ext),
                    )).toList(),
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }

  Widget _payCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value,
                style: GoogleFonts.outfit(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
            Text(label,
                style:
                    GoogleFonts.outfit(color: Colors.white60, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _PayrollRecordCard extends StatelessWidget {
  final PayrollRecord record;
  final AppThemeExtension ext;
  const _PayrollRecordCard({required this.record, required this.ext});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ext.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ext.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.receipt_long_outlined,
                color: ext.success, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${DateFormat('MMM').format(DateTime(record.year, record.month))} ${record.year}',
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: ext.textPrimary)),
                Text(
                    'Net: ₹${record.netSalary.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (m) => "${m[1]},")}',
                    style: GoogleFonts.outfit(
                        fontSize: 12, color: ext.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(label: record.status.toUpperCase(), type: record.status == 'processed' ? StatusType.success : StatusType.warning),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.download_outlined,
                      size: 14, color: ext.primary),
                  const SizedBox(width: 4),
                  Text('Download',
                      style: GoogleFonts.outfit(
                          fontSize: 11,
                          color: ext.primary,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Detailed Payslip Screen
class PayslipDetailScreen extends StatelessWidget {
  const PayslipDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final payslip = ModalRoute.of(context)?.settings.arguments as PayrollRecord?;

    if (payslip == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Payslip Detail')),
        body: const Center(child: Text('No payslip data found.')),
      );
    }

    String formatCurrency(double amount) {
      return '₹${NumberFormat('#,##,###.##').format(amount)}';
    }

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Payslip Detail'),
        actions: [
          IconButton(
              icon: const Icon(Icons.download_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.share_outlined), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('HRMS Pro Technology',
                              style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700)),
                          Text('Payslip Details: ${DateFormat('MMMM yyyy').format(DateTime(payslip.year, payslip.month))}',
                              style: GoogleFonts.outfit(
                                  color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                      const Icon(Icons.receipt_long,
                          color: Colors.white30, size: 36),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const UserAvatar(
                          name: 'User', size: 44),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Employee ID: ${payslip.employeeId}',
                              style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                          Text('Status: ${payslip.status.toUpperCase()}',
                              style: GoogleFonts.outfit(
                                  color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Earnings
            _sectionCard(
              title: 'Earnings',
              ext: ext,
              child: Column(
                children: [
                  _salaryRow('Basic Salary', formatCurrency(payslip.basicSalary), false, ext),
                  _salaryRow('HRA', formatCurrency(payslip.hra), false, ext),
                  Divider(color: ext.border),
                  _salaryRow('Gross Earnings', formatCurrency(payslip.grossEarnings), true, ext),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Deductions
            _sectionCard(
              title: 'Deductions',
              ext: ext,
              child: Column(
                children: [
                  _salaryRow('PF', formatCurrency(payslip.pfDeduction), false, ext),
                  _salaryRow('TDS', formatCurrency(payslip.tdsDeduction), false, ext),
                  Divider(color: ext.border),
                  _salaryRow('Total Deductions', formatCurrency(payslip.totalDeductions), true, ext, isRed: true),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Net pay
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: ext.success.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: ext.success.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('NET PAY',
                          style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: ext.success)),
                      const SizedBox(height: 4),
                      Text(formatCurrency(payslip.netSalary),
                          style: GoogleFonts.outfit(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: ext.success)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget child, required AppThemeExtension ext}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ext.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ext.textPrimary)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _salaryRow(String label, String amount, bool bold, AppThemeExtension ext,
      {bool isRed = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: bold ? 14 : 13,
                  fontWeight:
                      bold ? FontWeight.w700 : FontWeight.w400,
                  color: bold
                      ? ext.textPrimary
                      : ext.textSecondary)),
          Text(amount,
              style: GoogleFonts.outfit(
                  fontSize: bold ? 14 : 13,
                  fontWeight:
                      bold ? FontWeight.w700 : FontWeight.w500,
                  color: bold
                      ? (isRed ? ext.error : ext.textPrimary)
                      : ext.textPrimary)),
        ],
      ),
    );
  }
}

// Salary Details Tab
class _SalaryDetailsTab extends StatelessWidget {
  const _SalaryDetailsTab();

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    
    return Consumer<PayrollProvider>(
      builder: (context, provider, _) {
        final current = provider.currentRecord;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // CTC banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: ext.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Annual CTC (Approx)',
                        style: GoogleFonts.outfit(
                            color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(current != null ? '₹${NumberFormat('#,##,###').format(current.basicSalary * 12)}' : 'N/A',
                        style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        );
      }
    );
  }
}
