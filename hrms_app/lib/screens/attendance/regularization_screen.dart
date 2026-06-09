import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class RegularizationScreen extends StatelessWidget {
  const RegularizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final records = [
      _RegRecord('May 8, 2026', 'Late Mark', '09:52 AM', 'Present', 'Traffic jam on Outer Ring Road'),
      _RegRecord('May 6, 2026', 'Missing Checkout', '09:01 AM', '--:-- (Auto)', 'Battery died, forgot to checkout'),
      _RegRecord('Apr 28, 2026', 'Absent (Wrong)', '--:--', '--:--', 'Was on approved travel'),
    ];

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Attendance Regularization')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: ext.info.withOpacity(0.07), borderRadius: BorderRadius.circular(12), border: Border.all(color: ext.info.withOpacity(0.2))),
            child: Row(children: [
              Icon(Icons.info_outline, color: ext.info, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text('Submit regularization requests for incorrect attendance records. HR will review within 48 hours.',
                  style: GoogleFonts.outfit(fontSize: 12, color: ext.info, height: 1.4))),
            ])),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Records Needing Attention'),
        const SizedBox(height: 12),
        ...records.map((r) => _RegCard(rec: r)),
        const SizedBox(height: 80),
      ]),
    );
  }
}

class _RegRecord { final String date, issue, checkIn, checkOut, reason; _RegRecord(this.date, this.issue, this.checkIn, this.checkOut, this.reason); }

class _RegCard extends StatefulWidget {
  final _RegRecord rec;
  const _RegCard({required this.rec});
  @override
  State<_RegCard> createState() => _RegCardState();
}

class _RegCardState extends State<_RegCard> {
  bool _expanded = false;
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
      child: Column(children: [
        InkWell(onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(14),
          child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
            Container(padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: ext.warning.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.edit_calendar_outlined, color: ext.warning, size: 18)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.rec.date, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
              Text(widget.rec.issue, style: GoogleFonts.outfit(fontSize: 11, color: ext.warning, fontWeight: FontWeight.w500)),
            ])),
            const StatusBadge(label: 'Pending', type: StatusType.warning),
            const SizedBox(width: 8),
            Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: ext.textTertiary),
          ])),
        ),
        if (_expanded) Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Divider(color: ext.border),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _timeBox('Recorded In', widget.rec.checkIn, ext.success, ext)),
              const SizedBox(width: 10),
              Expanded(child: _timeBox('Recorded Out', widget.rec.checkOut, ext.error, ext)),
            ]),
            const SizedBox(height: 12),
            TextField(
              style: TextStyle(color: ext.textPrimary),
              decoration: InputDecoration(
                labelText: 'Reason for Regularization',
                hintText: widget.rec.reason,
                prefixIcon: const Icon(Icons.notes_outlined),
                filled: true,
                fillColor: ext.surface,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () {}, child: const Text('Discard'))),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: ElevatedButton(onPressed: () {}, child: const Text('Submit Request'))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _timeBox(String label, String time, Color color, AppThemeExtension ext) {
    return Container(padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: color.withOpacity(0.06), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.2))),
        child: Column(children: [
          Text(time, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: color)),
          Text(label, style: GoogleFonts.outfit(fontSize: 10, color: ext.textSecondary)),
        ]));
  }
}
