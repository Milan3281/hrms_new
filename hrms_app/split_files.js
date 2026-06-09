const fs = require('fs');
const path = require('path');

const libDir = path.join(__dirname, 'lib');
const settingsDir = path.join(libDir, 'screens', 'settings');
const moreDir = path.join(libDir, 'screens', 'more');

function splitFile(filePath, fileConfigs) {
  const content = fs.readFileSync(filePath, 'utf-8');
  const lines = content.split('\n');
  
  let currentFile = null;
  let fileContents = {};
  
  const defaultImports = `import 'package:flutter/material.dart';\nimport 'package:google_fonts/google_fonts.dart';\nimport '../../theme/app_theme.dart';\nimport '../../widgets/common_widgets.dart';\n\n`;
  
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    
    // Check if this line is a section header
    let matchedConfig = null;
    for (const config of fileConfigs) {
      if (line.includes(config.headerStr)) {
        matchedConfig = config;
        break;
      }
    }
    
    if (matchedConfig) {
      currentFile = matchedConfig.outPath;
      if (!fileContents[currentFile]) {
        fileContents[currentFile] = defaultImports;
      }
      fileContents[currentFile] += line + '\n';
      continue;
    }
    
    // If not a header, append to the current file if we have one, otherwise it might be top-level imports
    if (currentFile && !line.startsWith('import ')) {
      fileContents[currentFile] += line + '\n';
    }
  }
  
  // Write output files
  for (const [outPath, outContent] of Object.entries(fileContents)) {
    const fullPath = path.join(libDir, outPath);
    fs.mkdirSync(path.dirname(fullPath), { recursive: true });
    fs.writeFileSync(fullPath, outContent);
    console.log('Created: ' + fullPath);
  }
}

// all_extra_screens configs
const extraConfigs = [
  { headerStr: 'LEARNING RECOMMENDATION ENGINE', outPath: 'screens/learning/learning_screen.dart' },
  { headerStr: 'TEAM CALENDAR SCREEN', outPath: 'screens/attendance/team_calendar_screen.dart' },
  { headerStr: 'ATTENDANCE REGULARIZATION SCREEN', outPath: 'screens/attendance/regularization_screen.dart' },
  { headerStr: 'PAYROLL RUN WIZARD SCREEN', outPath: 'screens/payroll/payroll_run_wizard_screen.dart' },
  { headerStr: 'COMPLIANCE SCREEN', outPath: 'screens/admin/compliance_screen.dart' },
  { headerStr: 'POLICY ACKNOWLEDGEMENT SCREEN', outPath: 'screens/settings/policy_screen.dart' },
  { headerStr: 'NOTIFICATION PREFERENCES SCREEN', outPath: 'screens/settings/notification_preferences_screen.dart' },
  { headerStr: 'APP SETTINGS SCREEN', outPath: 'screens/settings/settings_screen.dart' },
];

// more_screens configs
const moreConfigs = [
  { headerStr: 'SHIFT & SCHEDULE MANAGEMENT', outPath: 'screens/attendance/shift_management_screen.dart' },
  { headerStr: 'OVERTIME APPROVAL', outPath: 'screens/attendance/overtime_screen.dart' },
  { headerStr: 'SKILL DNA & ENDORSEMENTS', outPath: 'screens/learning/skill_dna_screen.dart' },
  { headerStr: 'WELLNESS & MENTAL HEALTH', outPath: 'screens/profile/wellness_screen.dart' },
  { headerStr: 'GIG MARKETPLACE', outPath: 'screens/more/gig_marketplace_screen.dart' },
  { headerStr: 'PAYROLL SIMULATOR', outPath: 'screens/payroll/payroll_simulator_screen.dart' },
  { headerStr: 'HR POLICY RULE ENGINE', outPath: 'screens/admin/rule_engine_screen.dart' },
  { headerStr: 'INTERACTIVE ORG CHART', outPath: 'screens/admin/org_chart_screen.dart' },
  { headerStr: 'AUDIT LOGS & COMPLIANCE', outPath: 'screens/admin/audit_logs_screen.dart' },
];

splitFile(path.join(settingsDir, 'all_extra_screens.dart'), extraConfigs);
splitFile(path.join(moreDir, 'more_screens.dart'), moreConfigs);

console.log('Done splitting files.');
