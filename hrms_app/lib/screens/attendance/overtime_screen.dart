import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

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
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Overtime Management')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: _otStat('₹28,400', 'OT Cost\nThis Month', ext.warning, ext)),
            const SizedBox(width: 12),
            Expanded(child: _otStat('342h', 'OT Hours\nThis Month', ext.primary, ext)),
            const SizedBox(width: 12),
            Expanded(child: _otStat('3', 'Fraud\nFlags', ext.error, ext)),
          ]),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Overtime Requests'),
          const SizedBox(height: 12),
          ...requests.map((r) => _OTCard(req: r, ext: ext)),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _otStat(String val, String label, Color color, AppThemeExtension ext) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.2))),
      child: Column(children: [
        Text(val, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 10, color: ext.textSecondary)),
      ]),
    );
  }
}

class _OTReq { final String name, date, duration, amount, status; _OTReq(this.name, this.date, this.duration, this.amount, this.status); }

class _OTCard extends StatelessWidget {
  final _OTReq req;
  final AppThemeExtension ext;
  const _OTCard({required this.req, required this.ext});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
      child: Row(children: [
        UserAvatar(name: req.name, size: 40),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(req.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
          Text('${req.date} · ${req.duration} OT · ${req.amount}', style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
        ])),
        StatusBadge(label: req.status, type: req.status == 'Approved' ? StatusType.success : StatusType.warning),
      ]),
    );
  }
}
