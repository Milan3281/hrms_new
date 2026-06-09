import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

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
