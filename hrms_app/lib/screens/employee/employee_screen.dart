import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'edit_employee_screen.dart';
import 'employee_aadhaar_screen.dart';
import 'employee_bank_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/employee_provider.dart';
import '../../providers/organization_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_routes.dart';
import '../../models/employee.dart' as model;

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});
  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  final _searchController = TextEditingController();
  String _selectedDept = 'All';
  String _selectedBranch = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
      Provider.of<OrganizationProvider>(context, listen: false).fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final org = Provider.of<OrganizationProvider>(context);
    final depts = ['All', ...org.departments.map((d) => d.name)];
    final branches = ['All', ...org.branches.map((b) => b.name)];

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Workforce Directory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined), 
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.addEmployee)
          ),
        ],
      ),
      body: Consumer<EmployeeProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());

          final employees = provider.employees.where((e) {
            final matchesSearch = _searchController.text.isEmpty ||
                e.fullName.toLowerCase().contains(_searchController.text.toLowerCase()) ||
                e.employeeCode.toLowerCase().contains(_searchController.text.toLowerCase());
            final matchesDept = _selectedDept == 'All' || e.department?.name == _selectedDept;
            final matchesBranch = _selectedBranch == 'All' || e.branch?.name == _selectedBranch;
            return matchesSearch && matchesDept && matchesBranch;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search by name or ID...',
                        prefixIcon: Icon(Icons.search, color: ext.textTertiary),
                        filled: true,
                        fillColor: ext.surface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _filterDropdown('Branch', _selectedBranch, branches, (v) => setState(() => _selectedBranch = v!), ext)),
                        const SizedBox(width: 12),
                        Expanded(child: _filterDropdown('Dept', _selectedDept, depts, (v) => setState(() => _selectedDept = v!), ext)),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [Text('${employees.length} Records Found', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: ext.textTertiary))]),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: employees.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => EmployeeDetailScreen(employee: employees[i]))),
                    child: _EmployeeCard(employee: employees[i], ext: ext),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _filterDropdown(String label, String val, List<String> items, ValueChanged<String?> onChanged, AppThemeExtension ext) {
    return DropdownButtonFormField<String>(
      value: val,
      items: items.map((i) => DropdownMenuItem(value: i, child: Text(i, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)))).toList(),
      onChanged: onChanged,
      dropdownColor: ext.surface,
      decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 12), labelText: label, filled: true, fillColor: ext.surface),
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  final model.Employee employee;
  final AppThemeExtension ext;
  const _EmployeeCard({required this.employee, required this.ext});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ext.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ext.border),
      ),
      child: Row(
        children: [
          UserAvatar(name: employee.fullName, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(employee.fullName,
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: ext.textPrimary)),
                const SizedBox(height: 2),
                Text(employee.designation?.name ?? 'Staff',
                    style: GoogleFonts.outfit(
                        fontSize: 12, color: ext.textSecondary)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (employee.department != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: ext.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(employee.department!.name,
                            style: GoogleFonts.outfit(
                                fontSize: 10, color: ext.textSecondary)),
                      ),
                    const SizedBox(width: 6),
                    Icon(Icons.location_on_outlined,
                        size: 11, color: ext.textTertiary),
                    Expanded(
                      child: Text(employee.branch?.name ?? 'Remote',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                              fontSize: 11, color: ext.textTertiary)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(employee.employeeCode,
                  style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: ext.primary,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              StatusBadge(
                  label: employee.status.toUpperCase(),
                  type: employee.status.toLowerCase() == 'active'
                      ? StatusType.success
                      : StatusType.warning),
            ],
          ),
        ],
      ),
    );
  }
}

class EmployeeDetailScreen extends StatefulWidget {
  final model.Employee employee;
  const EmployeeDetailScreen({super.key, required this.employee});

