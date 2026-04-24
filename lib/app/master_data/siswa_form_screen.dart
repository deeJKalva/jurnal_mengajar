import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../color.dart';
import '../controllers/siswa_controller.dart';

import '../controllers/kelas_controller.dart';

class SiswaFormScreen extends StatefulWidget {
  final Map<String, dynamic>? siswa;
  const SiswaFormScreen({super.key, this.siswa});

  @override
  State<SiswaFormScreen> createState() => _SiswaFormScreenState();
}

class _SiswaFormScreenState extends State<SiswaFormScreen> {
  final SiswaController controller = Get.find<SiswaController>();
  final KelasController kelasController = Get.put(KelasController());
  
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _nisnController = TextEditingController();
  final TextEditingController _hpController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _namaIbuController = TextEditingController();
  final TextEditingController _kontakIbuController = TextEditingController();
  final TextEditingController _namaAyahController = TextEditingController();
  final TextEditingController _kontakAyahController = TextEditingController();
  final TextEditingController _alasanController = TextEditingController();
  
  int? _selectedKelasId;
  String _selectedStatus = 'Baru';
  DateTime? _tanggalMasuk;
  DateTime? _tanggalKeluar;

  final List<String> _statusOptions = ['Baru', 'Lulus', 'Pindah Masuk', 'Pindah Keluar'];

  @override
  void initState() {
    super.initState();
    if (widget.siswa != null) {
      _namaController.text = widget.siswa!['nama_siswa'] ?? '';
      _nisnController.text = widget.siswa!['nisn']?.toString() ?? '';
      _hpController.text = widget.siswa!['nomor_hp'] ?? '';
      _alamatController.text = widget.siswa!['alamat'] ?? '';
      _namaIbuController.text = widget.siswa!['nama_ibu'] ?? '';
      _kontakIbuController.text = widget.siswa!['kontak_ibu'] ?? '';
      _namaAyahController.text = widget.siswa!['nama_ayah'] ?? '';
      _kontakAyahController.text = widget.siswa!['kontak_ayah'] ?? '';
      
      _selectedKelasId = widget.siswa!['kelas_id'];
      _alasanController.text = widget.siswa!['alasan_pindah'] ?? '';

      // Parse saved dates
      if (widget.siswa!['tanggal_masuk'] != null) {
        _tanggalMasuk = DateTime.tryParse(widget.siswa!['tanggal_masuk']);
      }
      if (widget.siswa!['tanggal_keluar'] != null) {
        _tanggalKeluar = DateTime.tryParse(widget.siswa!['tanggal_keluar']);
      }
      
      // Fix: Ensure the status from database exists in _statusOptions
      final dbStatus = widget.siswa!['status'] ?? 'Baru';
      if (dbStatus == 'Aktif') {
        _selectedStatus = 'Baru'; // Migration from old data
      } else if (_statusOptions.contains(dbStatus)) {
        _selectedStatus = dbStatus;
      } else {
        _selectedStatus = 'Baru'; // Fallback
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nisnController.dispose();
    _hpController.dispose();
    _alamatController.dispose();
    _namaIbuController.dispose();
    _kontakIbuController.dispose();
    _namaAyahController.dispose();
    _kontakAyahController.dispose();
    _alasanController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'nama_siswa': _namaController.text.trim(),
      'nisn': int.tryParse(_nisnController.text.trim()),
      'kelas_id': _selectedKelasId,
      'status': _selectedStatus,
      'is_active': ['Baru', 'Pindah Masuk'].contains(_selectedStatus),
      'nomor_hp': _hpController.text.trim(),
      'alamat': _alamatController.text.trim(),
      'nama_ibu': _namaIbuController.text.trim(),
      'kontak_ibu': _kontakIbuController.text.trim(),
      'nama_ayah': _namaAyahController.text.trim(),
      'kontak_ayah': _kontakAyahController.text.trim(),
      'alasan_pindah': _selectedStatus == 'Pindah Keluar' ? _alasanController.text.trim() : null,
      'tanggal_masuk': _tanggalMasuk?.toIso8601String().substring(0, 10),
      'tanggal_keluar': ['Lulus', 'Pindah Keluar'].contains(_selectedStatus)
          ? _tanggalKeluar?.toIso8601String().substring(0, 10)
          : null,
    };

    if (widget.siswa == null) {
      controller.createSiswa(data);
    } else {
      controller.updateSiswa(widget.siswa!['id'], data);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.siswa != null;

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: Text(isEdit ? 'Edit Siswa' : 'Tambah Siswa', 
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
                  title: 'Hapus Siswa',
                  middleText: 'Apakah Anda yakin ingin menghapus data siswa ini?',
                  textConfirm: 'Ya',
                  textCancel: 'Tidak',
                  confirmTextColor: Colors.white,
                  onConfirm: () => controller.deleteSiswa(widget.siswa!['id']),
                );
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Informasi Akademik'),
              _buildTextField(_namaController, 'Nama Lengkap Siswa', 'Contoh: Ahmad Dhani', isRequired: true),
              _buildTextField(_nisnController, 'NISN', 'Contoh: 0012345678', keyboardType: TextInputType.number),
              
              const SizedBox(height: 16),
              const Text('Kelas', style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 8),
              Obx(() => _buildDropdown<int>(
                value: _selectedKelasId,
                items: kelasController.allKelas.map((k) => 
                  DropdownMenuItem<int>(value: k['id'], child: Text(k['nama_kelas']))).toList(),
                onChanged: (val) => setState(() => _selectedKelasId = val),
                hint: 'Pilih Kelas (Opsional)',
              )),

              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Status', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  _buildDropdown<String>(
                    value: _selectedStatus,
                    items: _statusOptions.map((s) =>
                      DropdownMenuItem<String>(value: s, child: Text(s))).toList(),
                    onChanged: (val) => setState(() => _selectedStatus = val!),
                  ),
                ],
              ),
              
