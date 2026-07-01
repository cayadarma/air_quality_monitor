import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../models/telegram_config.dart';

//model data
class AlertLog {
  final String id;
  final String title;
  final String timestamp;
  final String imageUrl;
  final String fileId;
  final String status;

  AlertLog({
    required this.id,
    required this.title,
    required this.timestamp,
    required this.imageUrl,
    required this.fileId,
    required this.status,
  });

  factory AlertLog.fromMap(String id, Map<dynamic, dynamic> data) {
    return AlertLog(
      id: id,
      title: data['title'] ?? 'Peringatan Keamanan',
      timestamp: data['timestamp'] ?? DateTime.now().toString(),
      imageUrl: data['image_url'] ?? '', 
      fileId: data['file_id'] ?? '', 
      status: data['status'] ?? 'Unread',
    );
  }
}

class AlertHistoryPage extends StatefulWidget {
  const AlertHistoryPage({super.key});

  @override
  State<AlertHistoryPage> createState() => _AlertHistoryPageState();
}

class _AlertHistoryPageState extends State<AlertHistoryPage> {
  
  final DatabaseReference _logRef = FirebaseDatabase.instance.ref().child('logs/alerts');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Peringatan"),
        backgroundColor: Colors.redAccent.withOpacity(0.1),
      ),
      body: StreamBuilder(
        stream: _logRef.orderByChild('timestamp').onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text("Belum ada kejadian mencurigakan."));
          }

          Map<dynamic, dynamic> data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          List<AlertLog> logs = [];
          data.forEach((key, value) {
            logs.add(AlertLog.fromMap(key, value));
          });

          //terbaru di atas
          logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              return _buildAlertCard(log);
            },
          );
        },
      ),
    );
  }

  //alert card widget
  Widget _buildAlertCard(AlertLog log) {
    bool isVideo = log.fileId.isNotEmpty;
    bool isPhoto = log.imageUrl.isNotEmpty;

    return Card(
      color: const Color(0xFF1E202E),
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.redAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // tampilan video/foto
          if (isVideo)
             Container(
                width: double.infinity,
                height: 150,
                color: Colors.black26,
                child: Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.play_circle_fill, size: 60),
                    label: const Text("Putar Rekaman CCTV"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _showVideoDialog(context, log.fileId),
                  ),
                ),
             )
          else if (isPhoto)
             GestureDetector(
                onTap: () {
                   showDialog(context: context, builder: (_) => Dialog(
                     child: InteractiveViewer(child: Image.network(log.imageUrl)),
                   ));
                },
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(image: NetworkImage(log.imageUrl), fit: BoxFit.cover),
                  ),
                  child: const Center(child: Icon(Icons.zoom_in, color: Colors.white54, size: 40)),
                ),
             ),

          //keterangan text
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  isVideo ? Icons.videocam : (isPhoto ? Icons.camera_alt : Icons.warning),
                  color: Colors.redAccent,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(log.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(_formatDate(log.timestamp), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //fungsi memutar video telegram
  void _showVideoDialog(BuildContext context, String fileId) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: FutureBuilder<String?>(
            future: _getTelegramVideoLink(fileId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
              }
              if (snapshot.hasError || snapshot.data == null) {
                return const SizedBox(height: 200, child: Center(child: Text("Gagal memuat. Link kadaluarsa.", style: TextStyle(color: Colors.white))));
              }
              return TelegramVideoPlayer(videoUrl: snapshot.data!);
            },
          ),
        );
      },
    );
  }

  Future<String?> _getTelegramVideoLink(String fileId) async {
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
      debugPrint("Error: $e");
    }
    return null;
  }

  String _formatDate(String timestamp) {
    try {
      return DateFormat('dd MMM yyyy, HH:mm:ss').format(DateTime.parse(timestamp));
    } catch (e) { return timestamp; }
  }
}

//play video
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
      return AspectRatio(aspectRatio: _videoController.value.aspectRatio, child: Chewie(controller: _chewieController!));
    } else {
      return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    }
  }
}