import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'color.dart';
import 'controllers/auth_controller.dart';
import 'controllers/guru_dashboard_controller.dart';
import 'controllers/notifikasi_guru_controller.dart';
import 'widgets/guru_sidebar.dart';
import 'jurnal_guru_detail_screen.dart';

String toRoman(int num) {
  const map = {10: 'X', 9: 'IX', 5: 'V', 4: 'IV', 1: 'I'};
  String result = '';
  map.forEach((k, v) {
    while (num >= k) {
      result += v;
      num -= k;
    }
  });
  return result;
}

class DashboardGuru extends StatelessWidget {
  const DashboardGuru({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final GuruDashboardController ctrl = Get.put(GuruDashboardController());
    final NotifikasiGuruController notifCtrl = Get.put(NotifikasiGuruController());

    return Scaffold(
      backgroundColor: MainColor.secondaryColor,
      drawer: _buildDrawer(ctrl),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth > 720;
          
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
              // Sidebar on wide screens
              if (isWide)
                SizedBox(
                  width: 250,
                  child: GuruSidebar(onClose: () {}),
                ),

              // Main content
              Expanded(
                child: Column(
                  children: [
                    // App Bar
                    _buildTopBar(context, authController, ctrl, notifCtrl, isWide),

                    // Scrollable body
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: ctrl.fetchDashboardData,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Calendar Card
                              _buildCalendarCard(ctrl),
                              const SizedBox(height: 20),

                              // Jadwal Section
                              _buildSectionHeader('Jadwal Mengajar', '/jadwal_guru'),
                              const SizedBox(height: 12),
                              _buildScheduleSection(context, ctrl),
                              const SizedBox(height: 20),

                              // Jurnal Section
                              _buildSectionHeader('Jurnal Mengajar', '/jurnal_guru'),
                              const SizedBox(height: 12),
                              _buildJurnalSection(ctrl),
                              const SizedBox(height: 24),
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

  Widget _buildTopBar(BuildContext context, AuthController authController,
      GuruDashboardController ctrl, NotifikasiGuruController notifCtrl, bool isWide) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [MainColor.primaryColor, MainColor.secondaryColor],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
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
              // Hamburger menu on mobile
              if (!isWide)
                Builder(
                  builder: (ctx) => IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    mouseCursor: SystemMouseCursors.click,
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),

              // User Info
              Expanded(
                child: Obx(() {
                  final profile = authController.userProfile;
                  final jabatan = profile['jabatan'] ?? 'Guru';
                  final nama = profile['nama_lengkap'] ?? '';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        jabatan,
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
                onPressed: () => ctrl.fetchDashboardData(),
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

              // Profile Avatar
              Obx(() {
                final profile = authController.userProfile;
                return GestureDetector(
                  onTap: () => Get.toNamed('/user_profile'),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: MainColor.thirdColor,
                      backgroundImage: (profile['foto_url'] != null &&
                              profile['foto_url'] != '')
                          ? NetworkImage(profile['foto_url'])
                          : null,
                      child: (profile['foto_url'] == null ||
                              profile['foto_url'] == '')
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

  Widget _buildDrawer(GuruDashboardController ctrl) {
    return const Drawer(child: GuruSidebar());
  }

  Widget _buildCalendarCard(GuruDashboardController ctrl) {
    return Container(
      decoration: BoxDecoration(
        color: MainColor.primaryColor.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _iconNavButton(Icons.chevron_left, () {
                final cur = ctrl.selectedDate.value;
                ctrl.changeDate(DateTime(cur.year, cur.month - 1, cur.day));
              }),
              Obx(() => GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: Get.context!,
                    initialDate: ctrl.selectedDate.value,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    ctrl.changeDate(picked);
                  }
                },
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Row(
                    children: [
                      Text(
                        DateFormat('MMMM yyyy', 'id_ID')
                            .format(ctrl.selectedDate.value),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_drop_down, color: MainColor.thirdColor),
                    ],
                  ),
                ),
              )),
              _iconNavButton(Icons.chevron_right, () {
                final cur = ctrl.selectedDate.value;
                ctrl.changeDate(DateTime(cur.year, cur.month + 1, cur.day));
              }),
            ],
          ),
          const SizedBox(height: 10),

          // Monthly Calendar using TableCalendar
          Obx(() => TableCalendar(
                locale: 'id_ID',
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: ctrl.selectedDate.value,
                selectedDayPredicate: (day) =>
                    isSameDay(ctrl.selectedDate.value, day),
                calendarFormat: CalendarFormat.month,
                headerVisible: false,
                daysOfWeekHeight: 30,
                rowHeight: 42,
                availableGestures: AvailableGestures.all,
                onDaySelected: (selectedDay, focusedDay) {
                  ctrl.changeDate(selectedDay);
                },
                onPageChanged: (focusedDay) {
                  // Optional: update selectedDate when page changes if desired
                  // ctrl.changeDate(focusedDay);
                },
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                  weekendStyle: TextStyle(
                      color: MainColor.thirdColor.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
                calendarStyle: CalendarStyle(
                  defaultTextStyle: const TextStyle(color: Colors.white),
                  weekendTextStyle: TextStyle(
                      color: MainColor.thirdColor.withValues(alpha: 0.8)),
                  outsideTextStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.2), fontSize: 12),
                  selectedDecoration: BoxDecoration(
                    color: MainColor.thirdColor,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: MainColor.thirdColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: MainColor.thirdColor.withValues(alpha: 0.5)),
                  ),
                  markerDecoration: BoxDecoration(
                    color: MainColor.thirdColor,
                    shape: BoxShape.circle,
                  ),
                ),
              )),
        ],
      ),
    );
  }

  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _iconNavButton(IconData icon, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white70, size: 22),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String route) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: MainColor.fourthColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: () => Get.toNamed(route),
          child: Text(
            'Semua',
            style: TextStyle(
              color: MainColor.thirdColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleSection(BuildContext context, GuruDashboardController ctrl) {
    return Obx(() {
      if (ctrl.isLoading.value) {
        return const Center(
            child: CircularProgressIndicator(color: Colors.white));
      }
      if (ctrl.teachingSchedule.isEmpty) {
        return _buildEmptyCard('Tidak ada jadwal pada hari ini');
      }
      return Column(
        children: ctrl.teachingSchedule.map((s) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  MainColor.thirdColor.withValues(alpha: 0.8),
                  MainColor.thirdColor.withValues(alpha: 0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: MainColor.thirdColor.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (s['is_filled'] == true && s['journal_status'] == 'approved') {
                    Get.to(() => JurnalGuruDetailScreen(
                          journal: s['full_journal'],
                          selectedDate: ctrl.selectedDate.value,
                          schedule: s,
                        ))?.then((_) => ctrl.fetchDashboardData());
                  } else {
                    Get.toNamed('/jurnal_form', arguments: {
                      'schedule': s,
                      'date': ctrl.selectedDate.value,
                    })?.then((_) => ctrl.fetchDashboardData());
                  }
                },
                mouseCursor: SystemMouseCursors.click,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${s['start_time']} – ${s['end_time']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${s['nama_kelas']} (${_getJamRoman(s)})',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s['nama_mata_pelajaran'] ?? '-',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: Colors.white.withValues(alpha: 0.6)),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildJurnalSection(GuruDashboardController ctrl) {
    return Obx(() {
      if (ctrl.isLoading.value) {
        return const SizedBox.shrink();
      }
      if (ctrl.recentJournals.isEmpty) {
        return _buildEmptyCard('Belum ada jurnal yang tercatat');
      }
      return Column(
        children: ctrl.recentJournals.map((j) {
          final jadwal = j['jadwal'];
          final namaKelas =
              jadwal?['master_kelas']?['nama_kelas'] ?? '-';
          final namaMapel =
              jadwal?['master_mata_pelajaran']?['nama_mata_pelajaran'] ?? '-';
          
          final String status = j['status'] ?? 'pending';
          
          Color bgColor;
          Color iconColor;
          
          if (status == 'approved') {
            bgColor = Colors.green.withValues(alpha: 0.15); // Background B
            iconColor = Colors.greenAccent;
          } else if (status == 'rejected') {
            bgColor = Colors.redAccent.withValues(alpha: 0.15); // Background C
            iconColor = Colors.redAccent;
          } else {
            bgColor = Colors.white.withValues(alpha: 0.1); // Background A
            iconColor = Colors.white;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                   final schedule = ctrl.teachingSchedule.firstWhere(
                    (s) => s['id'] == j['jadwal_id'],
                    orElse: () => {
                      'id': j['jadwal_id'],
                      'kelas_id': jadwal?['master_kelas']?['id'],
                      'nama_kelas': namaKelas,
                      'nama_mata_pelajaran': namaMapel,
                    },
                  );
                  
                  if (status == 'approved') {
                    Get.to(() => JurnalGuruDetailScreen(
                          journal: j,
                          selectedDate: ctrl.selectedDate.value,
                          schedule: schedule,
                        ))?.then((_) => ctrl.fetchDashboardData());
                  } else {
                    Get.toNamed('/jurnal_form', arguments: {
                      'schedule': schedule,
                      'date': ctrl.selectedDate.value,
                    })?.then((_) => ctrl.fetchDashboardData());
                  }
                },
                mouseCursor: SystemMouseCursors.click,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 14),
                  child: Row(
                    children: [
                      // Left accent
                      Container(
                        width: 4,
                        height: 40,
                        decoration: BoxDecoration(
                          color: iconColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              namaKelas,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              namaMapel,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Attendance summary
                      Text(
                        j['attendance_summary'] ?? 'H:0 S:0 I:0 A:0',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        status == 'approved' ? Icons.check_circle_rounded : (status == 'rejected' ? Icons.cancel_rounded : Icons.pending_rounded),
                        color: iconColor,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  String _getJamRoman(Map<String, dynamic> schedule) {
    List<dynamic> slots = schedule['slots'] ?? [];
    if (slots.isEmpty) return '';
    slots.sort((a, b) => (a['jam_ke'] as int).compareTo(b['jam_ke'] as int));
    List<String> romans =
        slots.map((s) => toRoman(s['jam_ke'] as int)).toList();
    return 'Jam ${romans.join(", ")}';
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: MainColor.primaryColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_rounded,
              color: Colors.white.withValues(alpha: 0.3), size: 40),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
          ),
        ],
      ),
    );
  }
}
