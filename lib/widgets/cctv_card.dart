import 'package:flutter/material.dart';

class CCTVCard extends StatelessWidget {
  final String name;
  final String location;
  final String status;
  final bool isViolation;
  final bool showStatus; // <--- 1. TAMBAHKAN INI
  final VoidCallback onTap;

  const CCTVCard({
    super.key,
    required this.name,
    required this.location,
    required this.status,
    this.isViolation = false,
    this.showStatus = true, // <--- 2. DEFAULTNYA TRUE (TAMPIL)
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color statusColor = status.toLowerCase() == 'aktif' ? colorScheme.secondary : Colors.grey;
    if (isViolation) statusColor = colorScheme.error;
    // Jika status "Online" (Live), kita kasih warna hijau juga
    if (status == "Online") statusColor = colorScheme.secondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isViolation ? colorScheme.error.withOpacity(0.5) : colorScheme.outline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // BAGIAN KIRI (Ikon & Nama)
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isViolation ? Icons.warning_amber_rounded : Icons.videocam, 
                    color: isViolation ? colorScheme.error : Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleMedium!.copyWith(fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(location, style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ),
            
            // BAGIAN KANAN (Status & Tombol Detail)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // 3. BUNGKUS ROW STATUS DENGAN IF
                if (showStatus) 
                  Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        isViolation ? "VIOLATION" : status, 
                        style: TextStyle(
                          color: statusColor, 
                          fontWeight: FontWeight.bold, 
                          fontSize: 10
                        )
                      ),
                    ],
                  ),
                
                // Tambahkan jarak kalau statusnya tampil
                if (showStatus) const SizedBox(height: 8),

                Text("Lihat Live >", style: TextStyle(color: colorScheme.tertiary, fontSize: 10)),
              ],
            )
          ],
        ),
      ),
    );
  }
}