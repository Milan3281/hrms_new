# HRMS API Requirements

## Auth

### Login
- **Endpoint**: `/auth/login`
- **Method**: `POST`
- **Headers**: Content-Type
- **Payload**:
```json
{
  "email": "admin@company2.com",
  "password": "password"
}
```

### Refresh Token
- **Endpoint**: `/auth/refresh`
- **Method**: `POST`
- **Headers**: Content-Type
- **Payload**:
```json
{
  "refreshToken": "{{refreshToken}}"
}
```

### Logout
- **Endpoint**: `/auth/logout`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization

## Organization & Roles

### Get Roles
- **Endpoint**: `/roles`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Create Role
- **Endpoint**: `/roles`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "name": "MANAGER",
  "slug": "manager",
  "permissions": [
    "employee:read",
    "attendance:read"
  ]
}
```

### Get Branches
- **Endpoint**: `/branches`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Create Branch
- **Endpoint**: `/branches`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "name": "Delhi Branch",
  "address": "Plot 10, Connaught Place",
  "city": "New Delhi",
  "state": "Delhi",
  "country": "India",
  "pincode": "110001",
  "phone": "+91 11 4567 8900"
}
```

### Get Branch by ID
- **Endpoint**: `/branches/{{branchId}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Update Branch
- **Endpoint**: `/branches/{{branchId}}`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "name": "Updated Branch Name",
  "isActive": true
}
```

### Delete Branch
- **Endpoint**: `/branches/{{branchId}}`
- **Method**: `DELETE`
- **Headers**: Content-Type, Authorization

### Get Departments
- **Endpoint**: `/departments`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Create Department
- **Endpoint**: `/departments`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "name": "Product Management",
  "description": "Product strategy",
  "branchId": 1,
  "managerId": 2
}
```

### Get Department by ID
- **Endpoint**: `/departments/{{departmentId}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Update Department
- **Endpoint**: `/departments/{{departmentId}}`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "name": "Product & Engineering",
  "isActive": true
}
```

### Delete Department
- **Endpoint**: `/departments/{{departmentId}}`
- **Method**: `DELETE`
- **Headers**: Content-Type, Authorization

### Get Designations
- **Endpoint**: `/designations`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Create Designation
- **Endpoint**: `/designations`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "name": "Staff Engineer",
  "departmentId": 1,
  "level": "L5"
}
```

### Get Designation by ID
- **Endpoint**: `/designations/{{designationId}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Update Designation
- **Endpoint**: `/designations/{{designationId}}`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "name": "Lead Staff Engineer",
  "level": "L6",
  "isActive": true
}
```

### Delete Designation
- **Endpoint**: `/designations/{{designationId}}`
- **Method**: `DELETE`
- **Headers**: Content-Type, Authorization

## Employees

### Get Employees List
- **Endpoint**: `/employees`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Create Employee
- **Endpoint**: `/employees`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "first_name": "John",
  "last_name": "Doe",
  "email": "johndoe@company.com",
  "phone": "+91 99999 88888",
  "gender": "male",
  "dob": "1990-05-15",
  "joining_date": "2026-06-01",
  "employment_type": "permanent",
  "branch_id": 1,
  "department_id": 1,
  "designation_id": 6,
//   "reporting_manager_id": 2,
  "password": "Password@123"
}
```

### Get Employee by ID
- **Endpoint**: `/employees/{{employeeId}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Update Employee
- **Endpoint**: `/employees/{{employeeId}}`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "first_name": "John Updated",
  "employment_type": "contract"
}
```

### Delete Employee
- **Endpoint**: `/employees/{{employeeId}}`
- **Method**: `DELETE`
- **Headers**: Content-Type, Authorization

### Create Aadhaar Details
- **Endpoint**: `/employees/{{employeeId}}/aadhaar`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "aadhaar_number": "1234 5678 9012",
  "aadhaar_name": "John Doe",
  "dob_on_aadhaar": "1990-05-15",
  "address_on_aadhaar": "123 MG Road, Bangalore",
  "aadhaar_front_url": "http://example.com/front.jpg",
  "aadhaar_back_url": "http://example.com/back.jpg"
}
```

### Get Aadhaar Details
- **Endpoint**: `/employees/{{employeeId}}/aadhaar`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Verify Aadhaar Details
- **Endpoint**: `/employees/{{employeeId}}/aadhaar/verify`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization

### Create Bank Details
- **Endpoint**: `/employees/{{employeeId}}/bank`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "account_holder_name": "John Doe",
  "bank_name": "HDFC Bank",
  "branch_name": "Indiranagar",
  "account_number": "501002345678",
  "ifsc_code": "HDFC0000123",
  "account_type": "savings",
  "pan_number": "ABCDE1234F",
  "is_primary": true
}
```

### Get Bank Details
- **Endpoint**: `/employees/{{employeeId}}/bank`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

## Attendance

### Check-in
- **Endpoint**: `/attendance/check-in`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "employeeId": 2,
  "checkInTime": "2026-05-24T09:00:00Z",
  "location": "HQ Office"
}
```

