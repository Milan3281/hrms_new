import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/auth_provider.dart';
import 'super_admin_dashboard.dart';
import 'hr_dashboard_screen.dart';

import '../employee/employee_screen.dart';
import '../leave/leave_screen.dart';
import '../profile/profile_screen.dart';
import '../attendance/attendance_screen.dart';
import '../payroll/payroll_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    List<Widget> pages;
    List<BottomNavigationBarItem> navItems;

    if (user?.isSuperAdmin ?? false) {
      pages = const [
        SuperAdminDashboardScreen(),
        EmployeeListScreen(),
        LeaveScreen(), // This has an "Approvals" tab inside
        ReportsScreen(),
        ProfileScreen(),
      ];
      navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard_rounded), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people_rounded), label: 'Workforce'),
        BottomNavigationBarItem(icon: Icon(Icons.fact_check_outlined), activeIcon: Icon(Icons.fact_check_rounded), label: 'Approvals'),
        BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), activeIcon: Icon(Icons.analytics_rounded), label: 'Reports'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
      ];
    } else if (user?.isHR ?? false) {
      pages = const [
        HRDashboardScreen(),
        EmployeeListScreen(),
        LeaveScreen(),
        PayrollScreen(),
        ProfileScreen(),
      ];
      navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.badge_outlined), activeIcon: Icon(Icons.badge_rounded), label: 'Directory'),
        BottomNavigationBarItem(icon: Icon(Icons.rule_outlined), activeIcon: Icon(Icons.rule_rounded), label: 'Approvals'),
        BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), activeIcon: Icon(Icons.account_balance_wallet_rounded), label: 'Payroll'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
      ];
    } else {
      // Employee
      pages = const [
        _EmployeeHomeTab(),
        AttendanceScreen(),
        LeaveScreen(),
        PayrollScreen(),
        ProfileScreen(),
      ];
      navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.access_time_outlined), activeIcon: Icon(Icons.access_time_filled_rounded), label: 'Attendance'),
        BottomNavigationBarItem(icon: Icon(Icons.event_note_outlined), activeIcon: Icon(Icons.event_note_rounded), label: 'Leave'),
        BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), activeIcon: Icon(Icons.account_balance_wallet_rounded), label: 'Payroll'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
      ];
    }

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      floatingActionButton: (user?.isAdmin ?? false) && _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.addEmployee),
              backgroundColor: ext.primary,
              child: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: ext.border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: ext.primary,
          unselectedItemColor: ext.textTertiary,
          selectedLabelStyle: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w500),
          onTap: (i) => setState(() => _currentIndex = i),
          items: navItems,
        ),
      ),
    );
  }
}

// ── Role-Specific Home Tabs ──────────────────────────────────────────

