import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class PolicyScreen extends StatelessWidget {
  const PolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final policies = [
      _Policy('Work From Home Policy v2.0', 'Effective Jun 1, 2026', false, 'Required', 'May 31, 2026'),
      _Policy('Code of Conduct 2026', 'Effective Jan 1, 2026', true, 'Acknowledged', null),
      _Policy('Data Privacy Policy v3.1', 'Effective Mar 15, 2026', true, 'Acknowledged', null),
      _Policy('Anti-Harassment Policy', 'Effective Jan 1, 2025', true, 'Acknowledged', null),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Policies')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: policies.length,
        itemBuilder: (_, i) => _PolicyCard(policy: policies[i]),
      ),
    );
  }
}

class _Policy { final String title, effective, status; final bool acknowledged; final String? deadline; _Policy(this.title, this.effective, this.acknowledged, this.status, this.deadline); }

class _PolicyCard extends StatelessWidget {
  final _Policy policy;
  const _PolicyCard({required this.policy});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: !policy.acknowledged ? AppColors.warning.withOpacity(0.4) : AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(!policy.acknowledged ? Icons.policy_outlined : Icons.verified_outlined,
              color: !policy.acknowledged ? AppColors.warning : AppColors.success, size: 22),
          const SizedBox(width: 10),
          Expanded(child: Text(policy.title, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary))),
          StatusBadge(label: policy.status, type: policy.acknowledged ? StatusType.success : StatusType.warning),
        ]),
        const SizedBox(height: 8),
        Text(policy.effective, style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
        if (policy.deadline != null) ...[
          const SizedBox(height: 4),
          Text('Acknowledge by: \${policy.deadline}', style: GoogleFonts.outfit(fontSize: 11, color: AppColors.error, fontWeight: FontWeight.w500)),
        ],
        if (!policy.acknowledged) ...[
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () {}, child: const Text('Read Policy'))),
            const SizedBox(width: 10),
            Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('Acknowledge ✓'))),
          ]),
        ],
      ]),
    );
  }
}
