import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'color.dart';
import 'controllers/jadwal_admin_controller.dart';
import 'jadwal_form_screen.dart';

class JadwalAdminScreen extends StatelessWidget {
  const JadwalAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Using Get.put to ensure controller is available even if navigating directly
    final JadwalAdminController controller = Get.put(JadwalAdminController());

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.secondaryColor,
        elevation: 0,
        title: const Text(
          'Jadwal Mengajar',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white, size: 28),
            onPressed: () => Get.to(() => const JadwalFormScreen()),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDateHeader(context, controller),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.schedules.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (controller.schedules.isEmpty) {
                return const Center(
                  child: Text(
                    'Tidak ada jadwal untuk tanggal ini',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchSchedules,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  itemCount: controller.schedules.length,
                  itemBuilder: (context, index) {
                    final schedule = controller.schedules[index];
                    return _buildScheduleCard(schedule);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader(BuildContext context, JadwalAdminController controller) {
    return Container(
      color: MainColor.secondaryColor,
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.white),
                onPressed: () => controller.setDate(
                  controller.selectedDate.value.subtract(const Duration(days: 7)),
                ),
              ),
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
                    controller.setDate(picked);
                  }
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('MMMM yyyy', 'id_ID').format(controller.selectedDate.value),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_drop_down, color: MainColor.thirdColor),
                    ],
                  ),
                ),
              )),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.white),
                onPressed: () => controller.setDate(
                  controller.selectedDate.value.add(const Duration(days: 7)),
                ),
              ),
            ],
          ),
          Obx(() {
            final selected = controller.selectedDate.value;
            final startOfWeek = selected.subtract(Duration(days: selected.weekday % 7));
            
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (index) {
                  final day = startOfWeek.add(Duration(days: index));
                  final isSelected = day.day == selected.day && 
                                   day.month == selected.month && 
                                   day.year == selected.year;

                  return GestureDetector(
                    onTap: () => controller.setDate(day),
                    child: Column(
                      children: [
                        Text(
                          DateFormat('E', 'id_ID').format(day),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white38,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected ? MainColor.thirdColor : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            day.day.toString(),
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white54,
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> schedule) {
    final bool isValidated = schedule['isValidated'] ?? false;
    
    return GestureDetector(
      onTap: () => Get.to(() => JadwalFormScreen(schedule: schedule)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isValidated ? MainColor.secondaryColor : MainColor.thirdColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: (schedule['guru_photo'] != null && schedule['guru_photo'] != '')
                  ? NetworkImage(schedule['guru_photo'])
                  : null,
              backgroundColor: Colors.white24,
              child: (schedule['guru_photo'] == null || schedule['guru_photo'] == '')
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule['guru_name'] ?? 'Guru',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    schedule['mapel_name'] ?? '-',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    schedule['kelas_name'] ?? '-',
                    style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isValidated ? Colors.green.withValues(alpha: 0.2) : Colors.black12,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: 16,
                    color: isValidated ? Colors.green : Colors.black26,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  schedule['time_range'] ?? '00.00 - 00.00',
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
