import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'color.dart';
import 'controllers/auth_controller.dart';
import 'controllers/admin_dashboard_controller.dart';
import 'widgets/admin_drawer.dart';
import 'controllers/notifikasi_guru_controller.dart';

class DashboardAdmin extends StatelessWidget {
  const DashboardAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final AdminDashboardController dashboardController =
        Get.find<AdminDashboardController>();
    final NotifikasiGuruController notifCtrl = Get.put(NotifikasiGuruController());

    return Scaffold(
      backgroundColor: Colors.grey[100],
      // Drawer is only used on narrow (mobile) screens
      drawer: const AdminDrawer(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 900;
          
          // Auto-close drawer when switching to wide layout
          if (isWide) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (Scaffold.of(context).isDrawerOpen) {
                Scaffold.of(context).closeDrawer();
              }
            });
          }

          return Row(
            children: [
              // Persistent sidebar on wide screens
              if (isWide) _buildSidebar(authController),

              // Main content area
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(context, authController, dashboardController, notifCtrl, isWide),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: dashboardController.refreshData,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Interactive Monthly Calendar
                              _buildMonthlyCalendar(context, dashboardController),
                              const SizedBox(height: 24),

                              // Stats Section Label
                              Text(
                                'Statistik Harian',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: MainColor.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Stats Grid
                              LayoutBuilder(
                                builder: (ctx, cst) {
                                  int cols = cst.maxWidth > 700
                                      ? 4
                                      : cst.maxWidth > 450
                                          ? 2
                                          : 1;
                                  double ratio = cst.maxWidth > 700
                                      ? 1.0
                                      : cst.maxWidth > 450
                                          ? 1.1
                                          : 2.5;
                                  return GridView.count(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    crossAxisCount: cols,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: ratio,
                                    children: [
                                      _buildStatCard(
                                        title: 'Jurnal',
                                        value: dashboardController.totalJurnal,
                                        color: MainColor.thirdColor,
                                        icon: Icons.assignment_rounded,
                                        isLoading:
                                            dashboardController.isLoading,
                                        onTap: () =>
                                            Get.toNamed('/jurnal_admin', arguments: {'date': dashboardController.selectedDate.value}),
                                      ),
                                      _buildStatCard(
                                        title: 'Jadwal',
                                        value:
                                            dashboardController.totalJadwal,
                                        color: MainColor.secondaryColor,
                                        icon: Icons.calendar_today_rounded,
                                        isLoading:
                                            dashboardController.isLoading,
                                        onTap: () =>
                                            Get.toNamed('/jadwal_admin', arguments: {'date': dashboardController.selectedDate.value}),
                                      ),
                                      _buildStatCard(
                                        title: 'Approval',
                                        value:
                                            dashboardController.totalApproval,
                                        color: Colors.orange[700]!,
                                        icon: Icons.pending_actions_rounded,
                                        isLoading:
                                            dashboardController.isLoading,
                                        onTap: () =>
                                            Get.toNamed('/jurnal_admin', arguments: {'date': dashboardController.selectedDate.value, 'status': 'pending_rejected'}),
                                      ),
                                      _buildStatCard(
                                        title: 'Belum Input',
                                        value: dashboardController
                                            .totalBelumInput,
                                        color: Colors.redAccent,
                                        icon:
                                            Icons.warning_amber_rounded,
                                        isLoading:
                                            dashboardController.isLoading,
                                        onTap: () => Get.toNamed('/belum_input_admin', arguments: {'date': dashboardController.selectedDate.value}),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── Persistent Sidebar ───────────────────────────────────────────────────

  Widget _buildSidebar(AuthController authController) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: MainColor.primaryColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Logo section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                children: [
                  Image.asset(
                    'assets/image/logoApp.png',
                    height: 72,
                    errorBuilder: (ctx, e, st) =>
                        Icon(Icons.school, size: 72, color: MainColor.thirdColor),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Jurnal Mengajar',
                    style: TextStyle(
                      color: MainColor.thirdColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),

            // Profile tile
            Obx(() {
              final p = authController.userProfile;
              return InkWell(
                onTap: () => Get.toNamed('/user_profile'),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: MainColor.thirdColor,
                        backgroundImage: (p['foto_url'] != null &&
                                p['foto_url'] != '')
                            ? NetworkImage(p['foto_url'])
                            : null,
                        child: (p['foto_url'] == null || p['foto_url'] == '')
                            ? const Icon(Icons.person,
                                color: Colors.white, size: 20)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p['nama_lengkap'] ?? 'Admin',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              (p['role']?.toString() ?? 'administrator')
                                  .toUpperCase(),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
            const SizedBox(height: 8),

            // Main menu items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _sidebarItem(
                      icon: Icons.dashboard_rounded,
                      label: 'Dashboard',
                      route: '/dashboard_admin',
                      useOffAll: true),
                  _sidebarItem(
                      icon: Icons.check_circle_rounded,
                      label: 'Jurnal Mengajar',
                      route: '/jurnal_admin'),
                  _sidebarItem(
                      icon: Icons.calendar_today_rounded,
                      label: 'Jadwal Mengajar',
                      route: '/jadwal_admin'),
                  _sidebarItem(
                      icon: Icons.notifications_rounded,
                      label: 'Kotak Notifikasi',
                      route: '/notifikasi_guru'),
                  _sidebarItem(
                      icon: Icons.settings_rounded,
                      label: 'Pengaturan',
                      route: '/pengaturan'),
                  _sidebarItem(
                      icon: Icons.info_outline_rounded,
                      label: 'Tentang Aplikasi',
                      route: '/tentang_aplikasi'),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 0, 8),
                    child: Text(
                      'MASTER DATA',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),

                  _sidebarItem(
                      icon: Icons.label_rounded,
                      label: 'Periode',
                      route: '/master_periode'),
                  _sidebarItem(
                      icon: Icons.book_rounded,
                      label: 'Pelajaran',
                      route: '/master_pelajaran'),
                  _sidebarItem(
                      icon: Icons.access_time_rounded,
                      label: 'Jam Pelajaran',
                      route: '/master_jam'),
                  _sidebarItem(
                      icon: Icons.room_rounded,
                      label: 'Kelas',
                      route: '/master_kelas'),
                  _sidebarItem(
                      icon: Icons.people_rounded,
                      label: 'Guru',
                      route: '/master_guru'),
                  _sidebarItem(
                      icon: Icons.person_add_alt_1_rounded,
                      label: 'Siswa',
                      route: '/master_siswa'),
                ],
              ),
            ),

            // Logout
            Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                leading:
                    const Icon(Icons.logout_rounded, color: Colors.redAccent),
                title: const Text('Keluar',
                    style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600)),
                onTap: () async {
                  await Supabase.instance.client.auth.signOut();
                  Get.offAllNamed('/login');
                },
                hoverColor: Colors.red.withValues(alpha: 0.1),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _sidebarItem({
    required IconData icon,
    required String label,
    required String route,
    bool useOffAll = false,
  }) {
    final bool isActive = Get.currentRoute == route;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            if (!isActive) {
              useOffAll ? Get.offAllNamed(route) : Get.toNamed(route);
            }
          },
          borderRadius: BorderRadius.circular(12),
          mouseCursor: SystemMouseCursors.click,
          hoverColor: MainColor.secondaryColor.withValues(alpha: 0.5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: isActive
                  ? MainColor.secondaryColor.withValues(alpha: 0.6)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isActive
                  ? Border.all(
                      color: MainColor.thirdColor.withValues(alpha: 0.4))
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isActive ? MainColor.thirdColor : Colors.white54,
                  size: 20,
                ),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.white54,
                    fontWeight: isActive
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Top AppBar (mobile only shows hamburger) ─────────────────────────────

  Widget _buildTopBar(BuildContext context, AuthController authController,
      AdminDashboardController dashboardController, NotifikasiGuruController notifCtrl, bool isWide) {
    return Container(
      decoration: BoxDecoration(
        color: MainColor.secondaryColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Hamburger only on narrow screens
              if (!isWide)
                Builder(
                  builder: (ctx) => IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),

              Expanded(
                child: Obx(() {
                  final p = authController.userProfile;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p['nama_lengkap'] ?? 'Administrator',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Administrator',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  );
                }),
              ),

               IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white70),
                mouseCursor: SystemMouseCursors.click,
                onPressed: () => dashboardController.refreshData(),
              ),
              const SizedBox(width: 4),

              // Notification Icon
              Obx(() => Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Colors.white70),
                    mouseCursor: SystemMouseCursors.click,
                    onPressed: () => Get.toNamed('/notifikasi_guru'),
                  ),
                  if (notifCtrl.unreadCount.value > 0)
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${notifCtrl.unreadCount.value}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              )),
              const SizedBox(width: 8),

              Obx(() {
                final p = authController.userProfile;
                return GestureDetector(
                  onTap: () => Get.toNamed('/user_profile'),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: MainColor.thirdColor,
                      backgroundImage: (p['foto_url'] != null &&
                              p['foto_url'] != '')
                          ? NetworkImage(p['foto_url'])
                          : null,
                      child: (p['foto_url'] == null || p['foto_url'] == '')
                          ? const Icon(Icons.person, color: Colors.white)
                          : null,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Full Monthly Interactive Calendar ───────────────────────────────────

  Widget _buildMonthlyCalendar(
      BuildContext context, AdminDashboardController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Month header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _calNavBtn(
                  Icons.chevron_left, controller.previousMonth),
              Obx(() => InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: controller.selectedDate.value,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        locale: const Locale('id', 'ID'),
                      );
                      if (picked != null) {
                        controller.changeDate(picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateFormat('MMMM yyyy', 'id_ID')
                                .format(controller.viewedMonth.value),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: MainColor.secondaryColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_drop_down, color: MainColor.thirdColor),
                        ],
                      ),
                    ),
                  )),
              _calNavBtn(
                  Icons.chevron_right, controller.nextMonth),
            ],
          ),
          const SizedBox(height: 16),

          // Day-of-week labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab']
                .map((d) => SizedBox(
                      width: 36,
                      child: Text(
                        d,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),

          // Calendar grid
          Obx(() {
            final selected = controller.selectedDate.value;
            final viewed = controller.viewedMonth.value;
            final today = DateTime.now();

            // First day of the viewed month
            final firstDay = DateTime(viewed.year, viewed.month, 1);
            // weekday: 1=Mon … 7=Sun; convert to 0=Sun … 6=Sat
            final startOffset = firstDay.weekday % 7;
            // Total days in month
            final daysInMonth =
                DateTime(viewed.year, viewed.month + 1, 0).day;

            final totalCells = startOffset + daysInMonth;
            final rows = (totalCells / 7).ceil();

            return Column(
              children: List.generate(rows, (row) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(7, (col) {
                    final cellIndex = row * 7 + col;
                    final dayNum = cellIndex - startOffset + 1;

                    if (dayNum < 1 || dayNum > daysInMonth) {
                      return const SizedBox(width: 36, height: 36);
                    }

                    final date = DateTime(viewed.year, viewed.month, dayNum);
                    final bool isSelected =
                        date.day == selected.day &&
                            date.month == selected.month &&
                            date.year == selected.year;
                    final bool isToday = date.day == today.day &&
                        date.month == today.month &&
                        date.year == today.year;

                    return GestureDetector(
                      onTap: () => controller.changeDate(date),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 36,
                        height: 36,
                        margin:
                            const EdgeInsets.symmetric(vertical: 3),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? MainColor.secondaryColor
                              : isToday
                                  ? MainColor.thirdColor.withValues(
                                      alpha: 0.15)
                                  : Colors.transparent,
                          shape: BoxShape.circle,
                          border: isToday && !isSelected
                              ? Border.all(
                                  color: MainColor.thirdColor,
                                  width: 1.5)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$dayNum',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : isToday
                                    ? MainColor.thirdColor
                                    : Colors.black87,
                            fontWeight: isSelected || isToday
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              }),
            );
          }),

          // Selected date label
          const SizedBox(height: 12),
          Obx(() {
            final sel = controller.selectedDate.value;
            return Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: MainColor.secondaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_rounded,
                      size: 16, color: MainColor.secondaryColor),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(sel),
                    style: TextStyle(
                      color: MainColor.secondaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _calNavBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      mouseCursor: SystemMouseCursors.click,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: MainColor.secondaryColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: MainColor.secondaryColor, size: 22),
      ),
    );
  }

  // ─── Stat Card ─────────────────────────────────────────────────────────

  Widget _buildStatCard({
    required String title,
    required RxInt value,
    required Color color,
    required IconData icon,
    required RxBool isLoading,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          mouseCursor: SystemMouseCursors.click,
          child: Stack(
            children: [
              Positioned(
                right: -10,
                bottom: -10,
                child: Icon(icon,
                    size: 80,
                    color: Colors.white.withValues(alpha: 0.15)),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Obx(() => isLoading.value
                        ? const SizedBox(
                            height: 40,
                            width: 40,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 3))
                        : Text(
                            '${value.value}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          )),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
