import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class LiveLocationScreen extends StatefulWidget {
  const LiveLocationScreen({super.key});
  @override
  State<LiveLocationScreen> createState() => _LiveLocationScreenState();
}

class _LiveLocationScreenState extends State<LiveLocationScreen> {
  bool _trackingEnabled = true;
  String _selectedEmployee = 'All Field Employees';

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    
    final _employees = [
      _FieldEmp('Vikram Nair', 'Sales Executive', 'En Route to Client', '12.9716° N, 77.5946° E', '2 min ago', ext.success, true),
      _FieldEmp('Suresh Kumar', 'Service Engineer', 'At Customer Site', '12.9352° N, 77.6245° E', '5 min ago', ext.primary, true),
      _FieldEmp('Ritu Sharma', 'Delivery Agent', 'Idle - 45 min', '12.9582° N, 77.6408° E', '1 min ago', ext.warning, false),
      _FieldEmp('Anil Gupta', 'Field Sales', 'Travelling', '12.9008° N, 77.5912° E', 'Live', ext.info, true),
    ];

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Live Location Tracking'),
        actions: [
          IconButton(icon: const Icon(Icons.history_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {}),
        ],
      ),
      body: Column(children: [
        // Consent banner
        Container(
          color: ext.info.withOpacity(0.07),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Icon(Icons.info_outline, color: ext.info, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text('Location tracked only during shift hours. Employees have consented.',
                style: GoogleFonts.outfit(fontSize: 11, color: ext.info))),
          ]),
        ),

        // Map placeholder
        Container(
          height: 240,
          width: double.infinity,
          decoration: BoxDecoration(
            color: ext.success.withOpacity(0.05),
            border: Border.all(color: ext.border),
          ),
          child: Stack(children: [
            // Fake map grid
            CustomPaint(painter: _MapGridPainter(ext: ext), child: const SizedBox.expand()),
            // Location pins
            ..._employees.map((e) => Positioned(
              left: 60 + _employees.indexOf(e) * 70.0,
              top: 80 + (_employees.indexOf(e) % 2) * 60.0,
              child: _MapPin(emp: e),
            )),
            // Legend
            Positioned(bottom: 12, right: 12,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: ext.surface.withOpacity(0.9), borderRadius: BorderRadius.circular(8)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _legendItem(ext.success, 'Active', ext),
                  _legendItem(ext.warning, 'Idle', ext),
                  _legendItem(ext.primary, 'At Site', ext),
                ]),
              ),
            ),
          ]),
        ),

        // Controls
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedEmployee,
                items: ['All Field Employees', ..._employees.map((e) => e.name)]
                    .map((n) => DropdownMenuItem(value: n, child: Text(n, overflow: TextOverflow.ellipsis, style: TextStyle(color: ext.textPrimary))))
                    .toList(),
                onChanged: (v) => setState(() => _selectedEmployee = v!),
                decoration: InputDecoration(labelText: 'Filter Employee', labelStyle: TextStyle(color: ext.textSecondary), prefixIcon: Icon(Icons.person_pin_outlined, color: ext.textSecondary)),
                dropdownColor: ext.surface,
              ),
            ),
            const SizedBox(width: 12),
            Column(children: [
              Text('Track', style: GoogleFonts.outfit(fontSize: 10, color: ext.textSecondary)),
              Switch.adaptive(value: _trackingEnabled, onChanged: (v) => setState(() => _trackingEnabled = v), activeColor: ext.success),
            ]),
          ]),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _employees.length,
            itemBuilder: (_, i) => _EmployeeLocCard(emp: _employees[i], ext: ext),
          ),
        ),
      ]),
    );
  }

  Widget _legendItem(Color color, String label, AppThemeExtension ext) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Text(label, style: GoogleFonts.outfit(fontSize: 10, color: ext.textPrimary)),
    ]),
  );
}

class _MapPin extends StatelessWidget {
  final _FieldEmp emp;
  const _MapPin({required this.emp});
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 32, height: 32, decoration: BoxDecoration(color: emp.color, shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [BoxShadow(color: emp.color.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 2))]),
        child: Center(child: Text(emp.name[0], style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)))),
    Container(width: 2, height: 8, color: emp.color),
    Container(width: 6, height: 6, decoration: BoxDecoration(color: emp.color, shape: BoxShape.circle)),
  ]);
}

class _FieldEmp {
  final String name, role, status, coords, lastUpdate;
  final Color color;
  final bool isMoving;
  _FieldEmp(this.name, this.role, this.status, this.coords, this.lastUpdate, this.color, this.isMoving);
}

class _EmployeeLocCard extends StatelessWidget {
  final _FieldEmp emp;
  final AppThemeExtension ext;
  const _EmployeeLocCard({required this.emp, required this.ext});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
      child: Row(children: [
        Stack(children: [
          UserAvatar(name: emp.name, size: 44),
          Positioned(right: 0, bottom: 0, child: Container(width: 12, height: 12,
              decoration: BoxDecoration(color: emp.color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
        ]),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(emp.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
          Text(emp.role, style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
          const SizedBox(height: 4),
          Row(children: [
            Icon(Icons.location_on_outlined, size: 12, color: emp.color),
            const SizedBox(width: 3),
            Text(emp.status, style: GoogleFonts.outfit(fontSize: 11, color: emp.color, fontWeight: FontWeight.w600)),
          ]),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(emp.lastUpdate, style: GoogleFonts.outfit(fontSize: 10, color: ext.textTertiary)),
          const SizedBox(height: 6),
          Row(children: [
            GestureDetector(onTap: () {},
                child: Container(padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: ext.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                    child: Icon(Icons.route_outlined, size: 14, color: ext.primary))),
            const SizedBox(width: 6),
            GestureDetector(onTap: () {},
                child: Container(padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: ext.success.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                    child: Icon(Icons.call_outlined, size: 14, color: ext.success))),
          ]),
        ]),
      ]),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  final AppThemeExtension ext;
  _MapGridPainter({required this.ext});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = ext.success.withOpacity(0.08)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 30) canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    for (double y = 0; y < size.height; y += 30) canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    final roadPaint = Paint()..color = ext.surface..strokeWidth = 6..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(0, 120), Offset(size.width, 120), roadPaint);
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), roadPaint);
  }
  @override
  bool shouldRepaint(_) => false;
}
