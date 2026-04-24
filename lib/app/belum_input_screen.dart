import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'color.dart';
import 'controllers/belum_input_controller.dart';

class BelumInputAdminScreen extends StatelessWidget {
  const BelumInputAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BelumInputController controller = Get.put(BelumInputController());

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.secondaryColor,
        elevation: 0,
        title: const Text(
          'Jurnal Belum Diisi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          _buildDateHeader(context, controller),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.schedulesWithoutJournal.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (controller.schedulesWithoutJournal.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline, size: 80, color: Colors.white.withValues(alpha: 0.2)),
                      const SizedBox(height: 16),
                      const Text(
                        'Semua jurnal telah diisi untuk hari ini!',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchData,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.schedulesWithoutJournal.length,
                  itemBuilder: (context, index) {
                    final schedule = controller.schedulesWithoutJournal[index];
                    return _buildMissingJournalCard(schedule);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader(BuildContext context, BelumInputController controller) {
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
                            border: isSelected ? null : Border.all(color: Colors.white10, width: 1),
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

  Widget _buildMissingJournalCard(Map<String, dynamic> schedule) {
    final teacher = schedule['profiles'];
    final kelas = schedule['master_kelas'];
    final mapel = schedule['master_mata_pelajaran'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Teacher Photo
          CircleAvatar(
            radius: 24,
            backgroundImage: (teacher != null && teacher['foto_url'] != null && teacher['foto_url'] != '')
                ? NetworkImage(teacher['foto_url'])
                : null,
            backgroundColor: Colors.white12,
            child: (teacher == null || teacher['foto_url'] == null || teacher['foto_url'] == '')
                ? const Icon(Icons.person, color: Colors.white54)
                : null,
          ),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher != null ? teacher['nama_lengkap'] : 'Nama Guru',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${kelas?['nama_kelas'] ?? '-'} • ${mapel?['nama_mata_pelajaran'] ?? '-'}',
                  style: TextStyle(
                    color: MainColor.thirdColor.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.white.withValues(alpha: 0.4)),
                    const SizedBox(width: 6),
                    Text(
                      '${schedule['jam_display'] ?? '-'} (${schedule['waktu_display'] ?? '-'})',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Warning Icon
          Column(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 22),
              const SizedBox(height: 4),
              const Text(
                'Belum',
                style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Input',
                style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
