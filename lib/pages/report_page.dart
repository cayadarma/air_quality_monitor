import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../widgets/cctv_card.dart';
import 'detail_log_page.dart'; // Pastikan ini mengarah ke file yang benar

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  // Ambil referensi ke database yang sama dengan LogPage
  final DatabaseReference _reportRef = FirebaseDatabase.instance.ref().child('logs/alerts');

  // Helper untuk format tanggal
  String _formatDate(String timestamp) {
    try {
      DateTime dt = DateTime.parse(timestamp);
      return DateFormat('dd MMM yyyy, HH:mm').format(dt);
    } catch (e) {
      return timestamp;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Laporan Pelanggaran", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Text("Terdeteksi Asap Rokok / Kualitas Udara Buruk", style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 20),

          // StreamBuilder untuk mengambil data realtime
          Expanded(
            child: StreamBuilder(
              stream: _reportRef.orderByChild('timestamp').onValue,
              builder: (context, snapshot) {
                // 1. Loading State
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // 2. Data Kosong
                if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                  return const Center(child: Text("Tidak ada pelanggaran terdeteksi."));
                }

                // 3. Olah Data
                Map<dynamic, dynamic> data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                List<Map<String, dynamic>> reports = [];

                data.forEach((key, value) {
                  // Cek apakah statusnya berbahaya (Opsional: Filter hanya yang bahaya)
                  // Di sini kita tampilkan semua agar list tidak kosong saat dites
                  reports.add({
                    "key": key,
                    "title": value['title'] ?? "Violation Report",
                    "location": value['location'] ?? "Unknown Area",
                    "timestamp": value['timestamp'] ?? "",
                    
                    // PENTING: Ambil data snapshot
                    "file_id": value['file_id'] ?? "",
                    "status": value['status'] ?? "Unknown", // "KURANG_SEHAT"
                    "pm25": value['pm25'] ?? 0,             // 15
                  });
                });

                // Urutkan dari yang terbaru
                reports.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

                // 4. Tampilkan List
                return ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final report = reports[index];
                    
                    // Tentukan warna icon merah jika statusnya berbahaya
                    bool isDanger = !["SEHAT", "NORMAL", "AMAN"].contains(report['status'].toString().toUpperCase());

                    return CCTVCard(
                      name: report['title'],
                      location: report['location'],
                      status: report['status'],
                      isViolation: isDanger, // Merah jika bahaya
                      onTap: () {
                        // 5. NAVIGASI KE DETAIL LOG (FIXED ERROR)
                        // Kita harus mengirim semua data yang diminta oleh DetailLogPage
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailLogPage(
                              cameraName: report['title'],
                              timestamp: _formatDate(report['timestamp']),
                              fileId: report['file_id'],
                              
                              // INI YANG SEBELUMNYA MUNGKIN BIKIN ERROR:
                              // Pastikan parameter ini dikirim!
                              airStatus: report['status'].toString(),
                              pm25Value: report['pm25'].toString(),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}