import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'color.dart';
import 'controllers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Setup the animation controller for the bounce effect
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _animation = CurvedAnimation(parent: _controller, curve: Curves.bounceOut);

    _controller.forward();

    // Delay 3 seconds then navigate
    Future.delayed(const Duration(seconds: 3), () async {
      try {
        debugPrint("Splash: Checking session...");
        final AuthController authController = Get.find<AuthController>();
        bool isLoggedIn = await authController.checkSession();
        
        debugPrint("Splash: Logged in: $isLoggedIn");
        if (isLoggedIn) {
          if (authController.isProfileComplete) {
            String role = authController.userProfile['role'] ?? 'guru';
            debugPrint("Splash: Profile complete. Role: $role");
            if (role == 'admin') {
              Get.offAllNamed('/dashboard_admin');
            } else {
              Get.offAllNamed('/dashboard_guru');
            }
          } else {
            debugPrint("Splash: Profile incomplete. Navigating to complete_profile");
            final user = authController.supabase.auth.currentUser;
            Get.offAllNamed('/complete_profile', arguments: {
              'uid': user?.id,
              'email': user?.email,
              'name': user?.userMetadata?['full_name'],
            });
          }
        } else {
          debugPrint("Splash: Navigating to login");
          Get.offAllNamed('/login');
        }
      } catch (e) {
        debugPrint("Splash: Error in navigation: $e");
        Get.offAllNamed('/login'); // Fallback
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _animation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Image.asset(
                  'assets/image/LogoJr.png',
                  width: MediaQuery.of(context).size.width * 0.7, // Responsive width
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.school,
                      size: 150,
                      color: MainColor.primaryColor,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
