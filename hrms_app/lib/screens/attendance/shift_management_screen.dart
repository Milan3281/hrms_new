import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ShiftManagementScreen extends StatelessWidget {
  const ShiftManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final shifts = [
      _Shift('Morning Shift', '09:00 AM', '06:00 PM', '9h', 'Mon-Fri', 3240, ext.success),
      _Shift('Evening Shift', '02:00 PM', '11:00 PM', '9h', 'Mon-Sat', 840, ext.warning),
      _Shift('Night Shift', '10:00 PM', '07:00 AM', '9h', 'All Days', 210, ext.accent),
      _Shift('Flexible', '10:00 AM', '07:00 PM', 'Flexible', 'Mon-Fri', 1240, ext.info),
    ];
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Shift Management')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: ext.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Create Shift', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Today's coverage
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: ext.primaryGradient, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text("Today's Shift Coverage", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                Text('May 12, 2026', style: GoogleFonts.outfit(color: Colors.white60, fontSize: 12)),
              ]),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _coverageStat('4,218', 'Present', Colors.white),
                _coverageStat('310', 'WFH', Colors.white),
                _coverageStat('142', 'On Leave', Colors.white),
                _coverageStat('58', 'Absent', Colors.white),
              ]),
            ]),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Active Shifts'),
          const SizedBox(height: 12),
          ...shifts.map((s) => _ShiftCard(shift: s, ext: ext)),
          const SizedBox(height: 20),
          const SectionHeader(title: 'AI Shift Optimizer'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF4C1D95), Color(0xFF7C3AED)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text('Auto-assign optimal shifts this week', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 8),
              Text('AI will analyze skill requirements, employee preferences, rest periods, and compliance rules to suggest optimal shift assignments.',
                  style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12, height: 1.4)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF7C3AED)),
                child: const Text('Run AI Optimizer'),
              ),
            ]),
          ),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _coverageStat(String val, String label, Color color) {
    return Column(children: [
      Text(val, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
      Text(label, style: GoogleFonts.outfit(fontSize: 11, color: color.withOpacity(0.7))),
    ]);
  }
}

class _Shift {
  final String name, startTime, endTime, duration, days;
  final int employees;
  final Color color;
  _Shift(this.name, this.startTime, this.endTime, this.duration, this.days, this.employees, this.color);
}

class _ShiftCard extends StatelessWidget {
  final _Shift shift;
  final AppThemeExtension ext;
  const _ShiftCard({required this.shift, required this.ext});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
      child: Row(children: [
        Container(width: 4, height: 56, decoration: BoxDecoration(color: shift.color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(shift.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: ext.textPrimary)),
          const SizedBox(height: 4),
          Row(children: [
            Icon(Icons.schedule, size: 12, color: ext.textTertiary),
            const SizedBox(width: 4),
            Text('${shift.startTime} – ${shift.endTime}', style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
            const SizedBox(width: 10),
            Icon(Icons.calendar_today_outlined, size: 12, color: ext.textTertiary),
            const SizedBox(width: 4),
            Text(shift.days, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
          ]),
          const SizedBox(height: 4),
          Text('${shift.employees} employees assigned', style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
        ])),
        Column(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: shift.color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(shift.duration, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: shift.color))),
          const SizedBox(height: 8),
          Icon(Icons.edit_outlined, size: 16, color: ext.textTertiary),
        ]),
      ]),
    );
  }
}
