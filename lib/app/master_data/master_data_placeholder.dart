import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';

class MasterDataPlaceholder extends StatelessWidget {
  final String title;
  const MasterDataPlaceholder({super.key, required this.title});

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
            Icon(Icons.construction, size: 100, color: MainColor.thirdColor),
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
              child: const Text("Back", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}
