import 'package:flutter/material.dart';

class EditCCTVListPage extends StatelessWidget {
  const EditCCTVListPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Data Dummy Sementara
    final List<Map<String, String>> cctvList = [
      {"name": "CCTV Lobi Utama", "ip": "192.168.1.10"},
      {"name": "CCTV Parkiran B1", "ip": "192.168.1.12"},
      {"name": "CCTV Kantin", "ip": "192.168.1.15"},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Daftar CCTV"),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: cctvList.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = cctvList[index];
          
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.videocam, color: Colors.blueAccent),
              ),
              title: Text(item['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text(item['ip']!, style: const TextStyle(color: Colors.grey)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tombol Edit
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blueAccent),
                    onPressed: () {
                      // Nanti arahkan ke halaman AddCCTVPage tapi mode Edit
                      ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(content: Text("Edit ${item['name']}")),
                      );
                    },
                  ),
                  // Tombol Hapus
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      // Nanti tambahkan dialog konfirmasi hapus
                      ScaffoldMessenger.of(context).showSnackBar(
                         const SnackBar(content: Text("Menghapus data...")),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}