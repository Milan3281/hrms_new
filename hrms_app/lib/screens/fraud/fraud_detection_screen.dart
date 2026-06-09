import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class FraudDetectionScreen extends StatefulWidget {
  const FraudDetectionScreen({super.key});
  @override
  State<FraudDetectionScreen> createState() => _FraudDetectionScreenState();
}

class _FraudDetectionScreenState extends State<FraudDetectionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  final _incidents = [
    _FraudIncident('INC-0041', 'Buddy Punching', 'Rohit Singh', 88, 'High', 'Open',
        'Same device used by 2 employees within 3 minutes. Face mismatch detected.', 'Today 09:14 AM'),
    _FraudIncident('INC-0040', 'Location Spoofing', 'Unknown User', 72, 'High', 'Investigating',
        'Mock location flag detected on Android. Network triangulation mismatch of 4.2km.', 'Today 08:45 AM'),
    _FraudIncident('INC-0038', 'Overtime Fraud', 'Neha Patel', 65, 'Medium', 'Investigating',
        'OT hours 3.2σ above peer group. All OT claimed on payroll cutoff dates.', 'Yesterday'),
    _FraudIncident('INC-0035', 'Buddy Punching', 'Amit Kumar', 45, 'Low', 'Resolved',
        'Duplicate check-in within geo-fence. Employee confirmed was checking device.', '3 days ago'),
  ];

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Fraud Detection'),
        actions: [
          IconButton(icon: const Icon(Icons.tune_outlined), onPressed: () {}),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: ext.primary,
          unselectedLabelColor: ext.textSecondary,
          indicatorColor: ext.primary,
          labelStyle: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [Tab(text: 'Incidents'), Tab(text: 'Analytics'), Tab(text: 'Settings')],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _IncidentsTab(incidents: _incidents),
          _AnalyticsTab(),
          _FraudSettingsTab(),
        ],
      ),
    );
  }
}

class _FraudIncident {
  final String id, type, employee;
  final int score;
  final String severity, status, detail, time;
  _FraudIncident(this.id, this.type, this.employee, this.score, this.severity, this.status, this.detail, this.time);
}

class _IncidentsTab extends StatelessWidget {
  final List<_FraudIncident> incidents;
  const _IncidentsTab({required this.incidents});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary
        Row(children: [
          _statChip('4', 'Total', ext.primary, ext),
          const SizedBox(width: 8),
          _statChip('2', 'Open', ext.error, ext),
          const SizedBox(width: 8),
          _statChip('1', 'Investigating', ext.warning, ext),
          const SizedBox(width: 8),
          _statChip('1', 'Resolved', ext.success, ext),
        ]),
        const SizedBox(height: 16),
        ...incidents.map((i) => _IncidentCard(incident: i, ext: ext)),
      ],
    );
  }

  Widget _statChip(String val, String label, Color color, AppThemeExtension ext) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.2))),
      child: Column(children: [
        Text(val, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: GoogleFonts.outfit(fontSize: 10, color: ext.textSecondary)),
      ]),
    ));
  }
}

class _IncidentCard extends StatelessWidget {
  final _FraudIncident incident;
  final AppThemeExtension ext;
  const _IncidentCard({required this.incident, required this.ext});
  @override
  Widget build(BuildContext context) {
    Color sevColor = incident.severity == 'High' ? ext.error : incident.severity == 'Medium' ? ext.warning : ext.success;
    StatusType st = incident.status == 'Open' ? StatusType.error : incident.status == 'Investigating' ? StatusType.warning : StatusType.success;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: incident.status == 'Open' ? ext.error.withOpacity(0.3) : ext.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: sevColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
              child: Text(incident.id, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: sevColor))),
          const SizedBox(width: 8),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: ext.surfaceVariant, borderRadius: BorderRadius.circular(6)),
              child: Text(incident.type, style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary))),
          const Spacer(),
          StatusBadge(label: incident.status, type: st),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          UserAvatar(name: incident.employee, size: 32),
          const SizedBox(width: 8),
          Text(incident.employee, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: sevColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                Text('Fraud Score: ', style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
                Text('${incident.score}', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: sevColor)),
              ])),
        ]),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: ext.surfaceVariant, borderRadius: BorderRadius.circular(8)),
            child: Text(incident.detail, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary, height: 1.4))),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(incident.time, style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
          if (incident.status != 'Resolved')
            TextButton(onPressed: () {}, child: Text('Investigate', style: GoogleFonts.outfit(color: ext.primary, fontSize: 12, fontWeight: FontWeight.w600))),
        ]),
      ]),
    );
  }
}

