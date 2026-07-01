import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'add_cctv_pages.dart'; 
import 'edit_cctv_list_page.dart'; 

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // State untuk switch tombol (Simulasi setting lokal)
  bool _enableObjectDetection = true;
  bool _enableVideoRecording = false;
  bool _enableAutoCapture = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Judul
            Text("Settings", style: theme.textTheme.headlineSmall),
            const SizedBox(height: 20),

            // --- BAGIAN 1: CCTV MANAGEMENT (FOKUS UTAMA) ---
            // Ini nanti yang akan berinteraksi dengan Firebase (Create/Update/Delete)
            _buildSectionHeader("CCTV Management"),
            
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: _buildIconBox(Icons.add_circle_outline, Colors.blueAccent),
              title: const Text("Tambah CCTV Baru", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
              subtitle: const Text("Daftarkan IP Camera & Lokasi baru ke Database"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                 // Navigasi ke halaman form tambah CCTV (yang pakai Firebase .push())
                 // Navigator.push(context, MaterialPageRoute(builder: (context) => const AddCCTVPage()));
                 
                 ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(content: Text("Fitur Tambah CCTV siap dihubungkan"))
                 );
              },
            ),
            const SizedBox(height: 10),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: _buildIconBox(Icons.edit_location_alt_outlined, Colors.orangeAccent),
              title: const Text("Kelola Daftar CCTV", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
              subtitle: const Text("Edit nama, hapus, atau ubah konfigurasi"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                 // Navigasi ke halaman list CCTV (yang pakai Firebase .update() / .remove())
                 // Navigator.push(context, MaterialPageRoute(builder: (context) => const EditCCTVListPage()));
                 
                 ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(content: Text("Fitur Edit/Hapus CCTV siap dihubungkan"))
                 );
              },
            ),

            const Divider(height: 40, color: Colors.white10),

            // --- BAGIAN 2: CAMERA & AI AUTOMATION ---
            _buildSectionHeader("Camera & AI Automation"),
            
            _buildCustomSwitch(
              title: "Enable Object Detection",
              subtitle: "Deteksi rokok/api menggunakan AI",
              value: _enableObjectDetection,
              onChanged: (val) => setState(() => _enableObjectDetection = val),
              activeColor: colorScheme.secondary,
            ),

            _buildCustomSwitch(
              title: "Auto-Capture Violations",
              subtitle: "Otomatis simpan bukti saat ada pelanggaran",
              value: _enableAutoCapture,
              onChanged: (val) => setState(() => _enableAutoCapture = val),
              activeColor: colorScheme.secondary,
            ),

            _buildCustomSwitch(
              title: "Record to Local Storage",
              subtitle: "Backup rekaman video ke memori HP",
              value: _enableVideoRecording,
              onChanged: (val) => setState(() => _enableVideoRecording = val),
              activeColor: colorScheme.secondary,
            ),
            
            const SizedBox(height: 20),
            
            // --- BAGIAN 3: SYSTEM INFO ---
            _buildSectionHeader("System Info"),
             ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Database Status", style: TextStyle(color: Colors.white)),
              subtitle: const Text("Connected to Firebase Realtime Database"),
              trailing: Icon(Icons.check_circle, color: colorScheme.secondary, size: 16),
            ),
             ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("App Version", style: TextStyle(color: Colors.white)),
              subtitle: const Text("v1.3.0 (CCTV Manager Edition)"),
              trailing: const Text("Beta", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildIconBox(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color),
    );
  }

  Widget _buildCustomSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color activeColor,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      value: value,
      onChanged: onChanged,
      thumbColor: MaterialStateProperty.all(Colors.white),
      trackColor: MaterialStateProperty.resolveWith<Color>((states) {
        if (states.contains(MaterialState.selected)) return activeColor;
        return Colors.transparent;
      }),
      trackOutlineColor: MaterialStateProperty.resolveWith<Color?>((states) {
        if (states.contains(MaterialState.selected)) return Colors.transparent;
        return Colors.white;
      }),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.grey, 
          fontWeight: FontWeight.bold, 
          fontSize: 12, 
          letterSpacing: 1.2
        ),
      ),
    );
  }
}