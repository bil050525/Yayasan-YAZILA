import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class ChatMessage {
  final String text;
  final bool isMe;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isMe,
    required this.timestamp,
  });
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  String _localNis = "";
  String _localNama = "";
  
  // List pesan awal (index 0 adalah pesan paling baru jika menggunakan ListView reverse)
  final List<ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    _muatSesiSiswa();
    
    // Inisialisasi pesan awal secara berurutan (terlama di paling atas layar, terbaru di paling bawah)
    // Karena menggunakan ListView reverse: true, kita masukkan pesan terbaru di index 0
    _messages.addAll([
      ChatMessage(
        text: "Alhamdulillah, terima kasih atas perhatiannya Bapak/Ibu. Semoga ananda terus istiqomah belajar di pondok.",
        isMe: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      ChatMessage(
        text: "Waalaikumsalam ustadz. Baik, insya Allah kami akan hadir tepat waktu.",
        isMe: true,
        timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 15)),
      ),
      ChatMessage(
        text: "Assalamualaikum Bapak/Ibu Wali Murid. Mengingatkan kembali untuk agenda rapat pleno wali murid hari Sabtu depan nggih.",
        isMe: false,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ]);
  }

  Future<void> _muatSesiSiswa() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _localNis = prefs.getString('nis') ?? "20241220068";
      _localNama = prefs.getString('nama_siswa') ?? "Wali Murid";
    });
  }

  void _kirimPesan() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      // Masukkan ke index 0 agar muncul paling bawah pada ListView reverse
      _messages.insert(
        0,
        ChatMessage(
          text: text,
          isMe: true,
          timestamp: DateTime.now(),
        ),
      );
    });

    // Cetak Log ke Terminal sesuai instruksi
    print("==================================================");
    print("[FITUR PESAN] Mengirim Pesan Baru");
    print("Pengirim    : $_localNama ($_localNis)");
    print("Penerima    : Ustadz Fulan (Wali Kelas 7A)");
    print("Isi Pesan   : $text");
    print("Tindakan    : Menyimpan pesan ke database lokal/server...");
    print("Status      : Terdampar di layar chat (Real-time update).");
    print("==================================================");

    _messageController.clear();

    // Scroll otomatis ke bawah (index 0)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Fungsi untuk mengambil gambar (Kamera / Galeri)
  Future<void> _ambilGambar(ImageSource sumber) async {
    final picker = ImagePicker();
    final namaSumber = sumber == ImageSource.camera ? "Kamera" : "Galeri";
    
    print("==================================================");
    print("[SISTEM LAMPIRAN] Membuka modul $namaSumber...");
    
    try {
      final XFile? fotoTerpilih = await picker.pickImage(source: sumber);
      
      if (fotoTerpilih != null) {
        print("[BERHASIL] File gambar dipilih.");
        print("Nama File : ${fotoTerpilih.name}");
        print("Path      : ${fotoTerpilih.path}");
        print("Tindakan  : Siap dikirim ke Ustadz Fulan.");
      } else {
        print("[BATAL] Pengguna menutup $namaSumber tanpa memilih gambar.");
      }
    } catch (e) {
      print("[ERROR] Gagal membuka $namaSumber. Detail: $e");
    }
    print("==================================================");
    
    // Menutup laci menu bawah setelah selesai
    if (mounted) Navigator.pop(context); 
  }

  // Fungsi untuk mengambil dokumen
  Future<void> _ambilDokumen() async {
    print("==================================================");
    print("[SISTEM LAMPIRAN] Membuka File Explorer (Dokumen)...");
    
    try {
      FilePickerResult? hasil = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'], // Batasi file tugas
      );

      if (hasil != null) {
        print("[BERHASIL] File dokumen dipilih.");
        print("Nama File : ${hasil.files.single.name}");
        print("Ukuran    : ${hasil.files.single.size} bytes");
        print("Tindakan  : Siap diunggah dan dikirim.");
      } else {
        print("[BATAL] Pengguna menutup File Explorer tanpa memilih dokumen.");
      }
    } catch (e) {
      print("[ERROR] Gagal membuka File Explorer. Detail: $e");
    }
    print("==================================================");
    
    // Menutup laci menu bawah setelah selesai
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      
      // 1. Header Obrolan (AppBar Khusus Premium)
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false, // Menghilangkan tombol back default jika tertanam di tab
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              // Foto profil wali kelas dengan indikator online
              Stack(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.green[100],
                    child: Text(
                      'UF',
                      style: TextStyle(color: Colors.green[900], fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              
              // Nama Guru & Subtitle
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Ustadz Fulan',
                      style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          'Wali Kelas 7A',
                          style: TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.fiber_manual_record, color: Colors.green, size: 8),
                        SizedBox(width: 2),
                        Text(
                          'Online',
                          style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Tombol aksi pelengkap
              IconButton(
                icon: const Icon(Icons.phone_outlined, color: Colors.black54),
                onPressed: () async {
                  // Format nomor telepon internasional (gunakan +62 untuk Indonesia)
                  final Uri telUrl = Uri.parse('tel:+6281234567890'); 

                  print("==================================================");
                  print("[SISTEM TELEPON] Memulai inisiasi panggilan...");
                  print("Target Nomor   : ${telUrl.path}");
                  print("Penerima       : Ustadz Fulan");
                  print("Tindakan       : Mengecek ketersediaan aplikasi telepon bawaan...");
                  print("--------------------------------------------------");

                  try {
                    if (await canLaunchUrl(telUrl)) {
                      print("[STATUS KONEKSI] Berhasil. Mengalihkan ke aplikasi telepon.");
                      print("==================================================");
                      await launchUrl(telUrl);
                    } else {
                      print("[GAGAL] Perangkat ini tidak memiliki aplikasi telepon yang valid.");
                      print("Solusi : Uji coba pada perangkat HP fisik, bukan emulator.");
                      print("==================================================");
                    }
                  } catch (e) {
                    print("[SISTEM ERROR] Terjadi kesalahan saat memproses URL.");
                    print("Detail Error   : $e");
                    print("==================================================");
                  }
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.black54),
                onSelected: (String value) {
                  print("==================================================");
                  print("[TINDAKAN] Memilih opsi menu: $value");
                  print("==================================================");
                  if (value == 'bersihkan') {
                    setState(() {
                      _messages.clear();
                    });
                  }
                },
                itemBuilder: (BuildContext context) {
                  return [
                    const PopupMenuItem(
                      value: 'profil',
                      child: Text('Lihat Profil Ustadz'),
                    ),
                    const PopupMenuItem(
                      value: 'bersihkan',
                      child: Text('Bersihkan Obrolan'),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
      
      // 2. Area Pesan Utama (ListView.builder reverse)
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: true, // Pesan baru di bagian bawah ke atas
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildChatBubble(message);
              },
            ),
          ),
          
          // 3. Kolom Input Pesan Melayang (Bottom Bar)
          _buildInputBar(),
        ],
      ),
    );
  }

  // Desain Gelembung Obrolan (Chat Bubble)
  Widget _buildChatBubble(ChatMessage message) {
    final timeStr = DateFormat('HH:mm').format(message.timestamp);
    
    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: message.isMe ? const Color(0xFF1B5E20) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isMe ? 16 : 0),
            bottomRight: Radius.circular(message.isMe ? 0 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: message.isMe ? Colors.white : Colors.black87,
                fontSize: 14,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeStr,
                  style: TextStyle(
                    color: message.isMe ? Colors.white60 : Colors.grey,
                    fontSize: 10,
                  ),
                ),
                if (message.isMe) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all,
                    color: Colors.white60,
                    size: 14,
                  ),
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Desain Kolom Input Pesan Khas WhatsApp/Telegram
  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Tombol Klip Kertas (Attachment)
          IconButton(
            icon: const Icon(Icons.attach_file, color: Colors.grey),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (builder) => Container(
                  height: 120,
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Ikon Kamera
                      GestureDetector(
                        onTap: () => _ambilGambar(ImageSource.camera),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.pink,
                              child: Icon(Icons.camera_alt, color: Colors.white),
                            ),
                            SizedBox(height: 5),
                            Text("Kamera", style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                      // Ikon Galeri
                      GestureDetector(
                        onTap: () => _ambilGambar(ImageSource.gallery),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.purple,
                              child: Icon(Icons.insert_photo, color: Colors.white),
                            ),
                            SizedBox(height: 5),
                            Text("Galeri", style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                      // Ikon Dokumen
                      GestureDetector(
                        onTap: _ambilDokumen,
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.blue,
                              child: Icon(Icons.insert_drive_file, color: Colors.white),
                            ),
                            SizedBox(height: 5),
                            Text("Dokumen", style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          
          // Bidang Ketik Pesan (TextField)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F8),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _messageController,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Ketik pesan untuk wali kelas...',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _kirimPesan(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          
          // Tombol Kirim Bulat Hijau
          GestureDetector(
            onTap: _kirimPesan,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFF1B5E20),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
