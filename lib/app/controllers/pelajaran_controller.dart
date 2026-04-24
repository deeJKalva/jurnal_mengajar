import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PelajaranController extends GetxController {
  final supabase = Supabase.instance.client;
  
  var isLoading = false.obs;
  var allPelajaran = <Map<String, dynamic>>[].obs;
  var filteredPelajaran = <Map<String, dynamic>>[].obs;
  
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchPelajaran();
  }

  Future<void> fetchPelajaran() async {
    try {
      isLoading.value = true;
      final List<Map<String, dynamic>> response = await supabase
          .from('master_mata_pelajaran')
          .select()
          .order('id', ascending: false);
      
      allPelajaran.assignAll(response);
      filterPelajaran(searchController.text);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat data pelajaran: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  void filterPelajaran(String query) {
    if (query.isEmpty) {
      filteredPelajaran.assignAll(allPelajaran);
    } else {
      filteredPelajaran.assignAll(allPelajaran.where((p) =>
          p['nama_mata_pelajaran']
              .toString()
              .toLowerCase()
              .contains(query.toLowerCase())));
    }
  }

  Future<void> createPelajaran(String nama, bool isActive) async {
    try {
      isLoading.value = true;
      await supabase.from('master_mata_pelajaran').insert({
        'nama_mata_pelajaran': nama,
        'is_active': isActive,
      });
      await fetchPelajaran();
      Get.back();
      Get.snackbar('Berhasil', 'Pelajaran baru berhasil ditambahkan',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan pelajaran: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updatePelajaran(int id, String nama, bool isActive) async {
    try {
      isLoading.value = true;
      await supabase.from('master_mata_pelajaran').update({
        'nama_mata_pelajaran': nama,
        'is_active': isActive,
      }).eq('id', id);
      await fetchPelajaran();
      Get.back();
      Get.snackbar('Berhasil', 'Pelajaran berhasil diperbarui',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memperbarui pelajaran: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deletePelajaran(int id) async {
    try {
      isLoading.value = true;
      await supabase.from('master_mata_pelajaran').delete().eq('id', id);
      await fetchPelajaran();
      Get.back();
      Get.snackbar('Berhasil', 'Pelajaran berhasil dihapus',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus pelajaran: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
