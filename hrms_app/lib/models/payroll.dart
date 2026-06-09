class PayrollRecord {
  final int id;
  final int employeeId;
  final int month;
  final int year;
  final double basicSalary;
  final double hra;
  final double transportAllowance;
  final double medicalAllowance;
  final double specialAllowance;
  final double otherEarnings;
  final double grossEarnings;
  final double pfDeduction;
  final double esiDeduction;
  final double tdsDeduction;
  final double professionalTax;
  final double otherDeductions;
  final double totalDeductions;
  final double netSalary;
  final String status;
  final DateTime? processedAt;

  PayrollRecord({
    required this.id,
    required this.employeeId,
    required this.month,
    required this.year,
    required this.basicSalary,
    required this.hra,
    required this.transportAllowance,
    required this.medicalAllowance,
    required this.specialAllowance,
    required this.otherEarnings,
    required this.grossEarnings,
    required this.pfDeduction,
    required this.esiDeduction,
    required this.tdsDeduction,
    required this.professionalTax,
    required this.otherDeductions,
    required this.totalDeductions,
    required this.netSalary,
    required this.status,
    this.processedAt,
  });

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? 0.0;
    return 0.0;
  }

  factory PayrollRecord.fromJson(Map<String, dynamic> json) {
    return PayrollRecord(
      id: json['id'] ?? 0,
      employeeId: json['employee_id'] ?? json['employeeId'] ?? 0,
      month: json['payPeriodMonth'] ?? json['pay_period_month'] ?? json['month'] ?? 0,
      year: json['payPeriodYear'] ?? json['pay_period_year'] ?? json['year'] ?? 0,
      basicSalary: _toDouble(json['basicSalary'] ?? json['basic_salary']),
      hra: _toDouble(json['hra']),
      transportAllowance: _toDouble(json['transportAllowance'] ?? json['transport_allowance']),
      medicalAllowance: _toDouble(json['medicalAllowance'] ?? json['medical_allowance']),
      specialAllowance: _toDouble(json['specialAllowance'] ?? json['special_allowance']),
      otherEarnings: _toDouble(json['otherEarnings'] ?? json['other_earnings']),
      grossEarnings: _toDouble(json['grossEarnings'] ?? json['gross_earnings']),
      pfDeduction: _toDouble(json['pfDeduction'] ?? json['pf_deduction']),
      esiDeduction: _toDouble(json['esiDeduction'] ?? json['esi_deduction']),
      tdsDeduction: _toDouble(json['tdsDeduction'] ?? json['tds_deduction']),
      professionalTax: _toDouble(json['professionalTax'] ?? json['professional_tax']),
      otherDeductions: _toDouble(json['otherDeductions'] ?? json['other_deductions']),
      totalDeductions: _toDouble(json['totalDeductions'] ?? json['total_deductions']),
      netSalary: _toDouble(json['netSalary'] ?? json['net_salary']),
      status: json['status'] ?? 'draft',
      processedAt: (json['processedAt'] ?? json['processed_at']) != null
          ? DateTime.parse(json['processedAt'] ?? json['processed_at'])
          : null,
    );
  }
}
