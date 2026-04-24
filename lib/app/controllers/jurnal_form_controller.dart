import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'auth_controller.dart';
import 'pengaturan_controller.dart';
import '../color.dart';
import '../jurnal_guru_detail_screen.dart';

class JurnalFormController extends GetxController {
  final supabase = Supabase.instance.client;
  final AuthController authController = Get.find<AuthController>();
  final PengaturanController settingsController = Get.find<PengaturanController>();

  Map<String, dynamic> schedule = {};
  DateTime selectedDate = DateTime.now();
  
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      if (args['schedule'] != null) schedule = Map<String, dynamic>.from(args['schedule']);
      if (args['date'] != null) selectedDate = args['date'];
    }
    initForm();
  }
  
  var isLoading = false.obs;
  var isSaving = false.obs;
  
  // Student list
  var students = <Map<String, dynamic>>[].obs;
  
  // Attendance state: Map<student_id, status_string>
  // Status: 'H', 'S', 'I', 'A' (null means not filled)
  var attendanceMap = <int, String?>{}.obs;
  // Map<student_id, keterangan_string>
  var attendanceNotes = <int, String>{}.obs;
  
  // Attachments
  var attachments = <XFile>[].obs;
  
  // Backup for "Hadir Semua" undo logic
  var previousAttendanceMap = <int, String?>{};
  final picker = ImagePicker();

  // Form fields
  final materiController = TextEditingController();
  final catatanController = TextEditingController();

  // Existing journal if any
  var existingJournal = Rxn<Map<String, dynamic>>();
  var isReadOnly = false.obs;

  Future<void> initForm() async {
    await fetchStudents();
    await checkExistingJournal();
  }

  Future<void> checkExistingJournal() async {
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);
      
      // Preference: Use explicit journal_id from dashboard if provided
      final int? journalIdFromArgs = schedule['journal_id'];
      final int? jadwalId = schedule['id'] ?? (schedule['slots'] != null && (schedule['slots'] as List).isNotEmpty ? schedule['slots'][0]['id'] : null);

      if (journalIdFromArgs == null && jadwalId == null) return;

      dynamic response;
      if (journalIdFromArgs != null) {
        debugPrint('Checking journal by explicit ID: $journalIdFromArgs');
        response = await supabase
            .from('jurnal_harian')
            .select('*, presensi_siswa(*)')
            .eq('id', journalIdFromArgs)
            .maybeSingle();
      } else {
        debugPrint('Checking journal by jadwal_id: $jadwalId and tanggal: $dateStr');
        // If duplicates exist in DB due to bug, we take the newest one to allow progress
        final list = await supabase
            .from('jurnal_harian')
            .select('*, presensi_siswa(*)')
            .eq('jadwal_id', jadwalId!)
            .eq('tanggal', dateStr)
            .order('created_at', ascending: false)
            .limit(1);
        
        if ((list as List).isNotEmpty) {
          response = list[0];
        }
      }

      if (response != null) {
        existingJournal.value = Map<String, dynamic>.from(response);
        materiController.text = response['materi'] ?? '';
        catatanController.text = response['catatan'] ?? '';
        
        // Load attendance
        final presensi = response['presensi_siswa'] as List?;
        if (presensi != null) {
          for (var p in presensi) {
            attendanceMap[p['siswa_id']] = p['status'];
            attendanceNotes[p['siswa_id']] = p['keterangan'] ?? '';
          }
        }

        // Set read-only if approved
        if (response['status'] == 'approved') {
          isReadOnly.value = true;
        }
      }
    } catch (e) {
      debugPrint('Error checking existing journal: $e');
    }
  }

  Future<void> fetchStudents() async {
    try {
      isLoading.value = true;
      final kelasId = schedule['kelas_id'];
      if (kelasId == null) return;

      final List<dynamic> response = await supabase
          .from('master_siswa')
          .select()
          .eq('kelas_id', kelasId)
          .order('nama_siswa', ascending: true);
      
      students.assignAll(response.map((e) => Map<String, dynamic>.from(e)).toList());
      
      // Initialize attendance with null
      for (var s in students) {
        attendanceMap[s['id']] = null;
        attendanceNotes[s['id']] = '';
      }
    } catch (e) {
      debugPrint('Error fetching students: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void setAttendance(int studentId, String status) {
    attendanceMap[studentId] = status;
  }

  void markAllPresent() {
    bool allPresent = attendanceMap.values.every((v) => v == 'H');
    if (allPresent) {
      if (previousAttendanceMap.isNotEmpty) {
        attendanceMap.assignAll(previousAttendanceMap);
      } else {
        for (var s in students) {
          attendanceMap[s['id']] = null;
        }
      }
    } else {
      previousAttendanceMap = Map.from(attendanceMap);
      for (var s in students) {
        attendanceMap[s['id']] = 'H';
      }
    }
    attendanceMap.refresh();
  }

  Future<void> pickFromCamera() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      // In a real app, we might show a custom review dialog here.
      // Since GetX is available, we'll implement a custom review flow in the screen 
      // by passing the file back or handling it here.
      // To meet the user's specific request for "review/retake", I'll implement a 
      // confirmation step.
      _showReviewDialog(XFile(pickedFile.path));
    }
  }

  void _showReviewDialog(XFile file) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFF1E1E1E),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              child: const Text('Review Foto', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(File(file.path), height: 300, width: double.infinity, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Get.back();
                        pickFromCamera(); // Retake
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: MainColor.thirdColor),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: Text('Retake', style: TextStyle(color: MainColor.thirdColor)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        attachments.add(file);
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MainColor.thirdColor,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text('Simpan', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<void> pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'mp4', 'pdf', 'doc', 'docx', 'ppt', 'pptx'],
    );

    if (result != null) {
      for (var file in result.files) {
        if (file.bytes != null) {
          attachments.add(XFile.fromData(file.bytes!, name: file.name, path: file.path));
        } else if (file.path != null) {
          attachments.add(XFile(file.path!));
        }
      }
    }
  }

  void removeAttachment(int index) {
    attachments.removeAt(index);
  }

  bool get isValid {
    if (materiController.text.trim().isEmpty) return false;
    
    // Check if all students have attendance
    if (attendanceMap.values.any((v) => v == null)) return false;
    
    // Minimal 3 attachments
    if (attachments.length < 3) return false;
    
    return true;
  }

  bool isTodayOrOld(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    return target.isBefore(today) || target.isAtSameMomentAs(today);
  }

  Future<bool> checkBatasInput() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // scheduleDate is from DashboardGuru controller (passed through arguments)
    // Actually we need the specific date guru selected in dashboard.
    // DashboardGuru's Get.toNamed includes 'schedule' but maybe not 'date'.
    // Let's assume Get.arguments['date'] is also passed.
    final DateTime scheduleDate = Get.arguments['date'] ?? today;
    
    // Check if it's in the future
    if (scheduleDate.isAfter(today)) {
      Get.snackbar('Gagal', 'Tidak diperbolehkan mengisi jurnal untuk hari esok/nanti',
          backgroundColor: Colors.red, colorText: Colors.white);
      return false;
    }

    // Check batas input
    final batasDays = int.tryParse(settingsController.selectedBatasInput.value) ?? 3;
    final diff = today.difference(scheduleDate).inDays;
    
    if (diff > batasDays) {
      Get.snackbar('Gagal', 'Batas input jurnal sudah terlewati ($batasDays hari)',
          backgroundColor: Colors.red, colorText: Colors.white);
      return false;
    }

    return true;
  }

  Future<void> saveJurnal() async {
    if (!isValid) return;
    if (!await checkBatasInput()) return;

    try {
      isSaving.value = true;
      
      final guruId = authController.userProfile['id'];
      final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);

      // 1. Upload files to storage and get URLs
      List<String> fileUrls = [];
      for (var i = 0; i < attachments.length; i++) {
        final xfile = attachments[i];
        final ext = xfile.name.split('.').last;
        final fileName = 'jurnal_${guruId}_${DateTime.now().millisecondsSinceEpoch}_$i.$ext';
        
        final bytes = await xfile.readAsBytes();
        await supabase.storage.from('jurnal_images').uploadBinary(fileName, bytes);
        final url = supabase.storage.from('jurnal_images').getPublicUrl(fileName);
        fileUrls.add(url);
      }

      final int? jadwalId = schedule['id'] ?? (schedule['slots'] != null && (schedule['slots'] as List).isNotEmpty ? schedule['slots'][0]['id'] : null);

      Map<String, dynamic> journalData = {
        'jadwal_id': jadwalId,
        'tanggal': dateStr,
        'materi': materiController.text.trim(),
        'catatan': catatanController.text.trim(),
        'foto_lampiran_url': fileUrls.isNotEmpty ? fileUrls.join(',') : (existingJournal.value?['foto_lampiran_url'] ?? ''),
        'status': 'pending', // Reset to pending if edited from rejected
        'updated_at': DateTime.now().toIso8601String(),
      };

      dynamic journalResponse;
      if (existingJournal.value != null) {
        // UPDATE existing
        journalResponse = await supabase
            .from('jurnal_harian')
            .update(journalData)
            .eq('id', existingJournal.value!['id'])
            .select()
            .single();
        
        // Delete old attendance to replace
        await supabase.from('presensi_siswa').delete().eq('jurnal_id', existingJournal.value!['id']);
      } else {
        // INSERT new
        journalData['created_at'] = DateTime.now().toIso8601String();
        journalResponse = await supabase.from('jurnal_harian').insert(journalData).select().single();
      }

      final journalId = journalResponse['id'];

      // 3. Insert into presensi_siswa
      List<Map<String, dynamic>> attendanceData = [];
      attendanceMap.forEach((studentId, status) {
        attendanceData.add({
          'jurnal_id': journalId,
          'siswa_id': studentId,
          'status': status,
          'keterangan': attendanceNotes[studentId],
        });
      });

      await supabase.from('presensi_siswa').insert(attendanceData);
      
      // Notify Admin
      try {
        final List<dynamic> admins = await supabase.from('profiles').select('id').eq('role', 'admin');
        for (var admin in admins) {
          await supabase.from('notifikasi').insert({
            'guru_id': admin['id'],
            'judul': 'Jurnal Baru 📝',
            'pesan': '${authController.userProfile['nama_lengkap']} telah mengirim jurnal untuk kelas ${schedule['nama_kelas']}.',
            'is_read': false,
            'created_at': DateTime.now().toIso8601String(),
          });
        }
      } catch (e) {
        debugPrint('Error notifying admins: $e');
      }

      // Re-fetch THE COMPLETE journal object with joins for the detail screen
      final reFetched = await supabase
          .from('jurnal_harian')
          .select('''
            *,
            presensi_siswa (*),
            jadwal:jadwal_mengajar (
              guru_id,
              master_kelas (nama_kelas),
              master_mata_pelajaran (nama_mata_pelajaran)
            )
          ''')
          .eq('id', journalId)
          .single();

      // Calculate stats for the refetched object
      final presensiRecords = reFetched['presensi_siswa'] as List? ?? [];
      int hadir = presensiRecords.where((p) => ['Hadir', 'H'].contains(p['status'])).length;
      int sakit = presensiRecords.where((p) => ['Sakit', 'S'].contains(p['status'])).length;
      int izin = presensiRecords.where((p) => ['Izin', 'I'].contains(p['status'])).length;
      int alpha = presensiRecords.where((p) => ['Alpha', 'A', 'Alfa'].contains(p['status'])).length;

      final fullJournal = {
        ...reFetched,
        'stats': {
          'hadir': hadir,
          'sakit': sakit,
          'izin': izin,
          'alpha': alpha,
        }
      };

      Get.off(() => JurnalGuruDetailScreen(
        journal: fullJournal,
        selectedDate: selectedDate,
        schedule: schedule,
      ));

      Get.snackbar('Berhasil', 'Jurnal berhasil disimpan',
          backgroundColor: Colors.green, colorText: Colors.white);
          
    } catch (e) {
      debugPrint('Error saving journal: $e');
      Get.snackbar('Error', 'Gagal menyimpan jurnal: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isSaving.value = false;
    }
  }
}
