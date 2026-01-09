import 'package:flutter/material.dart';
import '../routes/routes.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(child: SidebarContent());
  }
}

// Widget terpisah untuk konten sidebar (bisa dipakai di Drawer atau langsung di body)
class SidebarContent extends StatelessWidget {
  const SidebarContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade800, Colors.blue.shade600],
        ),
      ),
      child: Column(
        children: [
          // Menu items dalam Expanded ListView
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerHeader(),
                const SizedBox(height: 10),
                _buildMenuItem(
                  context,
                  icon: Icons.dashboard_rounded,
                  title: 'Dashboard',
                  route: AppRoutes.dashboard,
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.apartment_rounded,
                  title: 'Departemen',
                  route: AppRoutes.departments,
                ),
                _buildExpansionMenu(
                  context,
                  icon: Icons.business_rounded,
                  title: 'Perusahaan',
                  children: [
                    _buildSubMenuItem(
                      context,
                      icon: Icons.add_business_rounded,
                      title: 'Tambah Perusahaan',
                      route: AppRoutes.addCompany,
                    ),
                    _buildSubMenuItem(
                      context,
                      icon: Icons.list_alt_rounded,
                      title: 'List Perusahaan',
                      route: AppRoutes.companies,
                    ),
                  ],
                ),
                _buildExpansionMenu(
                  context,
                  icon: Icons.access_time_rounded,
                  title: 'Dashboard Absensi',
                  children: [
                    _buildSubMenuItem(
                      context,
                      icon: Icons.check_circle_outline_rounded,
                      title: 'Absensi',
                      route: AppRoutes.attendance,
                    ),
                    _buildSubMenuItem(
                      context,
                      icon: Icons.event_note_rounded,
                      title: 'Izin',
                      route: AppRoutes.leave,
                    ),
                    _buildSubMenuItem(
                      context,
                      icon: Icons.work_history_rounded,
                      title: 'Lembur',
                      route: AppRoutes.overtime,
                    ),
                  ],
                ),
                _buildExpansionMenu(
                  context,
                  icon: Icons.manage_accounts_rounded,
                  title: 'User Management',
                  children: [
                    _buildSubMenuItem(
                      context,
                      icon: Icons.schedule_rounded,
                      title: 'Work Shift',
                      route: AppRoutes.workShift,
                    ),
                    _buildSubMenuItem(
                      context,
                      icon: Icons.people_rounded,
                      title: 'Data Karyawan',
                      route: AppRoutes.employees,
                    ),
                  ],
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.settings_rounded,
                  title: 'Pengaturan',
                  route: AppRoutes.settings,
                ),
              ],
            ),
          ),
          // Footer di luar ListView
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            "Admin Panel",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Management System",
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
  }) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final isActive = currentRoute == route;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isActive ? Colors.white.withOpacity(0.2) : Colors.transparent,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        hoverColor: Colors.white.withOpacity(0.1),
        onTap: () {
          if (!isActive) {
            // Tutup drawer jika ada (untuk mobile)
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
            Navigator.pushReplacementNamed(context, route);
          }
        },
      ),
    );
  }

  Widget _buildExpansionMenu(
    BuildContext context, {
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.transparent,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          iconColor: Colors.white,
          collapsedIconColor: Colors.white,
          children: children,
        ),
      ),
    );
  }

  Widget _buildSubMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
  }) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final isActive = currentRoute == route;

    return Container(
      margin: const EdgeInsets.only(left: 20, right: 12, top: 4, bottom: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: isActive
            ? Colors.white.withOpacity(0.15)
            : Colors.white.withOpacity(0.05),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white70, size: 20),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        hoverColor: Colors.white.withOpacity(0.1),
        onTap: () {
          if (!isActive) {
            // Tutup drawer jika ada (untuk mobile)
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
            Navigator.pushReplacementNamed(context, route);
          }
        },
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(color: Colors.white.withOpacity(0.3)),
          const SizedBox(height: 10),
          Text(
            "© 2025 Admin System",
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
