import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/attendance_provider.dart';
import '../../models/attendance.dart';
import '../../providers/auth_provider.dart';
import '../../providers/employee_provider.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.user != null) {
        final now = DateTime.now();
        final prov = Provider.of<AttendanceProvider>(context, listen: false);
        prov.fetchTodayStatus(auth.user!.userId);
        prov.fetchHistory(auth.user!.userId, now.month, now.year);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Attendance'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: ext.primary,
          unselectedLabelColor: ext.textSecondary,
          indicatorColor: ext.primary,
          indicatorSize: TabBarIndicatorSize.tab,
          labelStyle: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Today'),
            Tab(text: 'History'),
            Tab(text: 'Team'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _TodayTab(),
          _HistoryTab(),
          _TeamTab(),
        ],
      ),
    );
  }
}

class _TodayTab extends StatelessWidget {
  const _TodayTab();

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Consumer<AttendanceProvider>(
      builder: (context, provider, _) {
        final today = provider.todayRecord;
        final isCheckedIn = today != null && today.checkInTime != null;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: ext.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(DateFormat('EEEE, d MMM yyyy').format(DateTime.now()),
                                style: GoogleFonts.outfit(
                                    color: Colors.white60, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(isCheckedIn ? 'Checked In' : 'Not Checked In',
                                style: GoogleFonts.outfit(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withOpacity(0.2), width: 2),
                          ),
                          child: const Icon(Icons.access_time_rounded,
                              color: Colors.white, size: 28),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  Row(
                    children: [
                      _timeBox('Check In', today?.formattedCheckIn ?? '--:--', ext.success),
                      const SizedBox(width: 12),
                      _timeBox('Check Out', today?.formattedCheckOut ?? '--:--', ext.error),
                      const SizedBox(width: 12),
                      _timeBox('Hours', today != null ? '${(today.workedMinutes / 60).floor()}h ${today.workedMinutes % 60}m' : '0h 0m', ext.info),
                    ],
                  ),
                  if (today != null && today.breaks.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.coffee_rounded, color: Colors.white60, size: 14),
                        const SizedBox(width: 6),
                        Text('Break: ${today.breaks.last.breakType.toUpperCase()}', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11)),
                        const Spacer(),
                        Text('${today.breaks.last.breakMinutes ?? 0} mins', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Break Controls
            if (isCheckedIn && today.checkOutTime == null)
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ext.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ext.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: today.breaks.isEmpty || today.breaks.last.breakEnd != null 
                            ? () => _handleBreak(context, 'lunch') 
                            : null,
                        icon: const Icon(Icons.play_circle_outline),
                        label: const Text('Start Break'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: today.breaks.isNotEmpty && today.breaks.last.breakEnd == null 
                            ? () => _handleEndBreak(context) 
                            : null,
                        icon: const Icon(Icons.stop_circle_outlined),
                        label: const Text('End Break'),
                        style: ElevatedButton.styleFrom(backgroundColor: ext.warning, foregroundColor: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              // Shift info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ext.surface,
                  borderRadius: BorderRadius.circular(16),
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
                      child: Icon(Icons.work_outline_rounded,
                          color: ext.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Morning Shift',
                              style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: ext.textPrimary)),
                          Text('09:00 AM – 06:00 PM | Grace: 15 min',
                              style: GoogleFonts.outfit(
                                  fontSize: 12, color: ext.textSecondary)),
                        ],
                      ),
                    ),
                    const StatusBadge(label: 'Active', type: StatusType.success),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (!isCheckedIn || today.checkOutTime != null) ...[
                const SectionHeader(title: 'Check In Methods'),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _CheckInMethodCard(
                      Icons.gps_fixed_rounded,
                      'GPS Location',
                      'Geo-fence verified',
                      ext.success,
                      ext,
                      () => _handleCheckIn(context),
                    ),
                    _CheckInMethodCard(
                      Icons.face_retouching_natural,
                      'Face Recognition',
                      'Liveness detection',
                      ext.primary,
                      ext,
                      () => _handleCheckIn(context),
                    ),
                    _CheckInMethodCard(
                      Icons.qr_code_scanner,
                      'QR Code',
                      'Scan office QR',
                      ext.warning,
                      ext,
                      () => _handleCheckIn(context),
                    ),
                    _CheckInMethodCard(
                      Icons.computer,
                      'Web / Desktop',
                      'IP whitelisted',
                      ext.info,
                      ext,
                      () => _handleCheckIn(context),
                    ),
                  ],
                ),
              ] else ...[
                const SectionHeader(title: 'Check Out'),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _handleCheckOut(context),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ext.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: ext.error.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded, color: ext.error),
                        const SizedBox(width: 12),
                        Text('Punch Out for the Day', style: GoogleFonts.outfit(color: ext.error, fontWeight: FontWeight.w700, fontSize: 15)),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // Weekly summary
              const SectionHeader(title: 'This Month Summary'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ext.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ext.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _WeekStat(provider.history.where((r) => r.status == 'present').length.toString(), 'Present', ext),
                        _WeekStat(provider.history.where((r) => r.status == 'absent').length.toString(), 'Absent', ext),
                        _WeekStat(provider.history.where((r) => r.status == 'late').length.toString(), 'Late', ext),
                        _WeekStat(provider.history.where((r) => r.status == 'on_leave').length.toString(), 'Leave', ext),
                      ],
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

