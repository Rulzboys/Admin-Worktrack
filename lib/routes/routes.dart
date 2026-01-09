import 'package:admin_worktrack/pages/attendace_page.dart';
import 'package:admin_worktrack/pages/leave_request_page.dart';
import 'package:admin_worktrack/pages/overtime_request_page.dart';
import 'package:admin_worktrack/pages/workshift_page.dart';
import 'package:flutter/material.dart';
import '../pages/add_company_page.dart';
import '../pages/admin_login_page.dart';
import '../pages/admin_register_page.dart';
import '../pages/dashboard_page.dart';
import '../pages/departemen_page.dart';
import '../pages/employees_page.dart';
import '../pages/companies_page.dart';
import '../pages/settings_page.dart';


class AppRoutes {
  static const adminlogin = '/'; // Set admin login sebagai root
  static const adminregister = '/admin-register';
  static const dashboard = '/dashboard';
  static const employees = '/employees';
  static const companies = '/companies';
  static const settings = '/settings';
  static const addCompany = '/add-company';
  static const String departments = '/departments';
  static const String attendance = '/attendance';
  static const String leave = '/leave';
  static const String overtime = '/overtime';
  static const String workShift = '/work-shift';

  static Map<String, WidgetBuilder> get routes => {
    adminlogin: (context) => const AdminLoginPage(),
    adminregister: (context) => const AdminRegisterPage(),
    dashboard: (context) => const DashboardPage(),
    employees: (context) => const EmployeesPage(),
    companies: (context) => const CompaniesPage(),
    addCompany: (context) => const AddCompanyPage(),
    settings: (context) => const SettingsPage(),
    departments: (context) => const DepartemenPage(),
    attendance: (context) => const AttendancePage(),
    leave: (context) => const LeaveRequestPage(),
    overtime: (context) => const OvertimeRequestPage(),
    workShift: (context) => const WorkShiftPage(),
  };
}
