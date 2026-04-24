import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'color.dart';
import 'controllers/jurnal_form_controller.dart';

class JurnalFormScreen extends StatelessWidget {
  const JurnalFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final JurnalFormController controller = Get.put(JurnalFormController());
    final schedule = controller.schedule;
    final String jamKeStr = (schedule['slots'] as List?)?.map((s) => s['jam_ke']).join(', ') ?? '-';

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        title: const Text('Isi Jurnal Mengajar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: MainColor.secondaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                // ── Status Banner ──────────────────────────────────────────
                if (controller.existingJournal.value != null &&
                    controller.existingJournal.value!['status'] == 'rejected')
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.redAccent.withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(children: [
                          Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 20),
                          SizedBox(width: 8),
                          Text('Jurnal Ditolak Admin',
                              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                        ]),
                        const SizedBox(height: 8),
                        Text(
                          'Catatan Admin: ${controller.existingJournal.value!['catatan_admin'] ?? "Silakan dikoreksi"}',
                          style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                        ),
                      ],
                    ),
                  )
                else if (controller.isReadOnly.value)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Jurnal sudah disetujui admin (Read-Only)',
                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ]),
                  ),
                // ──────────────────────────────────────────────────────────

              // Locked Info Section
              _buildInfoField('Tanggal', DateFormat('d MMMM yyyy', 'id_ID').format(controller.selectedDate), Icons.calendar_today),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildInfoField('Jam Ke', jamKeStr, Icons.access_time)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInfoField('Kelas', schedule['nama_kelas'] ?? '-', Icons.meeting_room)),
                ],
              ),
              const SizedBox(height: 16),
              _buildInfoField('Waktu', '${schedule['start_time']} - ${schedule['end_time']}', Icons.timer),
              const SizedBox(height: 16),
              _buildInfoField('Pelajaran', schedule['nama_mata_pelajaran'] ?? '-', Icons.book),
              
              const SizedBox(height: 24),
              const Text('Materi', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildTextField('Masukkan materi...', controller.materiController, maxLines: 3, enabled: !controller.isReadOnly.value),

              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Absensi (Total Siswa: ${controller.students.length})', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      const Text('Hadir Semua', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      const SizedBox(width: 4),
                      Checkbox(
                        value: controller.attendanceMap.values.every((v) => v == 'H'),
                        onChanged: controller.isReadOnly.value ? null : (val) => controller.markAllPresent(),
                        activeColor: MainColor.thirdColor,
                        side: const BorderSide(color: Colors.white54),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Attendance List
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.students.length,
                  separatorBuilder: (context, index) => const Divider(color: Colors.white10, height: 1),
                  itemBuilder: (context, index) {
                    final student = controller.students[index];
                    final studentId = student['id'];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(student['nama_siswa'] ?? '-', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                                    Text('NISN: ${student['nisn'] ?? '-'}', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                                  ],
                                ),
                              ),
                              _buildAttendanceButtons(studentId, controller),
                            ],
                          ),
                          Obx(() {
                            final status = controller.attendanceMap[studentId];
                            if (status != null && status != 'H') {
                              final note = controller.attendanceNotes[studentId] ?? '';
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0, left: 0),
                                child: InkWell(
                                  onTap: controller.isReadOnly.value ? null : () => _showNoteDialog(context, controller, studentId, student['nama_siswa']),
                                  child: Row(
                                    children: [
                                      Icon(Icons.notes, size: 14, color: MainColor.fourthColor.withValues(alpha: 0.5)),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          note.isEmpty ? 'Tambah keterangan...' : note,
                                          style: TextStyle(
                                            color: note.isEmpty ? Colors.white24 : MainColor.fourthColor,
                                            fontSize: 12,
                                            fontStyle: note.isEmpty ? FontStyle.italic : FontStyle.normal,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (!controller.isReadOnly.value)
                                        Icon(Icons.edit, size: 12, color: MainColor.fourthColor.withValues(alpha: 0.5)),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Mini cards summary
              Container(
                margin: const EdgeInsets.only(top: 16),
                child: Obx(() {
                  int h = controller.attendanceMap.values.where((v) => v == 'H').length;
                  int s = controller.attendanceMap.values.where((v) => v == 'S').length;
                  int i = controller.attendanceMap.values.where((v) => v == 'I').length;
                  int a = controller.attendanceMap.values.where((v) => v == 'A').length;
                  return Row(
                    children: [
                      Expanded(child: _buildSummaryCard('Hadir', h, Colors.green)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildSummaryCard('Sakit', s, Colors.blue)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildSummaryCard('Izin', i, Colors.amber)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildSummaryCard('Alfa', a, Colors.red)),
                    ],
                  );
                }),
              ),

              const SizedBox(height: 32),
              const Text('Lampiran (Min. 3)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildAttachmentSection(controller),

              const SizedBox(height: 24),
              const Text('Catatan', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildTextField('Tambahkan catatan jika ada...', controller.catatanController, maxLines: 2),

              const SizedBox(height: 40),
              
              // Simpan Button
              if (!controller.isReadOnly.value)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: Obx(() => ElevatedButton(
                    onPressed: controller.isValid && !controller.isSaving.value ? () => controller.saveJurnal() : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MainColor.thirdColor,
                      disabledBackgroundColor: MainColor.thirdColor.withValues(alpha: 0.2),
                      elevation: controller.isValid ? 8 : 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: controller.isSaving.value 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          controller.existingJournal.value != null ? 'Update Jurnal' : 'Simpan Jurnal', 
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                        ),
                  )),
                ),
              const SizedBox(height: 40),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoField(String label, String val, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            children: [
              Icon(icon, color: MainColor.thirdColor, size: 18),
              const SizedBox(width: 12),
              Expanded(child: Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String hint, TextEditingController ctrl, {int maxLines = 1, bool enabled = true}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      enabled: enabled,
      style: TextStyle(color: enabled ? Colors.white : Colors.white38),
      onChanged: (_) => Get.find<JurnalFormController>().attendanceMap.refresh(), // Trigger validation check
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24),
        filled: true,
        fillColor: Colors.white.withValues(alpha: enabled ? 0.05 : 0.02),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildAttendanceButtons(int studentId, JurnalFormController controller) {
    final statusList = ['H', 'S', 'I', 'A'];
    final colors = {
      'H': Colors.green,
      'S': Colors.orange,
      'I': Colors.blue,
      'A': Colors.red,
    };

    return Row(
      children: statusList.map((status) {
        final isSelected = controller.attendanceMap[studentId] == status;
        return Padding(
          padding: const EdgeInsets.only(left: 4),
          child: InkWell(
            onTap: controller.isReadOnly.value ? null : () => controller.setAttendance(studentId, status),
            borderRadius: BorderRadius.circular(4),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected ? colors[status] : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: isSelected ? Colors.transparent : Colors.white12),
              ),
              alignment: Alignment.center,
              child: Text(
                status,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white24,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAttachmentSection(JurnalFormController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!controller.isReadOnly.value)
          Row(
            children: [
              _actionButton(Icons.camera_alt, 'Kamera', controller.pickFromCamera),
              const SizedBox(width: 12),
              _actionButton(Icons.attach_file, 'File', controller.pickFiles),
            ],
          ),
        if (controller.attachments.isNotEmpty) ...[
          const SizedBox(height: 20),
          // Attachments List (Vertical)
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.attachments.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final file = controller.attachments[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: _filePreview(file),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    file.name,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    file.name.split('.').last.toUpperCase(),
                                    style: TextStyle(color: MainColor.thirdColor, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => controller.removeAttachment(index),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _actionButton(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, int count, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Text('$count', style: TextStyle(color: accentColor, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _filePreview(XFile file) {
    final ext = file.name.split('.').last.toLowerCase();
    Widget iconWidget;
    if (['jpg', 'jpeg', 'png', 'gif'].contains(ext)) {
      return kIsWeb 
          ? Image.network(file.path, fit: BoxFit.cover) 
          : Image.file(File(file.path), fit: BoxFit.cover);
    } else if (['mp4', 'mov', 'avi'].contains(ext)) {
      iconWidget = const Icon(Icons.videocam, color: Colors.blue);
    } else if (ext == 'pdf') {
      iconWidget = const Icon(Icons.picture_as_pdf, color: Colors.redAccent);
    } else {
      iconWidget = const Icon(Icons.insert_drive_file, color: Colors.white38);
    }
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        iconWidget,
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            file.name,
            style: const TextStyle(color: Colors.white, fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showNoteDialog(BuildContext context, JurnalFormController controller, int studentId, String studentName) {
    final noteController = TextEditingController(text: controller.attendanceNotes[studentId]);
    Get.dialog(
      AlertDialog(
        backgroundColor: MainColor.secondaryColor,
        title: Text('Keterangan: $studentName', style: const TextStyle(color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: noteController,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Masukkan keterangan...',
            hintStyle: const TextStyle(color: Colors.white24),
            fillColor: Colors.white.withValues(alpha: 0.05),
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: MainColor.thirdColor),
            onPressed: () {
              controller.attendanceNotes[studentId] = noteController.text.trim();
              Get.back();
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
