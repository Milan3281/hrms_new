import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/organization_provider.dart';
import '../../providers/employee_provider.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  State<SuperAdminDashboardScreen> createState() => _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrganizationProvider>(context, listen: false).fetchAll();
      Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final auth = Provider.of<AuthProvider>(context);
    final org = Provider.of<OrganizationProvider>(context);
    final emp = Provider.of<EmployeeProvider>(context);

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        backgroundColor: ext.surface,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CEO Dashboard', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: ext.textPrimary)),
            Text(DateFormat('EEEE, d MMM yyyy').format(DateTime.now()), style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
          ],
        ),
        actions: [
          IconButton(icon: Icon(Icons.person_add_alt_1_outlined, color: ext.primary), onPressed: () => Navigator.pushNamed(context, AppRoutes.addEmployee)),
          IconButton(icon: Icon(Icons.notifications_none_rounded, color: ext.textSecondary), onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications)),
          IconButton(icon: Icon(Icons.logout_rounded, color: ext.error), onPressed: () async {
            await auth.logout();
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            }
          }),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: UserAvatar(name: auth.user?.email ?? 'Admin', size: 36),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await org.fetchAll();
          await emp.fetchEmployees();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Statistics Cards
              Row(
                children: [
                  _miniStat('Total Workforce', emp.employees.length.toString(), Icons.people_alt_rounded, ext.primary, ext),
                  const SizedBox(width: 12),
                  _miniStat('Present Today', '--', Icons.how_to_reg_rounded, ext.success, ext),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _miniStat('Departments', org.departments.length.toString(), Icons.business_center_rounded, ext.warning, ext),
                  const SizedBox(width: 12),
                  _miniStat('Active Roles', org.roles.length.toString(), Icons.admin_panel_settings_rounded, ext.info, ext),
                ],
              ),
              const SizedBox(height: 24),

              // Staff Preview Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Active Workforce', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: ext.textPrimary)),
                  TextButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.employeeList), child: const Text('View All')),
                ],
              ),
              const SizedBox(height: 12),
              if (emp.employees.isEmpty)
                _emptyState('No employees onboarded yet.', ext)
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: emp.employees.length > 5 ? 5 : emp.employees.length,
                  itemBuilder: (ctx, i) => _DashboardEmployeeTile(emp: emp.employees[i]),
                ),
              const SizedBox(height: 24),

              // Branches Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Branch Operations', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: ext.textPrimary)),
                  TextButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.ruleEngine), child: const Text('Manage Org')),
                ],
              ),
              const SizedBox(height: 12),
              if (org.branches.isEmpty)
                _emptyState('No branches configured yet.', ext)
              else
                SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: org.branches.length,
                    itemBuilder: (ctx, i) => _BranchCard(branch: org.branches[i]),
                  ),
                ),
              const SizedBox(height: 24),

              // CEO Quick Actions
              Text('CEO Control Center', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: ext.textPrimary)),
              const SizedBox(height: 12),
              _actionGrid(context, ext),
              const SizedBox(height: 24),

              // System Status
              _systemHealthCard(ext),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniStat(String label, String value, IconData icon, Color color, AppThemeExtension ext) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 18)),
            const SizedBox(height: 12),
            Text(value, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: ext.textPrimary)),
            Text(label, style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _actionGrid(BuildContext context, AppThemeExtension ext) {
    final actions = [
      _ControlAction(Icons.person_add_rounded, 'Add Staff', ext.primary, AppRoutes.addEmployee),
      _ControlAction(Icons.account_balance_wallet_rounded, 'Run Payroll', ext.success, AppRoutes.payroll),
      _ControlAction(Icons.assignment_ind_rounded, 'Roles/Perms', ext.warning, AppRoutes.ruleEngine),
      _ControlAction(Icons.bar_chart_rounded, 'Company Audit', ext.error, AppRoutes.reports),
      _ControlAction(Icons.task_rounded, 'System Tasks', ext.info, AppRoutes.tasks),
      _ControlAction(Icons.support_agent_rounded, 'Help Desk', ext.accent, AppRoutes.support),
    ];
    return GridView.count(
      crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1,
      children: actions.map((a) => _ControlBtn(action: a, ext: ext)).toList(),
    );
  }

  Widget _systemHealthCard(AppThemeExtension ext) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: ext.primaryDark, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Row(children: [
            const Icon(Icons.flash_on_rounded, color: Colors.yellow, size: 18),
            const SizedBox(width: 8),
            Text('Enterprise Status', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
            const Spacer(),
            const StatusBadge(label: 'Online', type: StatusType.success),
          ]),
          const Divider(color: Colors.white10, height: 24),
          _healthRow('Core API', 'Operational', ext.success),
          _healthRow('DB Node', 'Optimized', ext.success),
          _healthRow('Cloud Auth', 'Secured', ext.info),
        ],
      ),
    );
  }

  Widget _healthRow(String s, String st, Color c) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Text(s, style: GoogleFonts.outfit(color: Colors.white60, fontSize: 12)),
      const Spacer(),
      Text(st, style: GoogleFonts.outfit(color: c, fontSize: 11, fontWeight: FontWeight.w600)),
    ]),
  );

  Widget _emptyState(String msg, AppThemeExtension ext) => Container(width: double.infinity, padding: const EdgeInsets.all(24), 
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border, style: BorderStyle.none)),
      child: Center(child: Text(msg, style: GoogleFonts.outfit(color: ext.textTertiary, fontSize: 13))));
}

class _DashboardEmployeeTile extends StatelessWidget {
  final dynamic emp;
  const _DashboardEmployeeTile({required this.emp});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
      child: Row(
        children: [
          UserAvatar(name: emp.fullName, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(emp.fullName, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: ext.textPrimary)),
                Text('${emp.designation?.name ?? 'Staff'} · ${emp.department?.name ?? 'Office'}', style: GoogleFonts.outfit(color: ext.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          StatusBadge(label: emp.status.toUpperCase(), type: emp.status.toLowerCase() == 'active' ? StatusType.success : StatusType.warning),
        ],
      ),
    );
  }
}

class _BranchCard extends StatelessWidget {
  final dynamic branch;
  const _BranchCard({required this.branch});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      width: 240, margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Icon(Icons.location_on_rounded, color: ext.primary, size: 20),
          StatusBadge(label: branch.isActive ? 'Active' : 'Closed', type: branch.isActive ? StatusType.success : StatusType.error),
        ]),
        const Spacer(),
        Text(branch.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: ext.textPrimary)),
        Text(branch.city ?? 'Location', style: GoogleFonts.outfit(color: ext.textSecondary, fontSize: 12)),
        const SizedBox(height: 8),
        Row(children: [
          Icon(Icons.phone_rounded, size: 12, color: ext.textTertiary),
          const SizedBox(width: 4),
          Text(branch.phone ?? 'No contact', style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
        ]),
      ]),
    );
  }
}

class _ControlAction {
  final IconData icon;
  final String label, route;
  final Color color;
  _ControlAction(this.icon, this.label, this.color, this.route);
}

class _ControlBtn extends StatelessWidget {
  final _ControlAction action;
  final AppThemeExtension ext;
  const _ControlBtn({required this.action, required this.ext});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, action.route),
      child: Container(
        decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: action.color.withOpacity(0.08), shape: BoxShape.circle),
              child: Icon(action.icon, color: action.color, size: 22)),
          const SizedBox(height: 8),
          Text(action.label, textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: ext.textSecondary)),
        ]),
      ),
    );
  }
}
