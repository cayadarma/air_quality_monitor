import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../models/telegram_config.dart';

class VideoLogPage extends StatefulWidget {
  const VideoLogPage({super.key});

  @override
  State<VideoLogPage> createState() => _VideoLogPageState();
}

class _VideoLogPageState extends State<VideoLogPage> {
  final DatabaseReference _logRef = FirebaseDatabase.instance.ref().child('logs/alerts');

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
    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Pelanggaran")),
      body: StreamBuilder(
        stream: _logRef.orderByChild('timestamp').onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text("Belum ada pelanggaran."));
          }

          Map<dynamic, dynamic> data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          List<Map<String, dynamic>> logs = [];
          
          data.forEach((key, value) {
            logs.add({
              "key": key,
              "title": value['title'] ?? "Alert",
              "timestamp": value['timestamp'] ?? "",
              "file_id": value['file_id'] ?? "", // KUNCI RAHASIANYA DI SINI
            });
          });

          // Urutkan dari yang terbaru
          logs.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

          return ListView.builder(
            itemCount: logs.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final log = logs[index];
              return Card(
                color: const Color(0xFF1E202E),
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.warning, color: Colors.redAccent),
                      title: Text(log['title'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Text(_formatDate(log['timestamp']), 
                      style: const TextStyle(color: Colors.grey)),
                    ),
                    
                    // TOMBOL "LIHAT REKAMAN"
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.play_circle_fill),
                        label: const Text("Putar Bukti Rekaman"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          // Saat ditekan, buka Player Popup
                          if (log['file_id'] != "") {
                            _showVideoDialog(context, log['file_id']);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("File ID rusak/hilang")));
                          }
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  //Fungsi memanggil video Telegram & Putar
  void _showVideoDialog(BuildContext context, String fileId) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: FutureBuilder<String?>(
            //Mengambil link video Telegram
            future: _getTelegramVideoLink(fileId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 200, 
                  child: Center(child: CircularProgressIndicator())
                );
              }
              
              if (snapshot.hasError || snapshot.data == null) {
                return const SizedBox(
                  height: 200,
                  child: Center(child: Text("Gagal memuat video. Link kadaluarsa?", style: TextStyle(color: Colors.white)))
                );
              }

              //Play video
              return TelegramVideoPlayer(videoUrl: snapshot.data!);
            },
          ),
        );
      },
    );
  }

  // Fungsi Request ke API Telegram
  Future<String?> _getTelegramVideoLink(String fileId) async {
    try {
      // API Telegram: getFile
      final url = TelegramConfig.getFileUrl(fileId);
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['ok'] == true) {
          final filePath = json['result']['file_path'];
          // Gabungkan jadi Direct Link Video
          return TelegramConfig.createDirectLink(filePath);
        }
      }
    } catch (e) {
      debugPrint("Error fetching video: $e");
    }
    return null;
  }
}

//WIDGET PLAYER TERPISAH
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
          looping: false,
          aspectRatio: _videoController.value.aspectRatio,
          errorBuilder: (context, errorMessage) {
            return Center(child: Text(errorMessage, style: const TextStyle(color: Colors.white)));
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
      return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    }
  }
}