import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'color.dart';
import 'controllers/auth_controller.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final AuthController authController = Get.find<AuthController>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController jabatanController = TextEditingController();
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController noTelpController = TextEditingController();

  XFile? _imageFile;
  final picker = ImagePicker();
  
  late String userId;
  late String email;

  @override
  void initState() {
    super.initState();
    // Get data passed from Google Login or from Supabase Session
    final args = Get.arguments ?? {};
    final currentUser = authController.supabase.auth.currentUser;

    userId = args['uid'] ?? currentUser?.id ?? '';
    email = args['email'] ?? currentUser?.email ?? '';
    nameController.text = args['name'] ?? currentUser?.userMetadata?['full_name'] ?? '';
  }

  Future getImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      if (pickedFile != null) {
        _imageFile = pickedFile;
      }
    });
  }

  Widget _buildTextField(String hint, TextEditingController controller, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.grey, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainColor.secondaryColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Logo
                    Center(
                      child: Image.asset(
                        'assets/image/LogoJr.png',
                        height: 80, // Increased size since it's now the only element
                        errorBuilder: (context, error, stackTrace) => 
                          Icon(Icons.school, size: 60, color: MainColor.secondaryColor),
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    const Text(
                      'Lengkapi Profil Anda',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Isi data berikut untuk melanjutkan',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Profile Image Selector
                    GestureDetector(
                      onTap: getImage,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.grey.shade200, width: 2),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: 120,
                                height: 120,
                                color: Colors.grey.shade50,
                                child: _imageFile != null
                                    ? (kIsWeb
                                        ? Image.network(_imageFile!.path, fit: BoxFit.cover)
                                        : Image.file(File(_imageFile!.path), fit: BoxFit.cover))
                                    : const Icon(Icons.person, size: 60, color: Colors.grey),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: 150,
                      child: ElevatedButton(
                        onPressed: getImage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEEDCC6),
                          foregroundColor: Colors.black87,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Ambil Foto', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    
                    const SizedBox(height: 32),

                    // Form Fields
                    _buildTextField("Nama Lengkap", nameController, Icons.person_outline),
                    _buildTextField("Jabatan", jabatanController, Icons.work_outline),
                    _buildTextField("Alamat", alamatController, Icons.location_on_outlined),
                    _buildTextField("No Telp", noTelpController, Icons.phone_outlined),

                    const SizedBox(height: 32),

                    // Save Button
                    Obx(() => SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: authController.isLoading.value 
                          ? null 
                          : () => authController.completeGoogleProfile(
                              userId: userId,
                              email: email,
                              namaLengkap: nameController.text,
                              jabatan: jabatanController.text,
                              alamat: alamatController.text,
                              noTelp: noTelpController.text,
                              imageFile: _imageFile,
                            ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3F63B4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: authController.isLoading.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Simpan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
