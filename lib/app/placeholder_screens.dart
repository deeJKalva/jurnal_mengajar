import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'color.dart';

class GeneralPlaceholderScreen extends StatelessWidget {
  final String title;
  const GeneralPlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: MainColor.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.build_circle, size: 100, color: MainColor.thirdColor),
            const SizedBox(height: 20),
            Text(
              "$title Screen",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: MainColor.primaryColor,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Under Development",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: MainColor.secondaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              child: const Text("Kembali", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}





class TentangAplikasiScreen extends StatelessWidget {
  const TentangAplikasiScreen({super.key});
  @override
  Widget build(BuildContext context) => const GeneralPlaceholderScreen(title: 'Tentang Aplikasi');
}

class ApprovalAdminScreen extends StatelessWidget {
  const ApprovalAdminScreen({super.key});
  @override
  Widget build(BuildContext context) => const GeneralPlaceholderScreen(title: 'Approval');
}

class JadwalGuruPlaceholder extends StatelessWidget {
  const JadwalGuruPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => const GeneralPlaceholderScreen(title: 'Jadwal Mengajar');
}

class JurnalGuruPlaceholder extends StatelessWidget {
  const JurnalGuruPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => const GeneralPlaceholderScreen(title: 'Jurnal Mengajar');
}
