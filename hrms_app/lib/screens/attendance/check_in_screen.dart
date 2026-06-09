import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/attendance_provider.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen>
    with TickerProviderStateMixin {
  int _selectedMethod = 0;
  bool _scanning = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
    _pulseAnim =
        Tween<double>(begin: 0.9, end: 1.05).animate(_pulseController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final methods = [
      _Method(Icons.face_retouching_natural, 'Face ID', ext.primary),
      _Method(Icons.gps_fixed_rounded, 'GPS', ext.success),
      _Method(Icons.qr_code_scanner, 'QR Code', ext.warning),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Check In',
          style: GoogleFonts.outfit(
              color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text('History',
                style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Camera / Scan area
          Expanded(
            flex: 3,
            child: _buildScanArea(ext),
          ),

          // Bottom panel
          Container(
            decoration: BoxDecoration(
              color: ext.background,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Method selector
                Row(
                  children: methods.asMap().entries.map((e) {
                    final selected = _selectedMethod == e.key;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedMethod = e.key),
                        child: Container(
                          margin: EdgeInsets.only(
                              right: e.key < methods.length - 1 ? 8 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? e.value.color.withOpacity(0.1)
                                : ext.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? e.value.color
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(e.value.icon,
                                  color: selected
                                      ? e.value.color
                                      : ext.textTertiary,
                                  size: 22),
                              const SizedBox(height: 4),
                              Text(e.value.label,
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? e.value.color
                                        : ext.textTertiary,
                                  )),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Location info
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ext.success.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: ext.success.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          color: ext.success, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('HQ - Bangalore Office',
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    color: ext.textPrimary)),
                            Text('Within geo-fence (45m from center)',
                                style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    color: ext.textSecondary)),
                          ],
                        ),
                      ),
                      Icon(Icons.verified_outlined,
                          color: ext.success, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Check In button
                GradientButton(
                  label: _scanning ? 'Scanning...' : 'Check In Now',
                  isLoading: _scanning,
                  width: double.infinity,
                  icon: Icons.fingerprint,
                  onPressed: () async {
                    setState(() => _scanning = true);
                    final authProvider = Provider.of<AuthProvider>(context, listen: false);
                    final empId = authProvider.user?.employeeId ?? 0;
                    
                    final success = await Provider.of<AttendanceProvider>(context, listen: false)
                        .checkIn(empId, 'HQ - Bangalore Office');
                    
                    if(!mounted) return;
                    setState(() => _scanning = false);
                    
                    if (success) {
                      _showSuccessDialog(context, ext);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to check in. Please try again.', style: GoogleFonts.outfit())),
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Current time: 09:14 AM',
                    style: GoogleFonts.outfit(
                        fontSize: 12, color: ext.textTertiary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanArea(AppThemeExtension ext) {
    switch (_selectedMethod) {
      case 0: // Face ID
        return Stack(
          children: [
            Container(
              color: const Color(0xFF0F172A),
              child: Center(
                child: AnimatedBuilder(
                  animation: _pulseAnim,
                  builder: (_, child) => Transform.scale(
                    scale: _pulseAnim.value,
                    child: child,
                  ),
                  child: Container(
                    width: 220,
                    height: 260,
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: ext.primary.withOpacity(0.6),
                          width: 2),
                      borderRadius: BorderRadius.circular(120),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.face_retouching_natural,
                              color: Colors.white30, size: 80),
                          const SizedBox(height: 12),
                          Text('Position your face\nin the oval',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.outfit(
                                  color: Colors.white54, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Corner guides
            ..._cornerGuides(ext.primary),
          ],
        );
      case 1: // GPS
        return Container(
          color: const Color(0xFF0F172A),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _pulseAnim,
                  builder: (_, child) => Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.scale(
                        scale: _pulseAnim.value * 1.3,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ext.success.withOpacity(0.08),
                          ),
                        ),
                      ),
                      Transform.scale(
                        scale: _pulseAnim.value,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ext.success.withOpacity(0.15),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ext.success.withOpacity(0.2),
                          border: Border.all(
                              color: ext.success.withOpacity(0.5),
                              width: 2),
                        ),
                        child: Icon(Icons.my_location_rounded,
                            color: ext.success, size: 32),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('GPS Location Acquired',
                    style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('12.9716° N, 77.5946° E',
                    style:
                        GoogleFonts.outfit(color: Colors.white54, fontSize: 13)),
              ],
            ),
          ),
        );
      default: // QR
        return Container(
          color: const Color(0xFF0F172A),
          child: Stack(
            children: [
              Center(
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white24, width: 1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 240),
                    Text('Scan the office QR code',
                        style: GoogleFonts.outfit(
                            color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
              ..._cornerGuides(ext.warning),
            ],
          ),
        );
    }
  }

  List<Widget> _cornerGuides(Color color) {
    return [
      Positioned(top: 60, left: 40,
          child: _Corner(color: color, top: true, left: true)),
      Positioned(top: 60, right: 40,
          child: _Corner(color: color, top: true, left: false)),
      Positioned(bottom: 20, left: 40,
          child: _Corner(color: color, top: false, left: true)),
      Positioned(bottom: 20, right: 40,
          child: _Corner(color: color, top: false, left: false)),
    ];
  }

  void _showSuccessDialog(BuildContext context, AppThemeExtension ext) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: ext.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ext.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child:
                  Icon(Icons.check_circle, color: ext.success, size: 40),
            ),
            const SizedBox(height: 16),
            Text('Checked In Successfully!',
                style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: ext.textPrimary)),
            const SizedBox(height: 8),
            Text('09:14 AM | HQ Bangalore',
                style: GoogleFonts.outfit(
                    fontSize: 13, color: ext.textSecondary)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
                backgroundColor: ext.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Method {
  final IconData icon;
  final String label;
  final Color color;
  _Method(this.icon, this.label, this.color);
}

class _Corner extends StatelessWidget {
  final Color color;
  final bool top, left;
  const _Corner({required this.color, required this.top, required this.left});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: CustomPaint(
        painter: _CornerPainter(color: color, top: top, left: left),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final bool top, left;
  _CornerPainter({required this.color, required this.top, required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sx = left ? 0.0 : size.width;
    final sy = top ? 0.0 : size.height;
    final ex1 = left ? size.width : 0.0;
    final ey2 = top ? size.height : 0.0;

    canvas.drawLine(Offset(sx, sy), Offset(ex1, sy), paint);
    canvas.drawLine(Offset(sx, sy), Offset(sx, ey2), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
