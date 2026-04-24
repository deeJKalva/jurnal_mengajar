import 'dart:io';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthController extends GetxController {
  final supabase = Supabase.instance.client;

  final RxMap userProfile = {}.obs;
  final RxBool isLoading = false.obs;

  User? get currentUser => supabase.auth.currentUser;

  bool get isProfileComplete {
    if (userProfile.isEmpty) return false;
    // A profile is complete if it has essential fields filled
    // Checking jabatan as the main indicator of completed onboarding
    return userProfile['jabatan'] != null && 
           userProfile['jabatan'].toString().trim().isNotEmpty;
  }
  
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: '424923226694-1gihvbgufhq7sltukivuvr0vo07ecqb8.apps.googleusercontent.com',
  );

  @override
  void onInit() {
    super.onInit();
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    supabase.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      if (session != null) {
        await _saveSession(session);
        await fetchUserProfile(session.user.id);
      } else {
        await _clearSession();
        userProfile.clear();
      }
    });
  }

  Future<void> _saveSession(Session session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', session.accessToken);
    await prefs.setString('user_id', session.user.id);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('user_id');
  }

  Future<bool> checkSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token != null) {
        // Supabase will automatically try to recover session if it's not expired
        final session = supabase.auth.currentSession;
        if (session != null) {
          await fetchUserProfile(session.user.id);
          return true;
        }
      }
    } catch (e) {
      debugPrint("Error checking session: $e");
    }
    return false;
  }

  Future<void> fetchUserProfile(String userId) async {
    try {
      final profile = await supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (profile != null) {
        userProfile.assignAll(profile);
      }
    } catch (e) {
      debugPrint("Error fetching profile: $e");
    }
  }

  Future<void> updateProfile({
    required String namaLengkap, 
    String? noTelp,
    String? alamat,
    XFile? imageFile
  }) async {
    try {
      isLoading.value = true;
      final user = supabase.auth.currentUser;
      if (user != null) {
        String? imageUrl;
        
        if (imageFile != null) {
          final fileName = '${user.id}_profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
          
          if (kIsWeb) {
            final bytes = await imageFile.readAsBytes();
            await supabase.storage.from('profile_images').uploadBinary(fileName, bytes);
          } else {
            await supabase.storage.from('profile_images').upload(fileName, File(imageFile.path));
          }
          
          imageUrl = supabase.storage.from('profile_images').getPublicUrl(fileName);
        }

        final Map<String, dynamic> updateData = {
          'nama_lengkap': namaLengkap,
        };
        if (noTelp != null) updateData['no_telp'] = noTelp;
        if (alamat != null) updateData['alamat'] = alamat;
        if (imageUrl != null) {
          updateData['foto_url'] = imageUrl;
        }

        await supabase
            .from('profiles')
            .update(updateData)
            .eq('id', user.id);
        
        await fetchUserProfile(user.id);
        
        Get.snackbar(
          "Berhasil",
          "Profil berhasil diperbarui",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Gagal",
        "Terjadi kesalahan saat memperbarui profil: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await fetchUserProfile(response.user!.id);

        Get.snackbar(
          "Berhasil",
          "Login successful",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        if (userProfile.isNotEmpty) {
          String role = userProfile['role'] ?? 'guru';
          if (role == 'admin') {
            Get.offAllNamed('/dashboard_admin');
          } else {
            Get.offAllNamed('/dashboard_guru');
          }
        } else {
          Get.offAllNamed('/dashboard_guru');
        }
      }
    } on AuthException catch (e) {
      Get.snackbar(
        "Gagal",
        e.message,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      isLoading.value = true;
      
      // Native Google Sign In
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        isLoading.value = false;
        return; // User canceled
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw 'Gagal mendapatkan ID Token dari Google';
      }

      final response = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      final user = response.user;
      if (user != null) {
        // Authenticated! Now check if profile exists
        final profile = await supabase
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();

        userProfile.assignAll(profile ?? {});
        
        if (isProfileComplete) {
          // Profile exists and is complete, direct to dashboard
          String role = userProfile['role'] ?? 'guru';
          if (role == 'admin') {
            Get.offAllNamed('/dashboard_admin');
          } else {
            Get.offAllNamed('/dashboard_guru');
          }
        } else {
          // NEW USER or INCOMPLETE PROFILE: Go to complete profile
          Get.offAllNamed('/complete_profile', arguments: {
            'uid': user.id,
            'email': user.email,
            'name': googleUser.displayName,
          });
        }
      }
    } catch (e) {
      debugPrint('Google Sign In Error: $e');
      Get.snackbar(
        "Gagal",
        "Terjadi kesalahan saat Login Google: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> completeGoogleProfile({
    required String userId,
    required String email,
    required String namaLengkap,
    required String jabatan,
    required String alamat,
    required String noTelp,
    XFile? imageFile,
  }) async {
    try {
      isLoading.value = true;

      // 1. Upload Image if exists
      String? imageUrl;
      if (imageFile != null) {
        final fileName = '${userId}_google_profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
        if (kIsWeb) {
          final bytes = await imageFile.readAsBytes();
          await supabase.storage.from('profile_images').uploadBinary(fileName, bytes);
        } else {
          await supabase.storage.from('profile_images').upload(fileName, File(imageFile.path));
        }
        imageUrl = supabase.storage.from('profile_images').getPublicUrl(fileName);
      }

      // 2. Upsert into profiles (Role Guru locked as requested)
      // Using upsert in case a trigger already created a skeleton profile
      final profileData = {
        'id': userId,
        'email': email,
        'nama_lengkap': namaLengkap,
        'jabatan': jabatan,
        'alamat': alamat,
        'no_telp': noTelp,
        'role': 'guru', // Locked
        'foto_url': imageUrl,
      };

      await supabase.from('profiles').upsert(profileData);
      
      // 3. Fetch and Go
      await fetchUserProfile(userId);
      Get.offAllNamed('/dashboard_guru');

      Get.snackbar(
        "Berhasil",
        "Profil Anda telah dilengkapi. Selamat datang!",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Complete Profile Error: $e');
      Get.snackbar(
        "Gagal",
        "Gagal menyimpan profil: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> register({
    required String email,
    required String password,
    required String namaLengkap,
    required String role,
    required String jabatan,
    required String alamat,
    required String noTelp,
    XFile? imageFile,
  }) async {
    try {
      isLoading.value = true;

      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'nama_lengkap': namaLengkap,
          'jabatan': jabatan,
          'alamat': alamat,
          'no_telp': noTelp,
          'role': role.toLowerCase(),
        },
      );

      final user = response.user;
      final session = response.session;

      if (user != null) {
        if (session != null) await _saveSession(session);
        // --- MANDATORY: Persist directly to profiles table ---
        try {
          await supabase.from('profiles').upsert({
            'id': user.id,
            'email': email,
            'nama_lengkap': namaLengkap,
            'jabatan': jabatan,
            'role': role.toLowerCase(),
            'alamat': alamat,
            'no_telp': noTelp,
          });
        } catch (dbError) {
          debugPrint('Error manual upsert profile: $dbError');
        }

        // Upload file fotonya
        try {
          if (imageFile != null && response.session != null) {
            String imageUrl;
            final fileName =
                '${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';

            // Web safe upload (menggunakan binary data) karena path tidak tersedia langsung di Chrome
            if (kIsWeb) {
              final bytes = await imageFile.readAsBytes();
              await supabase.storage
                  .from('profile_images')
                  .uploadBinary(fileName, bytes);
            } else {
              await supabase.storage
                  .from('profile_images')
                  .upload(fileName, File(imageFile.path));
            }

            imageUrl = supabase.storage
                .from('profile_images')
                .getPublicUrl(fileName);

            // Update info public
            await supabase
                .from('profiles')
                .update({'foto_url': imageUrl})
                .eq('id', user.id);
          }
        } catch (storageError) {
          debugPrint(
            'Info: Gagal upload foto. Mungkin akun butuh konfirmasi dulu. $storageError',
          );
        }

        Get.snackbar(
          "Berhasil",
          "Akun berhasil didaftarkan, cek email untuk memverifikasi akun.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
        Get.offAllNamed('/login');
      }
    } on AuthException catch (e) {
      Get.snackbar(
        "Gagal",
        e.message,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