### Check-out
- **Endpoint**: `/attendance/check-out`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "employeeId": 2,
  "checkOutTime": "2026-05-24T18:00:00Z",
  "location": "HQ Office"
}
```

### Start Break
- **Endpoint**: `/attendance/break/start`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "employeeId": 2,
  "breakType": "lunch",
  "breakStart": "2026-05-24T13:00:00Z"
}
```

### End Break
- **Endpoint**: `/attendance/break/end`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "employeeId": 2,
  "breakEnd": "2026-05-24T14:00:00Z"
}
```

### Get Today Attendance Summary
- **Endpoint**: `/attendance/today?employee_id={{employeeId}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Get Monthly Attendance Report
- **Endpoint**: `/attendance/monthly?employee_id={{employeeId}}&month={{month}}&year={{year}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

## Leave

### Get Leave Types
- **Endpoint**: `/leave-types`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Create Leave Type
- **Endpoint**: `/leave-types`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "name": "Casual Leave",
  "code": "CL",
  "annualEntitlement": 12.0,
  "isPaid": true,
  "isCarryForward": false,
  "requiresDocument": false,
  "minNoticeDays": 2
}
```

### Apply Leave
- **Endpoint**: `/leaves/apply`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "employeeId": 2,
  "leaveTypeId": 1,
  "fromDate": "2026-06-10",
  "toDate": "2026-06-12",
  "reason": "Family vacation",
  "documentUrl": "http://example.com/doc.pdf"
}
```

### Approve Leave
- **Endpoint**: `/leaves/{{leaveId}}/approve`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "remarks": "Approved"
}
```

### Reject Leave
- **Endpoint**: `/leaves/{{leaveId}}/reject`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "rejection_reason": "Insufficient resources during this time period."
}
```

### Get Leave Balance
- **Endpoint**: `/leaves/balance/{{employeeId}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### List Leave Applications
- **Endpoint**: `/leaves?employee_id={{employeeId}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

## Payroll

### Run Payroll
- **Endpoint**: `/payroll/run`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "employeeId": 2,
  "month": 5,
  "year": 2026
}
```

### Get Payroll Summary
- **Endpoint**: `/payroll/{{month}}/{{year}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Get Employee Payroll Record
- **Endpoint**: `/payroll/employee/{{employeeId}}/{{month}}/{{year}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Get Employee Payslip
- **Endpoint**: `/payroll/employee/{{employeeId}}/{{month}}/{{year}}/payslip`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Get Employee Payslip PDF
- **Endpoint**: `/payroll/employee/{{employeeId}}/{{month}}/{{year}}/payslip/pdf`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

## Collaboration & Support

### Get Tasks
- **Endpoint**: `/tasks`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Create Task
- **Endpoint**: `/tasks`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "title": "Complete Code Audit",
  "description": "Perform full compliance testing and verify against SRS",
  "assigned_to": 2,
  "due_date": "2026-05-30",
  "priority": "high",
  "category": "Engineering"
}
```

### Get Task by ID
- **Endpoint**: `/tasks/{{taskId}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Update Task
- **Endpoint**: `/tasks/{{taskId}}`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "title": "Updated Code Audit",
  "assigned_to": 2,
  "priority": "medium",
  "status": "in_progress"
}
```

### Delete Task
- **Endpoint**: `/tasks/{{taskId}}`
- **Method**: `DELETE`
- **Headers**: Content-Type, Authorization

### Update Task Status
- **Endpoint**: `/tasks/{{taskId}}/status`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "status": "completed"
}
```

### Get Conversations
- **Endpoint**: `/conversations`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Create Conversation
- **Endpoint**: `/conversations`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "type": "direct",
  "member_ids": [
    1,
    2
  ]
}
```

### Get Message History
- **Endpoint**: `/conversations/{{conversationId}}/messages`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Send Message
- **Endpoint**: `/conversations/{{conversationId}}/messages`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "message": "Hi, check out the audited report."
}
```

### Mark Message History as Read
- **Endpoint**: `/conversations/{{conversationId}}/messages/read`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization

### Get Support Tickets
- **Endpoint**: `/support/tickets`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Create Support Ticket
- **Endpoint**: `/support/tickets`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "title": "VPN connection issues",
  "description": "Cannot connect to Bangalore subnet",
  "category": "IT",
  "priority": "high"
}
```

### Get Support Ticket by ID
- **Endpoint**: `/support/tickets/{{ticketId}}`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Send Reply to Ticket
- **Endpoint**: `/support/tickets/{{ticketId}}/replies`
- **Method**: `POST`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "message": "We are resetting the route tables."
}
```

### Update Support Ticket Status
- **Endpoint**: `/support/tickets/{{ticketId}}/status`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization
- **Payload**:
```json
{
  "status": "resolved"
}
```

### Get Notifications
- **Endpoint**: `/notifications`
- **Method**: `GET`
- **Headers**: Content-Type, Authorization

### Mark Notification as Read
- **Endpoint**: `/notifications/{{notificationId}}/read`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization

### Mark All Notifications as Read
- **Endpoint**: `/notifications/read-all`
- **Method**: `PUT`
- **Headers**: Content-Type, Authorization