class _AnalyticsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeader(title: 'Fraud Types Distribution'),
      const SizedBox(height: 12),
      ...[
        _FraudType('Buddy Punching', 12, ext.error, 0.45),
        _FraudType('Location Spoofing', 7, ext.warning, 0.28),
        _FraudType('Overtime Fraud', 5, ext.accent, 0.18),
        _FraudType('Other', 2, ext.info, 0.09),
      ].map((f) => _FraudTypeRow(f: f, ext: ext)),
      const SizedBox(height: 20),
      const SectionHeader(title: 'Detection Summary'),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
        child: Column(children: [
          InfoRow(icon: Icons.calendar_month_outlined, label: 'This Month Incidents', value: '26 flagged', iconColor: ext.error),
          InfoRow(icon: Icons.check_circle_outline, label: 'Auto-resolved', value: '18 (69%)', iconColor: ext.success),
          InfoRow(icon: Icons.savings_outlined, label: 'Estimated Savings', value: '₹48,200', iconColor: ext.primary),
          InfoRow(icon: Icons.speed_outlined, label: 'Avg Detection Time', value: '2.4 minutes', iconColor: ext.info),
        ]),
      ),
    ]));
  }
}

class _FraudType { final String name; final int count; final Color color; final double ratio; _FraudType(this.name, this.count, this.color, this.ratio); }

class _FraudTypeRow extends StatelessWidget {
  final _FraudType f;
  final AppThemeExtension ext;
  const _FraudTypeRow({required this.f, required this.ext});
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
      SizedBox(width: 140, child: Text(f.name, style: GoogleFonts.outfit(fontSize: 13, color: ext.textPrimary))),
      Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: f.ratio, backgroundColor: f.color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(f.color), minHeight: 8))),
      const SizedBox(width: 10),
      Text('${f.count}', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: f.color)),
    ]));
  }
}

class _FraudSettingsTab extends StatefulWidget {
  @override
  State<_FraudSettingsTab> createState() => _FraudSettingsTabState();
}

class _FraudSettingsTabState extends State<_FraudSettingsTab> {
  bool _buddyPunching = true;
  bool _locationSpoof = true;
  bool _otFraud = true;
  bool _autoTicket = true;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return ListView(padding: const EdgeInsets.all(16), children: [
      _settingToggle('Buddy Punching Detection', 'Face + device fingerprint check', _buddyPunching, (v) => setState(() => _buddyPunching = v), ext),
      _settingToggle('Location Spoofing Detection', 'Mock GPS + velocity cross-check', _locationSpoof, (v) => setState(() => _locationSpoof = v), ext),
      _settingToggle('Overtime Fraud Detection', 'Statistical anomaly scoring', _otFraud, (v) => setState(() => _otFraud = v), ext),
      _settingToggle('Auto-create Ticket on Flag', 'Assign to HR on high score', _autoTicket, (v) => setState(() => _autoTicket = v), ext),
      const SizedBox(height: 16),
      const SectionHeader(title: 'Fraud Score Threshold'),
      const SizedBox(height: 8),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Auto-flag threshold', style: GoogleFonts.outfit(fontSize: 13, color: ext.textPrimary)),
              Text('60 / 100', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: ext.error)),
            ]),
            Slider(value: 60, min: 30, max: 90, divisions: 12, activeColor: ext.error, onChanged: (_) {}),
          ])),
    ]);
  }

  Widget _settingToggle(String title, String subtitle, bool value, Function(bool) onChanged, AppThemeExtension ext) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: ext.border)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: ext.textPrimary)),
          Text(subtitle, style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
        ])),
        Switch.adaptive(value: value, onChanged: onChanged, activeColor: ext.success),
      ]),
    );
  }
}
