import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class JurnalGuruDetailController extends GetxController {
  final supabase = Supabase.instance.client;

  Future<Map<String, List<Map<String, dynamic>>>> getPresensiDetail(int journalId) async {
    try {
      final List<dynamic> response = await supabase
          .from('presensi_siswa')
          .select('''
            status,
            keterangan,
            master_siswa ( id, nama_siswa, nisn )
          ''')
          .eq('jurnal_id', journalId);

      Map<String, List<Map<String, dynamic>>> grouped = {
        'H': [],
        'S': [],
        'I': [],
        'A': []
      };

      for (var item in response) {
        final rawStatus = item['status'].toString().toUpperCase();
        String statusKey = 'H';
        if (rawStatus == 'SAKIT' || rawStatus == 'S') statusKey = 'S';
        if (rawStatus == 'IZIN' || rawStatus == 'I') statusKey = 'I';
        if (rawStatus == 'ALPHA' || rawStatus == 'A' || rawStatus == 'ALFA') statusKey = 'A';
        
        if (item['master_siswa'] != null) {
          final studentData = Map<String, dynamic>.from(item['master_siswa']);
          studentData['keterangan'] = item['keterangan'];
          grouped[statusKey]?.add(studentData);
        }
      }

      return grouped;
    } catch (e) {
      debugPrint('Error fetching presensi details: $e');
      return {'H': [], 'S': [], 'I': [], 'A': []};
    }
  }
}
