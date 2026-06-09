import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'utils/app_routes.dart';
import 'utils/toast_utils.dart';
import 'providers/auth_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/leave_provider.dart';
import 'providers/task_provider.dart';
import 'providers/payroll_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/support_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/employee_provider.dart';
import 'providers/organization_provider.dart';
import 'providers/theme_provider.dart';

// Auth
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/otp_verification_screen.dart';
import 'screens/auth/change_password_screen.dart';
// Dashboards
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/dashboard/hr_dashboard_screen.dart';
import 'screens/dashboard/super_admin_dashboard.dart';
import 'screens/admin/organization_structure_screen.dart';

// Employee
import 'screens/employee/employee_screen.dart';
import 'screens/employee/add_employee_screen.dart';
import 'screens/employee/onboarding_screen.dart';

// Attendance
import 'screens/attendance/attendance_screen.dart';
import 'screens/attendance/check_in_screen.dart';

// Leave
import 'screens/leave/leave_screen.dart';
import 'screens/leave/apply_leave_screen.dart';

// Payroll
import 'screens/payroll/payroll_screen.dart';

// Tasks
import 'screens/tasks/tasks_screen.dart';

// Chat
import 'screens/chat/chat_screen.dart';

// Support
import 'screens/support/support_screen.dart';

// Notes
import 'screens/notes/notes_screen.dart';

// Location
import 'screens/location/live_location_screen.dart';

// Fraud
import 'screens/fraud/fraud_detection_screen.dart';

// Profile + Notifications + AI + Reports
import 'screens/profile/profile_screen.dart';

// More screens (Shift, OT, SkillDNA, Wellness, Gig, PayrollSim, Rules, OrgChart, Audit)
import 'screens/more/more_screens.dart';

// Settings screens (Learning, TeamCal, Regularization, PayrollRun, Compliance, Policy, NotifPrefs, Settings)
import 'screens/settings/settings_screen.dart';
import 'screens/learning/learning_screen.dart';
import 'screens/attendance/team_calendar_screen.dart';
import 'screens/attendance/regularization_screen.dart';
import 'screens/payroll/payroll_run_wizard_screen.dart';
import 'screens/admin/compliance_screen.dart';
import 'screens/settings/policy_screen.dart';
import 'screens/settings/notification_preferences_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => LeaveProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => PayrollProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => SupportProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => EmployeeProvider()),
        ChangeNotifierProvider(create: (_) => OrganizationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const HRMSApp(),
    ),
  );
}

class HRMSApp extends StatelessWidget {
  const HRMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'HRMS Pro',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          initialRoute: AppRoutes.splash,
          scaffoldMessengerKey: ToastUtils.messengerKey,
      onGenerateRoute: (settings) {
        switch (settings.name) {

          // ── Auth ──────────────────────────────────────────
          case AppRoutes.splash:
            return _route(const SplashScreen());
          case AppRoutes.login:
            return _route(const LoginScreen());
          case AppRoutes.forgotPassword:
            return _route(const ForgotPasswordScreen());
          case AppRoutes.otpVerification:
            return _route(const OTPVerificationScreen());
          case AppRoutes.changePassword:
            return _route(const ChangePasswordScreen());

          // ── Dashboards ────────────────────────────────────
          case AppRoutes.dashboard:
            return _route(const DashboardScreen());
          case AppRoutes.hrDashboard:
            return _route(const HRDashboardScreen());
          case AppRoutes.superAdminDashboard:
            return _route(const SuperAdminDashboardScreen());
          case AppRoutes.ruleEngine:
            return _route(const OrganizationStructureScreen());

          // ── Employee ──────────────────────────────────────
          case AppRoutes.employeeList:
            return _route(const EmployeeListScreen());
          case AppRoutes.addEmployee:
            return _route(const AddEmployeeScreen());
          case AppRoutes.onboarding:
            return _route(const OnboardingWizardScreen());
          case AppRoutes.orgChart:
            return _route(const OrgChartScreen());

          // ── Attendance ────────────────────────────────────
          case AppRoutes.attendance:
            return _route(const AttendanceScreen());
          case AppRoutes.checkIn:
            return _route(const CheckInScreen());
          case AppRoutes.regularization:
            return _route(const RegularizationScreen());

          // ── Leave ─────────────────────────────────────────
          case AppRoutes.leave:
            return _route(const LeaveScreen());
          case AppRoutes.applyLeave:
            return _route(const ApplyLeaveScreen());
          case AppRoutes.teamCalendar:
            return _route(const TeamCalendarScreen());

          // ── Payroll ───────────────────────────────────────
          case AppRoutes.payroll:
            return _route(const PayrollScreen());
          case AppRoutes.payslip:
            return _route(const PayslipDetailScreen());
          case AppRoutes.payrollRun:
            return _route(const PayrollRunWizardScreen());
          case AppRoutes.payrollSimulator:
            return _route(const PayrollSimulatorScreen());

          // ── Tasks ─────────────────────────────────────────
          case AppRoutes.tasks:
            return _route(const TasksScreen());

          // ── Chat ──────────────────────────────────────────
          case AppRoutes.chat:
            return _route(const ChatScreen());

          // ── Support ───────────────────────────────────────
          case AppRoutes.support:
            return _route(const SupportScreen());

          // ── Notes & Files ─────────────────────────────────
          case AppRoutes.notes:
            return _route(const NotesScreen());

          // ── Location ──────────────────────────────────────
          case AppRoutes.liveLocation:
            return _route(const LiveLocationScreen());

          // ── Fraud Detection ───────────────────────────────
          case AppRoutes.fraudDetection:
            return _route(const FraudDetectionScreen());

          // ── Learning ──────────────────────────────────────
          case AppRoutes.learning:
            return _route(const LearningScreen());

          // ── Wellness ──────────────────────────────────────
          case AppRoutes.wellness:
            return _route(const WellnessScreen());

          // ── Gig Marketplace ───────────────────────────────
          case AppRoutes.gigMarketplace:
            return _route(const GigMarketplaceScreen());

          // ── Skill DNA ─────────────────────────────────────
          case AppRoutes.skillDNA:
            return _route(const SkillDNAScreen());

          // ── Compliance ────────────────────────────────────
          case AppRoutes.compliance:
            return _route(const ComplianceScreen());

          // ── Policies ──────────────────────────────────────
          case AppRoutes.policies:
            return _route(const PolicyScreen());

          // ── Reports ───────────────────────────────────────
          case AppRoutes.reports:
            return _route(const ReportsScreen());

          // ── AI Assistant ──────────────────────────────────

          // ── Notifications ─────────────────────────────────
          case AppRoutes.notifications:
            return _route(const NotificationsScreen());
          case AppRoutes.notificationPrefs:
            return _route(const NotificationPreferencesScreen());

          // ── Profile & Settings ────────────────────────────
          case AppRoutes.profile:
            return _route(const ProfileScreen());
          case AppRoutes.settings:
            return _route(const SettingsScreen());

          // ── Admin / HR Only ───────────────────────────────
          case AppRoutes.auditLogs:
            return _route(const AuditLogsScreen());
          case AppRoutes.shiftManagement:
            return _route(const ShiftManagementScreen());
          case AppRoutes.overtime:
            return _route(const OvertimeScreen());

          default:
            return _route(const DashboardScreen());
        }
      },
    );
      },
    );
  }

  PageRoute _route(Widget page) {
    return MaterialPageRoute(
      builder: (_) => page,
    );
  }
}

