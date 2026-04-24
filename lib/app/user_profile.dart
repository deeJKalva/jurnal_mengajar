import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'color.dart';
import 'controllers/auth_controller.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final AuthController authController = Get.find<AuthController>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  
  bool _isEditing = false;
  XFile? _imageFile;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final p = authController.userProfile;
    _nameController.text = p['nama_lengkap'] ?? '';
    _phoneController.text = p['no_telp'] ?? '';
    _addressController.text = p['alamat'] ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      if (_isEditing) {
        final p = authController.userProfile;
        _nameController.text = p['nama_lengkap'] ?? '';
        _phoneController.text = p['no_telp'] ?? '';
        _addressController.text = p['alamat'] ?? '';
        _imageFile = null;
      }
      _isEditing = !_isEditing;
    });
  }

  Future<void> _getImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile;
      });
    }
  }

  Future<void> _saveProfile() async {
    await authController.updateProfile(
      namaLengkap: _nameController.text,
      noTelp: _phoneController.text,
      alamat: _addressController.text,
      imageFile: _imageFile,
    );
    setState(() {
      _isEditing = false;
      _imageFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = authController.userProfile;
      final bool isLoading = authController.isLoading.value;
      final String role = (profile['role']?.toString() ?? 'User').toUpperCase();
      final bool isAdmin = role != 'GURU';
      final String displayRole = !isAdmin ? 'Guru Pengajar' : 'Administrator';

      // Role-based Color Scheme
      final Color accentColor = isAdmin ? MainColor.secondaryColor : MainColor.thirdColor;
      final Color cardBg = isAdmin ? Colors.white : MainColor.primaryColor.withValues(alpha: 0.4);
      final Color textPrimary = isAdmin ? Colors.black87 : Colors.white;
      final Color textSecondary = isAdmin ? Colors.black54 : Colors.white70;
      final Color dividerColor = isAdmin ? Colors.grey[200]! : Colors.white.withValues(alpha: 0.1);

      return Scaffold(
        backgroundColor: isAdmin ? Colors.grey[100] : MainColor.secondaryColor,
        appBar: AppBar(
          title: const Text('Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: !isAdmin 
                  ? LinearGradient(
                      colors: [MainColor.primaryColor, MainColor.secondaryColor],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              color: isAdmin ? MainColor.secondaryColor : null,
            ),
          ),
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          actions: [
            IconButton(
              icon: Icon(_isEditing ? Icons.close : Icons.edit, color: Colors.white),
              onPressed: _toggleEdit,
            ),
          ],
        ),
        body: Column(
          children: [
            // Top Section (Blue Header)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 40),
              decoration: BoxDecoration(
                gradient: !isAdmin 
                    ? LinearGradient(
                        colors: [MainColor.primaryColor, MainColor.secondaryColor],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : null,
                color: isAdmin ? MainColor.secondaryColor : null,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 70,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: _imageFile != null
                              ? (kIsWeb ? NetworkImage(_imageFile!.path) : FileImage(File(_imageFile!.path)) as ImageProvider)
                              : (profile['foto_url'] != null && profile['foto_url'] != ''
                                  ? NetworkImage(profile['foto_url'])
                                  : null),
                          child: (_imageFile == null && (profile['foto_url'] == null || profile['foto_url'] == ''))
                              ? Icon(Icons.person, size: 70, color: accentColor)
                              : null,
                        ),
                      ),
                      if (_isEditing)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _getImage,
                            child: CircleAvatar(
                              backgroundColor: isAdmin ? MainColor.thirdColor : MainColor.fourthColor,
                              radius: 20,
                              child: Icon(Icons.camera_alt, color: isAdmin ? Colors.white : MainColor.primaryColor, size: 18),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    profile['nama_lengkap'] ?? '-',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    displayRole,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: isAdmin ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      )
                    ] : null,
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          icon: Icons.location_on,
                          label: 'Alamat',
                          controller: _addressController,
                          isEditing: _isEditing,
                          value: profile['alamat'] ?? '-',
                          textColor: textPrimary,
                          labelColor: textSecondary,
                          accentColor: accentColor,
                          dividerColor: dividerColor,
                        ),
                        const SizedBox(height: 24),
                        _buildInfoRow(
                          icon: Icons.phone,
                          label: 'No Telp',
                          controller: _phoneController,
                          isEditing: _isEditing,
                          value: profile['no_telp'] ?? '-',
                          textColor: textPrimary,
                          labelColor: textSecondary,
                          accentColor: accentColor,
                          dividerColor: dividerColor,
                        ),
                        const SizedBox(height: 24),
                        _buildInfoRow(
                          icon: Icons.email,
                          label: 'Email',
                          value: profile['email'] ?? authController.currentUser?.email ?? '-',
                          isEditing: false,
                          textColor: textPrimary,
                          labelColor: textSecondary,
                          accentColor: accentColor,
                          dividerColor: dividerColor,
                        ),
                        
                        const SizedBox(height: 48),
                        
                        // Action Button
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : (_isEditing ? _saveProfile : _toggleEdit),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 4,
                              shadowColor: accentColor.withValues(alpha: 0.4),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text(
                                    _isEditing ? 'Simpan Perubahan' : 'Edit Profile',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    String? value,
    TextEditingController? controller,
    required bool isEditing,
    required Color textColor,
    required Color labelColor,
    required Color accentColor,
    required Color dividerColor,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: accentColor.withValues(alpha: 0.8), size: 26),
            const SizedBox(width: 24),
            Expanded(
              child: isEditing && controller != null
                  ? TextField(
                      controller: controller,
                      style: TextStyle(fontSize: 16, color: textColor),
                      decoration: InputDecoration(
                        labelText: label,
                        labelStyle: TextStyle(color: labelColor),
                        isDense: true,
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: dividerColor)),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: accentColor)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            color: labelColor,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          value ?? '-',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Divider(height: 1, thickness: 1, color: dividerColor),
      ],
    );
  }
}
