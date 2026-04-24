import 'package:flutter/material.dart';

/// Neutral teal/green color for the About screen — distinct from
/// Admin (primaryColor dark navy) and Guru (secondaryColor purple).
const Color _aboutBg = Color(0xFF121212);
const Color _aboutCard = Color(0xFF1E1E1E);
const Color _aboutAccent = Color(0xFF64B5F6); // Soft blue accent for dark theme

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _aboutBg,
      appBar: AppBar(
        backgroundColor: _aboutCard,
        foregroundColor: Colors.white,
        title: const Text('Tentang Aplikasi'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // App Logo & Name
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _aboutCard,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _aboutAccent.withValues(alpha: 0.25),
                          blurRadius: 32,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/image/logoApp.png',
                      width: 72,
                      height: 72,
                      errorBuilder: (ctx, e, st) => Icon(
                        Icons.menu_book_rounded,
                        color: _aboutAccent,
                        size: 60,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Jurnal Mengajar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: _aboutAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: _aboutAccent.withValues(alpha: 0.3)),
                    ),
                    child: const Text(
                      'Versi 1.0.0',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 36),

            _buildSection(
              title: 'Tentang',
              icon: Icons.info_outline_rounded,
              children: [
                _buildInfoRow(
                  label: 'Tujuan Aplikasi',
                  value:
                      'Sistem Jurnal Mengajar Digital untuk SMK. Membantu guru mencatat kehadiran siswa dan jurnal pembelajaran secara efisien dan terstruktur.',
                  isMultiLine: true,
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildSection(
              title: 'Fitur Utama',
              icon: Icons.star_outline_rounded,
              children: [
                _buildFeatureItem(
                    Icons.calendar_month_rounded, 'Jadwal Mengajar Digital'),
                _buildFeatureItem(
                    Icons.book_rounded, 'Pencatatan Jurnal Harian'),
                _buildFeatureItem(Icons.people_alt_rounded,
                    'Manajemen Data Guru & Kelas'),
                _buildFeatureItem(Icons.check_circle_outline_rounded,
                    'Approval Jurnal oleh Admin'),
                _buildFeatureItem(
                    Icons.bar_chart_rounded, 'Laporan & Statistik'),
              ],
            ),

            const SizedBox(height: 16),

            _buildSection(
              title: 'Informasi Developer',
              icon: Icons.code_rounded,
              children: [
                _buildInfoRow(
                    label: 'Pengembang',
                    value: 'deeJKalva'),
                _buildInfoRow(
                    label: 'Platform', value: 'Flutter (Cross-Platform)'),
                _buildInfoRow(
                    label: 'Backend', value: 'Supabase (PostgreSQL)'),
                _buildInfoRow(
                    label: 'Kontak', value: 'hakari96k@gmail.com'),
              ],
            ),

            const SizedBox(height: 16),

            _buildSection(
              title: 'Teknologi',
              icon: Icons.settings_ethernet_rounded,
              children: [
                _buildInfoRow(label: 'Framework', value: 'Flutter 3.x'),
                _buildInfoRow(label: 'State Management', value: 'GetX'),
                _buildInfoRow(
                    label: 'Database', value: 'Supabase / PostgreSQL'),
                _buildInfoRow(
                    label: 'Storage', value: 'Supabase Storage'),
                _buildInfoRow(label: 'Auth', value: 'Supabase Auth'),
              ],
            ),

            const SizedBox(height: 16),

            _buildSection(
              title: 'Lisensi',
              icon: Icons.gavel_rounded,
              children: [
                _buildInfoRow(
                  label: 'Hak Cipta',
                  value:
                      '© 2026 deeJKalva. Seluruh hak cipta dilindungi undang-undang.',
                  isMultiLine: true,
                ),
              ],
            ),

            const SizedBox(height: 40),
            Text(
              'Dibuat dengan ❤️ untuk kemajuan pendidikan SMK',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35), fontSize: 12),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _aboutCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Icon(icon, color: _aboutAccent, size: 20),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: _aboutAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          Divider(
              color: Colors.white.withValues(alpha: 0.08), height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      {required String label,
      required String value,
      bool isMultiLine = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: isMultiLine
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                Text(value,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14)),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 13)),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 18),
          const SizedBox(width: 14),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 14)),
        ],
      ),
    );
  }
}
