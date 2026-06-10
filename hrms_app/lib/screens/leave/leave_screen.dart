import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/leave_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/leave.dart';
import '../../services/api_service.dart';

class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Leave Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.teamCalendar),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: ext.primary,
          unselectedLabelColor: ext.textSecondary,
          indicatorColor: ext.primary,
          labelStyle: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Balance'),
            Tab(text: 'My Requests'),
            Tab(text: 'Approvals'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.applyLeave),
        backgroundColor: ext.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Apply Leave',
            style: GoogleFonts.outfit(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          _BalanceTab(),
          _RequestsTab(),
          _ApprovalsTab(),
        ],
      ),
    );
  }
}

class _BalanceTab extends StatefulWidget {
  const _BalanceTab();

  @override
  State<_BalanceTab> createState() => _BalanceTabState();
}

class _BalanceTabState extends State<_BalanceTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.user != null) {
        Provider.of<LeaveProvider>(context, listen: false).fetchMyData(auth.user!.employeeId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Consumer<LeaveProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final balances = provider.balances;
        final totalBalance = balances.fold<double>(0, (sum, b) => sum + b.remaining);
        final usedYtd = balances.fold<double>(0, (sum, b) => sum + b.availed);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Year selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: ext.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ext.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.chevron_left, color: ext.textSecondary),
                    Text('Year ${DateTime.now().year}',
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w600,
                            color: ext.textPrimary)),
                    Icon(Icons.chevron_right, color: ext.textSecondary),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Summary banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: ext.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _summaryItem('Total Entitled', '${balances.fold<double>(0, (sum, b) => sum + b.entitled)} days', Colors.white),
                    ),
                    Container(
                        width: 1, height: 40, color: Colors.white24),
                    Expanded(
                      child: _summaryItem('Used YTD', '${usedYtd.toStringAsFixed(1)} days', Colors.white),
                    ),
                    Container(
                        width: 1, height: 40, color: Colors.white24),
                    Expanded(
                      child: _summaryItem('Remaining', '${totalBalance.toStringAsFixed(1)} days', Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const SectionHeader(title: 'Leave Type Breakdown'),
              const SizedBox(height: 12),
              if (balances.isEmpty)
                const Center(child: Text('No leave balances found'))
              else
                ...balances.map((b) => _LeaveBalanceCard(balance: b, ext: ext)),

              const SizedBox(height: 20),
              // AI suggestion
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ext.accent.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: ext.accent.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline,
                        color: ext.accent, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'AI Tip: You have ${totalBalance.toStringAsFixed(1)} days remaining. Consider planning your annual vacation for better approval odds.',
                        style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: ext.accent,
                            height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color)),
        const SizedBox(height: 2),
        Text(label,
            style: GoogleFonts.outfit(fontSize: 11, color: color.withOpacity(0.7))),
      ],
    );
  }
}

class _LeaveBalanceCard extends StatelessWidget {
  final LeaveBalance balance;
  final AppThemeExtension ext;
  const _LeaveBalanceCard({required this.balance, required this.ext});

  @override
  Widget build(BuildContext context) {
    final color = balance.code == 'CL' ? ext.primary :
                  balance.code == 'EL' ? ext.success :
                  balance.code == 'SL' ? ext.warning : ext.accent;

    final pct = balance.entitled > 0 ? balance.availed / (balance.entitled + balance.carryForward) : 0.0;
    final remaining = balance.remaining;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ext.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(balance.code,
                      style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: color)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(balance.typeName,
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: ext.textPrimary)),
              ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: remaining.toStringAsFixed(1),
                      style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: color),
                    ),
                    TextSpan(
                      text: '/${(balance.entitled + balance.carryForward).toStringAsFixed(1)}',
                      style: GoogleFonts.outfit(
                          fontSize: 13, color: ext.textTertiary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct.clamp(0.0, 1.0),
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Used: ${balance.availed} days',
                  style: GoogleFonts.outfit(
                      fontSize: 11, color: ext.textTertiary)),
              Text('Available: ${remaining.toStringAsFixed(1)} days',
                  style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: color,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}

// Requests Tab
class _RequestsTab extends StatelessWidget {
  const _RequestsTab();

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Consumer<LeaveProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final requests = provider.myRequests;

        if (requests.isEmpty) {
          return const Center(child: Text('No leave requests found'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: requests.map((r) => _LeaveReqCard(req: r, ext: ext)).toList(),
        );
      },
    );
  }
}

