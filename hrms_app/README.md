# HRMS Pro — Flutter Static UI

AI-Powered Human Resource Management System  
**Version:** 1.0.0 | **Platform:** Android & iOS | **Type:** Static UI (no API calls)

---

## 🚀 Setup Instructions

```bash
# 1. Extract the zip
unzip hrms_app.zip

# 2. Get dependencies
cd hrms_app
flutter pub get

# 3. Run on device/emulator
flutter run
```

**Requirements:** Flutter 3.x, Dart 3.x, Android SDK 21+ / iOS 12+

---

## 📱 All Screens (35 total)

### 🔐 Authentication (3 screens)
| Screen | File | Route |
|--------|------|-------|
| Splash Screen | `screens/auth/splash_screen.dart` | `/` |
| Role-Based Login (Admin/HR/Employee) | `screens/auth/login_screen.dart` | `/login` |
| Forgot Password | `screens/auth/forgot_password_screen.dart` | `/forgot-password` |
| OTP Verification | `screens/auth/forgot_password_screen.dart` | `/otp-verification` |

### 📊 Dashboards (3 screens)
| Screen | File | Route |
|--------|------|-------|
| Employee Dashboard | `screens/dashboard/dashboard_screen.dart` | `/dashboard` |
| HR Manager Dashboard | `screens/dashboard/hr_dashboard_screen.dart` | `/hr-dashboard` |
| Super Admin Dashboard | `screens/dashboard/super_admin_dashboard.dart` | `/super-admin-dashboard` |

### 👥 Employee Management (3 screens)
| Screen | File | Route |
|--------|------|-------|
| Employee List | `screens/employee/employee_screen.dart` | `/employees` |
| Employee Detail + Profile | `screens/employee/employee_screen.dart` | (push) |
| Onboarding Wizard (6 steps) | `screens/employee/onboarding_screen.dart` | `/onboarding` |
| Org Chart | `screens/more/more_screens.dart` | `/org-chart` |

### ⏰ Attendance (3 screens)
| Screen | File | Route |
|--------|------|-------|
| Attendance (Today/History/Team) | `screens/attendance/attendance_screen.dart` | `/attendance` |
| Check-In (Face/GPS/QR) | `screens/attendance/check_in_screen.dart` | `/check-in` |
| Regularization | `screens/settings/all_extra_screens.dart` | `/regularization` |

### 🌴 Leave Management (3 screens)
| Screen | File | Route |
|--------|------|-------|
| Leave (Balance/Requests/Approvals) | `screens/leave/leave_screen.dart` | `/leave` |
| Apply Leave | `screens/leave/apply_leave_screen.dart` | `/apply-leave` |
| Team Calendar | `screens/settings/all_extra_screens.dart` | `/team-calendar` |

### 💰 Payroll (4 screens)
| Screen | File | Route |
|--------|------|-------|
| Payroll & Payslip History | `screens/payroll/payroll_screen.dart` | `/payroll` |
| Payslip Detail | `screens/payroll/payroll_screen.dart` | `/payslip` |
| Payroll Run Wizard (5 steps) | `screens/settings/all_extra_screens.dart` | `/payroll-run` |
| Smart Payroll Simulator | `screens/more/more_screens.dart` | `/payroll-simulator` |

### ✅ Tasks (1 screen)
| Screen | File | Route |
|--------|------|-------|
| Tasks (List + Kanban) | `screens/tasks/tasks_screen.dart` | `/tasks` |

### 💬 Chat (2 screens)
| Screen | File | Route |
|--------|------|-------|
| Chat List (E2EE) | `screens/chat/chat_screen.dart` | `/chat` |
| Chat Detail | `screens/chat/chat_screen.dart` | (push) |

### 🎫 Support Tickets (2 screens)
| Screen | File | Route |
|--------|------|-------|
| Support Tickets | `screens/support/support_screen.dart` | `/support` |
| Ticket Detail + Timeline | `screens/support/support_screen.dart` | (push) |

### 📝 Notes & Files (1 screen)
| Screen | File | Route |
|--------|------|-------|
| Notes (Grid/List) + Files | `screens/notes/notes_screen.dart` | `/notes` |

### 📍 Location Tracking (1 screen)
| Screen | File | Route |
|--------|------|-------|
| Live Location (Field Employees) | `screens/location/live_location_screen.dart` | `/live-location` |

### 🔍 Fraud Detection (1 screen)
| Screen | File | Route |
|--------|------|-------|
| Fraud Detection (Incidents/Analytics) | `screens/fraud/fraud_detection_screen.dart` | `/fraud-detection` |

