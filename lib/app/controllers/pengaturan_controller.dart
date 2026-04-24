import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'jadwal_admin_controller.dart';

class PengaturanController extends GetxController {
  final supabase = Supabase.instance.client;

  var isLoading = false.obs;
  var periods = <Map<String, dynamic>>[].obs;
  
  var selectedPeriodId = Rxn<dynamic>();
  var selectedBatasInput = '3'.obs; // Default 3 days
  var selectedTipeWaktu = 'reguler'.obs; // Default to reguler

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    try {
      isLoading.value = true;
      
      // Fetch all periods
      final pResp = await supabase.from('master_periode').select().order('nama_periode');
      periods.assignAll(List<Map<String, dynamic>>.from(pResp));

      // Find active period
      final active = periods.firstWhereOrNull((p) => p['is_active'] == true);
      if (active != null) {
        selectedPeriodId.value = active['id'];
      }

      // Fetch Batas Input from master_pengaturan (if exists)
      try {
        final sResp = await supabase
            .from('master_pengaturan')
            .select()
            .eq('key', 'batas_input_jurnal')
            .maybeSingle();
        
        if (sResp != null) {
          selectedBatasInput.value = sResp['value'];
        }

        // Fetch Tipe Waktu
        final tResp = await supabase
            .from('master_pengaturan')
            .select()
            .eq('key', 'tipe_waktu_global')
            .maybeSingle();
        
        if (tResp != null) {
          selectedTipeWaktu.value = tResp['value'];
        }
      } catch (e) {
        debugPrint('Tabel master_pengaturan belum ada atau error: $e');
      }

    } catch (e) {
      debugPrint('Error fetchInitialData: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveSettings() async {
    if (selectedPeriodId.value == null) return;

    try {
      isLoading.value = true;

      // 1. Update Active Period logic:
      // Set ALL to is_active = false first
      await supabase
          .from('master_periode')
          .update({'is_active': false})
          .neq('id', -1); // Dummy filter to allow update all

      // Set the selected one to active
      await supabase
          .from('master_periode')
          .update({'is_active': true})
          .eq('id', selectedPeriodId.value);

      // 2. Update Batas Input:
      try {
        await supabase.from('master_pengaturan').upsert({
          'key': 'batas_input_jurnal',
          'value': selectedBatasInput.value,
        }, onConflict: 'key');

        await supabase.from('master_pengaturan').upsert({
          'key': 'tipe_waktu_global',
          'value': selectedTipeWaktu.value,
        }, onConflict: 'key');

      } catch (e) {
        debugPrint('Gagal simpan pengaturan global: $e');
      }

      // 3. Refresh global schedule controller to pick up the new active period
      if (Get.isRegistered<JadwalAdminController>()) {
        Get.find<JadwalAdminController>().fetchInitialData();
      }

      Get.snackbar(
        'Berhasil', 
        'Pengaturan berhasil disimpan dan diterapkan secara global.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM
      );
    } catch (e) {
      Get.snackbar(
        'Gagal', 
        'Terjadi kesalahan: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM
      );
    } finally {
      isLoading.value = false;
    }
  }
}
