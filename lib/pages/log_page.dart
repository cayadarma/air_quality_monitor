import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../widgets/cctv_card.dart';
import 'detail_log_page.dart';

class LogPage extends StatefulWidget {
  final Function(String name, String loc)? onSwitchToLive;
  const LogPage({super.key, this.onSwitchToLive});

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  // Referensi ke database logs (HANYA untuk riwayat)
  final DatabaseReference _logRef = FirebaseDatabase.instance.ref().child('logs/alerts');
  
  int _selectedFilterIndex = 2; // Default: Live
  DateTime? _selectedDate; 

  // --- DATA KAMERA STATIS (UNTUK MODE LIVE) ---
  // Kamu bisa menambah kamera di sini sesuai kebutuhan
  final List<Map<String, String>> _liveCameras = [
    {"name": "CCTV Gedung Elektro A", "loc": "R.208"},
    {"name": "CCTV Gedung Elektro B", "loc": "Lobi Utama"},
    {"name": "CCTV Koridor Lt.2", "loc": "Area Tangga"},
  ];

  // Helper Format Tanggal
  String _formatDateDisplay(DateTime date) {
    const List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  String _formatTimestamp(String timestamp) {
    try {
      DateTime dt = DateTime.parse(timestamp);
      return DateFormat('dd MMM yyyy, HH:mm').format(dt);
    } catch (e) {
      return timestamp;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Daftar CCTV & Log", style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          
          // --- FILTER CHIPS ---
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  index: 0,
                  label: _selectedDate == null ? "Pilih Tanggal" : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                  icon: Icons.calendar_today,
                  onTap: () => _showDatePicker(),
                ),
                _buildFilterChip(
                  index: 1,
                  label: "Hari Ini",
                  icon: Icons.today,
                  onTap: () => setState(() {
                    _selectedFilterIndex = 1;
                    _selectedDate = DateTime.now();
                  }),
                ),
                _buildFilterChip(
                  index: 2,
                  label: "Saat Ini (Live)",
                  icon: Icons.sensors,
                  onTap: () => setState(() {
                    _selectedFilterIndex = 2;
                    _selectedDate = null;
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // --- LOGIC TAMPILAN BERDASARKAN FILTER ---
          if (_selectedFilterIndex == 2)
            // === TAMPILAN MODE LIVE (List Kamera Netral) ===
            Expanded(
              child: ListView.builder(
                itemCount: _liveCameras.length,
                itemBuilder: (context, index) {
                  final cam = _liveCameras[index];
                  return CCTVCard(
                    name: cam['name']!,
                    location: cam['loc']!,
                    status: "",         
                    isViolation: false,
                    
                    showStatus: false,
                    
                    onTap: () {
                      if (widget.onSwitchToLive != null) {
                        widget.onSwitchToLive!(cam['name']!, cam['loc']!);
                      }
                    },  
                  );
                },
              ),
            )
          else
            // === TAMPILAN MODE RIWAYAT (Ambil dari Firebase Logs) ===
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text("Menampilkan rekaman: ${_formatDateDisplay(_selectedDate ?? DateTime.now())}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ),
                  Expanded(
                    child: StreamBuilder(
                      stream: _logRef.orderByChild('timestamp').onValue,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) return const Center(child: Text("Tidak ada data log."));

                        Map<dynamic, dynamic> data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                        List<Map<String, dynamic>> logs = [];

                        data.forEach((key, value) {
                          String timestampStr = value['timestamp'] ?? "";
                          DateTime? logDate = DateTime.tryParse(timestampStr);
                          
                          // Filter Tanggal
                          bool include = true;
                          if (logDate != null && _selectedDate != null) {
                            if (logDate.year != _selectedDate!.year || logDate.month != _selectedDate!.month || logDate.day != _selectedDate!.day) {
                              include = false;
                            }
                          }

                          if (include) {
                            logs.add({
                              "key": key,
                              "name": value['title'] ?? "Unknown",
                              "loc": value['location'] ?? "Unknown",
                              "timestamp": timestampStr,
                              "file_id": value['file_id'] ?? "",
                              "status": value['status'] ?? "Unknown",
                              "pm25": value['pm25'] ?? 0,
                            });
                          }
                        });

                        logs.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

                        if (logs.isEmpty) return const Center(child: Text("Tidak ada rekaman pada tanggal ini."));

                        return ListView.builder(
                          itemCount: logs.length,
                          itemBuilder: (context, index) {
                            final log = logs[index];
                            bool isDanger = ["KURANG_SEHAT", "BERBAHAYA", "TIDAK_SEHAT"].contains(log['status'].toString().toUpperCase());

                            return CCTVCard(
                              name: log['name'], // Nama Pelanggaran (misal: Terdeteksi Asap)
                              location: log['loc'],
                              status: log['status'], 
                              isViolation: isDanger, 
                              onTap: () => _handleCardTap(context, log),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _handleCardTap(BuildContext context, Map<String, dynamic> logData) {
    // Mode Riwayat -> Detail Page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailLogPage(
          cameraName: logData['name'],
          timestamp: _formatTimestamp(logData['timestamp']),
          fileId: logData['file_id'],
          airStatus: logData['status'].toString(),
          pm25Value: logData['pm25'].toString(),
        ),
      ),
    );
  }

  Future<void> _showDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(data: ThemeData.dark(), child: child!),
    );
    if (picked != null) setState(() { _selectedDate = picked; _selectedFilterIndex = 0; });
  }

  Widget _buildFilterChip({required int index, required String label, required IconData icon, required VoidCallback onTap}) {
    bool isSelected = _selectedFilterIndex == index;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Row(children: [if (isSelected) Icon(icon, size: 16, color: Colors.black), if(isSelected) const SizedBox(width: 6), Text(label)]),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: theme.colorScheme.secondary,
        labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
      ),
    );
  }
}