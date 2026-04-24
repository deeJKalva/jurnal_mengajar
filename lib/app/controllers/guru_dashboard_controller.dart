import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_controller.dart';
import '../controllers/pengaturan_controller.dart';

class GuruDashboardController extends GetxController {
  final supabase = Supabase.instance.client;
  final AuthController authController = Get.find<AuthController>();
  final PengaturanController settingsController = Get.find<PengaturanController>();

  var isLoading = false.obs;
  var selectedDate = DateTime.now().obs;
  
  var activePeriodId = Rxn<int>();
  var teachingSchedule = <Map<String, dynamic>>[].obs;
  var recentJournals = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;
      await fetchActivePeriod();
      final userId = authController.userProfile['id'];
      if (userId != null) {
        await fetchScheduleForDate(userId, selectedDate.value);
        await fetchSelectedDateJournals(userId, selectedDate.value);
      }
    } catch (e) {
      debugPrint('Error fetching dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchActivePeriod() async {
    try {
      final response = await supabase
          .from('master_periode')
          .select()
          .eq('is_active', true)
          .maybeSingle();
      if (response != null) {
        activePeriodId.value = response['id'];
      }
    } catch (e) {
      debugPrint('Error fetching active period: $e');
    }
  }

  Future<void> changeDate(DateTime date) async {
    selectedDate.value = date;
    final userId = authController.userProfile['id'];
    if (userId != null) {
      await fetchScheduleForDate(userId, date);
      await fetchSelectedDateJournals(userId, date);
    }
  }

  Future<void> fetchScheduleForDate(String guruId, DateTime date) async {
    try {
      int hari = date.weekday;

      final List<dynamic> response = await supabase
          .from('jadwal_mengajar')
          .select('''
            *,
            master_kelas (nama_kelas),
            master_jam (*),
            master_mata_pelajaran (nama_mata_pelajaran)
          ''')
          .eq('guru_id', guruId)
          .eq('periode_id', activePeriodId.value ?? -1)
          .eq('hari', hari)
          .order('jam_id', ascending: true);
      
      List<Map<String, dynamic>> rawSlots = response.map((e) => Map<String, dynamic>.from(e)).toList();
      
      // Grouping Logic (Same as GuruController detail logic)
      Map<String, Map<String, dynamic>> groups = {};
      final String globalTipe = settingsController.selectedTipeWaktu.value;

      for (var slot in rawSlots) {
        final key = '${slot['kelas_id']}_${slot['mata_pelajaran_id']}';
        final jam = slot['master_jam'];
        if (jam == null) continue;

        // Use global setting for time display
        String rawWaktu = '';
        if (globalTipe == 'puasa') {
          rawWaktu = (jam['waktu_puasa'] ?? jam['waktu_reguler'] ?? '').toString();
        } else {
          rawWaktu = (jam['waktu_reguler'] ?? jam['waktu_puasa'] ?? '').toString();
        }

        final separator = rawWaktu.contains(' - ') ? ' - ' : (rawWaktu.contains('-') ? '-' : ' ');
        final times = rawWaktu.split(separator);
        final start = times.isNotEmpty ? times[0].trim() : '';
        final end = times.length > 1 ? times[1].trim() : start;

        if (!groups.containsKey(key)) {
          groups[key] = {
            'id': slot['id'],
            'kelas_id': slot['kelas_id'],
            'mata_pelajaran_id': slot['mata_pelajaran_id'],
            'nama_kelas': slot['master_kelas']?['nama_kelas'] ?? '?',
            'nama_mata_pelajaran': slot['master_mata_pelajaran']?['nama_mata_pelajaran'] ?? '?',
            'slots': []
          };
        }
        groups[key]!['slots'].add({
          'jam_id': slot['jam_id'],
          'jam_ke': jam['jam_ke'],
          'start_time': start,
          'end_time': end,
        });
      }

      List<Map<String, dynamic>> consolidated = [];

      // Fetch existing journals with full details for the selected date
      final String dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final List<dynamic> journalsResponse = await supabase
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
          .eq('tanggal', dateString);

      Map<int, Map<String, dynamic>> journalDataMap = {};
      for (var j in journalsResponse) {
        final presensi = j['presensi_siswa'] as List? ?? [];
        int hadir = presensi.where((p) => ['Hadir', 'H'].contains(p['status'])).length;
        int sakit = presensi.where((p) => ['Sakit', 'S'].contains(p['status'])).length;
        int izin = presensi.where((p) => ['Izin', 'I'].contains(p['status'])).length;
        int alpha = presensi.where((p) => ['Alpha', 'A', 'Alfa'].contains(p['status'])).length;

        journalDataMap[j['jadwal_id'] as int] = {
          ...Map<String, dynamic>.from(j),
          'stats': {
            'hadir': hadir,
            'sakit': sakit,
            'izin': izin,
            'alpha': alpha,
          }
        };
      }

      groups.forEach((key, group) {
        List<dynamic> slots = group['slots'];
        slots.sort((a, b) => (a['jam_id'] as int).compareTo(b['jam_id'] as int));
        
        final fullJournal = journalDataMap[group['id']];
        bool isFilled = fullJournal != null;
        String journalStatus = fullJournal?['status'] ?? 'pending';

        consolidated.add({
          ...group,
          'jam_ke_start': slots.first['jam_ke'],
          'jam_ke_end': slots.last['jam_ke'],
          'start_time': slots.first['start_time'],
          'end_time': slots.last['end_time'],
          'min_jam_id': slots.first['jam_id'],
          'is_filled': isFilled,
          'journal_status': journalStatus,
          'full_journal': fullJournal,
          'journal_id': fullJournal?['id'],
        });
      });
      consolidated.sort((a, b) => (a['min_jam_id'] as int).compareTo(b['min_jam_id'] as int));
      
      teachingSchedule.assignAll(consolidated);
    } catch (e) {
      debugPrint('Error fetching schedule: $e');
    }
  }

  Future<void> fetchSelectedDateJournals(String guruId, DateTime date) async {
    try {
      final String dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      final List<dynamic> response = await supabase
          .from('jurnal_harian')
          .select('''
            *,
            jadwal:jadwal_mengajar!inner(
              guru_id,
              master_kelas (nama_kelas),
              master_mata_pelajaran (nama_mata_pelajaran)
            ),
            presensi_siswa (*)
          ''')
          .eq('jadwal.guru_id', guruId)
          .eq('tanggal', dateString)
          .order('created_at', ascending: false);
      
      List<Map<String, dynamic>> processed = [];
      for (var journal in response) {
        final presensi = journal['presensi_siswa'] as List;
        int hadir = presensi.where((p) => ['Hadir', 'H'].contains(p['status'])).length;
        int sakit = presensi.where((p) => ['Sakit', 'S'].contains(p['status'])).length;
        int izin = presensi.where((p) => ['Izin', 'I'].contains(p['status'])).length;
        int alpha = presensi.where((p) => ['Alpha', 'A'].contains(p['status'])).length;
        
        processed.add({
          ...Map<String, dynamic>.from(journal),
          'attendance_summary': 'H:$hadir S:$sakit I:$izin A:$alpha',
          'is_completed': true, 
          'stats': {
            'hadir': hadir,
            'sakit': sakit,
            'izin': izin,
            'alpha': alpha,
          }
        });
      }
      recentJournals.assignAll(processed);
    } catch (e) {
      debugPrint('Error fetching journals: $e');
    }
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
    Get.offAllNamed('/login');
  }
}