  void _handleCheckIn(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user == null) return;

    final success = await Provider.of<AttendanceProvider>(context, listen: false)
        .checkIn(auth.user!.userId, 'HQ Office');

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Checked in successfully!' : 'Check-in failed')),
      );
    }
  }

  void _handleCheckOut(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user == null) return;

    final success = await Provider.of<AttendanceProvider>(context, listen: false)
        .checkOut(auth.user!.userId, 'HQ Office');

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Checked out successfully!' : 'Check-out failed')),
      );
    }
  }

  void _handleBreak(BuildContext context, String type) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user == null) return;
    final success = await Provider.of<AttendanceProvider>(context, listen: false).startBreak(auth.user!.userId, type);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Break started' : 'Failed to start break')));
    }
  }

  void _handleEndBreak(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user == null) return;
    final success = await Provider.of<AttendanceProvider>(context, listen: false).endBreak(auth.user!.userId);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Break ended' : 'Failed to end break')));
    }
  }

  Widget _timeBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value,
                style: GoogleFonts.outfit(
                    color: color, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label,
                style:
                    GoogleFonts.outfit(color: Colors.white60, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _CheckInMethodCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final AppThemeExtension ext;
  final VoidCallback onTap;

  const _CheckInMethodCard(
      this.icon, this.title, this.subtitle, this.color, this.ext, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ext.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(title,
                style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ext.textPrimary)),
            Text(subtitle,
                style: GoogleFonts.outfit(
                    fontSize: 11, color: ext.textSecondary)),
          ],
        ),
      ),
    );
  }
}

enum _DayStatus { present, absent, late, wfh, today }

class _DayDot extends StatelessWidget {
  final String day;
  final _DayStatus status;
  final AppThemeExtension ext;

  const _DayDot({required this.day, required this.status, required this.ext});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData? icon;
    switch (status) {
      case _DayStatus.present:
        color = ext.success;
        icon = Icons.check_rounded;
        break;
      case _DayStatus.absent:
        color = ext.error;
        icon = Icons.close_rounded;
        break;
      case _DayStatus.late:
        color = ext.warning;
        icon = Icons.schedule_rounded;
        break;
      case _DayStatus.wfh:
        color = ext.info;
        icon = Icons.home_work_outlined;
        break;
      case _DayStatus.today:
        color = ext.primary;
        icon = null;
        break;
    }

    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: status == _DayStatus.today
                ? ext.primary
                : color.withOpacity(0.12),
            shape: BoxShape.circle,
            border: status == _DayStatus.today
                ? null
                : Border.all(color: color.withOpacity(0.3)),
          ),
          child: Center(
            child: icon != null
                ? Icon(icon, color: color, size: 18)
                : Text(
                    '?',
                    style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(day,
            style: GoogleFonts.outfit(
                fontSize: 11, color: ext.textTertiary)),
      ],
    );
  }
}

class _WeekStat extends StatelessWidget {
  final String value;
  final String label;
  final AppThemeExtension ext;
  const _WeekStat(this.value, this.label, this.ext);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: ext.textPrimary)),
        Text(label,
            style:
                GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
      ],
    );
  }
}

class _HistoryTab extends StatefulWidget {
  const _HistoryTab();

