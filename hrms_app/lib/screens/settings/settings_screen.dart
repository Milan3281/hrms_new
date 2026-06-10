import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/theme_provider.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _biometric = true;
  bool _offlineMode = true;
  bool _locationTracking = true;
  String _language = 'English';
  String _theme = 'System';

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        child: Column(children: [
          _section('Appearance', [
            _settingTile('Dark Mode', Icons.dark_mode_outlined, ext, trailing: Switch.adaptive(value: themeProvider.isDarkMode, onChanged: (v) => themeProvider.toggleTheme(v), activeColor: ext.primary)),
            _settingTile('Language', Icons.language_outlined, ext, trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(_language, style: GoogleFonts.outfit(color: ext.textTertiary, fontSize: 13)),
              Icon(Icons.chevron_right, size: 16, color: ext.textTertiary),
            ])),
            _settingTile('Theme Color', Icons.palette_outlined, ext, trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(_theme, style: GoogleFonts.outfit(color: ext.textTertiary, fontSize: 13)),
              Icon(Icons.chevron_right, size: 16, color: ext.textTertiary),
            ])),
          ], ext),
          _section('Security', [
            _settingTile('Biometric Login', Icons.fingerprint, ext, trailing: Switch.adaptive(value: _biometric, onChanged: (v) => setState(() => _biometric = v), activeColor: ext.primary)),
            _settingTile('Change Password', Icons.lock_outline, ext, onTap: () {}),
            _settingTile('Active Sessions', Icons.devices_outlined, ext, onTap: () {}),
            _settingTile('Two-Factor Authentication', Icons.shield_outlined, ext, onTap: () {}),
          ], ext),
          _section('Data & Privacy', [
            _settingTile('Offline Mode', Icons.cloud_off_outlined, ext, trailing: Switch.adaptive(value: _offlineMode, onChanged: (v) => setState(() => _offlineMode = v), activeColor: ext.primary)),
            _settingTile('Location Tracking', Icons.location_on_outlined, ext, trailing: Switch.adaptive(value: _locationTracking, onChanged: (v) => setState(() => _locationTracking = v), activeColor: ext.primary)),
            _settingTile('Export My Data', Icons.download_outlined, ext, onTap: () {}),
            _settingTile('Delete My Data', Icons.delete_outline, ext, iconColor: ext.error, onTap: () {}),
          ], ext),
          _section('About', [
            _settingTile('App Version', Icons.info_outline, ext, trailing: Text('1.0.0', style: GoogleFonts.outfit(color: ext.textTertiary, fontSize: 13))),
            _settingTile('Privacy Policy', Icons.policy_outlined, ext, onTap: () {}),
            _settingTile('Terms of Service', Icons.gavel_outlined, ext, onTap: () {}),
            _settingTile('Contact Support', Icons.support_outlined, ext, onTap: () {}),
          ], ext),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  Widget _section(String title, List<Widget> children, AppThemeExtension ext) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(title, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: ext.textTertiary, letterSpacing: 0.5))),
      Container(decoration: BoxDecoration(border: Border(top: BorderSide(color: ext.border), bottom: BorderSide(color: ext.border))),
          child: Column(children: children)),
    ]);
  }

  Widget _settingTile(String title, IconData icon, AppThemeExtension ext, {Widget? trailing, VoidCallback? onTap, Color? iconColor}) {
    return InkWell(onTap: onTap,
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), child: Row(children: [
        Icon(icon, size: 20, color: iconColor ?? ext.textSecondary),
        const SizedBox(width: 14),
        Expanded(child: Text(title, style: GoogleFonts.outfit(fontSize: 14, color: iconColor ?? ext.textPrimary))),
        trailing ?? (onTap != null ? Icon(Icons.chevron_right, size: 18, color: ext.textTertiary) : const SizedBox()),
      ])),
    );
  }
}
