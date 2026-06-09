import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

// ══════════════════════════════════════════════════════════════
//  SHIFT MANAGEMENT SCREEN
// ══════════════════════════════════════════════════════════════
class ShiftManagementScreen extends StatelessWidget {
  const ShiftManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final shifts = [
      _Shift('Morning Shift', '09:00 AM', '06:00 PM', '9h', 'Mon-Fri', 3240, AppColors.success),
      _Shift('Evening Shift', '02:00 PM', '11:00 PM', '9h', 'Mon-Sat', 840, AppColors.warning),
      _Shift('Night Shift', '10:00 PM', '07:00 AM', '9h', 'All Days', 210, AppColors.accent),
      _Shift('Flexible', '10:00 AM', '07:00 PM', 'Flexible', 'Mon-Fri', 1240, AppColors.info),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Shift Management')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Create Shift', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Today's coverage
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16)),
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
          ...shifts.map((s) => _ShiftCard(shift: s)),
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
  const _ShiftCard({required this.shift});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        Container(width: 4, height: 56, decoration: BoxDecoration(color: shift.color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(shift.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.schedule, size: 12, color: AppColors.textTertiary),
            const SizedBox(width: 4),
            Text('${shift.startTime} – ${shift.endTime}', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(width: 10),
            const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.textTertiary),
            const SizedBox(width: 4),
            Text(shift.days, style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
          ]),
          const SizedBox(height: 4),
          Text('${shift.employees} employees assigned', style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textTertiary)),
        ])),
        Column(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: shift.color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(shift.duration, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: shift.color))),
          const SizedBox(height: 8),
          Icon(Icons.edit_outlined, size: 16, color: AppColors.textTertiary),
        ]),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  OVERTIME SCREEN
// ══════════════════════════════════════════════════════════════
class OvertimeScreen extends StatelessWidget {
  const OvertimeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final requests = [
      _OTReq('Priya Sharma', 'May 11', '3h 30m', '₹1,837', 'Pending'),
      _OTReq('Rohit Singh', 'May 10', '4h 00m', '₹1,600', 'Approved'),
      _OTReq('Amit Kumar', 'May 9', '2h 15m', '₹945', 'Approved'),
      _OTReq('Neha Patel', 'May 8', '5h 00m', '₹2,500', 'Pending'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Overtime Management')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: _otStat('₹28,400', 'OT Cost\nThis Month', AppColors.warning)),
            const SizedBox(width: 12),
            Expanded(child: _otStat('342h', 'OT Hours\nThis Month', AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(child: _otStat('3', 'Fraud\nFlags', AppColors.error)),
          ]),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Overtime Requests'),
          const SizedBox(height: 12),
          ...requests.map((r) => _OTCard(req: r)),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _otStat(String val, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.2))),
      child: Column(children: [
        Text(val, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 10, color: AppColors.textSecondary)),
      ]),
    );
  }
}

class _OTReq { final String name, date, duration, amount, status; _OTReq(this.name, this.date, this.duration, this.amount, this.status); }

class _OTCard extends StatelessWidget {
  final _OTReq req;
  const _OTCard({required this.req});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        UserAvatar(name: req.name, size: 40),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(req.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary)),
          Text('${req.date} · ${req.duration} OT · ${req.amount}', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
        ])),
        StatusBadge(label: req.status, type: req.status == 'Approved' ? StatusType.success : StatusType.warning),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  SKILL DNA PROFILE SCREEN
