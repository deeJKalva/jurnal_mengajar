import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:jurnal_mengajar/app/login.dart';
import 'package:jurnal_mengajar/app/register.dart';
import 'package:jurnal_mengajar/app/dashboard_guru.dart';
import 'package:jurnal_mengajar/app/dashboard_admin.dart';
import 'package:jurnal_mengajar/app/splash.dart';
import 'package:jurnal_mengajar/app/complete_profile_screen.dart';
import 'package:jurnal_mengajar/app/controllers/auth_controller.dart';
import 'package:jurnal_mengajar/app/controllers/admin_dashboard_controller.dart';
import 'package:jurnal_mengajar/app/controllers/pengaturan_controller.dart';
import 'package:jurnal_mengajar/app/master_data/periode_screen.dart';
import 'package:jurnal_mengajar/app/master_data/pelajaran_screen.dart';
import 'package:jurnal_mengajar/app/master_data/jam_pelajaran_screen.dart';
import 'package:jurnal_mengajar/app/master_data/kelas_screen.dart';
import 'package:jurnal_mengajar/app/master_data/guru_screen.dart';
import 'package:jurnal_mengajar/app/master_data/siswa_screen.dart';
import 'package:jurnal_mengajar/app/jurnal_admin_list.dart';
import 'package:jurnal_mengajar/app/jadwal_admin_list.dart';
import 'package:jurnal_mengajar/app/placeholder_screens.dart';
import 'package:jurnal_mengajar/app/user_profile.dart';
import 'package:jurnal_mengajar/app/about_screen.dart';
import 'package:jurnal_mengajar/app/pengaturan_screen.dart';
import 'package:jurnal_mengajar/app/notifikasi_guru_screen.dart';
import 'package:jurnal_mengajar/app/jadwal_guru_screen.dart';
import 'package:jurnal_mengajar/app/jurnal_form_screen.dart';
import 'package:jurnal_mengajar/app/jurnal_guru_screen.dart';
import 'package:jurnal_mengajar/app/belum_input_screen.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    debugPrint("App starting: Initializing DateFormatting...");
    await initializeDateFormatting('id_ID', null);

    debugPrint("Initializing Supabase...");
    await Supabase.initialize(
      url: 'https://kvqipffrcdxplwaxrlgi.supabase.co',
      anonKey: 'sb_publishable_Fbhm2AU67K2_B765tZqLdQ_70VqA5J0',
    );

    debugPrint("Putting global controllers...");
    Get.put(AuthController());
    Get.put(AdminDashboardController());
    Get.put(PengaturanController());

    debugPrint("Running MyApp...");
    runApp(const MyApp());
  } catch (e, stack) {
    debugPrint("FATAL ERROR IN MAIN: $e");
    debugPrint(stack.toString());
    // Still try to run app so user sees SOMETHING if possible
    runApp(MaterialApp(home: Scaffold(body: Center(child: Text("Fatal Error: $e")))));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jurnal Mengajar',
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      locale: const Locale('id', 'ID'),
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(
          name: '/login',
          page: () => const LoginScreen(),
          transition: Transition.fadeIn,
          transitionDuration: const Duration(seconds: 1),
        ),
        GetPage(
          name: '/register',
          page: () => const RegisterScreen(),
          transition: Transition.fadeIn,
          transitionDuration: const Duration(milliseconds: 500),
        ),
        GetPage(
          name: '/complete_profile',
          page: () => const CompleteProfileScreen(),
        ),
        GetPage(name: '/dashboard_guru', page: () => const DashboardGuru()),
        GetPage(name: '/dashboard_admin', page: () => const DashboardAdmin()),

        // Master Data Routes
        GetPage(name: '/master_periode', page: () => const PeriodeScreen()),
        GetPage(name: '/master_pelajaran', page: () => const PelajaranScreen()),
        GetPage(name: '/master_jam', page: () => const JamPelajaranScreen()),
        GetPage(name: '/master_kelas', page: () => const KelasScreen()),
        GetPage(name: '/master_guru', page: () => const TeacherListScreen()),
        GetPage(name: '/master_siswa', page: () => const SiswaScreen()),

        // Admin Dashboard Menus & Actions
        GetPage(name: '/user_profile', page: () => const UserProfileScreen()),
        GetPage(name: '/jurnal_admin', page: () => const JurnalAdminScreen()),
        GetPage(name: '/jadwal_admin', page: () => const JadwalAdminScreen()),
        GetPage(name: '/pengaturan', page: () => const PengaturanScreen()),
        GetPage(name: '/tentang_aplikasi', page: () => const AboutScreen()),
        GetPage(
          name: '/approval_admin',
          page: () => const ApprovalAdminScreen(),
        ),
        GetPage(
          name: '/belum_input_admin',
          page: () => const BelumInputAdminScreen(),
        ),

        // Guru Routes
        GetPage(
          name: '/jadwal_guru',
          page: () => const JadwalGuruScreen(),
        ),
        GetPage(
          name: '/jurnal_guru',
          page: () => const JurnalGuruScreen(),
        ),
        GetPage(name: '/jurnal_form', page: () => const JurnalFormScreen()),
        GetPage(
          name: '/notifikasi_guru',
          page: () => const NotifikasiGuruScreen(),
        ),
      ],
    );
  }
}
