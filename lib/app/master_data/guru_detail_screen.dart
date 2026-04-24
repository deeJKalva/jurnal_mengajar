import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';
import '../color.dart';
import '../controllers/guru_controller.dart';
import '../jurnal_admin_detail.dart';

class TeacherDetailScreen extends StatefulWidget {
  final String guruId;
  const TeacherDetailScreen({super.key, required this.guruId});

  @override
  State<TeacherDetailScreen> createState() => _TeacherDetailScreenState();
}

class _TeacherDetailScreenState extends State<TeacherDetailScreen> {
  late final GuruController controller;
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    controller = Get.find<GuruController>();
    _selectedDay = _focusedDay;
    controller.fetchTeacherDataDetail(widget.guruId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: const Text('Detail Guru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isDetailLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }

        final t = controller.teacherDetail.value;
        if (t == null) {
          return const Center(child: Text('Data guru tidak ditemukan', style: TextStyle(color: Colors.white)));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white24,
                      backgroundImage: t['foto_url'] != null ? NetworkImage(t['foto_url']) : null,
                      child: t['foto_url'] == null 
                          ? const Icon(Icons.person, color: Colors.white, size: 50) 
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      t['nama_lengkap'] ?? '-',
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      t['taught_subjects'] ?? '-',
                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    Text(
                      t['jabatan'] ?? '',
                      style: const TextStyle(color: Colors.white54, fontSize: 14, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Contact Info
              _buildInfoRow(Icons.phone, t['no_telp'] ?? '-'),
              _buildInfoRow(Icons.email, t['email'] ?? '-'),
              _buildInfoRow(Icons.location_on, t['alamat'] ?? '-'),
              
              const SizedBox(height: 30),
              
              // Calendar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 10, 16),
                  lastDay: DateTime.utc(2030, 3, 14),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                    controller.fetchScheduleForDate(widget.guruId, selectedDay);
                  },
                  onFormatChanged: (format) => setState(() => _calendarFormat = format),
                  onPageChanged: (focusedDay) => _focusedDay = focusedDay,
                  calendarStyle: CalendarStyle(
                    defaultTextStyle: const TextStyle(color: Colors.white),
                    weekendTextStyle: const TextStyle(color: Colors.redAccent),
                    selectedDecoration: BoxDecoration(color: MainColor.thirdColor, shape: BoxShape.circle),
                    todayDecoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.24), shape: BoxShape.circle),
                  ),
                   headerStyle: const HeaderStyle(
                    titleTextStyle: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    formatButtonVisible: false,
                    leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
                    rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
                  ),
                  daysOfWeekStyle: const DaysOfWeekStyle(
                    weekdayStyle: TextStyle(color: Colors.white54),
                    weekendStyle: TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              const Text(
                'Jadwal Mengajar',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              // Schedule List
              controller.teacherSchedule.isEmpty 
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: Text('Tidak ada jadwal pada hari ini', style: TextStyle(color: Colors.white54))),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.teacherSchedule.length,
                      itemBuilder: (context, index) {
                        final s = controller.teacherSchedule[index];
                        final jamKeList = s['jam_ke_list'] as List<int>;
                        final romanJamKe = jamKeList.map((e) => _toRoman(e)).join(', ');
                        final waktuRange = '${s['start_time']} - ${s['end_time']}';
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: MainColor.thirdColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: ListTile(
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            title: Text(
                              '${s['nama_kelas']} (Jam $romanJamKe)',
                              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${s['nama_mata_pelajaran']} • $waktuRange',
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            // Removed chevron_right because it's Read-only for Admin
                          ),
                        );
                      },
                    ),
              
              const SizedBox(height: 30),
              
              const Text(
                'Jurnal Mengajar',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              // Journal List
              controller.teacherJournals.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: Text('Belum ada jurnal mengajar', style: TextStyle(color: Colors.white54))),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.teacherJournals.length,
                      itemBuilder: (context, index) {
                        final j = controller.teacherJournals[index];
                        return _buildJournalCard(j);
                      },
                    ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: MainColor.thirdColor, size: 20),
          const SizedBox(width: 15),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 15))),
        ],
      ),
    );
  }

  String _toRoman(int n) {
    const map = {10: 'X', 9: 'IX', 5: 'V', 4: 'IV', 1: 'I'};
    String result = '';
    var keys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    for (var key in keys) {
      while (n >= key) {
        result += map[key]!;
        n -= key;
      }
    }
    return result;
  }

  Widget _buildJournalCard(Map<String, dynamic> journal) {
    bool isMissing = journal['is_missing'] ?? false;
    final status = journal['status'];
    final isPending = status == 'pending';
    final isValidated = status == 'approved';
    final isRejected = status == 'rejected';
    
    // Determine Card Background Color
    Color cardColor = MainColor.thirdColor; // Default pending (Light Blue)
    if (isValidated) cardColor = Colors.white.withValues(alpha: 0.1); 
    if (isRejected) cardColor = Colors.red.withValues(alpha: 0.2); 
    if (isMissing) cardColor = Colors.white.withValues(alpha: 0.02); 
    
    final jadwal = journal['jadwal_mengajar'];
    final teacher = jadwal != null ? jadwal['profiles'] : null;
    final kelas = jadwal != null ? jadwal['master_kelas'] : null;
    final mapel = jadwal != null ? jadwal['master_mata_pelajaran'] : null;
    final stats = journal['stats'];

    // Determine checkmark indicator
    Widget checkMarkIcon;
    if (isMissing) {
      checkMarkIcon = const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 24);
    } else if (isValidated) {
      checkMarkIcon = const Icon(Icons.check_circle, color: Colors.green, size: 24);
    } else if (isRejected) {
      checkMarkIcon = const Icon(Icons.cancel, color: Colors.redAccent, size: 24);
    } else {
      // Pending
      checkMarkIcon = Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check, size: 16, color: MainColor.thirdColor),
      );
    }

    return GestureDetector(
      onTap: isMissing ? null : () => Get.to(() => JurnalDetailScreen(journal: journal)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          border: isMissing ? Border.all(color: Colors.white10) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Teacher Photo
            CircleAvatar(
              radius: 26,
              backgroundImage: (teacher != null && teacher['foto_url'] != null && teacher['foto_url'] != '')
                  ? NetworkImage(teacher['foto_url'])
                  : null,
              backgroundColor: isMissing ? Colors.white10 : Colors.white24,
              child: (teacher == null || teacher['foto_url'] == null || teacher['foto_url'] == '')
                  ? Icon(Icons.person, color: isMissing ? Colors.white24 : Colors.white)
                  : null,
            ),
            const SizedBox(width: 16),
            
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teacher != null ? teacher['nama_lengkap'] : 'Nama Guru',
                    style: TextStyle(
                      color: isPending ? MainColor.primaryColor : (isMissing ? Colors.white54 : MainColor.thirdColor),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kelas != null ? (kelas['nama_kelas'] ?? '-') : '-',
                    style: TextStyle(
                      color: isPending ? MainColor.primaryColor.withValues(alpha: 0.8) : (isMissing ? Colors.white38 : Colors.white70),
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    mapel != null ? (mapel['nama_mata_pelajaran'] ?? '-') : '-',
                    style: TextStyle(
                      color: isPending ? MainColor.primaryColor.withValues(alpha: 0.6) : (isMissing ? Colors.white24 : Colors.white54),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Trailing status & stats
            if (!isMissing)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      checkMarkIcon,
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right, 
                        color: isPending ? MainColor.primaryColor.withValues(alpha: 0.5) : Colors.white38, 
                        size: 24,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'T:${stats?['total'] ?? 0}  H:${stats?['hadir'] ?? 0}  S:${stats?['sakit'] ?? 0}  I:${stats?['izin'] ?? 0}  A:${stats?['alpha'] ?? 0}',
                    style: TextStyle(
                      color: isPending ? MainColor.primaryColor.withValues(alpha: 0.7) : Colors.white54,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
          ],
        ),
      ),
    );
  }
}