// ══════════════════════════════════════════════════════════════
class SkillDNAScreen extends StatelessWidget {
  const SkillDNAScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final skills = [
      _Skill('Flutter', 'Mobile', 90, AppColors.primary),
      _Skill('Dart', 'Mobile', 85, AppColors.primary),
      _Skill('React', 'Frontend', 70, AppColors.info),
      _Skill('Java', 'Backend', 75, AppColors.success),
      _Skill('PostgreSQL', 'Database', 65, AppColors.warning),
      _Skill('AWS', 'DevOps', 55, AppColors.accent),
      _Skill('UI/UX Design', 'Design', 80, AppColors.error),
      _Skill('Agile/Scrum', 'Process', 90, AppColors.success),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Skill DNA Profile'), actions: [
        TextButton(onPressed: () {}, child: Text('Edit Skills', style: GoogleFonts.outfit(color: AppColors.primary, fontWeight: FontWeight.w500))),
      ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Profile header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              const UserAvatar(name: 'Rahul Kumar', size: 52),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Rahul Kumar', style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                Text('Senior Developer · Level L4', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                  const SizedBox(width: 4),
                  Text('87/100 Skill Score', style: GoogleFonts.outfit(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                ]),
              ]),
            ]),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Technical Skills'),
          const SizedBox(height: 12),
          ...skills.map((s) => _SkillBar(skill: s)),
          const SizedBox(height: 20),

          // Skill gap
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.warning.withOpacity(0.06), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.warning.withOpacity(0.2))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.trending_up, color: AppColors.warning, size: 18),
                const SizedBox(width: 8),
                Text('Skill Gap for L5 Role', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
              ]),
              const SizedBox(height: 12),
              ...[
                _gapRow('Kubernetes', 55, 80, AppColors.warning),
                _gapRow('System Design', 60, 85, AppColors.warning),
                _gapRow('Go Language', 20, 70, AppColors.error),
              ],
            ]),
          ),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _gapRow(String skill, int current, int required, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(skill, style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textPrimary)),
          Text('$current% → $required%', style: GoogleFonts.outfit(fontSize: 11, color: color)),
        ]),
        const SizedBox(height: 4),
        Stack(children: [
          Container(height: 6, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4))),
          FractionallySizedBox(widthFactor: current / 100,
              child: Container(height: 6, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)))),
        ]),
      ]),
    );
  }
}

class _Skill { final String name, category; final int level; final Color color; _Skill(this.name, this.category, this.level, this.color); }

class _SkillBar extends StatelessWidget {
  final _Skill skill;
  const _SkillBar({required this.skill});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        SizedBox(width: 110, child: Text(skill.name, style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textPrimary))),
        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: skill.level / 100, backgroundColor: skill.color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation(skill.color), minHeight: 8))),
        const SizedBox(width: 10),
        Text('${skill.level}%', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: skill.color)),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  WELLNESS TRACKING SCREEN
// ══════════════════════════════════════════════════════════════
class WellnessScreen extends StatefulWidget {
  const WellnessScreen({super.key});
  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  int? _selectedMood;
  final _moods = ['😞', '😐', '🙂', '😊', '😄'];
  final _moodLabels = ['Stressed', 'Okay', 'Good', 'Great', 'Excellent'];

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      appBar: AppBar(title: const Text('Wellness & Mood')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Weekly mood survey
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20)),
            child: Column(children: [
              Text('How are you feeling this week?', style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('Your responses are anonymous and help us support you better.', textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(5, (i) {
                final selected = _selectedMood == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMood = i),
                  child: Column(children: [
                    AnimatedContainer(duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.all(selected ? 10 : 6),
                        decoration: BoxDecoration(color: selected ? Colors.white.withOpacity(0.2) : Colors.transparent, shape: BoxShape.circle,
                            border: Border.all(color: selected ? Colors.white : Colors.transparent, width: 2)),
                        child: Text(_moods[i], style: TextStyle(fontSize: selected ? 30 : 24))),
                    const SizedBox(height: 6),
                    Text(_moodLabels[i], style: GoogleFonts.outfit(color: selected ? Colors.white : Colors.white54, fontSize: 10)),
                  ]),
                );
              })),
              if (_selectedMood != null) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF7C3AED), minimumSize: const Size(double.infinity, 42)),
                  child: const Text('Submit Weekly Check-in'),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 20),

          // Burnout score
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.monitor_heart_outlined, color: AppColors.warning, size: 20),
                const SizedBox(width: 8),
                Text('Your Burnout Score', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
                const Spacer(),
                const StatusBadge(label: 'Medium', type: StatusType.warning),
              ]),
              const SizedBox(height: 14),
              ClipRRect(borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: 0.42, backgroundColor: AppColors.warning.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation(AppColors.warning), minHeight: 12)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('42/100', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.warning)),
                Text('Moderate burnout signals detected', style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary)),
              ]),
              const SizedBox(height: 12),
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),
              Text('Contributing Signals:', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              ...[
                _signalRow('Overtime Hours', 'High (22h this week)', AppColors.warning),
                _signalRow('Leave Not Taken', '60 days since last leave', AppColors.error),
                _signalRow('Weekend Work', '2 out of last 3 weekends', AppColors.warning),
              ],
            ]),
          ),
          const SizedBox(height: 20),

          // Wellness resources
          const SectionHeader(title: 'Wellness Resources'),
          const SizedBox(height: 12),
          ...[
            _WResource('5-Minute Mindfulness', 'Guided breathing exercise', Icons.self_improvement_outlined, AppColors.success),
            _WResource('Work-Life Balance Tips', '10 proven strategies', Icons.balance_outlined, AppColors.info),
            _WResource('Talk to EAP Counsellor', 'Free & confidential support', Icons.support_outlined, AppColors.primary),
          ].map((r) => _ResourceCard(res: r)),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _signalRow(String signal, String detail, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(signal, style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textPrimary)),
        const Spacer(),
        Text(detail, style: GoogleFonts.outfit(fontSize: 11, color: color)),
      ]),
    );
  }
}

