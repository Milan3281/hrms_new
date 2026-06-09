import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../utils/app_routes.dart';

// ── Forgot Password ──────────────────────────────────────────────
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ext.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.lock_reset_outlined,
                  color: ext.primary, size: 32),
            ),
            const SizedBox(height: 24),
            Text('Forgot Password?',
                style: GoogleFonts.outfit(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: ext.textPrimary)),
            const SizedBox(height: 8),
            Text(
                'Enter your registered email address. We\'ll send you a password reset link.',
                style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: ext.textSecondary,
                    height: 1.5)),
            const SizedBox(height: 32),
            TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.mail_outline_rounded,
                    color: ext.primary),
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              label: 'Send Reset Link',
              width: double.infinity,
              icon: Icons.send_rounded,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.otpVerification),
            ),
            const SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  '← Back to Login',
                  style: GoogleFonts.outfit(
                      color: ext.primary,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

