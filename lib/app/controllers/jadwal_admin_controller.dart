import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_controller.dart';

class JadwalAdminController extends GetxController {
  final supabase = Supabase.instance.client;
  final AuthController authController = Get.find<AuthController>();

  var selectedDate = DateTime.now().obs;
  var isLoading = false.obs;
  var schedules = <Map<String, dynamic>>[].obs;
  var activePeriod = Rxn<Map<String, dynamic>>();

  // Form data
  var periods = <Map<String, dynamic>>[].obs;
  var teachers = <Map<String, dynamic>>[].obs;
  var classes = <Map<String, dynamic>>[].obs;
  var subjects = <Map<String, dynamic>>[].obs;
  var jamSlots = <Map<String, dynamic>>[].obs;
  var occupiedJamIds = <int>[].obs; // IDs of jam slots already taken

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args['date'] != null) {
      selectedDate.value = args['date'];
    }
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    await fetchActivePeriod();
    await fetchSchedules();
  }

  Future<void> fetchActivePeriod() async {
    try {
      final response = await supabase
          .from('master_periode')
          .select()
          .eq('is_active', true)
          .maybeSingle();
      if (response != null) {
        activePeriod.value = response;
      }
    } catch (e) {
      debugPrint('Error fetching active period: $e');
      Get.snackbar('Koneksi Buruk', 'Gagal memuat periode aktif. Pastikan ada periode yang aktif di menu Master Data.', 
          backgroundColor: Colors.orange, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }

  void setDate(DateTime date) {
    selectedDate.value = date;
    fetchSchedules();
  }

  void setMonthYear(int month, int year) {
    int day = selectedDate.value.day;
    int lastDayOfMonth = DateTime(year, month + 1, 0).day;
    if (day > lastDayOfMonth) day = lastDayOfMonth;
    selectedDate.value = DateTime(year, month, day);
    fetchSchedules();
  }

  Future<void> fetchSchedules() async {
    try {
      isLoading.value = true;
      if (activePeriod.value == null) await fetchActivePeriod();

      final date = selectedDate.value;
      final int hari = date.weekday; // 1=Mon, 7=Sun
      final dateString = DateFormat('yyyy-MM-dd').format(date);

      // Fetch schedules for the day: 
      // (hari = dayOfWeek AND tanggal IS NULL) -> Routine
      // OR (tanggal = specificDate) -> One-off
      final List<dynamic> scheduleResponse = await supabase
          .from('jadwal_mengajar')
          .select('''
            *,
            profiles:guru_id (id, nama_lengkap, foto_url),
            master_kelas (id, nama_kelas),
            master_mata_pelajaran (id, nama_mata_pelajaran),
            master_jam (id, jam_ke, waktu_reguler, waktu_puasa)
          ''')
          .or('and(hari.eq.$hari,tanggal.is.null),tanggal.eq.$dateString')
          .eq('periode_id', activePeriod.value?['id'] ?? -1);

      // Fetch journals for the day to check validation
      final List<dynamic> journalResponse = await supabase
          .from('jurnal_harian')
          .select('jadwal_id, status')
          .eq('tanggal', dateString);

      // Map validation status
      Map<int, String> validationMap = {};
      for (var j in journalResponse) {
        validationMap[j['jadwal_id']] = j['status'];
      }

      // Consolidation logic: Group by Guru + Kelas + Mapel
      Map<String, Map<String, dynamic>> groups = {};
      for (var s in scheduleResponse) {
        final guruId = s['guru_id'];
        final kelasId = s['kelas_id'];
        final mapelId = s['mata_pelajaran_id'];
        final key = '${guruId}_${kelasId}_$mapelId';

        if (!groups.containsKey(key)) {
          groups[key] = {
            'guru': s['profiles'],
            'kelas': s['master_kelas'],
            'mapel': s['master_mata_pelajaran'],
            'slots': [],
            'isValidated': false,
          };
        }

        groups[key]!['slots'].add(s);
        if (validationMap[s['id']] == 'approved') {
          groups[key]!['isValidated'] = true;
        }
      }

      // Process groups into consolidated items
      List<Map<String, dynamic>> consolidated = [];
      groups.forEach((key, group) {
        List<dynamic> slots = group['slots'];
        // Ensure all slots have jam_id before sorting
        slots.removeWhere((s) => s['jam_id'] == null);
        if (slots.isEmpty) return;
        
        slots.sort((a, b) => (a['jam_id'] as int).compareTo(b['jam_id'] as int));

        final firstSlotJam = slots.first['master_jam'];
        final lastSlotJam = slots.last['master_jam'];

        if (firstSlotJam == null || lastSlotJam == null) return;


        // Since we need async for extractTimeRange, we'll build the list and resolve it
        consolidated.add({
          'guru_name': group['guru'] != null ? group['guru']['nama_lengkap'] : 'Guru Tidak Diketahui',
          'guru_photo': group['guru'] != null ? group['guru']['foto_url'] : null,
          'kelas_name': group['kelas'] != null ? group['kelas']['nama_kelas'] : '-',
          'mapel_name': group['mapel'] != null ? group['mapel']['nama_mata_pelajaran'] : '-',
          'slots_for_time': slots, // Temp for time calculation
          'isValidated': group['isValidated'],
          'raw_slots': slots,
          'min_jam_id': slots.first['jam_id'],
        });
      });

      // Fetch global setting once
      String globalTipe = 'reguler';
      try {
        final pref = await supabase.from('master_pengaturan').select().eq('key', 'tipe_waktu_global').maybeSingle();
        if (pref != null) globalTipe = pref['value'];
      } catch (_) {}

      // Calculate time_range for each item
      for (var item in consolidated) {
        final slots = item['slots_for_time'];
        final firstJam = slots.first['master_jam'];
        final lastJam = slots.last['master_jam'];

        String getWaktu(dynamic jamData) {
          final raw = (globalTipe == 'puasa' 
              ? jamData['waktu_puasa'] ?? jamData['waktu_reguler'] 
              : jamData['waktu_reguler'] ?? jamData['waktu_puasa'] ?? '00.00-00.00').toString();
          return raw;
        }

        final startParts = getWaktu(firstJam).split(RegExp(r'\s*[-–—]\s*'));
        final endParts = getWaktu(lastJam).split(RegExp(r'\s*[-–—]\s*'));
        final start = startParts.isNotEmpty ? startParts[0].trim() : '00.00';
        final end = endParts.length > 1 ? endParts[1].trim() : (endParts.isNotEmpty ? endParts[0].trim() : '00.00');

        item['time_range'] = '$start - $end';
      }

      consolidated.sort((a, b) => (a['min_jam_id'] as int).compareTo(b['min_jam_id'] as int));
      schedules.assignAll(consolidated);
    } catch (e) {
      debugPrint('Error fetching schedules: $e');
      Get.snackbar('Error', 'Gagal memuat jadwal: $e', 
          backgroundColor: Colors.red, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkJamConflicts(DateTime date, dynamic kelasId, {List<int>? excludeSlotIds}) async {
    if (kelasId == null) {
      occupiedJamIds.clear();
      return;
    }

    try {
      final int hari = date.weekday;
      final String dateString = DateFormat('yyyy-MM-dd').format(date);
      
      // Query schedules for the same class on the same day (Routine) OR specific date (One-off)
      var query = supabase
          .from('jadwal_mengajar')
          .select('id, jam_id')
          .eq('kelas_id', kelasId)
          .eq('periode_id', activePeriod.value?['id'] ?? -1)
          .or('and(hari.eq.$hari,tanggal.is.null),tanggal.eq.$dateString');

      final List<dynamic> response = await query;
      
      List<int> taken = [];
      for (var row in response) {
        // If we are editing, we skip the slots currently being edited
        if (excludeSlotIds != null && excludeSlotIds.contains(row['id'] as int)) {
          continue;
        }
        taken.add(row['jam_id'] as int);
      }
      
      occupiedJamIds.assignAll(taken.toSet().toList());
    } catch (e) {
      debugPrint('Error checking jam conflicts: $e');
    }
  }

  // --- Form Master Data Fetching ---

  Future<void> fetchMasterData() async {
    try {
      final pResp = await supabase.from('master_periode').select().order('nama_periode');
      periods.assignAll(List<Map<String, dynamic>>.from(pResp));

      final gResp = await supabase.from('profiles').select().eq('role', 'guru').order('nama_lengkap');
      teachers.assignAll(List<Map<String, dynamic>>.from(gResp));

      final kResp = await supabase.from('master_kelas').select().order('nama_kelas');
      classes.assignAll(List<Map<String, dynamic>>.from(kResp));

      final mResp = await supabase.from('master_mata_pelajaran').select().order('nama_mata_pelajaran');
      subjects.assignAll(List<Map<String, dynamic>>.from(mResp));

      final jResp = await supabase.from('master_jam').select().order('jam_ke');
      jamSlots.assignAll(List<Map<String, dynamic>>.from(jResp));
    } catch (e) {
      debugPrint('Error fetching master data: $e');
    }
  }

  Future<bool> saveSchedule({
    required int periodeId,
    required DateTime date,
    required List<int> jamIds,
    required dynamic kelasId,
    required dynamic mapelId,
    required dynamic guruId,
    String? catatan,
    bool isActive = true,
    bool isRoutine = true,
    String? tipeWaktu,
  }) async {
    try {
      isLoading.value = true;
      final int hari = date.weekday;
      final String? dateString = isRoutine ? null : DateFormat('yyyy-MM-dd').format(date);

      // Use Global Tipe Waktu if not provided
      String finalTipeWaktu = tipeWaktu ?? 'reguler';
      if (tipeWaktu == null) {
        try {
          final pref = await supabase.from('master_pengaturan').select().eq('key', 'tipe_waktu_global').maybeSingle();
          if (pref != null) finalTipeWaktu = pref['value'];
        } catch (_) {}
      }

      // Insert multiple rows for multiple jamIds
      final List<Map<String, dynamic>> rows = jamIds.map((id) => {
        'periode_id': periodeId,
        'hari': hari,
        'tanggal': dateString,
        'jam_id': id,
        'kelas_id': kelasId,
        'mata_pelajaran_id': mapelId,
        'guru_id': guruId,
        'catatan': catatan,
        'is_active': isActive,
        'tipe_waktu': finalTipeWaktu,
      }).toList();

      await supabase.from('jadwal_mengajar').insert(rows);
      await fetchSchedules();
      return true;
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.contains('PGRST204')) {
        errorMsg = 'Kolom database belum lengkap. Mohon jalankan SQL berikut di Supabase: \nALTER TABLE jadwal_mengajar ADD COLUMN IF NOT EXISTS tanggal DATE, ADD COLUMN IF NOT EXISTS catatan TEXT, ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT true;';
      }
      Get.snackbar('Gagal', 'Gagal menyimpan jadwal: $errorMsg', 
          backgroundColor: Colors.red, colorText: Colors.white, duration: const Duration(seconds: 10));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSchedules(List<int> ids) async {
    try {
      isLoading.value = true;
      await supabase.from('jadwal_mengajar').delete().inFilter('id', ids);
      await fetchSchedules();
      Get.back();
      Get.snackbar('Berhasil', 'Jadwal berhasil dihapus', 
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Gagal', 'Gagal menghapus jadwal: $e', 
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
