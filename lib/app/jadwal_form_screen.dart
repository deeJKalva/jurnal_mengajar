import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'color.dart';
import 'controllers/jadwal_admin_controller.dart';

class JadwalFormScreen extends StatefulWidget {
  final Map<String, dynamic>? schedule; // If not null, we are in Edit mode
  const JadwalFormScreen({super.key, this.schedule});

  @override
  State<JadwalFormScreen> createState() => _JadwalFormScreenState();
}

class _JadwalFormScreenState extends State<JadwalFormScreen> {
  // Using Get.put to ensure controller is available even if navigating directly
  final JadwalAdminController controller = Get.put(JadwalAdminController());

  int? selectedPeriodId;
  DateTime selectedDate = DateTime.now();
  List<int> selectedJamIds = [];
  dynamic selectedKelasId;
  dynamic selectedMapelId;
  dynamic selectedGuruId;
  final TextEditingController catatanController = TextEditingController();
  bool isActive = true;
  bool isRoutine = true;
  bool isEdit = false;

  @override
  void initState() {
    super.initState();
    isEdit = widget.schedule != null;
    controller.fetchMasterData().then((_) {
      _initFormValues();
      _updateOccupiedJams();
    });
  }

  void _updateOccupiedJams() {
    List<int>? excludeIds;
    if (isEdit) {
      excludeIds = (widget.schedule!['raw_slots'] as List).map((s) => s['id'] as int).toList();
    }
    controller.checkJamConflicts(selectedDate, selectedKelasId, excludeSlotIds: excludeIds);
  }

