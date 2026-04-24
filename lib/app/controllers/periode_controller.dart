import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PeriodeController extends GetxController {
  final supabase = Supabase.instance.client;
  
  var isLoading = false.obs;
  var allPeriode = <Map<String, dynamic>>[].obs;
  var filteredPeriode = <Map<String, dynamic>>[].obs;
  
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchPeriode();
  }

  Future<void> fetchPeriode() async {
    try {
      isLoading.value = true;
      final List<Map<String, dynamic>> response = await supabase
          .from('master_periode')
          .select()
          .order('id', ascending: false);
      
      allPeriode.assignAll(response);
      filterPeriode(searchController.text);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat data periode: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  void filterPeriode(String query) {
    if (query.isEmpty) {
      filteredPeriode.assignAll(allPeriode);
    } else {
      filteredPeriode.assignAll(allPeriode.where((periode) =>
          periode['nama_periode']
              .toString()
              .toLowerCase()
              .contains(query.toLowerCase())));
    }
  }

  Future<void> createPeriode(String nama, bool isActive) async {
    try {
      isLoading.value = true;
      await supabase.from('master_periode').insert({
        'nama_periode': nama,
        'is_active': isActive,
      });
      await fetchPeriode();
      Get.back();
      Get.snackbar('Berhasil', 'Periode baru berhasil ditambahkan',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan periode: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updatePeriode(int id, String nama, bool isActive) async {
    try {
      isLoading.value = true;
      await supabase.from('master_periode').update({
        'nama_periode': nama,
        'is_active': isActive,
      }).eq('id', id);
      await fetchPeriode();
      Get.back();
      Get.snackbar('Berhasil', 'Periode berhasil diperbarui',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memperbarui periode: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deletePeriode(int id) async {
    try {
      isLoading.value = true;
      await supabase.from('master_periode').delete().eq('id', id);
      await fetchPeriode();
      Get.back();
      Get.snackbar('Berhasil', 'Periode berhasil dihapus',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus periode: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