class _WResource { final String title, desc; final IconData icon; final Color color; _WResource(this.title, this.desc, this.icon, this.color); }
class _ResourceCard extends StatelessWidget {
  final _WResource res;
  const _ResourceCard({required this.res});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: res.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(res.icon, color: res.color, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(res.title, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary)),
          Text(res.desc, style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
        ])),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.textTertiary),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  GIG MARKETPLACE SCREEN
// ══════════════════════════════════════════════════════════════
class GigMarketplaceScreen extends StatelessWidget {
  const GigMarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final gigs = [
      _Gig('Flutter UI Revamp', 'Engineering', ['Flutter', 'Dart', 'UI/UX'], '2 weeks', 200, 'Ravi Sharma'),
      _Gig('Data Pipeline Automation', 'Data', ['Python', 'AWS', 'ETL'], '1 week', 80, 'Data Team'),
      _Gig('HR Portal Content Audit', 'HR', ['Writing', 'HR Policy'], '3 days', 40, 'Meena Iyer'),
      _Gig('Sales Dashboard Design', 'Design', ['Figma', 'UI/UX', 'Data Viz'], '1 week', 120, 'Sales Dept'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Internal Gig Marketplace')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: AppColors.accent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Post Gig', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.lightbulb_outline, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text('AI matched 3 gigs for your skills! Explore opportunities and earn recognition.',
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 12, height: 1.4))),
            ]),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Available Gigs'),
          const SizedBox(height: 12),
          ...gigs.map((g) => _GigCard(gig: g)),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }
}

class _Gig { final String title, department, duration, postedBy; final List<String> skills; final int points; _Gig(this.title, this.department, this.skills, this.duration, this.points, this.postedBy); }

class _GigCard extends StatelessWidget {
  final _Gig gig;
  const _GigCard({required this.gig});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(gig.title, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
              child: Text('+${gig.points} pts', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accent))),
        ]),
        const SizedBox(height: 6),
        Text('Posted by ${gig.postedBy} · ${gig.duration}', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        Wrap(spacing: 6, children: gig.skills.map((s) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(6)),
          child: Text(s, style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary)),
        )).toList()),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity,
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.accent, side: const BorderSide(color: AppColors.accent),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('Apply for this Gig'),
          ),
        ),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  PAYROLL SIMULATOR SCREEN
// ══════════════════════════════════════════════════════════════
class PayrollSimulatorScreen extends StatefulWidget {
  const PayrollSimulatorScreen({super.key});
  @override
  State<PayrollSimulatorScreen> createState() => _PayrollSimulatorScreenState();
}

class _PayrollSimulatorScreenState extends State<PayrollSimulatorScreen> {
  double _ctc = 1200000;
  double _basic = 0.5;
  double _hra = 0.4;

