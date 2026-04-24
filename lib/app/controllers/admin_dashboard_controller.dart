import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class AdminDashboardController extends GetxController {
  final supabase = Supabase.instance.client;

  var selectedDate = DateTime.now().obs;
  /// The month currently displayed in the calendar grid
  late var viewedMonth = DateTime(DateTime.now().year, DateTime.now().month).obs;
  var isLoading = false.obs;

  // Stats
  var totalJadwal = 0.obs;
  var totalJurnal = 0.obs;
  var totalApproval = 0.obs;
  var totalBelumInput = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStats();
  }

  Future<void> fetchStats() async {
    isLoading.value = true;
    try {
      final dateString = DateFormat('yyyy-MM-dd').format(selectedDate.value);

      // 1. Total Jadwal (Routine + Specific for this date)
      final int hari = selectedDate.value.weekday;
      
      // Fetch active period first
      final periodRes = await supabase
          .from('master_periode')
          .select()
          .eq('is_active', true)
          .maybeSingle();
      final int periodId = periodRes?['id'] ?? -1;

      final allJadwalRes = await supabase
          .from('jadwal_mengajar')
          .select('id, guru_id, kelas_id, mata_pelajaran_id')
          .or('and(hari.eq.$hari,tanggal.is.null),tanggal.eq.$dateString')
          .eq('periode_id', periodId)
          .eq('is_active', true);
      
      // Grouping logic for totalJadwal requirements
      Map<String, List<int>> groupMap = {};
      for (var s in allJadwalRes) {
        final key = "${s['guru_id']}_${s['kelas_id']}_${s['mata_pelajaran_id']}";
        if (!groupMap.containsKey(key)) groupMap[key] = [];
        groupMap[key]!.add(s['id'] as int);
      }
      
      totalJadwal.value = groupMap.length;

      // 2. Total Jurnal
      final jurnalRes = await supabase
          .from('jurnal_harian')
          .select('id, status, jadwal_id')
          .eq('tanggal', dateString);
      
      totalJurnal.value = jurnalRes.length;

      // 3. Approval (Pending and Rejected Jurnal)
      final approvalCount = jurnalRes.where((j) => ['pending', 'rejected'].contains(j['status'])).length;
      totalApproval.value = approvalCount;

      // 4. Belum Input (Grouping logic: Guru + Kelas + Mapel = 1 Requirement)
      int missingRequirementCount = 0;
      final Set<int> jadwalIdsWithJournal = jurnalRes.map((j) => j['jadwal_id'] as int).toSet();
      
      groupMap.forEach((key, jadwalIds) {
        bool isFilled = jadwalIds.any((id) => jadwalIdsWithJournal.contains(id));
        if (!isFilled) {
          missingRequirementCount++;
        }
      });
      
      totalBelumInput.value = missingRequirementCount;
      
      // totalJurnal.value represents all duties (filled + missing) as per user requirement
      totalJurnal.value = totalJadwal.value;

    } catch (e) {
      debugPrint("Error fetching admin stats: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void changeDate(DateTime date) {
    selectedDate.value = date;
    // Keep viewedMonth in sync
    viewedMonth.value = DateTime(date.year, date.month);
    fetchStats();
  }

  void setMonthYear(int month, int year) {
    // Keep the current day if possible, or use the 1st
    int day = selectedDate.value.day;
    int lastDayOfMonth = DateTime(year, month + 1, 0).day;
    if (day > lastDayOfMonth) day = lastDayOfMonth;

    selectedDate.value = DateTime(year, month, day);
    viewedMonth.value = DateTime(year, month);
    fetchStats();
  }

  void nextMonth() {
    final cur = viewedMonth.value;
    viewedMonth.value = DateTime(cur.year, cur.month + 1);
  }

  void previousMonth() {
    final cur = viewedMonth.value;
    viewedMonth.value = DateTime(cur.year, cur.month - 1);
  }

  // Legacy day nav (kept for compatibility)
  void nextDay() => changeDate(selectedDate.value.add(const Duration(days: 1)));
  void previousDay() => changeDate(selectedDate.value.subtract(const Duration(days: 1)));

  Future<void> refreshData() async => await fetchStats();
}
