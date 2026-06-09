import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class TeamCalendarScreen extends StatefulWidget {
  const TeamCalendarScreen({super.key});
  @override
  State<TeamCalendarScreen> createState() => _TeamCalendarScreenState();
}

class _TeamCalendarScreenState extends State<TeamCalendarScreen> {
  int _selectedMonth = 4; // May (0-indexed)
  final _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final _teamLeave = [
      _TLeave('Priya Sharma', 'Annual Leave', 'Jun 3–7', 5, ext.success),
      _TLeave('Amit Kumar', 'WFH', 'May 13', 1, ext.info),
      _TLeave('Neha Patel', 'Sick Leave', 'May 14', 1, ext.error),
      _TLeave('Rohit Singh', 'Annual Leave', 'May 20–22', 3, ext.success),
    ];
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Team Calendar'), actions: [
        IconButton(icon: const Icon(Icons.filter_list_outlined), onPressed: () {}),
      ]),
      body: Column(children: [
        // Month picker
        SizedBox(height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: 12,
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => setState(() => _selectedMonth = i),
              child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: _selectedMonth == i ? ext.primary : ext.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _selectedMonth == i ? ext.primary : Colors.transparent),
                ),
                child: Text(_months[i], style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500,
                    color: _selectedMonth == i ? Colors.white : ext.textSecondary)),
              ),
            ),
          ),
        ),
        // Legend
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(children: [
            _legend('Annual Leave', ext.success, ext),
            const SizedBox(width: 12),
            _legend('Sick Leave', ext.error, ext),
            const SizedBox(width: 12),
            _legend('WFH', ext.info, ext),
            const SizedBox(width: 12),
            _legend('Holiday', ext.warning, ext),
          ]),
        ),
        // Calendar grid
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildCalendarGrid(ext),
        ),
        const SizedBox(height: 8),
        // Team leave list
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              const SectionHeader(title: 'Team Leave This Month'),
              const SizedBox(height: 8),
              ..._teamLeave.map((l) => _TeamLeaveCard(leave: l, ext: ext)),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildCalendarGrid(AppThemeExtension ext) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final leaveMap = {3: ext.success, 5: ext.error, 8: ext.info, 10: ext.warning, 15: ext.success, 16: ext.success, 22: ext.info};

    return Column(children: [
      Row(children: days.map((d) => Expanded(child: Center(child: Text(d, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: ext.textTertiary))))).toList()),
      const SizedBox(height: 6),
      ...List.generate(5, (week) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: List.generate(7, (dow) {
          final day = week * 7 + dow + 1;
          if (day > 31) return const Expanded(child: SizedBox());
          final isToday = day == 12;
          final leaveColor = leaveMap[day];
          return Expanded(child: Container(
            margin: const EdgeInsets.all(2),
            height: 36,
            decoration: BoxDecoration(
              color: isToday ? ext.primary : leaveColor?.withOpacity(0.15) ?? Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isToday ? ext.primary : leaveColor?.withOpacity(0.3) ?? ext.border.withOpacity(0.5)),
            ),
            child: Center(child: Text('$day', style: GoogleFonts.outfit(fontSize: 12, fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                color: isToday ? Colors.white : leaveColor ?? ext.textPrimary))),
          ));
        })),
      )),
    ]);
  }

  Widget _legend(String label, Color color, AppThemeExtension ext) {
    return Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 4),
      Text(label, style: GoogleFonts.outfit(fontSize: 10, color: ext.textSecondary)),
    ]);
  }
}

class _TLeave { final String name, type, dates; final int days; final Color color; _TLeave(this.name, this.type, this.dates, this.days, this.color); }

class _TeamLeaveCard extends StatelessWidget {
  final _TLeave leave;
  final AppThemeExtension ext;
  const _TeamLeaveCard({required this.leave, required this.ext});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: ext.border)),
      child: Row(children: [
        Container(width: 4, height: 40, decoration: BoxDecoration(color: leave.color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 10),
        UserAvatar(name: leave.name, size: 36),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(leave.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
          Text('${leave.type} · ${leave.dates}', style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
        ])),
        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: leave.color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Text('${leave.days}d', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: leave.color))),
      ]),
    );
  }
}
