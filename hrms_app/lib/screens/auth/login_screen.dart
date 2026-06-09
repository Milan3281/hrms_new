import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../utils/toast_utils.dart';
import '../more/more_screens.dart';

class _RoleOption {
  final String label, defaultEmail;
  final IconData icon;
  final Color Function(AppThemeExtension) colorBuilder;
  _RoleOption(this.label, this.icon, this.colorBuilder, this.defaultEmail);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  int _selectedRole = 1;

  final _formKey = GlobalKey<FormState>();
  
  final _roles = [
    _RoleOption('Super Admin', Icons.admin_panel_settings_outlined, (e) => e.error, 'admin@hrms.com'),
    _RoleOption('HR Manager', Icons.manage_accounts_outlined, (e) => e.primary, 'hr@company.com'),
    _RoleOption('Employee', Icons.person_outline_rounded, (e) => e.success, 'emp@company.com'),
  ];

  late TextEditingController _emailCtrl;
  final _passCtrl = TextEditingController(text: 'password');

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: _roles[_selectedRole].defaultEmail);
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;
    
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.login(_emailCtrl.text, _passCtrl.text);

    if (!mounted) return;

    if (success && auth.user != null) {
      ToastUtils.showSuccess('Login successful!');
      if (auth.user!.isSuperAdmin || auth.user!.isAdmin) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.superAdminDashboard);
      } else if (auth.user!.isHR) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.hrDashboard);
      } else {
        Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
      }
    } else {
      ToastUtils.showError(auth.errorMessage ?? 'Login failed. Please check your credentials.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final roleColor = _roles[_selectedRole].colorBuilder(ext);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ext.primaryDark,
              ext.primary,
            ],
            stops: const [0.0, 0.45],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.people_alt_rounded, color: Colors.white, size: 32),
                    ),
                    const SizedBox(height: 12),
                    Text('HRMS Pro', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text('AI-Powered HR Platform', style: GoogleFonts.outfit(fontSize: 13, color: Colors.white70)),
                  ]),
                ),
              ),
              Expanded(
                flex: 5,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ext.background,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                    child: SafeArea(
                      top: false,
                      child: Form(
                        key: _formKey,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Sign In', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: ext.textPrimary)),
                          const SizedBox(height: 4),
                          Text('Select your role to continue', style: GoogleFonts.outfit(fontSize: 14, color: ext.textSecondary)),
                          const SizedBox(height: 24),
    
                          // Role Selector
                          Row(
                            children: _roles.asMap().entries.map((e) {
                              final sel = _selectedRole == e.key;
                              final optionColor = e.value.colorBuilder(ext);
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    _selectedRole = e.key;
                                    _emailCtrl.text = _roles[e.key].defaultEmail;
                                  }),
                                  child: Container(
                                    margin: EdgeInsets.only(right: e.key < 2 ? 12 : 0),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    decoration: BoxDecoration(
                                      color: sel ? optionColor.withOpacity(0.1) : ext.surfaceVariant,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: sel ? optionColor : Colors.transparent, width: 2),
                                    ),
                                    child: Column(children: [
                                      Icon(e.value.icon, color: sel ? optionColor : ext.textTertiary, size: 24),
                                      const SizedBox(height: 6),
                                      Text(e.value.label, textAlign: TextAlign.center,
                                          style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600,
                                              color: sel ? optionColor : ext.textTertiary)),
                                    ]),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
    
                          // Permission hint
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: roleColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: roleColor.withOpacity(0.2)),
                            ),
                            child: Row(children: [
                              Icon(_roles[_selectedRole].icon, color: roleColor, size: 16),
                              const SizedBox(width: 12),
                              Expanded(child: Text(
                                _selectedRole == 0 ? 'Full platform control · All tenants · System config'
                                    : _selectedRole == 1 ? 'Employee CRUD · Payroll · Reports · Approvals'
                                    : 'Attendance · Leave · Payslip · Chat · Tasks',
                                style: GoogleFonts.outfit(fontSize: 12, color: roleColor, fontWeight: FontWeight.w500),
                              )),
                            ]),
                          ),
                          const SizedBox(height: 24),
    
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => v == null || v.isEmpty ? 'Email is required' : null,
                            decoration: InputDecoration(
                              labelText: _selectedRole == 2 ? 'Email / Employee ID' : 'Email Address',
                              prefixIcon: Icon(Icons.mail_outline_rounded, color: roleColor),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _passCtrl,
                            obscureText: _obscurePassword,
                            validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline_rounded, color: roleColor),
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: ext.textSecondary),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
    
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Row(children: [
                              Checkbox(value: _rememberMe, onChanged: (v) => setState(() => _rememberMe = v ?? false), activeColor: roleColor, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
                              Text('Remember me', style: GoogleFonts.outfit(fontSize: 14, color: ext.textSecondary)),
                            ]),
                            TextButton(
                              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
                              child: Text('Forgot Password?', style: GoogleFonts.outfit(fontSize: 14, color: roleColor, fontWeight: FontWeight.w600)),
                            ),
                          ]),
                          const SizedBox(height: 24),
    
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) => GestureDetector(
                              onTap: auth.isLoading ? null : _login,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [roleColor, roleColor.withOpacity(0.8)]),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: roleColor.withOpacity(0.3), 
                                      blurRadius: 16, 
                                      offset: const Offset(0, 6)
                                    )
                                  ],
                                ),
                                child: Center(
                                  child: auth.isLoading
                                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                      : Row(mainAxisSize: MainAxisSize.min, children: [
                                          Icon(_roles[_selectedRole].icon, color: Colors.white, size: 20),
                                          const SizedBox(width: 10),
                                          Text('Sign in as ${_roles[_selectedRole].label}',
                                              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                                        ]),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
    
                          Row(children: [
                            const Expanded(child: Divider()),
                            Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Or sign in with', style: GoogleFonts.outfit(fontSize: 13, color: ext.textTertiary))),
                            const Expanded(child: Divider()),
                          ]),
                          const SizedBox(height: 16),
    
                          Row(children: [
                            Expanded(child: _altBtn(Icons.fingerprint, 'Biometric', ext)),
                            const SizedBox(width: 12),
                            Expanded(child: _altBtn(Icons.qr_code_scanner, 'QR Login', ext)),
                            const SizedBox(width: 12),
                            Expanded(child: _altBtn(Icons.corporate_fare, 'SSO', ext)),
                          ]),
                          const SizedBox(height: 20),
    
                          if (_selectedRole < 2)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: ext.warning.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: ext.warning.withOpacity(0.2)),
                              ),
                              child: Row(children: [
                                Icon(Icons.shield_outlined, size: 18, color: ext.warning),
                                const SizedBox(width: 12),
                                Expanded(child: Text('MFA required. OTP will be sent to your registered device.',
                                    style: GoogleFonts.outfit(fontSize: 12, color: ext.warning))),
                              ]),
                            ),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _altBtn(IconData icon, String label, AppThemeExtension ext) {
    return GestureDetector(
      onTap: _login,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: ext.border)),
        child: Column(children: [
          Icon(icon, size: 24, color: ext.textSecondary),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w500, color: ext.textSecondary)),
        ]),
      ),
    );
  }
}
