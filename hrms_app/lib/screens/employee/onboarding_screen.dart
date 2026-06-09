import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class OnboardingWizardScreen extends StatefulWidget {
  const OnboardingWizardScreen({super.key});
  @override
  State<OnboardingWizardScreen> createState() => _OnboardingWizardScreenState();
}

class _OnboardingWizardScreenState extends State<OnboardingWizardScreen> {
  int _step = 0;
  final _pageController = PageController();

  final _steps = [
    _OnbStep('Personal Info', Icons.person_outline, 'Fill in your personal details'),
    _OnbStep('Contact & Address', Icons.location_on_outlined, 'Add your contact information'),
    _OnbStep('Bank Details', Icons.account_balance_outlined, 'Enter salary account details'),
    _OnbStep('Documents', Icons.description_outlined, 'Upload required documents'),
    _OnbStep('Emergency Contact', Icons.emergency_outlined, 'Add emergency contact info'),
    _OnbStep('All Done!', Icons.check_circle_outline, 'Your profile is complete'),
  ];

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding Wizard')),
      body: Column(children: [
        // Progress bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Step ${_step + 1} of ${_steps.length}',
                  style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
              Text('${((_step + 1) / _steps.length * 100).toInt()}% Complete',
                  style: GoogleFonts.outfit(fontSize: 12, color: ext.primary, fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                    value: (_step + 1) / _steps.length,
                    backgroundColor: ext.border,
                    valueColor: AlwaysStoppedAnimation(ext.primary),
                    minHeight: 6)),
          ]),
        ),

        // Step indicators
        SizedBox(height: 72,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _steps.length,
            itemBuilder: (_, i) {
              final done = i < _step;
              final current = i == _step;
              final color = done || current ? ext.primary : ext.textTertiary;
              return Container(
                width: 100,
                margin: const EdgeInsets.only(right: 8),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(width: 32, height: 32,
                      decoration: BoxDecoration(color: done ? ext.success : current ? ext.primary : ext.surfaceVariant, shape: BoxShape.circle),
                      child: Center(child: done
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                          : Icon(_steps[i].icon, size: 16, color: current ? Colors.white : ext.textTertiary))),
                  const SizedBox(height: 4),
                  Text(_steps[i].title, textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(fontSize: 10, fontWeight: current ? FontWeight.w700 : FontWeight.w400, color: color)),
                ]),
              );
            },
          ),
        ),

        Expanded(
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _StepPersonalInfo(ext: ext),
              _StepContact(ext: ext),
              _StepBank(ext: ext),
              _StepDocuments(ext: ext),
              _StepEmergency(ext: ext),
              _StepDone(ext: ext),
            ],
          ),
        ),

        // Bottom nav
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: ext.border))),
          child: Row(children: [
            if (_step > 0)
              Expanded(child: OutlinedButton(
                onPressed: () {
                  setState(() => _step--);
                  _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                },
                child: const Text('Back'),
              )),
            if (_step > 0) const SizedBox(width: 12),
            Expanded(flex: 2, child: GradientButton(
              label: _step == _steps.length - 1 ? 'Complete Onboarding' : 'Continue',
              onPressed: () {
                if (_step < _steps.length - 1) {
                  setState(() => _step++);
                  _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                } else {
                  Navigator.pop(context);
                }
              },
            )),
          ]),
        ),
      ]),
    );
  }
}

class _OnbStep { final String title, desc; final IconData icon; _OnbStep(this.title, this.icon, this.desc); }

class _StepPersonalInfo extends StatelessWidget {
  final AppThemeExtension ext;
  const _StepPersonalInfo({required this.ext});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
      Center(child: Stack(children: [
        const UserAvatar(name: 'New Employee', size: 80),
        Positioned(bottom: 0, right: 0, child: Container(padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: ext.primary, shape: BoxShape.circle),
            child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 14))),
      ])),
      const SizedBox(height: 20),
      Row(children: [
        Expanded(child: TextField(decoration: const InputDecoration(labelText: 'First Name', prefixIcon: Icon(Icons.person_outline)))),
        const SizedBox(width: 12),
        Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Last Name'))),
      ]),
      const SizedBox(height: 12),
      TextField(decoration: const InputDecoration(labelText: 'Date of Birth', prefixIcon: Icon(Icons.cake_outlined))),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: 'Male',
          items: ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
          onChanged: (_) {},
          decoration: const InputDecoration(labelText: 'Gender', prefixIcon: Icon(Icons.wc_outlined))),
      const SizedBox(height: 12),
      TextField(decoration: const InputDecoration(labelText: 'Nationality', prefixIcon: Icon(Icons.flag_outlined))),
      const SizedBox(height: 12),
      TextField(decoration: const InputDecoration(labelText: 'Personal Email', prefixIcon: Icon(Icons.mail_outline))),
    ]));
  }
}

