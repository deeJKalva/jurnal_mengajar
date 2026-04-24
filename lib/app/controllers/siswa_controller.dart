import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SiswaController extends GetxController {
  final supabase = Supabase.instance.client;
  
  var isLoading = false.obs;
  var allSiswa = <Map<String, dynamic>>[].obs;
  var filteredSiswa = <Map<String, dynamic>>[].obs;
  
  // Stats
  var totalActive = 0.obs;
  var totalGraduated = 0.obs;
  var totalTransferredOut = 0.obs;
  var totalTransferredIn = 0.obs;
  var totalAll = 0.obs;

  // Grouping
  var groupedSiswa = <String, List<Map<String, dynamic>>>{}.obs;
  var isAllExpanded = true.obs;
  
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchSiswa();
  }

  void toggleAllExpanded() {
    isAllExpanded.value = !isAllExpanded.value;
    // ExpansionTile in the UI will react to this via a key change or controller
  }

  Future<void> fetchSiswa() async {
    try {
      isLoading.value = true;
      final response = await supabase
          .from('master_siswa')
          .select('''
            *,
            master_kelas (id, nama_kelas)
          ''')
          .order('nama_siswa', ascending: true);
      
      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(response);
      allSiswa.assignAll(data);
      
      _calculateStats(data);
      filterSiswa(searchController.text);
    } catch (e) {
      debugPrint('Error fetching siswa: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _calculateStats(List<Map<String, dynamic>> data) {
    totalAll.value = data.length;
    totalActive.value = data.where((s) => s['status'] == 'Baru').length;
    totalGraduated.value = data.where((s) => s['status'] == 'Lulus').length;
    totalTransferredOut.value = data.where((s) => s['status'] == 'Pindah Keluar').length;
    totalTransferredIn.value = data.where((s) => s['status'] == 'Pindah Masuk').length;
  }

  void filterSiswa(String query) {
    List<Map<String, dynamic>> filtered = [];
    if (query.isEmpty) {
      filtered = allSiswa;
    } else {
      final q = query.toLowerCase();
      filtered = allSiswa.where((siswa) {
        final nama = siswa['nama_siswa'].toString().toLowerCase();
        final nisn = (siswa['nisn'] ?? '').toString().toLowerCase();
        final kelas = (siswa['master_kelas'] != null ? siswa['master_kelas']['nama_kelas'] : '').toString().toLowerCase();
        
        return nama.contains(q) || nisn.contains(q) || kelas.contains(q);
      }).toList();
    }
    
    filteredSiswa.assignAll(filtered);
    _groupSiswa(filtered);
  }

  void _groupSiswa(List<Map<String, dynamic>> list) {
    Map<String, List<Map<String, dynamic>>> groups = {};
    for (var s in list) {
      String firstChar = s['nama_siswa'].toString().substring(0, 1).toUpperCase();
      if (!RegExp(r'[A-Z]').hasMatch(firstChar)) firstChar = '#';
      
      if (!groups.containsKey(firstChar)) {
        groups[firstChar] = [];
      }
      groups[firstChar]!.add(s);
    }
    
    // Sort keys alphabetically
    var sortedKeys = groups.keys.toList()..sort();
    Map<String, List<Map<String, dynamic>>> sortedGroups = {
      for (var k in sortedKeys) k: groups[k]!
    };
    
    groupedSiswa.value = sortedGroups;
  }

  Future<void> createSiswa(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      await supabase.from('master_siswa').insert(data);
      await fetchSiswa();
      Get.back();
      Get.snackbar('Berhasil', 'Siswa baru berhasil ditambahkan',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan siswa: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateSiswa(int id, Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      await supabase.from('master_siswa').update(data).eq('id', id);
      await fetchSiswa();
      Get.back();
      Get.snackbar('Berhasil', 'Data siswa berhasil diperbarui',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memperbarui data siswa: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSiswa(int id) async {
    try {
      isLoading.value = true;
      await supabase.from('master_siswa').delete().eq('id', id);
      await fetchSiswa();
      Get.back();
      Get.snackbar('Berhasil', 'Data siswa berhasil dihapus',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus data siswa: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
