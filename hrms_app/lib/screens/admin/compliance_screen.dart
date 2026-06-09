import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ComplianceScreen extends StatelessWidget {
  const ComplianceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    
    final items = [
      _Comp('Provident Fund (EPF)', 'PF', 'Compliant', 'Jun 15, 2026', ext.success),
      _Comp("Employee State Insurance", 'ESI', 'Compliant', 'Jun 15, 2026', ext.success),
      _Comp('Tax Deducted at Source', 'TDS', 'Due Soon', 'May 31, 2026', ext.warning),
      _Comp('Professional Tax', 'PT', 'Compliant', 'Jun 30, 2026', ext.success),
      _Comp('Labour Welfare Fund', 'LWF', 'Pending', 'May 31, 2026', ext.error),
      _Comp('Form 16 / 16A', 'IT', 'In Progress', 'Jun 15, 2026', ext.info),
    ];

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Compliance Dashboard'), actions: [
        IconButton(icon: const Icon(Icons.download_outlined), onPressed: () {}),
      ]),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Overview
        Row(children: [
          _compStat('4', 'Compliant', ext.success, ext),
          const SizedBox(width: 8),
          _compStat('1', 'Due Soon', ext.warning, ext),
          const SizedBox(width: 8),
          _compStat('1', 'Pending', ext.error, ext),
        ]),
        const SizedBox(height: 20),

        // Deadline calendar
        Container(padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.calendar_today_outlined, color: ext.primary, size: 16),
                const SizedBox(width: 8),
                Text('Upcoming Deadlines', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: ext.textPrimary)),
              ]),
              const SizedBox(height: 12),
              _deadlineRow('TDS Deposit', '31 May', ext.warning, 19, ext),
              _deadlineRow('LWF Payment', '31 May', ext.error, 19, ext),
              _deadlineRow('PF ECR Filing', '15 Jun', ext.success, 34, ext),
              _deadlineRow('Form 16 Issue', '15 Jun', ext.info, 34, ext),
            ])),
        const SizedBox(height: 20),

        const SectionHeader(title: 'Statutory Requirements'),
        const SizedBox(height: 12),
        ...items.map((c) => _CompCard(comp: c, ext: ext)),
        const SizedBox(height: 80),
      ])),
    );
  }

  Widget _compStat(String val, String label, Color color, AppThemeExtension ext) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.2))),
      child: Column(children: [
        Text(val, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
      ]),
    ));
  }

  Widget _deadlineRow(String name, String date, Color color, int daysLeft, AppThemeExtension ext) {
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 10),
      Expanded(child: Text(name, style: GoogleFonts.outfit(fontSize: 13, color: ext.textPrimary))),
      Text(date, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
      const SizedBox(width: 8),
      Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
          child: Text('\$daysLeft days', style: GoogleFonts.outfit(fontSize: 10, color: color, fontWeight: FontWeight.w600))),
    ]));
  }
}

class _Comp { final String name, code, status, deadline; final Color color; _Comp(this.name, this.code, this.status, this.deadline, this.color); }

class _CompCard extends StatelessWidget {
  final _Comp comp;
  final AppThemeExtension ext;
  const _CompCard({required this.comp, required this.ext});
  @override
  Widget build(BuildContext context) {
    StatusType st = comp.status == 'Compliant' ? StatusType.success : comp.status == 'Due Soon' ? StatusType.warning : comp.status == 'Pending' ? StatusType.error : StatusType.info;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: ext.border)),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: comp.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Center(child: Text(comp.code, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w800, color: comp.color)))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(comp.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
          Text('Due: \${comp.deadline}', style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
        ])),
        StatusBadge(label: comp.status, type: st),
      ]),
    );
  }
}