### 🤖 AI Features (2 screens)
| Screen | File | Route |
|--------|------|-------|
| AI HR Assistant (Chat) | `screens/profile/profile_screen.dart` | `/ai-assistant` |
| AI Risk Insights (on HR Dashboard) | `screens/dashboard/hr_dashboard_screen.dart` | — |

### 📚 Learning & Development (1 screen)
| Screen | File | Route |
|--------|------|-------|
| Learning Recommendations | `screens/settings/all_extra_screens.dart` | `/learning` |

### 💚 Wellness (1 screen)
| Screen | File | Route |
|--------|------|-------|
| Wellness & Burnout Tracking | `screens/more/more_screens.dart` | `/wellness` |

### 🏪 Gig Marketplace (1 screen)
| Screen | File | Route |
|--------|------|-------|
| Internal Gig Marketplace | `screens/more/more_screens.dart` | `/gig-marketplace` |

### 🧬 Skill DNA (1 screen)
| Screen | File | Route |
|--------|------|-------|
| Skill DNA Profile | `screens/more/more_screens.dart` | `/skill-dna` |

### 📋 Reports (1 screen)
| Screen | File | Route |
|--------|------|-------|
| Reports & Analytics | `screens/profile/profile_screen.dart` | `/reports` |

### ⚙️ Admin / HR Tools (4 screens)
| Screen | File | Route |
|--------|------|-------|
| No-Code Rule Engine | `screens/more/more_screens.dart` | `/rule-engine` |
| Blockchain Audit Logs | `screens/more/more_screens.dart` | `/audit-logs` |
| Shift Management | `screens/more/more_screens.dart` | `/shifts` |
| Overtime Management | `screens/more/more_screens.dart` | `/overtime` |

### 📊 Compliance & Policy (2 screens)
| Screen | File | Route |
|--------|------|-------|
| Compliance Dashboard | `screens/settings/all_extra_screens.dart` | `/compliance` |
| Policy Acknowledgement | `screens/settings/all_extra_screens.dart` | `/policies` |

### 👤 Profile & Settings (4 screens)
| Screen | File | Route |
|--------|------|-------|
| My Profile | `screens/profile/profile_screen.dart` | `/profile` |
| Notifications | `screens/profile/profile_screen.dart` | `/notifications` |
| Notification Preferences | `screens/settings/all_extra_screens.dart` | `/notification-prefs` |
| App Settings (Dark Mode, Security) | `screens/settings/all_extra_screens.dart` | `/settings` |

---

## 🏗️ Project Structure

```
lib/
├── main.dart                    # App entry + all routes
├── theme/
│   └── app_theme.dart           # Colors, typography, theme
├── utils/
│   └── app_routes.dart          # All route constants
├── widgets/
│   └── common_widgets.dart      # StatCard, UserAvatar, StatusBadge, etc.
└── screens/
    ├── auth/                    # Splash, Login, ForgotPwd, OTP
    ├── dashboard/               # Employee, HR, Super Admin dashboards
    ├── employee/                # Employee list, detail, onboarding
    ├── attendance/              # Attendance, check-in
    ├── leave/                   # Leave management, apply
    ├── payroll/                 # Payroll, payslip
    ├── tasks/                   # Tasks (list + kanban)
    ├── chat/                    # Chat list + detail
    ├── support/                 # Tickets + detail
    ├── notes/                   # Notes & files
    ├── location/                # Live location
    ├── fraud/                   # Fraud detection
    ├── profile/                 # Profile, notifications, AI, reports
    ├── more/                    # Shifts, OT, SkillDNA, Wellness, Gig,
    │                            #   PayrollSim, RuleEngine, OrgChart, Audit
    └── settings/                # Learning, TeamCal, Regularization,
                                 #   PayrollRun, Compliance, Policy,
                                 #   NotifPrefs, Settings
```

---

## 🎨 Design System

- **Primary:** `#1E40AF` (Deep Blue)
- **Success:** `#10B981` | **Warning:** `#F59E0B` | **Error:** `#EF4444`
- **Font:** Inter (Google Fonts)
- **Border Radius:** 12–20px cards, 8–12px buttons
- **Elevation:** Border-only cards (0 elevation, 1px border)

---

## 📌 Next Steps (API Integration)

All screens are static. To connect APIs:
1. Create `lib/services/` directory with API service classes
2. Create `lib/models/` for data models
3. Replace hardcoded data in each screen with provider/bloc state
4. Add `flutter_riverpod` or `flutter_bloc` for state management
