import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/employee_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/leave_provider.dart';

class HRDashboardScreen extends StatefulWidget {
  const HRDashboardScreen({super.key});

  @override
  State<HRDashboardScreen> createState() => _HRDashboardScreenState();
}

class _HRDashboardScreenState extends State<HRDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
      Provider.of<LeaveProvider>(context, listen: false).fetchApprovals();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final auth = Provider.of<AuthProvider>(context);
    final emp = Provider.of<EmployeeProvider>(context);
    final leaveProvider = Provider.of<LeaveProvider>(context);
    final pendingLeaves = leaveProvider.approvalRequests.where((r) => r.status == 'PENDING').length;

    return Scaffold(
      drawer: _HRDrawer(),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160, pinned: true,
            backgroundColor: ext.primaryDark,
            leading: Builder(builder: (ctx) => IconButton(icon: const Icon(Icons.menu_rounded, color: Colors.white), onPressed: () => Scaffold.of(ctx).openDrawer())),
            actions: [
              IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.white), onPressed: () => Navigator.of(context).pushNamed(AppRoutes.notifications)),
              const SizedBox(width: 8),
              Padding(padding: const EdgeInsets.only(right: 12), child: UserAvatar(name: auth.user?.email ?? 'HR', size: 36)),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ext.primaryDark, ext.primary])),
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('Manager Hub', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text('Overseeing ${auth.user?.companyId} Operations', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _statSection(emp.employees.length, pendingLeaves, ext),
                  const SizedBox(height: 24),
                  
                  const SectionHeader(title: 'Recruitment & Onboarding'),
                  const SizedBox(height: 12),
                  _recruitmentCard(context, ext),
                  const SizedBox(height: 24),

                  const SectionHeader(title: 'Management Tasks'),
                  const SizedBox(height: 12),
                  _managementGrid(context, ext),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SectionHeader(title: 'Staff Directory'),
                      TextButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.employeeList), child: const Text('View All')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (emp.employees.isEmpty)
                    _emptyState('No active employees found.', ext)
                  else
                    ...emp.employees.take(4).map((e) => _HRStaffTile(emp: e)),
                  const SizedBox(height: 24),

                  const SectionHeader(title: 'Pending Leave Requests'),
                  const SizedBox(height: 12),
                  _pendingRequests(context, leaveProvider, ext),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statSection(int total, int pendingLeaves, AppThemeExtension ext) {
    return Row(
      children: [
        _kpi('Total Staff', total.toString(), ext.primary, ext),
        const SizedBox(width: 12),
        _kpi('Attendance', '92%', ext.success, ext), // Mock attendance
        const SizedBox(width: 12),
        _kpi('Leave Req', pendingLeaves.toString(), ext.warning, ext),
      ],
    );
  }

  Widget _kpi(String label, String val, Color c, AppThemeExtension ext) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
      child: Column(children: [
        Text(val, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: c)),
        Text(label, style: GoogleFonts.outfit(fontSize: 10, color: ext.textTertiary)),
      ]),
    ),
  );

  Widget _recruitmentCard(BuildContext ctx, AppThemeExtension ext) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(gradient: ext.primaryGradient, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      const Icon(Icons.person_search_rounded, color: Colors.white, size: 40),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Add New Talent', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700)),
        Text('Quickly onboard new joiners to the system', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12)),
      ])),
      ElevatedButton(onPressed: () => Navigator.pushNamed(ctx, AppRoutes.addEmployee), 
          style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: ext.primary), child: const Text('Add')),
    ]),
  );

  Widget _managementGrid(BuildContext context, AppThemeExtension ext) {
    final tools = [
      _Tool(Icons.badge_rounded, 'Directory', AppRoutes.employeeList, ext.info),
      _Tool(Icons.fact_check_rounded, 'Approvals', AppRoutes.leave, ext.success),
      _Tool(Icons.receipt_rounded, 'Payroll', AppRoutes.payroll, ext.warning),
      _Tool(Icons.business_outlined, 'Organization', AppRoutes.ruleEngine, ext.primary),
      _Tool(Icons.analytics_rounded, 'Analytics', AppRoutes.reports, ext.accent),
    ];
    return GridView.count(
      crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.8,
      children: tools.map((t) => _toolBtn(context, t, ext)).toList(),
    );
  }

  Widget _toolBtn(BuildContext ctx, _Tool t, AppThemeExtension ext) => Column(children: [
    GestureDetector(onTap: () => Navigator.pushNamed(ctx, t.route),
        child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: t.c.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(t.i, color: t.c, size: 24))),
    const SizedBox(height: 6),
    Text(t.label, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w600, color: ext.textSecondary)),
  ]);

  Widget _pendingRequests(BuildContext ctx, LeaveProvider leaveProvider, AppThemeExtension ext) {
    final pendingReqs = leaveProvider.approvalRequests.where((r) => r.status == 'PENDING').take(3).toList();
    
    if (pendingReqs.isEmpty) {
      return _emptyState('No pending leave requests.', ext);
    }
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
      child: Column(
        children: pendingReqs.asMap().entries.map((entry) {
          final idx = entry.key;
          final r = entry.value;
          final dateStr = DateFormat('MMM d, yyyy').format(r.fromDate);
          return Column(
            children: [
              _requestTile('Emp #${r.employeeId}', r.leaveTypeName ?? 'Leave', dateStr, ext.warning, ext),
              if (idx < pendingReqs.length - 1) const Divider(height: 24),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _requestTile(String name, String type, String status, Color c, AppThemeExtension ext) => Row(children: [
    UserAvatar(name: name, size: 32),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(name, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
      Text(type, style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
    ])),
    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
        child: Text(status, style: GoogleFonts.outfit(color: c, fontSize: 10, fontWeight: FontWeight.bold))),
  ]);

  Widget _emptyState(String m, AppThemeExtension ext) => Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(m, style: GoogleFonts.outfit(fontSize: 12, color: ext.textTertiary))));
}

class _HRStaffTile extends StatelessWidget {
  final dynamic emp;
  const _HRStaffTile({required this.emp});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
      child: Row(
        children: [
          UserAvatar(name: emp.fullName, size: 36),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(emp.fullName, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
            Text('${emp.designation?.name ?? 'Staff'} · ${emp.department?.name ?? 'Office'}', style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
          ])),
          Icon(Icons.arrow_forward_ios_rounded, size: 12, color: ext.textTertiary),
        ],
      ),
    );
  }
}

class _Tool {
  final IconData i;
  final String label, route;
  final Color c;
  _Tool(this.i, this.label, this.route, this.c);
}

class _HRDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Drawer(
      backgroundColor: ext.surface,
      child: Column(children: [
        DrawerHeader(decoration: BoxDecoration(gradient: ext.primaryGradient), child: const Center(child: Icon(Icons.corporate_fare_rounded, color: Colors.white, size: 48))),
        ListTile(
          leading: Icon(Icons.logout_rounded, color: ext.error),
          title: Text('Sign Out', style: GoogleFonts.outfit(color: ext.textPrimary)),
          onTap: () async {
            final auth = Provider.of<AuthProvider>(context, listen: false);
            await auth.logout();
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            }
          },
        ),
      ]),
    );
  }
}