              // Show Alasan Pindah only when status is 'Pindah Keluar'
              if (_selectedStatus == 'Pindah Keluar') ...[
                const SizedBox(height: 16),
                _buildTextField(
                  _alasanController,
                  'Alasan / Keterangan Pindah Keluar',
                  'Contoh: Mengikuti orang tua pindah ke luar kota',
                  maxLines: 3,
                ),
              ],

              const SizedBox(height: 16),
              _buildSectionTitle('Tanggal'),
              _buildDatePicker(
                label: 'Tanggal Masuk',
                value: _tanggalMasuk,
                onPicked: (d) => setState(() => _tanggalMasuk = d),
              ),
              if (['Lulus', 'Pindah Keluar'].contains(_selectedStatus)) ...[
                const SizedBox(height: 12),
                _buildDatePicker(
                  label: 'Tanggal Keluar / Lulus',
                  value: _tanggalKeluar,
                  onPicked: (d) => setState(() => _tanggalKeluar = d),
                ),
              ],
              _buildSectionTitle('Kontak & Alamat'),
              _buildTextField(_hpController, 'Nomor HP Siswa', '0812...', keyboardType: TextInputType.phone),
              _buildTextField(_alamatController, 'Alamat Lengkap', 'Jl. ...', maxLines: 3),

              const SizedBox(height: 32),
              _buildSectionTitle('Data Orang Tua'),
              _buildTextField(_namaIbuController, 'Nama Ibu Kandung', 'Nama Ibu'),
              _buildTextField(_kontakIbuController, 'Kontak Ibu', '08...', keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              _buildTextField(_namaAyahController, 'Nama Ayah', 'Nama Ayah'),
              _buildTextField(_kontakAyahController, 'Kontak Ayah', '08...', keyboardType: TextInputType.phone),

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
                    'Simpan Perubahan',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: MainColor.fourthColor, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Divider(color: Colors.white24),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint, {bool isRequired = false, TextInputType? keyboardType, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              fillColor: Colors.white.withValues(alpha: 0.1),
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white24),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            validator: isRequired ? (val) => val == null || val.isEmpty ? 'Harus diisi' : null : null,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({required T? value, required List<DropdownMenuItem<T>> items, required ValueChanged<T?> onChanged, String? hint}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          dropdownColor: MainColor.secondaryColor,
          items: items,
          onChanged: onChanged,
          hint: hint != null ? Text(hint, style: const TextStyle(color: Colors.white24)) : null,
          style: const TextStyle(color: Colors.white),
          isExpanded: true,
        ),
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime?> onPicked,
  }) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          builder: (context, child) => Theme(
            data: ThemeData.dark().copyWith(
              colorScheme: const ColorScheme.dark(primary: Color(0xFF8B6914)),
            ),
            child: child!,
          ),
        );
        if (picked != null) onPicked(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Colors.white54, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(
                    value != null ? DateFormat('d MMMM yyyy', 'id_ID').format(value) : 'Pilih Tanggal',
                    style: TextStyle(
                      color: value != null ? Colors.white : Colors.white38,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white38, size: 18),
          ],
        ),
      ),
    );
  }
}