class _EmployeeHomeTab extends StatelessWidget {
  const _EmployeeHomeTab();
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    // Reuse the previous home tab logic here
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180, pinned: true,
            backgroundColor: ext.primaryDark,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ext.primaryDark, ext.primary]),
                ),
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Good Morning, Employee 👋', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                            const SizedBox(height: 4),
                            Text('Monday, 11 May 2026', style: GoogleFonts.outfit(fontSize: 13, color: Colors.white60)),
                          ],
                        ),
                        _notifBtn(context),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _CheckInCard(context, ext),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Quick Overview'),
                  const SizedBox(height: 12),
                  _statsGrid(ext),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Recent Activity'),
                  const SizedBox(height: 12),
                  _activityTile('Leave Approved', 'Your CL for May 15 approved', '2h ago', Icons.check_circle_outline, ext.success, ext),
                  _activityTile('Payslip Ready', 'April 2026 payslip generated', '1d ago', Icons.receipt_outlined, ext.primary, ext),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Company Announcements'),
                  const SizedBox(height: 12),
                  _announcementCard('Q3 Townhall Meeting Scheduled', 'Join us this Friday for the quarterly update...', 'Today', ext),
                  _announcementCard('New Health Benefits', 'We have partnered with Apollo for comprehensive health coverage.', 'Yesterday', ext),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Celebrations & Events'),
                  const SizedBox(height: 12),
                  _celebrationTile('Rahul Sharma', 'Birthday', 'Tomorrow', Icons.cake, ext.warning, ext),
                  _celebrationTile('Priya Patel', '3rd Work Anniversary', 'May 14', Icons.celebration, ext.accent, ext),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Upcoming Holidays'),
                  const SizedBox(height: 12),
                  _holidayTile('Eid al-Adha', 'May 24, 2026', '12 days away', ext),
                  _holidayTile('Independence Day', 'Aug 15, 2026', 'Public Holiday', ext),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notifBtn(BuildContext context) => GestureDetector(
    onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.2))),
      child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
    ),
  );

  Widget _CheckInCard(BuildContext context, AppThemeExtension ext) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [ext.primaryDark, ext.primaryLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Not Checked In', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          Text('Shift: 09:00 AM – 06:00 PM', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white60)),
        ]),
        ElevatedButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.checkIn), 
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: ext.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Check In')),
      ],
    ),
  );

  Widget _statsGrid(AppThemeExtension ext) => GridView.count(
    crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
    crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.4,
    children: [
      StatCard(title: 'Leave Balance', value: '14', subtitle: 'Days remaining', icon: Icons.event_available_outlined, color: ext.success),
      StatCard(title: 'Pending Tasks', value: '5', subtitle: '2 due today', icon: Icons.task_alt_outlined, color: ext.warning),
    ],
  );

  Widget _activityTile(String t, String s, String time, IconData i, Color c, AppThemeExtension ext) => Container(
    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(i, color: c, size: 18)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: ext.textPrimary)),
        Text(s, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
      ])),
      Text(time, style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
    ]),
  );

  Widget _announcementCard(String title, String desc, String time, AppThemeExtension ext) => Container(
    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: ext.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.primary.withOpacity(0.2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [
          Icon(Icons.campaign_outlined, color: ext.primary, size: 18),
          const SizedBox(width: 8),
          Text('Announcement', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: ext.primary)),
        ]),
        Text(time, style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
      ]),
      const SizedBox(height: 8),
      Text(title, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: ext.textPrimary)),
      const SizedBox(height: 4),
      Text(desc, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
    ]),
  );

  Widget _celebrationTile(String name, String type, String date, IconData icon, Color color, AppThemeExtension ext) => Container(
    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: ext.border)),
    child: Row(children: [
      UserAvatar(name: name, size: 40, backgroundColor: color.withOpacity(0.2)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: ext.textPrimary)),
        Text(type, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 4),
        Text(date, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w500, color: color)),
      ]),
    ]),
  );

  Widget _holidayTile(String name, String date, String subtitle, AppThemeExtension ext) => Container(
    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: ext.border)),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: ext.success.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(Icons.park_outlined, color: ext.success, size: 18)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: ext.textPrimary)),
        Text(date, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
      ])),
      Text(subtitle, style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
    ]),
  );
}

// ── Placeholders for Tab Pages ───────────────────────────────────────

class _WorkforceTabPlaceholder extends StatelessWidget { const _WorkforceTabPlaceholder(); @override Widget build(BuildContext context) => const SizedBox.shrink(); }
class _ApprovalsTabPlaceholder extends StatelessWidget { const _ApprovalsTabPlaceholder(); @override Widget build(BuildContext context) => const SizedBox.shrink(); }
class _ReportsTabPlaceholder extends StatelessWidget { const _ReportsTabPlaceholder(); @override Widget build(BuildContext context) => const SizedBox.shrink(); }
class _ProfileTabPlaceholder extends StatelessWidget { const _ProfileTabPlaceholder(); @override Widget build(BuildContext context) => const SizedBox.shrink(); }
class _AttendanceTabPlaceholder extends StatelessWidget { const _AttendanceTabPlaceholder(); @override Widget build(BuildContext context) => const SizedBox.shrink(); }
class _LeaveTabPlaceholder extends StatelessWidget { const _LeaveTabPlaceholder(); @override Widget build(BuildContext context) => const SizedBox.shrink(); }
class _PayrollTabPlaceholder extends StatelessWidget { const _PayrollTabPlaceholder(); @override Widget build(BuildContext context) => const SizedBox.shrink(); }
class _MoreTabPlaceholder extends StatelessWidget { const _MoreTabPlaceholder(); @override Widget build(BuildContext context) => const SizedBox.shrink(); }
