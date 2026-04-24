import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';
import '../controllers/jam_pelajaran_controller.dart';
import '../controllers/pengaturan_controller.dart';

class JamPelajaranFormScreen extends StatefulWidget {
  final Map<String, dynamic>? jam;
  const JamPelajaranFormScreen({super.key, this.jam});

  @override
  State<JamPelajaranFormScreen> createState() => _JamPelajaranFormScreenState();
}

class _JamPelajaranFormScreenState extends State<JamPelajaranFormScreen> {
  final JamPelajaranController controller = Get.find<JamPelajaranController>();
  final PengaturanController settingsController = Get.find<PengaturanController>();
  final TextEditingController _jamKeController = TextEditingController();
  final TextEditingController _waktuController = TextEditingController();
  bool _isPuasa = false;

  // Track both values even if only one is shown
  String _storedReguler = "";
  String _storedPuasa = "";

  final Map<int, String> regulerDefaults = {
    1: '07.30 - 08.15',
    2: '08.15 - 09.00',
    3: '09.00 - 09.45',
    4: '10.00 - 10.45',
    5: '10.45 - 11.30',
    6: '11.30 - 12.15',
    7: '12.45 - 13.30',
    8: '13.30 - 14.15',
    9: '14.15 - 15.00',
    10: '15.00 - 15.45',
  };

  final Map<int, String> puasaDefaults = {
    1: '07.30 - 08.05',
    2: '08.05 - 08.40',
    3: '08.40 - 09.15',
    4: '09.30 - 10.05',
    5: '10.05 - 10.40',
    6: '10.40 - 11.15',
    7: '11.30 - 12.05',
    8: '12.05 - 12.40',
    9: '12.40 - 13.15',
    10: '13.15 - 13.50',
  };

  @override
  void initState() {
    super.initState();
    final globalTipe = settingsController.selectedTipeWaktu.value;
    _isPuasa = globalTipe == 'puasa';

    if (widget.jam != null) {
      _jamKeController.text = widget.jam!['jam_ke']?.toString() ?? '';
      _storedReguler = (widget.jam!['waktu_reguler'] ?? '').toString();
      _storedPuasa = (widget.jam!['waktu_puasa'] ?? '').toString();
      _waktuController.text = _isPuasa ? _storedPuasa : _storedReguler;
    }

    _jamKeController.addListener(_onJamKeChanged);
  }

  void _onJamKeChanged() {
    if (widget.jam != null) return; // Only suggest for new records
    
    final jamKe = int.tryParse(_jamKeController.text);
    if (jamKe != null) {
      // If the field being edited is empty, fill with default
      if (_waktuController.text.isEmpty) {
        final suggestion = _isPuasa ? puasaDefaults[jamKe] : regulerDefaults[jamKe];
        if (suggestion != null) {
          _waktuController.text = suggestion;
        }
      }
      
      // Also pre-fill the stored value for the OTHER mode if it's currently empty
      if (_storedReguler.isEmpty) _storedReguler = regulerDefaults[jamKe] ?? "";
      if (_storedPuasa.isEmpty) _storedPuasa = puasaDefaults[jamKe] ?? "";
    }
  }

  @override
  void dispose() {
    _jamKeController.removeListener(_onJamKeChanged);
    _jamKeController.dispose();
    _waktuController.dispose();
    super.dispose();
  }

  void _save() {
    final jamKeStr = _jamKeController.text.trim();
    final waktuManual = _waktuController.text.trim();

    if (jamKeStr.isEmpty || waktuManual.isEmpty) {
      Get.snackbar('Input Kosong', 'Semua field harus diisi',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    final jamKe = int.tryParse(jamKeStr);
    if (jamKe == null) {
      Get.snackbar('Input Salah', 'Jam Ke harus berupa angka',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    // Determine final values to save
    String finalReguler = _isPuasa ? _storedReguler : waktuManual;
    String finalPuasa = _isPuasa ? waktuManual : _storedPuasa;

    // Fallback to defaults if any is still empty (e.g. for new records)
    if (finalReguler.isEmpty) finalReguler = regulerDefaults[jamKe] ?? "";
    if (finalPuasa.isEmpty) finalPuasa = puasaDefaults[jamKe] ?? "";

    if (widget.jam == null) {
      controller.createJam(jamKe, finalReguler, finalPuasa);
    } else {
      controller.updateJam(widget.jam!['id'], jamKe, finalReguler, finalPuasa);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.jam != null;

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: Text(isEdit ? 'Edit Jam Pelajaran' : 'Tambah Jam Pelajaran', 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: () {
                Get.defaultDialog(
                  title: 'Hapus Jam Pelajaran',
                  middleText: 'Apakah Anda yakin ingin menghapus jam pelajaran ini?',
                  textConfirm: 'Ya',
                  textCancel: 'Tidak',
                  confirmTextColor: Colors.white,
                  onConfirm: () => controller.deleteJam(widget.jam!['id']),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mode Selection (STRICTLY LOCKED based on global setting)
            const Text(
              'Tipe Waktu (Sesuai Pengaturan Global)',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: !_isPuasa ? MainColor.thirdColor : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text('Waktu Reguler', 
                          style: TextStyle(
                            color: !_isPuasa ? Colors.white : Colors.white24, 
                            fontWeight: FontWeight.bold
                          )),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _isPuasa ? MainColor.thirdColor : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text('Waktu Puasa', 
                          style: TextStyle(
                            color: _isPuasa ? Colors.white : Colors.white24, 
                            fontWeight: FontWeight.bold
                          )),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            
            const Text(
              'Jam Ke',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _jamKeController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                fillColor: Colors.white.withValues(alpha: 0.1),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                hintText: 'Contoh: 1',
                hintStyle: const TextStyle(color: Colors.white24),
              ),
            ),
            const SizedBox(height: 24),
            
            const Text(
              'Pukul',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _waktuController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                fillColor: Colors.white.withValues(alpha: 0.1),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                hintText: 'Contoh: 07.30 - 08.15',
                hintStyle: const TextStyle(color: Colors.white24),
              ),
            ),
            const SizedBox(height: 48),
            
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MainColor.thirdColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: _save,
                child: const Text(
                  'Simpan',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
