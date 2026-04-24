import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'color.dart';
import 'controllers/notifikasi_guru_controller.dart';

class NotifikasiGuruScreen extends StatelessWidget {
  const NotifikasiGuruScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Use find since the controller is already registered in DashboardGuru
    final NotifikasiGuruController controller =
        Get.find<NotifikasiGuruController>();

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.secondaryColor,
        elevation: 0,
        title: const Text(
          'Kotak Notifikasi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          Obx(() {
            if (controller.unreadCount.value == 0) {
              return const SizedBox.shrink();
            }
            return TextButton.icon(
              onPressed: () => controller.markAllAsRead(),
              icon: const Icon(Icons.done_all, color: Colors.white70, size: 18),
              label: const Text(
                'Baca Semua',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            );
          }),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.notifikasi.isEmpty) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.white));
        }

        if (controller.notifikasi.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_off_outlined,
                    size: 80, color: Colors.white.withValues(alpha: 0.2)),
                const SizedBox(height: 16),
                const Text(
                  'Belum ada notifikasi',
                  style: TextStyle(color: Colors.white54, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchNotifikasi,
          color: MainColor.thirdColor,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.notifikasi.length,
            separatorBuilder: (context, i) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final notif = controller.notifikasi[index];
              final bool isRead = notif['is_read'] == true;
              final String judul = notif['judul'] ?? 'Notifikasi';
              final String pesan = notif['pesan'] ?? '';
              final String? createdAt = notif['created_at'];
              String timeStr = '';
              if (createdAt != null) {
                try {
                  final dt = DateTime.parse(createdAt).toLocal();
                  timeStr =
                      DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(dt);
                } catch (_) {}
              }

              return GestureDetector(
                onTap: () {
                  if (!isRead) {
                    controller.markAsRead(notif['id']);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    color: isRead
                        ? Colors.white.withValues(alpha: 0.04)
                        : Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isRead
                          ? Colors.white10
                          : MainColor.thirdColor.withValues(alpha: 0.4),
                      width: isRead ? 1 : 1.5,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isRead
                                ? Colors.white.withValues(alpha: 0.06)
                                : Colors.redAccent.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isRead
                                ? Icons.notifications_outlined
                                : Icons.notifications_active,
                            color: isRead ? Colors.white38 : Colors.redAccent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      judul,
                                      style: TextStyle(
                                        color: isRead
                                            ? Colors.white60
                                            : Colors.white,
                                        fontWeight: isRead
                                            ? FontWeight.normal
                                            : FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  if (!isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.only(left: 8),
                                      decoration: const BoxDecoration(
                                        color: Colors.redAccent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                pesan,
                                style: TextStyle(
                                  color:
                                      isRead ? Colors.white38 : Colors.white70,
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                              if (timeStr.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  timeStr,
                                  style: TextStyle(
                                    color:
                                        Colors.white.withValues(alpha: 0.25),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
