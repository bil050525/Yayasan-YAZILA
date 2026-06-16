import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoId;
  final String title;
  final String speaker;
  final String date;

  const VideoPlayerScreen({
    super.key,
    required this.videoId,
    required this.title,
    required this.speaker,
    required this.date,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );
    // Catatan: Pada versi youtube_player_iframe terbaru (6.0.0+),
    // fullscreen sudah di-*handle* otomatis oleh YoutubePlayer 
    // menggunakan OverlayPortal. Tidak perlu lagi SystemChrome manual.
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerControllerProvider(
      controller: _controller,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Pemutar Kajian'),
          backgroundColor: Colors.green[700],
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===============================
              // AREA ATAS: Pemutar Video YouTube
              // ===============================
              YoutubePlayer(controller: _controller),
              
              // ===============================
              // AREA TENGAH: Detail Kajian
              // ===============================
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.person, size: 20, color: Colors.grey[700]),
                        const SizedBox(width: 8),
                        Text(
                          widget.speaker,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[800],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 18, color: Colors.grey[500]),
                        const SizedBox(width: 8),
                        Text(
                          widget.date,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const Divider(height: 1, thickness: 1),
              
              // ===============================
              // AREA BAWAH: Tombol Aksi & Catatan
              // ===============================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(Icons.thumb_up_outlined, 'Suka'),
                    _buildActionButton(Icons.share_outlined, 'Bagikan'),
                    _buildActionButton(Icons.bookmark_border, 'Simpan'),
                    _buildActionButton(Icons.download_outlined, 'Unduh'),
                  ],
                ),
              ),
              
              const Divider(height: 1, thickness: 1),
              
              // Area Deskripsi
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Deskripsi Kajian',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Kajian rutin Yayasan Zainul Ilah yang diselenggarakan untuk memperdalam pemahaman agama. Mari simak penjelasan selengkapnya dalam video ini. Jangan lupa untuk membagikan kepada keluarga dan kerabat agar menjadi amal jariyah.',
                        style: TextStyle(color: Colors.grey[800], height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label ditekan (Demo)')),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: Column(
          children: [
            Icon(icon, size: 24, color: Colors.grey[800]),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[800])),
          ],
        ),
      ),
    );
  }
}
