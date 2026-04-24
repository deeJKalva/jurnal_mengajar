import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';
import '../controllers/periode_controller.dart';

class PeriodeFormScreen extends StatefulWidget {
  final Map<String, dynamic>? periode;
  const PeriodeFormScreen({super.key, this.periode});

  @override
  State<PeriodeFormScreen> createState() => _PeriodeFormScreenState();
}

class _PeriodeFormScreenState extends State<PeriodeFormScreen> {
  final PeriodeController controller = Get.find<PeriodeController>();
  final TextEditingController _namaController = TextEditingController();
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    if (widget.periode != null) {
      _namaController.text = widget.periode!['nama_periode'] ?? '';
      _isActive = widget.periode!['is_active'] == true;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  void _save() {
    final nama = _namaController.text.trim();
    if (nama.isEmpty) {
      Get.snackbar('Input Kosong', 'Nama periode tidak boleh kosong',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (widget.periode == null) {
      controller.createPeriode(nama, _isActive);
    } else {
      controller.updatePeriode(widget.periode!['id'], nama, _isActive);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.periode != null;

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: const Text('Periode', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                  title: 'Hapus Periode',
                  middleText: 'Apakah Anda yakin ingin menghapus periode ini?',
                  textConfirm: 'Ya',
                  textCancel: 'Tidak',
                  confirmTextColor: Colors.white,
                  onConfirm: () => controller.deletePeriode(widget.periode!['id']),
                );
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nama',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _namaController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                fillColor: Colors.white.withValues(alpha: 0.1),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                GestureDetector(
                   onTap: () => setState(() => _isActive = !_isActive),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _isActive ? MainColor.thirdColor : Colors.white24,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.check,
                      color: _isActive ? Colors.white : Colors.transparent,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Aktif',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
            const Spacer(),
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
