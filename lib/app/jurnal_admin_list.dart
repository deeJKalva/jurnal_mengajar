import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'color.dart';
import 'controllers/jurnal_admin_controller.dart';
import 'jurnal_admin_detail.dart';

class JurnalAdminScreen extends StatelessWidget {
  const JurnalAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final JurnalAdminController controller = Get.put(JurnalAdminController());

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.secondaryColor,
        elevation: 0,
        title: const Text(
          'Jurnal Mengajar',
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
              if (controller.isLoading.value && controller.journals.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (controller.journals.isEmpty) {
                return const Center(
                  child: Text(
                    'Tidak ada data jurnal untuk tanggal ini',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchJournals,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.journals.length,
                  itemBuilder: (context, index) {
                    final journal = controller.journals[index];
                    return _buildJournalCard(journal);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader(BuildContext context, JurnalAdminController controller) {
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
            // Logic to show the week of the selected date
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
                            border: isSelected ? null : Border.all(color: Colors.white10, width: 0),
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

  Widget _buildJournalCard(Map<String, dynamic> journal) {
    bool isMissing = journal['is_missing'] ?? false;
    final status = journal['status'];
    final isPending = status == 'pending';
    final isValidated = status == 'approved';
    final isRejected = status == 'rejected';
    
    // Determine Card Background Color
    Color cardColor = MainColor.thirdColor; // Default pending (Light Blue)
    if (isValidated) cardColor = Colors.white.withValues(alpha: 0.05); // Dark grey
    if (isRejected) cardColor = Colors.red.withValues(alpha: 0.2); // Dark Red
    if (isMissing) cardColor = Colors.white.withValues(alpha: 0.02); // Darker grey for missing
    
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
        margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          border: isMissing ? Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1) : null,
          boxShadow: [
            if (!isMissing)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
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
                  Row(
                    children: [
                      Text(
                        kelas != null ? (kelas['nama_kelas'] ?? '-') : '-',
                        style: TextStyle(
                          color: isPending ? MainColor.primaryColor.withValues(alpha: 0.8) : (isMissing ? Colors.white38 : Colors.white70),
                          fontSize: 13,
                        ),
                      ),
                      if (isMissing && journal['jam_display'] != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          '• ${journal['jam_display']}',
                          style: TextStyle(
                            color: Colors.orangeAccent.withValues(alpha: 0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    mapel != null ? (mapel['nama_mata_pelajaran'] ?? '-') : '-',
                    style: TextStyle(
                      color: isPending ? MainColor.primaryColor.withValues(alpha: 0.6) : (isMissing ? Colors.white24 : Colors.white54),
                      fontSize: 12,
                    ),
                  ),
                  if (isMissing)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'BELUM DIISI',
                        style: TextStyle(
                          color: Colors.orangeAccent.withValues(alpha: 0.6),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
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
                  const SizedBox(height: 20),
                  Text(
                    'T:${stats?['total'] ?? 0}  H:${stats?['hadir'] ?? 0}  S:${stats?['sakit'] ?? 0}  I:${stats?['izin'] ?? 0}  A:${stats?['alpha'] ?? 0}',
                    style: TextStyle(
                      color: isPending ? MainColor.primaryColor.withValues(alpha: 0.7) : Colors.white54,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: checkMarkIcon,
              ),
          ],
        ),
      ),
    );
  }
}
