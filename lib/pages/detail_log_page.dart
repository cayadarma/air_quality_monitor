import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../models/telegram_config.dart'; 

class DetailLogPage extends StatefulWidget {
  final String cameraName;
  final String timestamp;
  final String status;
  final String fileId;
  // --- TAMBAHAN DATA SENSOR ---
  final String pm25Value; // Data PM2.5 saat kejadian
  final String airStatus; // Status Udara saat kejadian

  const DetailLogPage({
    super.key,
    this.cameraName = "CCTV Lobi Utama",
    this.timestamp = "16 Jan 2026, 14:20:01",
    this.status = "Smoke Detected",
    required this.fileId,
    // Default value jika data tidak ada di database
    this.pm25Value = "--", 
    this.airStatus = "Unknown",
  });

  @override
  State<DetailLogPage> createState() => _DetailLogPageState();
}

class _DetailLogPageState extends State<DetailLogPage> {
  
  Future<String?> _getTelegramVideoLink(String fileId) async {
    if (fileId.isEmpty) return null;
    try {
      final url = TelegramConfig.getFileUrl(fileId);
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['ok'] == true) {
          final filePath = json['result']['file_path'];
          return TelegramConfig.createDirectLink(filePath);
        }
      }
    } catch (e) {
      debugPrint("Error fetching video: $e");
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Logika Warna Status Udara (Sama seperti Live Page)
    Color airStatusColor = (widget.airStatus == "KURANG_SEHAT" || widget.airStatus == "BERBAHAYA") 
        ? Colors.orange 
        : colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Log"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header Waktu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.timestamp, 
                  style: TextStyle(color: colorScheme.tertiary, fontWeight: FontWeight.bold, fontSize: 13)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.redAccent),
                  ),
                  child: const Text(
                    "VIOLATION RECORD", 
                    style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Text(widget.cameraName, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),

            // 2. VIDEO PLAYER
            Container(
              height: 240,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colorScheme.outline),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: widget.fileId.isEmpty 
                  ? const Center(child: Text("Tidak ada rekaman video", style: TextStyle(color: Colors.white)))
                  : FutureBuilder<String?>(
                      future: _getTelegramVideoLink(widget.fileId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError || snapshot.data == null) {
                          return const Center(child: Icon(Icons.error_outline, color: Colors.red));
                        }
                        return TelegramVideoPlayer(videoUrl: snapshot.data!);
                      },
                    ),
              ),
            ),
            const SizedBox(height: 20),

            // --- 3. CARD SENSOR (YANG BARU DITAMBAHKAN) ---
            _buildInfoCard(
              context, 
              "AIR QUALITY (SNAPSHOT)", // Judul beda dikit biar tau ini data rekaman
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget.pm25Value, 
                          style: const TextStyle(
                              fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                      Icon(Icons.air, color: colorScheme.tertiary),
                    ],
                  ),
                  Text("MG/M³ (${widget.airStatus})", 
                      style: TextStyle(color: airStatusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4. Info Analisis AI
            _buildInfoCard(context, "AI ANALYSIS RESULT", 
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                     children: [
                       const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
                       const SizedBox(width: 10),
                       Expanded(
                         child: Text(widget.status, 
                           style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)
                         ),
                       ),
                     ],
                   ),
                   const SizedBox(height: 8),
                   const Text(
                     "Confidence Score: 98.5%\nDetected object: Smoke, Cigarette",
                     style: TextStyle(color: Colors.grey, height: 1.5),
                   ),
                ],
              )
            ),
            const SizedBox(height: 12),

            // 5. Info Device
            _buildInfoCard(context, "DEVICE INFO", 
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.cameraName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                      const SizedBox(height: 4),
                      const Text("IP: 192.168.1.10", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  Icon(Icons.location_on, color: colorScheme.secondary, size: 24),
                ],
              )
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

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
          Text(title.toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 1.0, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

// Widget Player Tetap Sama
class TelegramVideoPlayer extends StatefulWidget {
  final String videoUrl;
  const TelegramVideoPlayer({super.key, required this.videoUrl});

  @override
  State<TelegramVideoPlayer> createState() => _TelegramVideoPlayerState();
}

class _TelegramVideoPlayerState extends State<TelegramVideoPlayer> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    _videoController.initialize().then((_) {
      setState(() {
        _chewieController = ChewieController(
          videoPlayerController: _videoController,
          autoPlay: true,
          looping: true,
          aspectRatio: _videoController.value.aspectRatio,
          errorBuilder: (context, errorMessage) {
            return Center(child: Text("Error: $errorMessage", style: const TextStyle(color: Colors.white)));
          },
        );
      });
    });
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_chewieController != null && _videoController.value.isInitialized) {
      return AspectRatio(
        aspectRatio: _videoController.value.aspectRatio,
        child: Chewie(controller: _chewieController!),
      );
    } else {
      return const Center(child: CircularProgressIndicator());
    }
  }
}