  double get monthly => _ctc / 12;
  double get basicMonthly => monthly * _basic;
  double get hraMonthly => basicMonthly * _hra;
  double get gross => monthly;
  double get pf => basicMonthly * 0.12;
  double get tds => gross * 0.1;
  double get net => gross - pf - tds;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Payroll Simulator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              Text('Annual CTC', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12)),
              Text('₹${(_ctc / 100000).toStringAsFixed(1)}L', style: GoogleFonts.outfit(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Monthly Gross: ₹${monthly.toStringAsFixed(0)}', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 20),

          Text('Adjust CTC', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          Slider(value: _ctc, min: 300000, max: 5000000, divisions: 47, activeColor: AppColors.primary,
              label: '₹${(_ctc / 100000).toStringAsFixed(1)}L',
              onChanged: (v) => setState(() => _ctc = v)),
          const SizedBox(height: 8),
          Text('Basic % of CTC', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          Slider(value: _basic, min: 0.3, max: 0.7, divisions: 8, activeColor: AppColors.success,
              label: '${(_basic * 100).toInt()}%',
              onChanged: (v) => setState(() => _basic = v)),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              _simRow('Basic Salary', '₹${basicMonthly.toStringAsFixed(0)}/mo', false),
              _simRow('HRA', '₹${hraMonthly.toStringAsFixed(0)}/mo', false),
              _simRow('Gross Monthly', '₹${gross.toStringAsFixed(0)}', true),
              const Divider(color: AppColors.border),
              _simRow('PF (12%)', '₹${pf.toStringAsFixed(0)}', false, isDeduction: true),
              _simRow('TDS (Est.)', '₹${tds.toStringAsFixed(0)}', false, isDeduction: true),
              const Divider(color: AppColors.border),
              _simRow('NET IN-HAND', '₹${net.toStringAsFixed(0)}/mo', true, isNet: true),
            ]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
            label: const Text('Export as PDF Advisory'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
          ),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _simRow(String label, String value, bool bold, {bool isDeduction = false, bool isNet = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(label, style: GoogleFonts.outfit(fontSize: bold ? 14 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: AppColors.textPrimary))),
        Text(value, style: GoogleFonts.outfit(fontSize: bold ? 14 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: isNet ? AppColors.success : isDeduction ? AppColors.error : AppColors.textPrimary)),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  RULE ENGINE SCREEN
// ══════════════════════════════════════════════════════════════
class RuleEngineScreen extends StatelessWidget {
  const RuleEngineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final rules = [
      _Rule('HRA Calculation', 'Payroll', 'IF grade >= L3 THEN hra = 0.40 × basic', true),
      _Rule('ESI Applicability', 'Compliance', 'IF gross ≤ ₹21,000 THEN esic = true', true),
      _Rule('Overtime Rate - Sunday', 'Attendance', 'IF day_type = Sunday THEN ot_rate = 2.0×', true),
      _Rule('Medical Certificate', 'Leave', 'IF sick_leave_days > 3 THEN require_cert = true', false),
      _Rule('Late Mark Rule', 'Attendance', 'IF late_minutes > 30 THEN mark = half_day', true),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('No-Code Rule Engine'), actions: [
        TextButton(onPressed: () {}, child: Text('+ New Rule', style: GoogleFonts.outfit(color: AppColors.primary, fontWeight: FontWeight.w600))),
      ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.warning.withOpacity(0.07), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.warning.withOpacity(0.2))),
            child: Row(children: [
              const Icon(Icons.info_outline, color: AppColors.warning, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text('Rules are applied in priority order. Changes take effect next payroll run.', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.warning))),
            ]),
          ),
          const SizedBox(height: 16),
          ...rules.map((r) => _RuleCard(rule: r)),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }
}

class _Rule { final String name, category, condition; final bool isActive; _Rule(this.name, this.category, this.condition, this.isActive); }

class _RuleCard extends StatefulWidget {
  final _Rule rule;
  const _RuleCard({required this.rule});
  @override
  State<_RuleCard> createState() => _RuleCardState();
}
class _RuleCardState extends State<_RuleCard> {
  late bool _active;
  @override void initState() { super.initState(); _active = widget.rule.isActive; }
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
              child: Text(widget.rule.category, style: GoogleFonts.outfit(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600))),
          const Spacer(),
          Switch.adaptive(value: _active, onChanged: (v) => setState(() => _active = v), activeColor: AppColors.success),
        ]),
        const SizedBox(height: 6),
        Text(widget.rule.name, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(8)),
            child: Text(widget.rule.condition, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontFamily: 'monospace'))),
        const SizedBox(height: 8),
        Row(children: [
          _ruleBtn(Icons.play_circle_outline, 'Simulate', AppColors.primary),
          const SizedBox(width: 8),
          _ruleBtn(Icons.edit_outlined, 'Edit', AppColors.warning),
          const SizedBox(width: 8),
          _ruleBtn(Icons.history_outlined, 'History', AppColors.textSecondary),
        ]),
      ]),
    );
  }
  Widget _ruleBtn(IconData icon, String label, Color color) {
    return GestureDetector(onTap: () {},
      child: Row(children: [Icon(icon, size: 14, color: color), const SizedBox(width: 4), Text(label, style: GoogleFonts.outfit(fontSize: 11, color: color, fontWeight: FontWeight.w500))]),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  ORG CHART SCREEN
// ══════════════════════════════════════════════════════════════
class OrgChartScreen extends StatelessWidget {
  const OrgChartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      appBar: AppBar(title: const Text('Organization Chart'), actions: [
        IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        IconButton(icon: const Icon(Icons.filter_alt_outlined), onPressed: () {}),
      ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          _OrgNode('Rajesh Patel', 'CEO & Founder', true, null),
          const SizedBox(height: 8),
          _connector(),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _OrgNode('Meena Iyer', 'HR Director', false, null),
            _OrgNode('Suresh Gupta', 'CTO', false, null),
            _OrgNode('Priya Das', 'CFO', false, null),
          ]),
          const SizedBox(height: 8),
          _connector(),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _OrgNode('Ravi Sharma', 'Eng Manager', false, null),
            _OrgNode('Anita Roy', 'QA Lead', false, null),
            _OrgNode('Dev Nair', 'DevOps Lead', false, null),
          ]),
          const SizedBox(height: 8),
          _connector(),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            _OrgNode('Priya S', 'Sr Developer', false, null),
            _OrgNode('Rohit S', 'Developer', false, null),
            _OrgNode('Amit K', 'Designer', false, null),
            _OrgNode('Neha P', 'QA Eng', false, null),
          ]),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }
  Widget _connector() => Container(height: 24, width: 2, color: AppColors.border, margin: const EdgeInsets.symmetric(vertical: 4));
}