class _LeaveReqCard extends StatelessWidget {
  final LeaveRequest req;
  final AppThemeExtension ext;
  const _LeaveReqCard({required this.req, required this.ext});

  @override
  Widget build(BuildContext context) {
    StatusType st;
    switch (req.status.toLowerCase()) {
      case 'approved':
        st = StatusType.success;
        break;
      case 'rejected':
        st = StatusType.error;
        break;
      default:
        st = StatusType.warning;
    }

    final dateRange = '${DateFormat('MMM d').format(req.fromDate)} – ${DateFormat('MMM d').format(req.toDate)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ext.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(req.leaveTypeName ?? 'Leave',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: ext.textPrimary)),
              StatusBadge(label: req.status.toUpperCase(), type: st),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  size: 13, color: ext.textTertiary),
              const SizedBox(width: 4),
              Text(dateRange,
                  style: GoogleFonts.outfit(
                      fontSize: 12, color: ext.textSecondary)),
              const SizedBox(width: 12),
              Icon(Icons.access_time, size: 13, color: ext.textTertiary),
              const SizedBox(width: 4),
              Text('${req.totalDays} days',
                  style: GoogleFonts.outfit(
                      fontSize: 12, color: ext.textSecondary)),
            ],
          ),
          const SizedBox(height: 6),
          Text('Reason: ${req.reason ?? 'N/A'}',
              style: GoogleFonts.outfit(
                  fontSize: 12, color: ext.textSecondary)),
        ],
      ),
    );
  }
}

class _ApprovalsTab extends StatefulWidget {
  const _ApprovalsTab();

  @override
  State<_ApprovalsTab> createState() => _ApprovalsTabState();
}

class _ApprovalsTabState extends State<_ApprovalsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LeaveProvider>(context, listen: false).fetchApprovals();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Consumer<LeaveProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        
        final pending = provider.approvalRequests.where((r) => r.status.toLowerCase() == 'pending').toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ext.warning.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ext.warning.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.pending_actions_outlined,
                      color: ext.warning, size: 18),
                  const SizedBox(width: 8),
                  Text('${pending.length} leave requests pending your approval',
                      style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: ext.warning,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...pending.map((p) => _PendingApprovalCard(request: p, ext: ext)),
          ],
        );
      },
    );
  }
}

class _PendingApprovalCard extends StatelessWidget {
  final LeaveRequest request;
  final AppThemeExtension ext;
  const _PendingApprovalCard({required this.request, required this.ext});

  @override
  Widget build(BuildContext context) {
    final dateRange = '${DateFormat('MMM d').format(request.fromDate)} – ${DateFormat('MMM d').format(request.toDate)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ext.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(name: 'Employee', size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Staff Member',
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: ext.textPrimary)),
                    Text('${request.leaveTypeName} | $dateRange | ${request.totalDays} days',
                        style: GoogleFonts.outfit(
                            fontSize: 12, color: ext.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final leaveProv = Provider.of<LeaveProvider>(context, listen: false);
                    final success = await leaveProv.approveLeave(request.id, 'Approved by Management');
                    if (success) leaveProv.fetchApprovals();
                  },
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: const Text('Approve'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ext.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final reasonCtrl = TextEditingController();
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: ext.surface,
                        title: Text('Reject Leave', style: TextStyle(color: ext.textPrimary)),
                        content: TextField(
                          controller: reasonCtrl,
                          decoration: InputDecoration(
                            labelText: 'Reason for rejection',
                            labelStyle: TextStyle(color: ext.textSecondary),
                          ),
                          style: TextStyle(color: ext.textPrimary),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: ext.error, foregroundColor: Colors.white),
                            onPressed: () => Navigator.pop(ctx, true), 
                            child: const Text('Reject')
                          ),
                        ],
                      )
                    );
                    if (confirm == true && context.mounted) {
                      final leaveProv = Provider.of<LeaveProvider>(context, listen: false);
                      final success = await leaveProv.rejectLeave(request.id, reasonCtrl.text);
                      if (success) leaveProv.fetchApprovals();
                    }
                  },
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Reject'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ext.error,
                    side: BorderSide(color: ext.error),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