  @override
  State<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends State<EmployeeDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.employee;
    final auth = Provider.of<AuthProvider>(context);
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      backgroundColor: ext.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: ext.primaryDark,
            actions: [
              if (auth.user?.isAdmin ?? false)
                IconButton(icon: const Icon(Icons.edit_note_rounded, color: Colors.white), 
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditEmployeeScreen(employee: e)))),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [ext.primaryDark, ext.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    UserAvatar(name: e.fullName, size: 72),
                    const SizedBox(height: 12),
                    Text(e.fullName,
                        style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                    Text('${e.employeeCode} · ${e.designation?.name ?? 'Staff'}',
                        style: GoogleFonts.outfit(
                            color: Colors.white60, fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _actionBtn(Icons.chat_bubble_outline_rounded, 'Message'),
                        const SizedBox(width: 12),
                        _actionBtn(Icons.call_outlined, 'Call'),
                        const SizedBox(width: 12),
                        _actionBtn(Icons.mail_outline_rounded, 'Email'),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              TabBar(
                controller: _tabs,
                labelColor: ext.primary,
                unselectedLabelColor: ext.textSecondary,
                indicatorColor: ext.primary,
                isScrollable: true,
                labelStyle: GoogleFonts.outfit(
                    fontSize: 13, fontWeight: FontWeight.w600),
                tabs: const [
                  Tab(text: 'Profile'),
                  Tab(text: 'Attendance'),
                  Tab(text: 'Leave'),
                  Tab(text: 'Documents'),
                ],
              ),
              ext,
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _ProfileTab(employee: e, ext: ext),
            _EmployeeAttTab(ext: ext),
            _EmployeeLeaveTab(ext: ext),
            _EmployeeDocsTab(employeeId: e.id, ext: ext),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 14),
            const SizedBox(width: 4),
            Text(label,
                style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final AppThemeExtension ext;
  _TabBarDelegate(this.tabBar, this.ext);

  @override
  Widget build(_, __, ___) => Container(
      color: ext.surface,
      child: tabBar);

  @override
  double get maxExtent => 48;
  @override
  double get minExtent => 48;
  @override
  bool shouldRebuild(_) => false;
}

class _ProfileTab extends StatelessWidget {
  final model.Employee employee;
  final AppThemeExtension ext;
  const _ProfileTab({required this.employee, required this.ext});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _section('Personal Information', [
            InfoRow(icon: Icons.mail_outline, label: 'Email', value: employee.email),
            InfoRow(icon: Icons.phone_outlined, label: 'Phone', value: employee.phone ?? 'N/A'),
            InfoRow(icon: Icons.cake_outlined, label: 'Gender', value: employee.gender?.toUpperCase() ?? 'N/A'),
          ]),
          const SizedBox(height: 16),
          _section('Employment Details', [
            InfoRow(icon: Icons.business_outlined, label: 'Department', value: employee.department?.name ?? 'N/A'),
            InfoRow(icon: Icons.work_outline, label: 'Designation', value: employee.designation?.name ?? 'N/A'),
            InfoRow(icon: Icons.location_city_outlined, label: 'Branch', value: employee.branch?.name ?? 'N/A'),
            InfoRow(icon: Icons.calendar_today_outlined, label: 'Joining Date', value: employee.joiningDate != null ? DateFormat('MMM d, yyyy').format(employee.joiningDate!) : 'N/A'),
            InfoRow(icon: Icons.person_outline, label: 'Manager', value: employee.reportingManager?.fullName ?? 'N/A'),
            InfoRow(icon: Icons.badge_outlined, label: 'Employment Type', value: employee.employmentType?.toUpperCase() ?? 'N/A'),
          ]),
          const SizedBox(height: 16),
          _section('AI Insights', [
            _aiInsightRow('Attrition Risk', '24%', ext.success, 'Low'),
            _aiInsightRow('Burnout Score', '42%', ext.warning, 'Medium'),
            _aiInsightRow('Productivity', '87%', ext.success, 'High'),
          ]),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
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
                  fontWeight: FontWeight.w700,
                  color: ext.textPrimary)),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _aiInsightRow(String label, String value, Color color, String level) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 13, color: ext.textSecondary)),
          const Spacer(),
          Text(value,
              style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(width: 8),
          StatusBadge(
              label: level,
              type: level == 'Low'
                  ? StatusType.success
                  : level == 'Medium'
                      ? StatusType.warning
                      : StatusType.error),
        ],
      ),
    );
  }
}