class _StepContact extends StatelessWidget {
  final AppThemeExtension ext;
  const _StepContact({required this.ext});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
    TextField(decoration: const InputDecoration(labelText: 'Mobile Number', prefixIcon: Icon(Icons.phone_outlined))),
    const SizedBox(height: 12),
    TextField(decoration: const InputDecoration(labelText: 'Address Line 1', prefixIcon: Icon(Icons.home_outlined))),
    const SizedBox(height: 12),
    TextField(decoration: const InputDecoration(labelText: 'Address Line 2')),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: TextField(decoration: const InputDecoration(labelText: 'City'))),
      const SizedBox(width: 12),
      Expanded(child: TextField(decoration: const InputDecoration(labelText: 'PIN Code'))),
    ]),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(value: 'Karnataka',
        items: ['Karnataka', 'Maharashtra', 'Delhi', 'Tamil Nadu'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
        onChanged: (_) {},
        decoration: const InputDecoration(labelText: 'State')),
  ]));
}

class _StepBank extends StatelessWidget {
  final AppThemeExtension ext;
  const _StepBank({required this.ext});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
    Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: ext.info.withOpacity(0.08), borderRadius: BorderRadius.circular(10), border: Border.all(color: ext.info.withOpacity(0.2))),
        child: Row(children: [
          Icon(Icons.security_outlined, color: ext.info, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text('Bank details are encrypted with AES-256 and used only for salary disbursement.', style: GoogleFonts.outfit(fontSize: 11, color: ext.info))),
        ])),
    const SizedBox(height: 16),
    TextField(decoration: const InputDecoration(labelText: 'Account Holder Name', prefixIcon: Icon(Icons.person_outline))),
    const SizedBox(height: 12),
    TextField(decoration: const InputDecoration(labelText: 'Account Number', prefixIcon: Icon(Icons.numbers_outlined))),
    const SizedBox(height: 12),
    TextField(decoration: const InputDecoration(labelText: 'IFSC Code', prefixIcon: Icon(Icons.code_outlined))),
    const SizedBox(height: 12),
    TextField(decoration: const InputDecoration(labelText: 'Bank Name', prefixIcon: Icon(Icons.account_balance_outlined))),
    const SizedBox(height: 12),
    TextField(decoration: const InputDecoration(labelText: 'PAN Number', prefixIcon: Icon(Icons.badge_outlined))),
  ]));
}

class _StepDocuments extends StatelessWidget {
  final AppThemeExtension ext;
  const _StepDocuments({required this.ext});
  @override
  Widget build(BuildContext context) {
    final docs = [
      _DocItem('Aadhaar Card', true),
      _DocItem('PAN Card', true),
      _DocItem('Previous Offer Letter', false),
      _DocItem('Educational Certificate', false),
      _DocItem('Passport (if applicable)', false),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: ext.accent.withOpacity(0.08), borderRadius: BorderRadius.circular(10), border: Border.all(color: ext.accent.withOpacity(0.2))),
          child: Row(children: [
            Icon(Icons.auto_awesome_outlined, color: ext.accent, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text('AI OCR will auto-extract data from uploaded documents to fill your profile.', style: GoogleFonts.outfit(fontSize: 11, color: ext.accent))),
          ])),
      const SizedBox(height: 16),
      ...docs.map((d) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: ext.border)),
        child: Row(children: [
          Icon(Icons.description_outlined, color: ext.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(d.name, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500, color: ext.textPrimary)),
            if (d.required) Text('Required', style: GoogleFonts.outfit(fontSize: 11, color: ext.error)),
          ])),
          TextButton(onPressed: () {}, child: const Text('Upload')),
        ]),
      )),
    ]);
  }
}

class _DocItem { final String name; final bool required; _DocItem(this.name, this.required); }

class _StepEmergency extends StatelessWidget {
  final AppThemeExtension ext;
  const _StepEmergency({required this.ext});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
    TextField(decoration: const InputDecoration(labelText: 'Contact Name', prefixIcon: Icon(Icons.emergency_outlined))),
    const SizedBox(height: 12),
    TextField(decoration: const InputDecoration(labelText: 'Relationship', prefixIcon: Icon(Icons.people_outline))),
    const SizedBox(height: 12),
    TextField(decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined))),
    const SizedBox(height: 12),
    TextField(decoration: const InputDecoration(labelText: 'Alternate Phone (Optional)', prefixIcon: Icon(Icons.phone_outlined))),
  ]));
}

class _StepDone extends StatelessWidget {
  final AppThemeExtension ext;
  const _StepDone({required this.ext});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: ext.success.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(Icons.check_circle_rounded, color: ext.success, size: 60)),
    const SizedBox(height: 20),
    Text('Onboarding Complete! 🎉', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: ext.textPrimary)),
    const SizedBox(height: 8),
    Text('Welcome to the team. Your profile is set up\nand your manager has been notified.',
        textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 14, color: ext.textSecondary, height: 1.5)),
    const SizedBox(height: 24),
    Container(padding: const EdgeInsets.all(16), margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(color: ext.primary.withOpacity(0.06), borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.primary.withOpacity(0.15))),
        child: Column(children: [
          _completionItem('Employee ID', 'EMP00198', ext),
          _completionItem('First Working Day', 'May 15, 2026', ext),
          _completionItem('Team', 'Engineering · Bangalore HQ', ext),
          _completionItem('Manager', 'Ravi Sharma', ext),
        ])),
  ]));

  Widget _completionItem(String label, String value, AppThemeExtension ext) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Text(label, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
      const Spacer(),
      Text(value, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: ext.textPrimary)),
    ]),
  );
}
