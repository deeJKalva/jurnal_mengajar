import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
// import 'package:collection/collection.dart';

class GuruController extends GetxController {
  final supabase = Supabase.instance.client;

  var isLoading = false.obs;
  var isDetailLoading = false.obs;

  var activePeriodId = Rxn<int>();

  var allTeachers = <Map<String, dynamic>>[].obs;
  var filteredTeachers = <Map<String, dynamic>>[].obs;

  var teacherDetail = Rxn<Map<String, dynamic>>();
  var teacherSchedule = <Map<String, dynamic>>[].obs;
  var teacherJournals = <Map<String, dynamic>>[].obs;

  var selectedDate = DateTime.now().obs;

  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    await fetchActivePeriod();
    await fetchTeachers();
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

  Future<void> fetchTeachers() async {
    try {
      isLoading.value = true;
      if (activePeriodId.value == null) await fetchActivePeriod();

      // Fetch all guru profiles
      final List<dynamic> profilesResponse = await supabase
          .from('profiles')
          .select('*')
          .eq('role', 'guru');

      // Fetch subjects taught in active period for these teachers
      final List<dynamic> scheduleResponse = await supabase
          .from('jadwal_mengajar')
          .select('''
            guru_id,
            master_mata_pelajaran (nama_mata_pelajaran)
          ''')
          .eq('periode_id', activePeriodId.value ?? -1);

      // Process and combine
      List<Map<String, dynamic>> processed = [];
      for (var profile in profilesResponse) {
        // Find unique subjects taught by this teacher in this period
        var teacherSchedules = scheduleResponse
            .where((s) => s['guru_id'] == profile['id'])
            .toList();
        var subjects = teacherSchedules
            .map((s) => s['master_mata_pelajaran']['nama_mata_pelajaran'])
            .toSet()
            .join(', ');

        processed.add({
          ...profile,
          'taught_subjects': subjects.isEmpty
              ? 'Belum ada mapel'
              : 'Guru $subjects',
        });
      }

      // User requested: "list yang tampil hanyalah list yang ada pada Periode yang aktif"
      // So we filter those with taught_subjects
      allTeachers.assignAll(
        processed.where((t) => t['taught_subjects'] != 'Belum ada mapel'),
      );
      filterTeachers(searchController.text);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat data guru: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void filterTeachers(String query) {
    if (query.isEmpty) {
      filteredTeachers.assignAll(allTeachers);
    } else {
      final q = query.toLowerCase();
      filteredTeachers.assignAll(
        allTeachers.where((t) {
          final name = t['nama_lengkap']?.toString().toLowerCase() ?? '';
          final subjects = t['taught_subjects']?.toString().toLowerCase() ?? '';
          return name.contains(q) || subjects.contains(q);
        }),
      );
    }
  }

  Future<void> fetchTeacherDataDetail(String guruId) async {
    try {
      isDetailLoading.value = true;

      // Profile & Subjects
      final profile = allTeachers.firstWhereOrNull((t) => t['id'] == guruId);
      teacherDetail.value = profile;

      await fetchScheduleForDate(guruId, selectedDate.value);
      // Removed: await fetchJournals(guruId); // fetchScheduleForDate already calls it now
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat detail guru: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<void> fetchScheduleForDate(String guruId, DateTime date) async {
    try {
      selectedDate.value = date;
      // Fetch journals for this date first or simultaneously
      await fetchJournals(guruId, date);

      // hari: 1 (Monday) to 7 (Sunday)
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

      List<Map<String, dynamic>> rawSlots = response
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      // Grouping Logic: Group by (Kelas + Mapel) regardless of continuity
      Map<String, Map<String, dynamic>> groups = {};

      for (var slot in rawSlots) {
        final kelasId = slot['kelas_id']?.toString() ?? 'unknown';
        final mapelId = slot['mata_pelajaran_id']?.toString() ?? 'unknown';
        final key = '${kelasId}_$mapelId';

        final jam = slot['master_jam'];
        if (jam == null) continue;

        final jamKe = jam['jam_ke'] ?? 0;
        final rawWaktu = (jam['waktu_reguler'] ?? jam['waktu_puasa'] ?? '')
            .toString();

        // Handle various dash characters and spaces
        final separator = rawWaktu.contains(' - ')
            ? ' - '
            : (rawWaktu.contains('-') ? '-' : ' ');
        final times = rawWaktu.split(separator);

        final slotStartTime = times.isNotEmpty ? times[0].trim() : '';
        final slotEndTime = times.length > 1
            ? times[1].trim()
            : (times.isNotEmpty ? times[0].trim() : '');

        if (!groups.containsKey(key)) {
          groups[key] = {
            'kelas_id': slot['kelas_id'],
            'mata_pelajaran_id': slot['mata_pelajaran_id'],
            'nama_kelas': slot['master_kelas'] != null
                ? slot['master_kelas']['nama_kelas']
                : 'Kelas ?',
            'nama_mata_pelajaran': slot['master_mata_pelajaran'] != null
                ? slot['master_mata_pelajaran']['nama_mata_pelajaran']
                : 'Mapel ?',
            'slots': [],
          };
        }

        groups[key]!['slots'].add({
          'jam_id': slot['jam_id'],
          'jam_ke': jamKe,
          'start_time': slotStartTime,
          'end_time': slotEndTime,
        });
      }

      // Process groups to find overall time range and sorted Jam Ke
      List<Map<String, dynamic>> consolidated = [];

      groups.forEach((key, group) {
        List<dynamic> slots = group['slots'];
        // Sort slots in group by jam_id
        slots.sort(
          (a, b) => (a['jam_id'] as int).compareTo(b['jam_id'] as int),
        );

        final firstSlot = slots.first;
        final lastSlot = slots.last;

        // Collect and sort jam_ke values
        List<int> jamKeList = slots.map((s) => s['jam_ke'] as int).toList();
        jamKeList.sort();

        consolidated.add({
          'kelas_id': group['kelas_id'],
          'mata_pelajaran_id': group['mata_pelajaran_id'],
          'nama_kelas': group['nama_kelas'],
          'nama_mata_pelajaran': group['nama_mata_pelajaran'],
          'jam_ke_list': jamKeList,
          'start_time': firstSlot['start_time'],
          'end_time': lastSlot['end_time'],
          'min_jam_id': firstSlot['jam_id'], // For final sorting
        });
      });

      // Sort final list chronologically
      consolidated.sort(
        (a, b) => (a['min_jam_id'] as int).compareTo(b['min_jam_id'] as int),
      );

      teacherSchedule.assignAll(consolidated);
    } catch (e) {
      debugPrint('Error fetching schedule: $e');
    }
  }

  Future<void> fetchJournals(String guruId, DateTime date) async {
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(date);

      // Fetch journals linked to this guru
      final List<dynamic> response = await supabase
          .from('jurnal_harian')
          .select('''
            *,
            jadwal_mengajar (
              id,
              guru_id,
              master_kelas (id, nama_kelas),
              master_mata_pelajaran (id, nama_mata_pelajaran),
              profiles:guru_id (id, nama_lengkap, foto_url)
            )
          ''')
          .eq('jadwal_mengajar.guru_id', guruId)
          .eq('tanggal', dateStr)
          .order('created_at', ascending: false);

      List<Map<String, dynamic>> processed = [];
      for (var item in response) {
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

        processed.add({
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

      teacherJournals.assignAll(processed);
    } catch (e) {
      debugPrint('Error fetching journals: $e');
    }
  }
}
