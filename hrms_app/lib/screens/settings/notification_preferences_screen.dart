import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});
  @override
  State<NotificationPreferencesScreen> createState() => _NotifPrefState();
}

class _NotifPrefState extends State<NotificationPreferencesScreen> {
  final prefs = {
    'Leave Updates': [true, true, false],
    'Attendance Alerts': [true, false, false],
    'Payroll Notifications': [true, true, false],
    'Task Reminders': [true, true, true],
    'Chat Messages': [true, false, false],
    'AI Insights': [false, true, false],
    'System Announcements': [true, true, true],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Preferences')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // DND
          Container(padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.do_not_disturb_on_outlined, color: AppColors.accent, size: 20),
                  const SizedBox(width: 8),
                  Text('Do Not Disturb', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
                  const Spacer(),
                  Switch.adaptive(value: true, onChanged: (_) {}, activeColor: AppColors.accent),
                ]),
                Text('10:00 PM – 07:00 AM daily', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
              ])),
          const SizedBox(height: 20),

          // Channel headers
          Table(columnWidths: const {0: FlexColumnWidth(3), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1), 3: FlexColumnWidth(1)},
              children: [
                TableRow(children: [
                  const SizedBox(),
                  ...[Icons.notifications_outlined, Icons.mail_outline, Icons.sms_outlined].map((icon) => Center(child: Icon(icon, size: 18, color: AppColors.textSecondary))),
                ]),
                ...prefs.entries.map((e) => TableRow(
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5))),
                    children: [
                      Padding(padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(e.key, style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textPrimary))),
                      ...List.generate(3, (i) => Center(child: Checkbox(
                        value: e.value[i], onChanged: (v) => setState(() => e.value[i] = v ?? false),
                        activeColor: AppColors.primary, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ))),
                    ])),
              ]),
          const SizedBox(height: 20),
          GradientButton(label: 'Save Preferences', width: double.infinity, onPressed: () => Navigator.pop(context)),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}
