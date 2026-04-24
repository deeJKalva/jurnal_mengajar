import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'color.dart';
import 'controllers/guru_dashboard_controller.dart';
import 'jurnal_guru_detail_screen.dart';

class JurnalGuruScreen extends StatelessWidget {
  const JurnalGuruScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GuruDashboardController ctrl = Get.isRegistered<GuruDashboardController>() 
        ? Get.find<GuruDashboardController>() 
        : Get.put(GuruDashboardController());

    return Scaffold(
      backgroundColor: MainColor.secondaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.primaryColor,
        foregroundColor: Colors.white,
        title: const Text('Jurnal Mengajar', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Weekly Calendar Header
          _buildWeeklyCalendar(ctrl),
          
          const SizedBox(height: 12),
          
          // List Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.book_rounded, color: MainColor.thirdColor, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Daftar Jurnal Mengajar',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // List Jurnal
          Expanded(
            child: Obx(() {
              if (ctrl.isLoading.value) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }
              if (ctrl.teachingSchedule.isEmpty) {
                return _buildEmptyState('Tidak ada jadwal pada tanggal ini');
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: ctrl.teachingSchedule.length,
                itemBuilder: (context, index) {
                  final s = ctrl.teachingSchedule[index];
                  final bool isFilled = s['is_filled'] == true;
                  final status = s['journal_status'] ?? 'pending';
                  
                  Color statusColor;
                  if (isFilled) {
                    if (status == 'approved') {
                      statusColor = Colors.green;
                    } else if (status == 'rejected') {
                      statusColor = Colors.redAccent;
                    } else {
                      statusColor = Colors.orange;
                    }
                  } else {
                    statusColor = Colors.white54;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          if (isFilled && status == 'approved') {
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
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // Left info (Time/Class)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${s['start_time']} – ${s['end_time']}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: MainColor.thirdColor.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      s['nama_kelas'] ?? '-',
                                      style: TextStyle(color: MainColor.thirdColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              // Middle info (Subject)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s['nama_mata_pelajaran'] ?? '-',
                                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      isFilled ? (status == 'approved' ? 'Terverifikasi' : (status == 'rejected' ? 'Ditolak' : 'Menunggu')) : 'Belum diisi',
                                      style: TextStyle(color: statusColor, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right, color: Colors.white24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyCalendar(GuruDashboardController ctrl) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MainColor.primaryColor,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _iconNav(Icons.chevron_left, () {
                ctrl.changeDate(ctrl.selectedDate.value.subtract(const Duration(days: 7)));
              }),
              Obx(() => GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: Get.context!,
                    initialDate: ctrl.selectedDate.value,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) ctrl.changeDate(picked);
                },
                child: Row(
                  children: [
                    Text(
                      DateFormat('MMMM yyyy', 'id_ID').format(ctrl.selectedDate.value),
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, color: MainColor.thirdColor),
                  ],
                ),
              )),
              _iconNav(Icons.chevron_right, () {
                ctrl.changeDate(ctrl.selectedDate.value.add(const Duration(days: 7)));
              }),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() => TableCalendar(
            locale: 'id_ID',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: ctrl.selectedDate.value,
            selectedDayPredicate: (day) => isSameDay(ctrl.selectedDate.value, day),
            calendarFormat: CalendarFormat.week,
            headerVisible: false,
            startingDayOfWeek: StartingDayOfWeek.monday,
            rowHeight: 60,
            onDaySelected: (selectedDay, focusedDay) {
              ctrl.changeDate(selectedDay);
            },
            calendarStyle: CalendarStyle(
              defaultTextStyle: const TextStyle(color: Colors.white70),
              weekendTextStyle: TextStyle(color: MainColor.thirdColor.withValues(alpha: 0.6)),
              selectedDecoration: BoxDecoration(color: MainColor.thirdColor, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(
                color: MainColor.thirdColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: MainColor.thirdColor.withValues(alpha: 0.4)),
              ),
            ),
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(color: Colors.white38, fontSize: 12),
              weekendStyle: TextStyle(color: Colors.white38, fontSize: 12),
            ),
          )),
        ],
      ),
    );
  }

  Widget _iconNav(IconData icon, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, color: Colors.white70, size: 24),
      onPressed: onTap,
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, color: Colors.white12, size: 80),
          const SizedBox(height: 16),
          Text(msg, style: const TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }

  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
