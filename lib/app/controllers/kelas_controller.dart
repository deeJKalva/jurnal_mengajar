import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class KelasController extends GetxController {
  final supabase = Supabase.instance.client;
  
  var isLoading = false.obs;
  var allKelas = <Map<String, dynamic>>[].obs;
  var filteredKelas = <Map<String, dynamic>>[].obs;
  var periods = <Map<String, dynamic>>[].obs;
  
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    await fetchPeriods();
    await fetchKelas();
  }

  Future<void> fetchPeriods() async {
    try {
      final List<Map<String, dynamic>> response = await supabase
          .from('master_periode')
          .select()
          .order('id', ascending: false);
      periods.assignAll(response);
    } catch (e) {
      debugPrint('Error fetching periods: $e');
    }
  }

  Future<void> fetchKelas() async {
    try {
      isLoading.value = true;
      
      // Fetch classes with joined period name
      final List<dynamic> response = await supabase
          .from('master_kelas')
          .select('''
            *,
            master_periode (id, nama_periode)
          ''')
          .order('nama_kelas', ascending: true);
      
      List<Map<String, dynamic>> processed = response.map((e) => Map<String, dynamic>.from(e)).toList();
      allKelas.assignAll(processed);
      filterKelas(searchController.text);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat data kelas: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  void filterKelas(String query) {
    if (query.isEmpty) {
      filteredKelas.assignAll(allKelas);
    } else {
      filteredKelas.assignAll(allKelas.where((k) =>
          k['nama_kelas']
              .toString()
              .toLowerCase()
              .contains(query.toLowerCase())));
    }
  }

  Future<void> createKelas(String nama, int periodeId, int jumlahSiswa) async {
    try {
      isLoading.value = true;
      await supabase.from('master_kelas').insert({
        'nama_kelas': nama,
        'periode_id': periodeId,
        'jumlah_siswa': jumlahSiswa,
      });
      await fetchKelas();
      Get.back();
      Get.snackbar('Berhasil', 'Kelas baru berhasil ditambahkan',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan kelas: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateKelas(int id, String nama, int periodeId, int jumlahSiswa) async {
    try {
      isLoading.value = true;
      await supabase.from('master_kelas').update({
        'nama_kelas': nama,
        'periode_id': periodeId,
        'jumlah_siswa': jumlahSiswa,
      }).eq('id', id);
      await fetchKelas();
      Get.back();
      Get.snackbar('Berhasil', 'Kelas berhasil diperbarui',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memperbarui kelas: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteKelas(int id) async {
    try {
      isLoading.value = true;
      await supabase.from('master_kelas').delete().eq('id', id);
      await fetchKelas();
      Get.back();
      Get.snackbar('Berhasil', 'Kelas berhasil dihapus',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus kelas: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