  void _initFormValues() {
    if (isEdit) {
      final s = widget.schedule!;
      // For consolidated items, we take the first slot's data
      final firstSlot = s['raw_slots'][0];
      selectedPeriodId = firstSlot['periode_id'];
      selectedDate = controller.selectedDate.value;
      selectedKelasId = firstSlot['kelas_id'];
      selectedMapelId = firstSlot['mata_pelajaran_id'];
      selectedGuruId = firstSlot['guru_id'];
      catatanController.text = firstSlot['catatan'] ?? '';
      isActive = firstSlot['is_active'] ?? true;
      isRoutine = firstSlot['tanggal'] == null;
      
      // All IDs in this group
      selectedJamIds = (s['raw_slots'] as List).map((slot) => slot['jam_id'] as int).toList();
    } else {
      selectedPeriodId = controller.activePeriod.value?['id'];
      selectedDate = controller.selectedDate.value;
      isRoutine = true;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.secondaryColor,
        elevation: 0,
        title: Text(
          isEdit ? 'Ubah Jadwal' : 'Tambah Jadwal',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: _showDeleteConfirmation,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final periodItems = controller.periods
                    .where((p) => p['id'] == (controller.activePeriod.value?['id'] ?? -1))
                    .map((p) => DropdownMenuItem(
                  value: p['id'] as int,
                  child: Text(p['nama_periode']),
                )).toList();
                
                // Assertion fix: Ensure selected value exists in items
                final currentValue = periodItems.any((item) => item.value == selectedPeriodId) ? selectedPeriodId : null;

                return _buildDropdownField<int>(
                  label: 'Periode',
                  value: currentValue,
                  items: periodItems,
                  onChanged: (_) {}, // Disabled as per user request
                );
              }),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildDateField(
                      label: 'Tanggal',
                      value: selectedDate,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Obx(() {
                      final kelasItems = controller.classes.map((k) => DropdownMenuItem(
                        value: k['id'],
                        child: Text(k['nama_kelas']),
                      )).toList();

                      final currentValue = kelasItems.any((item) => item.value == selectedKelasId) ? selectedKelasId : null;

                      return _buildDropdownField<dynamic>(
                        label: 'Kelas',
                        value: currentValue,
                        items: kelasItems,
                        onChanged: (val) {
                          setState(() {
                            selectedKelasId = val;
                            _updateOccupiedJams();
                          });
                        },
                        marginBottom: 0,
                      );
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Obx(() => _buildMultiSelectJam(
                label: 'Jam Ke',
                selectedIds: selectedJamIds,
                occupiedIds: controller.occupiedJamIds.toList(),
              )),


              Obx(() {
                final mapelItems = controller.subjects.map((m) => DropdownMenuItem(
                  value: m['id'],
                  child: Text(m['nama_mata_pelajaran']),
                )).toList();

                final currentValue = mapelItems.any((item) => item.value == selectedMapelId) ? selectedMapelId : null;

                return _buildDropdownField<dynamic>(
                  label: 'Pelajaran',
                  value: currentValue,
                  items: mapelItems,
                  onChanged: (val) => setState(() => selectedMapelId = val),
                );
              }),

              Obx(() {
                final guruItems = controller.teachers.map((g) => DropdownMenuItem(
                  value: g['id'],
                  child: Text(g['nama_lengkap']),
                )).toList();

                final currentValue = guruItems.any((item) => item.value == selectedGuruId) ? selectedGuruId : null;

                return _buildDropdownField<dynamic>(
                  label: 'Guru',
                  value: currentValue,
                  items: guruItems,
                  onChanged: (val) => setState(() => selectedGuruId = val),
                );
              }),

              const Text(
                'Catatan',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: catatanController,
                maxLines: 4,
                mouseCursor: SystemMouseCursors.text,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  hintText: 'Tambahkan catatan...',
                  hintStyle: const TextStyle(color: Colors.white24),
                ),
              ),

              const SizedBox(height: 20),
              Row(
                children: [
                  Checkbox(
                    value: isActive,
                    activeColor: MainColor.thirdColor,
                    checkColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    mouseCursor: SystemMouseCursors.click,
                    onChanged: (val) => setState(() => isActive = val ?? true),
                  ),
                  const Text('Aktif', style: TextStyle(color: Colors.white)),
                ],
              ),

              const SizedBox(height: 20),
              _buildRoutineCard(),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4DBAD9), // Light blue from mockup
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: _saveData,
                  child: Obx(() => controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          isEdit ? 'Simpan Perubahan' : 'Simpan',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        )),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required dynamic value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
    double marginBottom = 24,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              items: items,
              onChanged: onChanged,
              dropdownColor: const Color(0xFF1E1E1E),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              isExpanded: true,
              mouseCursor: SystemMouseCursors.click,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
            ),
          ),
        ),
        SizedBox(height: marginBottom),
      ],
    );
  }

  Widget _buildRoutineCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F2FF), // Light blue background from mockup
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.sync, color: Color(0xFF5D8BF4)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Buat Jadwal Rutin',
                  style: TextStyle(color: Color(0xFF4A69BD), fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  'Otomatis membuat jadwal mingguan untuk 6 bulan ke depan (1 Semester)',
                  style: TextStyle(color: Colors.black.withValues(alpha: 0.5), fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(
            value: isRoutine,
            mouseCursor: SystemMouseCursors.click,
            onChanged: (val) => setState(() => isRoutine = val),
            activeThumbColor: const Color(0xFF5D8BF4),
            activeTrackColor: const Color(0xFF5D8BF4).withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField({required String label, required DateTime value, required VoidCallback onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          mouseCursor: SystemMouseCursors.click,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('d MMMM yyyy', 'id_ID').format(value),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const Icon(Icons.calendar_today_outlined, color: Colors.white70, size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildMultiSelectJam({
    required String label, 
    required List<int> selectedIds,
    List<int> occupiedIds = const [],
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: controller.jamSlots.map((jam) {
            final id = jam['id'] as int;
            final isSelected = selectedIds.contains(id);
            final isOccupied = occupiedIds.contains(id);
            
            return GestureDetector(
              onTap: isOccupied ? null : () {
                setState(() {
                  if (isSelected) {
                    selectedIds.remove(id);
                  } else {
                    selectedIds.add(id);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 45,
                height: 45,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isOccupied 
                      ? Colors.grey.withValues(alpha: 0.2)
                      : (isSelected ? const Color(0xFFE8F5E9) : Colors.transparent), // Light green for selected
                  border: Border.all(
                    color: isOccupied
                        ? Colors.grey.withValues(alpha: 0.3)
                        : (isSelected ? const Color(0xFF2E7D32).withValues(alpha: 0.3) : Colors.white24), // Dark green border
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${jam['jam_ke']}',
                  style: TextStyle(
                    color: isOccupied
                        ? Colors.grey
                        : (isSelected ? const Color(0xFF2E7D32) : Colors.white70), // Dark green text
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: MainColor.thirdColor,
              onPrimary: Colors.white,
              surface: const Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
            dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF1E1E1E)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        _updateOccupiedJams();
      });
    }
  }

  void _saveData() async {
    if (selectedPeriodId == null || selectedKelasId == null || selectedMapelId == null || selectedGuruId == null || selectedJamIds.isEmpty) {
      Get.snackbar('Peringatan', 'Harap isi semua kolom yang diperlukan', 
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (isEdit) {
      // For editing, we delete old slots in the group and insert new ones
      final oldIds = (widget.schedule!['raw_slots'] as List).map((s) => s['id'] as int).toList();
      await controller.supabase.from('jadwal_mengajar').delete().inFilter('id', oldIds);
    }

    final success = await controller.saveSchedule(
      periodeId: selectedPeriodId!,
      date: selectedDate,
      jamIds: selectedJamIds,
      kelasId: selectedKelasId,
      mapelId: selectedMapelId,
      guruId: selectedGuruId,
      catatan: catatanController.text,
      isActive: isActive,
      isRoutine: isRoutine,
      tipeWaktu: null, // Use global setting
    );

    if (success) {
      Get.back();
      Get.snackbar('Berhasil', isEdit ? 'Jadwal diperbarui' : 'Jadwal ditambahkan', 
          backgroundColor: Colors.green, colorText: Colors.white);
    }
  }

  void _showDeleteConfirmation() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Hapus Jadwal?', style: TextStyle(color: Colors.white)),
        content: const Text('Apakah Anda yakin ingin menghapus jadwal ini?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal', style: TextStyle(color: Colors.white54))),
          TextButton(
            onPressed: () {
              final ids = (widget.schedule!['raw_slots'] as List).map((s) => s['id'] as int).toList();
              controller.deleteSchedules(ids);
            }, 
            child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}
