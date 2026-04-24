import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class JamPelajaranController extends GetxController {
  final supabase = Supabase.instance.client;
  
  var isLoading = false.obs;
  var allJam = <Map<String, dynamic>>[].obs;
  var filteredJam = <Map<String, dynamic>>[].obs;
  
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchJam();
  }

  Future<void> fetchJam() async {
    try {
      isLoading.value = true;
      final List<Map<String, dynamic>> response = await supabase
          .from('master_jam')
          .select()
          .order('jam_ke', ascending: true);
      
      allJam.assignAll(response);
      filterJam(searchController.text);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat data jam pelajaran: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  void filterJam(String query) {
    if (query.isEmpty) {
      filteredJam.assignAll(allJam);
    } else {
      filteredJam.assignAll(allJam.where((jam) {
        final jamKe = jam['jam_ke'].toString().toLowerCase();
        final reguler = (jam['waktu_reguler'] ?? '').toString().toLowerCase();
        final puasa = (jam['waktu_puasa'] ?? '').toString().toLowerCase();
        final q = query.toLowerCase();
        return jamKe.contains(q) || reguler.contains(q) || puasa.contains(q);
      }));
    }
  }

  Future<void> createJam(int jamKe, String reguler, String puasa) async {
    try {
      isLoading.value = true;
      await supabase.from('master_jam').insert({
        'jam_ke': jamKe,
        'waktu_reguler': reguler,
        'waktu_puasa': puasa,
      });
      await fetchJam();
      Get.back();
      Get.snackbar('Berhasil', 'Jam pelajaran baru berhasil ditambahkan',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan jam pelajaran: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateJam(int id, int jamKe, String reguler, String puasa) async {
    try {
      isLoading.value = true;
      await supabase.from('master_jam').update({
        'jam_ke': jamKe,
        'waktu_reguler': reguler,
        'waktu_puasa': puasa,
      }).eq('id', id);
      await fetchJam();
      Get.back();
      Get.snackbar('Berhasil', 'Jam pelajaran berhasil diperbarui',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memperbarui jam pelajaran: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteJam(int id) async {
    try {
      isLoading.value = true;
      await supabase.from('master_jam').delete().eq('id', id);
      await fetchJam();
      Get.back();
      Get.snackbar('Berhasil', 'Jam pelajaran berhasil dihapus',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus jam pelajaran: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
