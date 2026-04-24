import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../controllers/pengaturan_controller.dart';

class BelumInputController extends GetxController {
  final supabase = Supabase.instance.client;
  final PengaturanController settingsController = Get.find<PengaturanController>();

  var selectedDate = DateTime.now().obs;
  var isLoading = false.obs;
  var schedulesWithoutJournal = <Map<String, dynamic>>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args['date'] != null) {
      selectedDate.value = args['date'];
    }
    fetchData();
  }

  void setDate(DateTime date) {
    selectedDate.value = date;
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      isLoading.value = true;
      final date = selectedDate.value;
      final int hari = date.weekday;
      final dateString = DateFormat('yyyy-MM-dd').format(date);

      // 1. Fetch active period
      final periodResponse = await supabase
          .from('master_periode')
          .select()
          .eq('is_active', true)
          .maybeSingle();
      
      final int periodId = periodResponse?['id'] ?? -1;

      // 2. Fetch all schedules for this date (routine + specific)
      final List<dynamic> allSchedules = await supabase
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

      // 3. Fetch journals for this date
      final List<dynamic> existingJournalsResponse = await supabase
          .from('jurnal_harian')
          .select('jadwal_id')
          .eq('tanggal', dateString);
      
      Set<int> jadwalIdsWithJournal = existingJournalsResponse.map((j) => j['jadwal_id'] as int).toSet();

      // 4. Group all schedules by (guru_id, kelas_id, mata_pelajaran_id)
      // Key format: "guruId_kelasId_mapelId"
      Map<String, List<Map<String, dynamic>>> groupMap = {};
      
      for (var s in allSchedules) {
        final guruId = s['guru_id'];
        final kelasId = s['kelas_id'];
        final mapelId = s['mata_pelajaran_id'];
        final key = "${guruId}_${kelasId}_$mapelId";
        
        if (!groupMap.containsKey(key)) {
          groupMap[key] = [];
        }
        groupMap[key]!.add(Map<String, dynamic>.from(s));
      }

      // 5. Check each group: if any schedule in the group has a journal, the group is filled.
      List<Map<String, dynamic>> missing = [];
      final String globalTipe = settingsController.selectedTipeWaktu.value;

      groupMap.forEach((key, groupSchedules) {
        bool isGroupFilled = groupSchedules.any((s) => jadwalIdsWithJournal.contains(s['id']));
        
        if (!isGroupFilled) {
          // Group is missing. Show as 1 requirement.
          // Sort by jam_ke
          groupSchedules.sort((a, b) => (a['master_jam']['jam_ke'] as int).compareTo(b['master_jam']['jam_ke'] as int));
          
          final first = groupSchedules.first;
          final last = groupSchedules.last;
          
          Map<String, dynamic> representative = Map<String, dynamic>.from(first);
          
          // Helper to get correct time based on global setting
          String getWaktu(Map<String, dynamic> jam) {
            if (globalTipe == 'puasa') {
              return (jam['waktu_puasa'] ?? jam['waktu_reguler'] ?? "").toString();
            } else {
              return (jam['waktu_reguler'] ?? jam['waktu_puasa'] ?? "").toString();
            }
          }

          if (groupSchedules.length > 1) {
            representative['jam_display'] = "Jam ke ${first['master_jam']['jam_ke']}-${last['master_jam']['jam_ke']}";
            
            // Synthesis of waktu_display
            String timeStart = "";
            String timeEnd = "";
            
            String firstWaktu = getWaktu(first['master_jam']);
            String lastWaktu = getWaktu(last['master_jam']);
            
            if (firstWaktu.contains(' - ')) {
              timeStart = firstWaktu.split(' - ').first;
            } else {
              timeStart = firstWaktu;
            }
            
            if (lastWaktu.contains(' - ')) {
              timeEnd = lastWaktu.split(' - ').last;
            } else {
              timeEnd = lastWaktu;
            }
            
            representative['waktu_display'] = "$timeStart - $timeEnd";
          } else {
            representative['jam_display'] = "Jam ke ${first['master_jam']['jam_ke']}";
            representative['waktu_display'] = getWaktu(first['master_jam']);
          }
          
          missing.add(representative);
        }
      });

      // Sort the final missing list by jam_ke of the representative schedule
      missing.sort((a, b) => (a['master_jam']['jam_ke'] as int).compareTo(b['master_jam']['jam_ke'] as int));
      
      schedulesWithoutJournal.assignAll(missing);
    } catch (e) {
      debugPrint('Error fetching data for Belum Input: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
