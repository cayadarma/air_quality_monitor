import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class LivePage extends StatelessWidget {
  final String cameraName;
  final String location;
  final bool isDetailPage;

  // Constructor
  const LivePage({
    super.key,
    this.cameraName = "Hikvision Camera",
    this.location = "Primary Stream",
    this.isDetailPage = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool canPop = Navigator.canPop(context);

    // --- SETUP DATABASE ---
    final DatabaseReference dbRef = FirebaseDatabase.instance.ref().child('sensor/pm25');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Monitor"),
        leading: (isDetailPage && canPop)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER (Waktu & Admin) ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Info Waktu (Nanti bisa dibikin Realtime Clock kalau mau)
                Text("16 Jan 2026, 14:24:42",
                    style: TextStyle(
                        color: colorScheme.tertiary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text("Admin Fadhil",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12)),
                    Row(
                      children: [
                        Icon(Icons.circle,
                            size: 8, color: colorScheme.secondary),
                        const SizedBox(width: 4),
                        Text("Active",
                            style: TextStyle(
                                color: colorScheme.secondary, fontSize: 10)),
                      ],
                    )
                  ],
                )
              ],
            ),
            const SizedBox(height: 16),

            // --- JUDUL KAMERA ---
            Text(cameraName, style: theme.textTheme.headlineSmall),
            Text("$location • Control Section 04",
                style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),

            // --- VIDEO FEED (Placeholder) ---
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colorScheme.outline),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                      child: Icon(Icons.videocam_off,
                          size: 50, color: Colors.grey[800])),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: colorScheme.error,
                          borderRadius: BorderRadius.circular(4)),
                      child: Row(
                        children: const [
                          Icon(Icons.circle, size: 8, color: Colors.white),
                          SizedBox(width: 4),
                          Text("LIVE",
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- CARD 1: DEVICE STATUS ---
            _buildInfoCard(
                context,
                "DEVICE STATUS",
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cameraName,
                            style: theme.textTheme.titleMedium!
                                .copyWith(fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text("IP: 192.168.1.X",
                            style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    Icon(Icons.circle, color: colorScheme.secondary, size: 12),
                  ],
                )),
            const SizedBox(height: 12),

            // --- CARD 2: LOCATION ---
            _buildInfoCard(
                context,
                "LOCATION",
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(location,
                            style: theme.textTheme.titleMedium!
                                .copyWith(fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text("Floor Area",
                            style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    Icon(Icons.location_on, color: colorScheme.error, size: 24),
                  ],
                )),
            const SizedBox(height: 12),

            // --- CARD 3: AIR QUALITY (BAGIAN INI YANG KITA UPGRADE) ---
            // Kita bungkus Card ini dengan StreamBuilder agar datanya hidup
            StreamBuilder(
              stream: dbRef.onValue, // Mendengarkan data Firebase
              builder: (context, snapshot) {
                // Default Value (Kalau data belum masuk/error)
                String pm25Display = "--";
                String statusDisplay = "Loading...";
                Color statusColor = Colors.grey;

                // Cek jika data ada
                if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
                  final data = Map<dynamic, dynamic>.from(
                      snapshot.data!.snapshot.value as Map);
                  
                  // Ambil data 'pm2_5' dan 'status' dari database
                  var pm25 = data['pm2_5'] ?? 0;
                  var status = data['status'] ?? "Unknown";
                  
                  pm25Display = pm25.toString();
                  statusDisplay = status.toString();
                  
                  // Tentukan warna teks berdasarkan status
                  statusColor = (statusDisplay == "KURANG_SEHAT" || statusDisplay == "BERBAHAYA") 
                      ? Colors.orange 
                      : colorScheme.secondary; // Hijau kalau aman
                }

                // Tampilkan Card dengan data yang sudah diambil
                return _buildInfoCard(
                  context,
                  "AIR QUALITY PM2.5",
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(pm25Display, // Angka berubah otomatis
                              style: const TextStyle(
                                  fontSize: 32, fontWeight: FontWeight.bold)),
                          Icon(Icons.air, color: colorScheme.tertiary),
                        ],
                      ),
                      // Tampilkan Status (SEHAT / KURANG_SEHAT)
                      Text("MG/M³ ($statusDisplay)", 
                          style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Widget Helper untuk membuat kotak kartu
  Widget _buildInfoCard(BuildContext context, String title, Widget child) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 10,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}