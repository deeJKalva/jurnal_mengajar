import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_controller.dart';
import 'pengaturan_controller.dart';

class JurnalAdminController extends GetxController {
  final supabase = Supabase.instance.client;
  final AuthController authController = Get.find<AuthController>();
  final PengaturanController settingsController = Get.find<PengaturanController>();

  var selectedDate = DateTime.now().obs;
  final RxBool isLoading = false.obs;
  final RxBool isValidating = false.obs;
  final RxBool showSuccessCheck = false.obs;
  final RxBool showRejectedCheck = false.obs;
  var journals = <Map<String, dynamic>>[].obs;
  
  final TextEditingController catatanAdminController = TextEditingController();

  // Filters from arguments
  String? filterStatus;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      if (args['date'] != null) {
        selectedDate.value = args['date'];
      }
      if (args['status'] != null) {
        filterStatus = args['status']; // 'pending' or 'rejected'
      }
    }
    fetchJournals();
  }

  @override
  void onClose() {
    catatanAdminController.dispose();
    super.onClose();
  }

  void setDate(DateTime date) {
    selectedDate.value = date;
    fetchJournals();
  }

  void setMonthYear(int month, int year) {
    int day = selectedDate.value.day;
    int lastDayOfMonth = DateTime(year, month + 1, 0).day;
    if (day > lastDayOfMonth) day = lastDayOfMonth;

    selectedDate.value = DateTime(year, month, day);
    fetchJournals();
  }

  Future<void> fetchJournals() async {
    try {
      isLoading.value = true;
      final date = selectedDate.value;
      final int hari = date.weekday;
      final dateString = DateFormat('yyyy-MM-dd').format(date);

      // 1. Fetch active period
      final periodRes = await supabase
          .from('master_periode')
          .select()
          .order('id', ascending: false);
      
      final activePeriod = periodRes.firstWhereOrNull((p) => p['is_active'] == true) ?? (periodRes.isNotEmpty ? periodRes.first : null);
      final int periodId = activePeriod?['id'] ?? -1;

      // 2. Fetch journals with joins
      var journalQuery = supabase
          .from('jurnal_harian')
          .select('''
            *,
            jadwal_mengajar (
              id,
              guru_id,
              tanggal,
              master_kelas (id, nama_kelas, jumlah_siswa),
              master_jam (id, jam_ke, waktu_reguler, waktu_puasa),
              master_mata_pelajaran (id, nama_mata_pelajaran),
              profiles:guru_id (id, nama_lengkap, foto_url)
            )
          ''')
          .eq('tanggal', dateString);

      if (filterStatus != null) {
        if (filterStatus == 'pending_rejected') {
          journalQuery = journalQuery.inFilter('status', ['pending', 'rejected']);
        } else {
          journalQuery = journalQuery.eq('status', filterStatus!);
        }
      }

      final List<dynamic> journalResponse = await journalQuery.order('created_at', ascending: false);

      // 3. Process and fetch attendance counts for each journal
      List<Map<String, dynamic>> processedJournals = [];
      
      for (var item in journalResponse) {
        final journalId = item['id'];
        final List<dynamic> presensi = await supabase
            .from('presensi_siswa')
            .select('status')
            .eq('jurnal_id', journalId);

        int hadir = 0, sakit = 0, izin = 0, alpha = 0;
        for (var p in presensi) {
          final status = p['status'].toString().toLowerCase();
          if (status == 'hadir' || status == 'h') {
            hadir++;
          } else if (status == 'sakit' || status == 's') {
            sakit++;
          } else if (status == 'izin' || status == 'i') {
            izin++;
          } else if (status == 'alpha' || status == 'a') {
            alpha++;
          }
        }

        processedJournals.add({
          ...Map<String, dynamic>.from(item),
          'is_missing': false,
          'stats': {
            'total': hadir + sakit + izin + alpha,
            'hadir': hadir,
            'sakit': sakit,
            'izin': izin,
            'alpha': alpha,
          }
        });
      }

      // 4. If no specific status filter, add "missing" entries
      if (filterStatus == null) {
        final List<dynamic> allSchedulesRes = await supabase
            .from('jadwal_mengajar')
            .select('''
              *,
              profiles:guru_id (id, nama_lengkap, foto_url),
              master_kelas (id, nama_kelas),
              master_mata_pelajaran (id, nama_mata_pelajaran),
              master_jam (id, jam_ke, waktu_reguler, waktu_puasa)
            ''')
            .or('and(hari.eq.$hari,tanggal.is.null),tanggal.eq.$dateString')
            .eq('periode_id', periodId)
            .eq('is_active', true);

        Map<String, List<Map<String, dynamic>>> groupMap = {};
        for (var s in allSchedulesRes) {
          final key = "${s['guru_id']}_${s['kelas_id']}_${s['mata_pelajaran_id']}";
          if (!groupMap.containsKey(key)) groupMap[key] = [];
          groupMap[key]!.add(Map<String, dynamic>.from(s));
        }

        final Set<int> jadwalIdsWithJournal = journalResponse.map((j) => (j['jadwal_id'] as int?)).whereType<int>().toSet();

        List<Map<String, dynamic>> missingEntries = [];
        final String globalTipe = settingsController.selectedTipeWaktu.value;

        groupMap.forEach((key, group) {
          bool isFilled = group.any((s) => jadwalIdsWithJournal.contains(s['id']));
          if (!isFilled) {
            group.sort((a, b) => (a['master_jam']['jam_ke'] as int).compareTo(b['master_jam']['jam_ke'] as int));
            final first = group.first;
            final last = group.last;

            // Helper for time display
            String getWaktu(Map<String, dynamic> jam) {
              if (globalTipe == 'puasa') {
                return (jam['waktu_puasa'] ?? jam['waktu_reguler'] ?? "").toString();
              } else {
                return (jam['waktu_reguler'] ?? jam['waktu_puasa'] ?? "").toString();
              }
            }

            String jamDisp = group.length > 1 
                ? "Jam ${first['master_jam']['jam_ke']}-${last['master_jam']['jam_ke']} (${getWaktu(first['master_jam']).split(' - ').first} - ${getWaktu(last['master_jam']).split(' - ').last})" 
                : "Jam ${first['master_jam']['jam_ke']} (${getWaktu(first['master_jam'])})";
            
            missingEntries.add({
              'is_missing': true,
              'status': 'missing',
              'jadwal_mengajar': first,
              'jam_display': jamDisp,
              'materi': 'BELUM DIISI',
              'catatan': '-',
            });
          }
        });
        processedJournals.addAll(missingEntries);
      }

      // 5. Final Sort by jam_ke
      processedJournals.sort((a, b) {
        int jamA = a['jadwal_mengajar']?['master_jam']?['jam_ke'] ?? 99;
        int jamB = b['jadwal_mengajar']?['master_jam']?['jam_ke'] ?? 99;
        return jamA.compareTo(jamB);
      });

      journals.assignAll(processedJournals);
    } catch (e) {
      debugPrint('Error fetching journals: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, List<Map<String, dynamic>>>> getPresensiDetail(int journalId) async {
    try {
      final List<dynamic> response = await supabase
          .from('presensi_siswa')
          .select('''
            status,
            keterangan,
            master_siswa ( id, nama_siswa, nisn )
          ''')
          .eq('jurnal_id', journalId);

      Map<String, List<Map<String, dynamic>>> grouped = {
        'H': [],
        'S': [],
        'I': [],
        'A': []
      };

      for (var item in response) {
        final rawStatus = item['status'].toString().toUpperCase();
        String statusKey = 'H';
        if (rawStatus == 'SAKIT' || rawStatus == 'S') statusKey = 'S';
        if (rawStatus == 'IZIN' || rawStatus == 'I') statusKey = 'I';
        if (rawStatus == 'ALPHA' || rawStatus == 'A' || rawStatus == 'ALFA') statusKey = 'A';
        
        // Suppress warning if item['master_siswa'] might be null by treating carefully
        if (item['master_siswa'] != null) {
          final studentData = Map<String, dynamic>.from(item['master_siswa']);
          studentData['keterangan'] = item['keterangan']; // Add note here
          grouped[statusKey]?.add(studentData);
        }
      }

      return grouped;
    } catch (e) {
      debugPrint('Error fetching presensi details: $e');
      return {'H': [], 'S': [], 'I': [], 'A': []};
    }
  }

  Future<void> rejectJournal(int journalId, String? guruId) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;
      
      final catatan = catatanAdminController.text.trim();
      if (catatan.isEmpty) {
        Get.snackbar('Peringatan', 'Silakan isi Catatan Admin sebelum menolak jurnal.',
            backgroundColor: Colors.orange, colorText: Colors.white);
        return;
      }

      isValidating.value = true;

      // Update journal status to rejected
      await supabase.from('jurnal_harian').update({
        'status': 'rejected',
        'validated_by': user.id,
        'validated_at': DateTime.now().toIso8601String(),
        'catatan_admin': catatan,
      }).eq('id', journalId);

      // Insert notification for the Guru
      if (guruId != null) {
        try {
          await supabase.from('notifikasi').insert({
            'guru_id': guruId,
            'judul': 'Jurnal Ditolak ⚠️',
            'pesan': 'Jurnal Anda ditolak oleh Admin. Catatan: $catatan',
            'is_read': false,
            'created_at': DateTime.now().toIso8601String(),
          });
        } catch (e) {
          debugPrint('Error inserting notification (table might not exist yet): $e');
        }
      }

      isValidating.value = false;
      showRejectedCheck.value = true;

      // Clear input
      catatanAdminController.clear();

      await fetchJournals();
      
      Get.snackbar('Ditolak', 'Jurnal berhasil ditolak dan dikembalikan ke guru.',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
          
    } catch (e) {
      debugPrint('Error rejecting journal: $e');
      Get.snackbar('Error', 'Gagal menolak jurnal: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isValidating.value = false;
    }
  }


  Future<void> validateJournal(int journalId) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      isValidating.value = true;

      await supabase.from('jurnal_harian').update({
        'status': 'approved',
        'validated_by': user.id,
        'validated_at': DateTime.now().toIso8601String(),
        'catatan_admin': null, // Automatically clear catatan_admin when approved
      }).eq('id', journalId);

      // Fetch teacher ID to notify
      final journalDetails = journals.firstWhere((j) => j['id'] == journalId);
      final String? guruId = journalDetails['jadwal_mengajar']?['guru_id'];
      
      if (guruId != null) {
        try {
          await supabase.from('notifikasi').insert({
            'guru_id': guruId,
            'judul': 'Jurnal Disetujui ✅',
            'pesan': 'Jurnal Anda untuk kelas ${journalDetails['jadwal_mengajar']?['master_kelas']?['nama_kelas']} telah disetujui oleh Admin.',
            'is_read': false,
            'created_at': DateTime.now().toIso8601String(),
          });
        } catch (e) {
          debugPrint('Error inserting approval notification: $e');
        }
      }

      // Trigger success state for animation
      isValidating.value = false;
      showSuccessCheck.value = true;

      // Reload list in background
      await fetchJournals();
      
      Get.snackbar('Berhasil', 'Jurnal berhasil divalidasi',
          backgroundColor: Colors.green, colorText: Colors.white);
      
      // Navigate back after validation success state (user asked for 3rd image part)
      // Actually we stay on detail or show success view.
    } catch (e) {
      debugPrint('Error validating journal: $e');
      Get.snackbar('Error', 'Gagal memvalidasi jurnal: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