class _OrgNode extends StatelessWidget {
  final String name, role;
  final bool isTop;
  final VoidCallback? onTap;
  const _OrgNode(this.name, this.role, this.isTop, this.onTap);
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isTop ? 180 : 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isTop ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isTop ? AppColors.primary : AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(children: [
          UserAvatar(name: name, size: isTop ? 44 : 32, backgroundColor: isTop ? Colors.white.withOpacity(0.3) : null),
          const SizedBox(height: 6),
          Text(name, textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: isTop ? 13 : 11, fontWeight: FontWeight.w600, color: isTop ? Colors.white : AppColors.textPrimary)),
          Text(role, textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 10, color: isTop ? Colors.white70 : AppColors.textSecondary)),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  AUDIT LOGS SCREEN
// ══════════════════════════════════════════════════════════════
class AuditLogsScreen extends StatelessWidget {
  const AuditLogsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final logs = [
      _AuditLog('PAYROLL_APPROVED', 'Meena Iyer', 'payroll_runs', 'May 25 Run Approved', '09:14 AM', AppColors.success),
      _AuditLog('EMPLOYEE_UPDATED', 'Ravi Sharma', 'employees', 'Salary revised for EMP0042', '09:02 AM', AppColors.primary),
      _AuditLog('LEAVE_STATUS_CHANGED', 'Manager Portal', 'leave_requests', 'Leave LV-2024 approved', '08:45 AM', AppColors.info),
      _AuditLog('USER_LOGIN_FAILED', 'Unknown', 'auth', '5 failed attempts - IP 192.168.1.104', '08:30 AM', AppColors.error),
      _AuditLog('RULE_UPDATED', 'Admin', 'rule_definitions', 'OT rule multiplier changed to 2.0', '08:15 AM', AppColors.warning),
      _AuditLog('DOCUMENT_DOWNLOADED', 'HR Portal', 'documents', 'EMP0055 payslip downloaded', 'Yesterday', AppColors.accent),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Blockchain Audit Logs'), actions: [
        IconButton(icon: const Icon(Icons.verified_outlined), onPressed: () {}, tooltip: 'Verify Chain Integrity'),
        IconButton(icon: const Icon(Icons.download_outlined), onPressed: () {}),
      ]),
      body: Column(children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: AppColors.success.withOpacity(0.05),
          child: Row(children: [
            const Icon(Icons.lock_outlined, color: AppColors.success, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text('Hash chain verified · 100% integrity · 48,291 records',
                style: GoogleFonts.outfit(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w500))),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (_, i) => _AuditCard(log: logs[i]),
          ),
        ),
      ]),
    );
  }
}

class _AuditLog { final String event, actor, entity, detail, time; final Color color; _AuditLog(this.event, this.actor, this.entity, this.detail, this.time, this.color); }

class _AuditCard extends StatelessWidget {
  final _AuditLog log;
  const _AuditCard({required this.log});
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: log.color, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: log.color.withOpacity(0.08), borderRadius: BorderRadius.circular(4)),
                child: Text(log.event, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: log.color))),
          ]),
          const SizedBox(height: 4),
          Text(log.detail, style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textPrimary)),
          Text('Actor: ${log.actor} · Entity: ${log.entity}', style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(log.time, style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textTertiary)),
          const SizedBox(height: 4),
          const Icon(Icons.link_outlined, size: 13, color: AppColors.primary),
        ]),
      ]),
    );
  }
}
