import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SkillDNAScreen extends StatelessWidget {
  const SkillDNAScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
          Text('\$current% → \$required%', style: GoogleFonts.outfit(fontSize: 11, color: color)),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        SizedBox(width: 110, child: Text(skill.name, style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textPrimary))),
        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: skill.level / 100, backgroundColor: skill.color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation(skill.color), minHeight: 8))),
        const SizedBox(width: 10),
        Text('\${skill.level}%', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: skill.color)),
      ]),
    );
  }
}
