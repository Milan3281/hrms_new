import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/notification.dart' as model;
import '../../utils/app_routes.dart';

// ══════════════════════════════════════════════════════════════
//  PROFILE SCREEN
// ══════════════════════════════════════════════════════════════
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final user = auth.user;
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      backgroundColor: ext.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: ext.primaryGradient,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    UserAvatar(name: user?.email ?? 'User', size: 72),
                    const SizedBox(height: 10),
                    Text(user?.email ?? 'User', style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                    Text(user?.roleName ?? 'Staff', style: GoogleFonts.outfit(color: Colors.white60, fontSize: 12)),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _menuSection('Account Settings', [
                    _menuItem(Icons.person_outline, 'Edit Profile', () {}, ext),
                    _menuItem(Icons.lock_outline, 'Change Password', () => Navigator.pushNamed(context, AppRoutes.changePassword), ext),
                    _menuItem(Icons.notifications_outlined, 'Notifications', () => Navigator.pushNamed(context, AppRoutes.notifications), ext),
                  ], ext),
                  const SizedBox(height: 12),
                  _menuSection('Organization', [
                    if (user?.isAdmin ?? false)
                      _menuItem(Icons.business_outlined, 'Enterprise Structure', () => Navigator.pushNamed(context, AppRoutes.ruleEngine), ext),
                    _menuItem(Icons.description_outlined, 'My Documents', () {}, ext),
                    _menuItem(Icons.security_outlined, 'Privacy & Policy', () {}, ext),
                  ], ext),
                  const SizedBox(height: 12),
                  _menuSection('Preferences', [
                    _menuItem(Icons.dark_mode_outlined, 'Dark Mode', () {}, ext, trailing: Switch.adaptive(value: themeProvider.isDarkMode, onChanged: (v) => themeProvider.toggleTheme(v), activeColor: ext.primary)),
                    _menuItem(Icons.language_outlined, 'Language', () {}, ext, trailing: Text('English', style: GoogleFonts.outfit(fontSize: 12, color: ext.textTertiary))),
                  ], ext),
                  const SizedBox(height: 24),
                  _logoutBtn(context, auth, ext),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuSection(String title, List<Widget> items, AppThemeExtension ext) => Container(
    decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: Text(title, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: ext.textTertiary))),
      ...items,
    ]),
  );

  Widget _menuItem(IconData icon, String label, VoidCallback onTap, AppThemeExtension ext, {Widget? trailing}) => ListTile(
    onTap: onTap,
    dense: true,
    leading: Icon(icon, size: 20, color: ext.textSecondary),
    title: Text(label, style: GoogleFonts.outfit(fontSize: 14, color: ext.textPrimary)),
    trailing: trailing ?? Icon(Icons.chevron_right, size: 18, color: ext.textTertiary),
  );

  Widget _logoutBtn(BuildContext ctx, AuthProvider auth, AppThemeExtension ext) => GestureDetector(
    onTap: () async {
      await auth.logout();
      if (ctx.mounted) Navigator.pushReplacementNamed(ctx, AppRoutes.login);
    },
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: ext.error.withOpacity(0.06), borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.error.withOpacity(0.2))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.logout_rounded, color: ext.error, size: 20),
        const SizedBox(width: 8),
        Text('Sign Out', style: GoogleFonts.outfit(color: ext.error, fontWeight: FontWeight.w600, fontSize: 14)),
      ]),
    ),
  );
}

// ══════════════════════════════════════════════════════════════
//  NOTIFICATIONS SCREEN
// ══════════════════════════════════════════════════════════════
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationProvider>(context, listen: false).fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Notifications')),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());

          final notifs = provider.notifications;

          if (notifs.isEmpty) {
            return Center(child: Text('No notifications yet.', style: TextStyle(color: ext.textSecondary)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifs.length,
            itemBuilder: (_, i) => _NotifCard(notif: notifs[i], ext: ext),
          );
        },
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final model.AppNotification notif;
  final AppThemeExtension ext;
  const _NotifCard({required this.notif, required this.ext});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;

    switch (notif.type?.toLowerCase()) {
      case 'leave': color = ext.success; icon = Icons.event_available_outlined; break;
      case 'payroll': color = ext.primary; icon = Icons.receipt_long_outlined; break;
      case 'task': color = ext.warning; icon = Icons.task_outlined; break;
      default: color = ext.accent; icon = Icons.notifications_outlined;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notif.isRead ? ext.surface : ext.primary.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: notif.isRead ? ext.border : ext.primary.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notif.title, style: GoogleFonts.outfit(fontSize: 13, fontWeight: notif.isRead ? FontWeight.w500 : FontWeight.w700, color: ext.textPrimary)),
                const SizedBox(height: 4),
                Text(notif.body, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary, height: 1.4)),
                const SizedBox(height: 6),
                Text(DateFormat('MMM d, h:mm a').format(notif.createdAt), style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  REPORTS SCREEN
// ══════════════════════════════════════════════════════════════
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('Insights & Reports')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enterprise Analytics', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: ext.textPrimary)),
            const SizedBox(height: 16),
            _reportCard('Headcount Distribution', 'Breakdown by Branch and Department', Icons.pie_chart_outline_rounded, ext.primary, ext),
            _reportCard('Attendance Heatmap', 'Company-wide punctuality patterns', Icons.grid_view_rounded, ext.success, ext),
            _reportCard('Payroll Summary', 'Cost analysis for the current cycle', Icons.payments_outlined, ext.warning, ext),
            _reportCard('Leave Utilization', 'Year-to-date leave usage trends', Icons.event_note_rounded, ext.info, ext),
            const SizedBox(height: 24),
            _aiInsightBanner(ext),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _reportCard(String t, String s, IconData i, Color c, AppThemeExtension ext) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: c.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
          child: Icon(i, color: c, size: 24)),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: ext.textPrimary)),
        Text(s, style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
      ])),
      Icon(Icons.download_rounded, size: 18, color: ext.textTertiary),
    ]),
  );

  Widget _aiInsightBanner(AppThemeExtension ext) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(gradient: ext.primaryGradient, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 32),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('AI Optimization Report', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700)),
        Text('View AI-suggested workforce optimizations.', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11)),
      ])),
      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
    ]),
  );
}

// ══════════════════════════════════════════════════════════════
//  AI ASSISTANT SCREEN
// ══════════════════════════════════════════════════════════════
class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isTyping = false;

  final List<_AIMsg> _messages = [
    _AIMsg(
        'Hi! 👋 I\'m your AI HR Assistant. How can I help you today?',
        false),
  ];

  void _sendMessage(String msg) {
    if (msg.trim().isEmpty) return;
    setState(() {
      _messages.add(_AIMsg(msg, true));
      _isTyping = true;
    });
    _msgController.clear();

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(_AIMsg('I am processing your request. Please wait!', false));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(title: const Text('AI Assistant')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (ctx, i) => ListTile(
                title: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _messages[i].isUser ? ext.primary : ext.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_messages[i].text, style: TextStyle(color: _messages[i].isUser ? Colors.white : ext.textPrimary)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(child: TextField(
                  controller: _msgController,
                  style: TextStyle(color: ext.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Ask anything...',
                    hintStyle: TextStyle(color: ext.textSecondary),
                    filled: true,
                    fillColor: ext.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  ),
                )),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: ext.primary,
                  child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: () => _sendMessage(_msgController.text)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AIMsg {
  final String text;
  final bool isUser;
  _AIMsg(this.text, this.isUser);
}