  @override
  State<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<_HistoryTab> {
  @override
  void initState() {
    super.initState();
    // History is now fetched in the main screen's initState
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Consumer<AttendanceProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final records = provider.history;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Month selector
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
                  Text(DateFormat('MMMM yyyy').format(DateTime.now()),
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600,
                          color: ext.textPrimary)),
                  Icon(Icons.chevron_right, color: ext.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Summary
            Row(
              children: [
                _summaryBadge(records.where((r) => r.status == 'present').length.toString(), 'Present', ext.success, ext),
                const SizedBox(width: 8),
                _summaryBadge(records.where((r) => r.status == 'absent').length.toString(), 'Absent', ext.error, ext),
                const SizedBox(width: 8),
                _summaryBadge(records.where((r) => r.status == 'late').length.toString(), 'Late', ext.warning, ext),
                const SizedBox(width: 8),
                _summaryBadge(records.where((r) => r.status == 'on_leave').length.toString(), 'Leave', ext.info, ext),
              ],
            ),
            const SizedBox(height: 16),
            if (records.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.only(top: 40),
                child: Text('No attendance records found'),
              ))
            else
              ...records.map((r) => _RecordTile(record: r, ext: ext)),
          ],
        );
      },
    );
  }

  Widget _summaryBadge(String value, String label, Color color, AppThemeExtension ext) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(value,
                style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color)),
            Text(label,
                style: GoogleFonts.outfit(
                    fontSize: 10, color: ext.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  final AttendanceRecord record;
  final AppThemeExtension ext;
  const _RecordTile({required this.record, required this.ext});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    StatusType badgeType;
    switch (record.status.toLowerCase()) {
      case 'present':
        statusColor = ext.success;
        badgeType = StatusType.success;
        break;
      case 'late':
        statusColor = ext.warning;
        badgeType = StatusType.warning;
        break;
      case 'absent':
        statusColor = ext.error;
        badgeType = StatusType.error;
        break;
      case 'on_leave':
        statusColor = ext.info;
        badgeType = StatusType.info;
        break;
      default:
        statusColor = ext.textTertiary;
        badgeType = StatusType.neutral;
    }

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
          Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DateFormat('EEE, d MMM').format(record.date),
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: ext.textPrimary)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.login, size: 12, color: ext.success),
                    const SizedBox(width: 4),
                    Text(record.formattedCheckIn,
                        style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: ext.textSecondary)),
                    const SizedBox(width: 12),
                    Icon(Icons.logout, size: 12, color: ext.error),
                    const SizedBox(width: 4),
                    Text(record.formattedCheckOut,
                        style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: ext.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(
                  label: record.status.toUpperCase(),
                  type: badgeType),
              const SizedBox(height: 4),
              Text('${(record.workedMinutes / 60).floor()}h ${record.workedMinutes % 60}m',
                  style: GoogleFonts.outfit(
                      fontSize: 11, color: ext.textTertiary)),
            ],
          ),
        ],
      ),
    );
  }
}

// Team Tab
class _TeamTab extends StatelessWidget {
  const _TeamTab();

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        final team = provider.employees.take(8).toList();
        
        if (team.isEmpty) {
          return const Center(child: Text('No team members available.'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ext.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ext.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.people_outline, color: ext.primary, size: 22),
                  const SizedBox(width: 10),
                  Text('${team.length} members in your branch/department',
                      style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: ext.primary,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...team.map((m) => _TeamMemberTile(
              name: m.fullName,
              role: m.designation?.name ?? 'Employee',
              status: m.status.toLowerCase() == 'active' ? 'Present' : 'Unknown',
              checkIn: '09:00 AM',
              ext: ext,
            )),
          ],
        );
      }
    );
  }
}

class _TeamMemberTile extends StatelessWidget {
  final String name, role, status, checkIn;
  final AppThemeExtension ext;
  const _TeamMemberTile({required this.name, required this.role, required this.status, required this.checkIn, required this.ext});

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
          UserAvatar(name: name, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: ext.textPrimary)),
                Text(role,
                    style: GoogleFonts.outfit(
                        fontSize: 12, color: ext.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(
                  label: status,
                  type: status == 'Present'
                      ? StatusType.success
                      : status == 'WFH'
                          ? StatusType.info
                          : status == 'Leave'
                              ? StatusType.neutral
                              : status == 'Unknown'
                                  ? StatusType.neutral
                                  : StatusType.warning),
              const SizedBox(height: 4),
              if (checkIn != '--')
                Text(checkIn,
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: ext.textTertiary)),
            ],
          ),
        ],
      ),
    );
  }
}
