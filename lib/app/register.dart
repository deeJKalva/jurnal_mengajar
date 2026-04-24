import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'color.dart';
import 'controllers/auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthController authController = Get.find<AuthController>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController jabatanController = TextEditingController();
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController noTelpController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  String _selectedRole = 'Guru';
  final List<String> _roles = ['Guru', 'Admin'];

  bool _obscureText = true;
  bool _obscureTextConfirm = true;
  XFile? _imageFile;
  final picker = ImagePicker();

  Future getImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      if (pickedFile != null) {
        _imageFile = pickedFile;
      }
    });
  }

  Widget _buildTextField(
    String hint,
    TextEditingController controller, {
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    nameController.addListener(_updateState);
    emailController.addListener(_updateState);
    passwordController.addListener(_updateState);
  }

  @override
  void dispose() {
    nameController.removeListener(_updateState);
    emailController.removeListener(_updateState);
    passwordController.removeListener(_updateState);
    nameController.dispose();
    jabatanController.dispose();
    alamatController.dispose();
    noTelpController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _updateState() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainColor.thirdColor,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo
                  Image.asset(
                    'assets/image/LogoJr.png',
                    height: 80,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.school,
                        size: 80,
                        color: MainColor.primaryColor,
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Profile Image
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: getImage,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey[300],
                        backgroundImage: _imageFile != null
                            ? (kIsWeb
                                  ? NetworkImage(_imageFile!.path)
                                  : FileImage(File(_imageFile!.path))
                                        as ImageProvider)
                            : null,
                        child: _imageFile == null
                            ? Icon(
                                Icons.person,
                                size: 50,
                                color: Colors.grey[600],
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: getImage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[100],
                      foregroundColor: Colors.black,
                      elevation: 0,
                    ),
                    child: const Text('Upload Foto'),
                  ),
                  const SizedBox(height: 30),

                  _buildTextField("Nama Lengkap", nameController),
                  
                  // Role Dropdown
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedRole,
                        isExpanded: true,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                        items: _roles.map((String role) {
                          return DropdownMenuItem<String>(
                            value: role,
                            child: Text(role),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedRole = newValue;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  
                  _buildTextField("Jabatan", jabatanController),
                  _buildTextField("Alamat", alamatController),
                  _buildTextField("No Telp", noTelpController),
                  _buildTextField("Email", emailController),

                  _buildTextField(
                    "Password",
                    passwordController,
                    obscureText: _obscureText,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility : Icons.visibility_off,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                      },
                    ),
                  ),

                  _buildTextField(
                    "Konfirmasi Password",
                    confirmPasswordController,
                    obscureText: _obscureTextConfirm,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureTextConfirm
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureTextConfirm = !_obscureTextConfirm;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                  // Register Button
                  Obx(() {
                    bool isValid = emailController.text.isNotEmpty && 
                                  passwordController.text.isNotEmpty && 
                                  nameController.text.isNotEmpty;
                    bool isLoading = authController.isLoading.value;

                    return SizedBox(
                      width: double.infinity,
                      child: Opacity(
                        opacity: isLoading ? 0.25 : 1.0,
                        child: ElevatedButton(
                          onPressed: (isValid && !isLoading)
                              ? () {
                                  if (passwordController.text != confirmPasswordController.text) {
                                    Get.snackbar(
                                      "Error",
                                      "Password dan Konfirmasi Password tidak sama",
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }
                                  authController.register(
                                    email: emailController.text,
                                    password: passwordController.text,
                                    namaLengkap: nameController.text,
                                    role: _selectedRole,
                                    jabatan: jabatanController.text,
                                    alamat: alamatController.text,
                                    noTelp: noTelpController.text,
                                    imageFile: _imageFile,
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MainColor.secondaryColor,
                            disabledBackgroundColor: MainColor.secondaryColor.withValues(alpha: 0.5),
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            elevation: isValid ? 8 : 0, // "Menggunung" vs "Flat"
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  "Buat Akun",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 30),

                  // Login Text
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        Get.offAllNamed('/login');
                      },
                      child: RichText(
                        text: TextSpan(
                          text: "Sudah Punya Akun? ",
                          style: const TextStyle(color: Colors.black87),
                          children: [
                            TextSpan(
                              text: "Login Disini",
                              style: TextStyle(
                                color: MainColor.secondaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