class _EmployeeAttTab extends StatelessWidget {
  final AppThemeExtension ext;
  const _EmployeeAttTab({required this.ext});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Monthly summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: ext.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _attStat('22', 'Present', Colors.white),
                _attStat('1', 'Absent', Colors.white),
                _attStat('2', 'Late', Colors.white),
                _attStat('1', 'WFH', Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Heatmap placeholder
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ext.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ext.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('May 2026',
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        color: ext.textPrimary)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(31, (i) {
                    final colors = [ext.success, ext.success,
                        ext.warning, ext.success, ext.success,
                        ext.border];
                    final c = i < 11 ? colors[i % 5] : ext.surfaceVariant;
                    return Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: c.withOpacity(i < 11 ? 0.2 : 0.5),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: c.withOpacity(0.4)),
                      ),
                      child: Center(
                        child: Text('${i + 1}',
                            style: GoogleFonts.outfit(
                                fontSize: 9, color: ext.textSecondary)),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _attStat(String val, String label, Color color) {
    return Column(
      children: [
        Text(val, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: GoogleFonts.outfit(fontSize: 11, color: color.withOpacity(0.7))),
      ],
    );
  }
}

class _EmployeeLeaveTab extends StatelessWidget {
  final AppThemeExtension ext;
  const _EmployeeLeaveTab({required this.ext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              _leaveBalCard('Casual', '9', ext.primary, ext),
              const SizedBox(width: 8),
              _leaveBalCard('Earned', '14', ext.success, ext),
              const SizedBox(width: 8),
              _leaveBalCard('Sick', '7', ext.warning, ext),
            ],
          ),
        ],
      ),
    );
  }

  Widget _leaveBalCard(String type, String bal, Color color, AppThemeExtension ext) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(bal, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: color)),
            Text(type, style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _EmployeeDocsTab extends StatelessWidget {
  final int employeeId;
  final AppThemeExtension ext;
  const _EmployeeDocsTab({required this.employeeId, required this.ext});

  @override
  Widget build(BuildContext context) {
    final docs = [
      _Doc('Aadhaar Card', 'ID Proof', '✅ Verified', 'May 2, 2024', () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeeAadhaarScreen(employeeId: employeeId)));
      }),
      _Doc('Bank Account', 'Payroll', '✅ Verified', 'May 2, 2024', () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeeBankScreen(employeeId: employeeId)));
      }),
      _Doc('PAN Card', 'Tax ID', '✅ Verified', 'May 2, 2024', null),
      _Doc('Offer Letter', 'Employment', '✅ Signed', 'Mar 1, 2021', null),
      _Doc('Passport', 'Travel', '⚠️ Expiring', 'Dec 1, 2026', null),
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: docs.length,
      itemBuilder: (_, i) {
        final d = docs[i];
        return GestureDetector(
          onTap: d.onTap,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ext.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ext.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ext.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(d.onTap != null ? Icons.edit_document : Icons.description_outlined,
                      color: ext.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.name,
                          style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: ext.textPrimary)),
                      Text('${d.type} · Updated ${d.date}',
                          style: GoogleFonts.outfit(
                              fontSize: 11, color: ext.textSecondary)),
                    ],
                  ),
                ),
                if (d.onTap != null) Icon(Icons.chevron_right, size: 16, color: ext.textTertiary)
                else Text(d.status,
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: ext.textSecondary)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Doc {
  final String name, type, status, date;
  final VoidCallback? onTap;
  _Doc(this.name, this.type, this.status, this.date, this.onTap);
}
