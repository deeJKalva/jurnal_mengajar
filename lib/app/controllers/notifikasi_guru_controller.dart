import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_controller.dart';

class NotifikasiGuruController extends GetxController {
  final supabase = Supabase.instance.client;
  final AuthController authController = Get.find<AuthController>();

  var notifikasi = <Map<String, dynamic>>[].obs;
  var unreadCount = 0.obs;
  var isLoading = false.obs;

  RealtimeChannel? _subscription;

  @override
  void onInit() {
    super.onInit();
    fetchNotifikasi();
    _setupRealtime();
  }

  @override
  void onClose() {
    _subscription?.unsubscribe();
    super.onClose();
  }

  void _setupRealtime() {
    final userId = authController.userProfile['id'];
    if (userId == null) return;

    _subscription = supabase
        .channel('public:notifikasi')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'notifikasi',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'guru_id',
            value: userId,
          ),
          callback: (payload) {
            final newRecord = payload.newRecord;
            if (payload.eventType == PostgresChangeEvent.insert) {
              notifikasi.insert(0, newRecord);
              _updateUnreadCount();

              // Only trigger Snackbar if this was an insert (not an update)
              Get.snackbar(
                newRecord['judul'] ?? 'Notifikasi Baru',
                newRecord['pesan'] ?? 'Ada pembaruan!',
                backgroundColor: Colors.white,
                colorText: Colors.black87,
                margin: const EdgeInsets.all(16),
                icon: const Icon(Icons.notifications_active, color: Colors.blue),
                snackPosition: SnackPosition.TOP,
                duration: const Duration(seconds: 4),
              );
            } else if (payload.eventType == PostgresChangeEvent.update) {
              final idx = notifikasi.indexWhere((n) => n['id'] == newRecord['id']);
              if (idx != -1) {
                notifikasi[idx] = newRecord;
                _updateUnreadCount();
              }
            } else if (payload.eventType == PostgresChangeEvent.delete) {
              final oldRecord = payload.oldRecord;
              notifikasi.removeWhere((n) => n['id'] == oldRecord['id']);
              _updateUnreadCount();
            }
          },
        )
        .subscribe();
  }

  Future<void> fetchNotifikasi() async {
    final userId = authController.userProfile['id'];
    if (userId == null) return;

    try {
      isLoading.value = true;
      final response = await supabase
          .from('notifikasi')
          .select()
          .eq('guru_id', userId)
          .order('created_at', ascending: false);
      
      notifikasi.assignAll(response.map((e) => Map<String, dynamic>.from(e)).toList());
      _updateUnreadCount();
    } catch (e) {
      debugPrint('Error fetching notifications (table might not exist yet): $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _updateUnreadCount() {
    unreadCount.value = notifikasi.where((n) => n['is_read'] != true).length;
  }

  Future<void> markAsRead(String notifId) async {
    try {
      await supabase.from('notifikasi').update({'is_read': true}).eq('id', notifId);
      final idx = notifikasi.indexWhere((n) => n['id'] == notifId);
      if (idx != -1) {
        notifikasi[idx]['is_read'] = true;
        notifikasi.refresh();
        _updateUnreadCount();
      }
    } catch (e) {
      debugPrint('Error marking notif as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    final userId = authController.userProfile['id'];
    if (userId == null) return;

    try {
      await supabase.from('notifikasi').update({'is_read': true}).eq('guru_id', userId).eq('is_read', false);
      for (var n in notifikasi) {
        n['is_read'] = true;
      }
      notifikasi.refresh();
      _updateUnreadCount();
    } catch (e) {
      debugPrint('Error marking all read: $e');
    }
  }
}
