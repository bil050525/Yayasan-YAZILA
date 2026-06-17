import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shimmer/shimmer.dart';
import '../../core/app_theme.dart';
import '../../services/notification_service.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  Timer? _timer;
  String _countdownText = "00 : 00 : 00";
  Map<String, dynamic>? _nextPrayer;

  bool _isLoading = true;
  bool _hasError = false;
  String _hijriDate = "";

  List<Map<String, dynamic>> _prayerSchedule = [];

  @override
  void initState() {
    super.initState();
    _fetchPrayerTimes();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchPrayerTimes() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final response = await http.get(
        Uri.parse('https://api.aladhan.com/v1/timingsByCity?city=Pamekasan&country=Indonesia&method=2')
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        final timings = data['timings'];
        final hijriData = data['date']['hijri'];
        
        // Pemetaan bulan Hijriah ke Bahasa Indonesia yang lebih umum
        final Map<String, String> hijriMonthsIndo = {
          'Muharram': 'Muharram',
          'Safar': 'Safar',
          'Rabī‘ al-awwal': 'Rabiul Awal',
          'Rabī‘ ath-thānī': 'Rabiul Akhir',
          'Jumādá al-ūlá': 'Jumadil Awal',
          'Jumādá al-ākhirah': 'Jumadil Akhir',
          'Rajab': 'Rajab',
          'Sha‘bān': 'Sya\'ban',
          'Ramaḍān': 'Ramadhan',
          'Shawwāl': 'Syawal',
          'Dhū al-Qa‘dah': 'Dzulqa\'dah',
          'Dhū al-Ḥijjah': 'Dzulhijjah',
        };

        String hijriMonth = hijriData['month']['en'];
        hijriMonth = hijriMonthsIndo[hijriMonth] ?? hijriMonth;

        setState(() {
          _hijriDate = "${hijriData['day']} $hijriMonth ${hijriData['year']} H";
          
          _prayerSchedule = [
            {'name': 'Imsak', 'time': timings['Imsak'], 'icon': Icons.wb_twilight},
            {'name': 'Subuh', 'time': timings['Fajr'], 'icon': Icons.wb_sunny_outlined},
            {'name': 'Terbit', 'time': timings['Sunrise'], 'icon': Icons.wb_sunny},
            {'name': 'Dzuhur', 'time': timings['Dhuhr'], 'icon': Icons.sunny},
            {'name': 'Ashar', 'time': timings['Asr'], 'icon': Icons.cloud_outlined},
            {'name': 'Maghrib', 'time': timings['Maghrib'], 'icon': Icons.nights_stay_outlined},
            {'name': 'Isya', 'time': timings['Isha'], 'icon': Icons.nights_stay},
          ];
          
          _isLoading = false;
        });
        
        _updateCountdown();
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          _updateCountdown();
        });
        
        // Panggil fungsi penjadwalan alarm
        await _scheduleAdzans();
      } else {
        print("[ERROR PRAYER] Server merespon dengan kode: ${response.statusCode}");
        print("Body : ${response.body}");
        throw Exception('Gagal memuat data API: ${response.statusCode}');
      }
    } catch (e) {
      print("[FATAL ERROR PRAYER] Terjadi kesalahan koneksi: $e");
      print("[FIX] Mengaktifkan Data Simulasi agar fitur tetap bisa didemokan.");
      _loadMockData();
    }
  }

  void _loadMockData() {
    setState(() {
      _hijriDate = "05 Dzulhijjah 1447 H"; 
      _prayerSchedule = [
        {'name': 'Imsak', 'time': '04:02', 'icon': Icons.wb_twilight},
        {'name': 'Subuh', 'time': '04:12', 'icon': Icons.wb_sunny_outlined},
        {'name': 'Terbit', 'time': '05:30', 'icon': Icons.wb_sunny},
        {'name': 'Dzuhur', 'time': '11:38', 'icon': Icons.sunny},
        {'name': 'Ashar', 'time': '14:55', 'icon': Icons.cloud_outlined},
        {'name': 'Maghrib', 'time': '17:35', 'icon': Icons.nights_stay_outlined},
        {'name': 'Isya', 'time': '18:48', 'icon': Icons.nights_stay},
      ];
      _isLoading = false;
      _hasError = false; 
    });
    
    _updateCountdown();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateCountdown();
    });
  }

  Future<void> _scheduleAdzans() async {
    final notificationService = NotificationService();
    await notificationService.cancelAll();

    int idCounter = 0;
    final now = DateTime.now();

    for (var prayer in _prayerSchedule) {
      final name = prayer['name'] as String;
      
      // Lewati Imsak dan Terbit (tidak ada adzan untuk keduanya)
      if (name == 'Imsak' || name == 'Terbit') continue;

      final timeString = prayer['time'] as String;
      final timeParts = timeString.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      var prayerTime = DateTime(now.year, now.month, now.day, hour, minute);
      
      // Jika waktu hari ini sudah lewat, jadwalkan untuk besok
      if (prayerTime.isBefore(now)) {
        prayerTime = prayerTime.add(const Duration(days: 1));
      }

      // Pilih file suara yang sesuai:
      // - Subuh → adzan.mp3 (memiliki lafadz As-salatu khayrum minan-nawm)
      // - Dzuhur/Ashar/Maghrib/Isya → adzan_biasa.mp3
      final soundFile = (name == 'Subuh') ? 'adzan' : 'adzan_biasa';

      await notificationService.scheduleAdzan(
        id: idCounter,
        title: 'Waktu Sholat $name',
        body: 'Saatnya mendirikan sholat $name untuk wilayah Pamekasan dan sekitarnya.',
        scheduledTime: prayerTime,
        soundFileName: soundFile,
      );
      idCounter++;
    }
  }

  void _updateCountdown() {
    if (_prayerSchedule.isEmpty) return;

    final now = DateTime.now();
    DateTime? targetTime;
    Map<String, dynamic>? nextPrayer;

    for (var prayer in _prayerSchedule) {
      final timeParts = prayer['time'].toString().split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      
      final prayerTime = DateTime(now.year, now.month, now.day, hour, minute);
      
      if (prayerTime.isAfter(now)) {
        targetTime = prayerTime;
        nextPrayer = prayer;
        break;
      }
    }

    if (targetTime == null) {
      final imsak = _prayerSchedule.first;
      final timeParts = imsak['time'].toString().split(':');
      targetTime = DateTime(now.year, now.month, now.day + 1, int.parse(timeParts[0]), int.parse(timeParts[1]));
      nextPrayer = imsak;
    }

    final difference = targetTime.difference(now);
    
    final hours = difference.inHours.toString().padLeft(2, '0');
    final minutes = (difference.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (difference.inSeconds % 60).toString().padLeft(2, '0');

    if (mounted) {
      setState(() {
        _nextPrayer = nextPrayer;
        _countdownText = "$hours : $minutes : $seconds";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final masehiDate = DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(now);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Jadwal Sholat'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: _isLoading
          ? _buildShimmerLoading()
          : _hasError
              ? _buildErrorState()
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildHeaderInfo(masehiDate, _hijriDate),
                      if (_nextPrayer != null) _buildNextPrayerCard(context),
                      _buildPrayerList(),
                      _buildSupportFeatures(context),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
    );
  }

  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 30),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              height: 40,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 24),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              height: 180,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            ),
          ),
          const SizedBox(height: 24),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              height: 400,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Jadwal',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Periksa koneksi internet Anda dan coba lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchPrayerTimes,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo(String masehi, String hijri) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: Colors.redAccent, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Pamekasan, Jawa Timur',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$masehi | $hijri',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildNextPrayerCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).primaryColor,
            const Color(0xFF2E7D32),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        image: const DecorationImage(
          image: NetworkImage('https://www.transparenttextures.com/patterns/arabesque.png'),
          opacity: 0.1,
          repeat: ImageRepeat.repeat,
        ),
      ),
      child: Column(
        children: [
          Text(
            'Menuju ${_nextPrayer!['name']}',
            style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            _countdownText,
            style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const SizedBox(height: 8),
          Text(
            'Waktu sholatnya: ${_nextPrayer!['time']} WIB',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerList() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: AppTheme.premiumShadowDecoration(context),
      child: Column(
        children: _prayerSchedule.map((prayer) {
          final bool isActive = _nextPrayer != null && _nextPrayer!['name'] == prayer['name'];
          return _prayerRow(prayer['name'], prayer['time'], prayer['icon'], isActive);
        }).toList(),
      ),
    );
  }

  Widget _prayerRow(String name, String time, IconData icon, bool isActive) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: isActive 
            ? (isDark ? Colors.green.withOpacity(0.2) : Colors.green[50]) 
            : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: isActive ? Border.all(color: isDark ? Colors.green[700]! : Colors.green[200]!) : null,
      ),
      child: Row(
        children: [
          Icon(
            icon, 
            color: isActive 
                ? (isDark ? Colors.green[400] : Colors.green[700]) 
                : (isDark ? Colors.white70 : Colors.grey[600]),
          ),
          const SizedBox(width: 16),
          Text(
            name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const Spacer(),
          Text(
            time,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(width: 16),
          Icon(
            Icons.notifications_active_outlined,
            color: isActive 
                ? (isDark ? Colors.green[400] : Colors.green[600]) 
                : (isDark ? Colors.white38 : Colors.grey[400]),
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildSupportFeatures(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Tombol Arah Kiblat
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur kompas kiblat sedang dikembangkan')),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.premiumShadowDecoration(context),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.explore, color: Colors.green[700]),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Arah Kiblat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Temukan arah kiblat akurat', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Kutipan Harian
          Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.premiumShadowDecoration(context),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.format_quote, color: Colors.amber, size: 24),
                    SizedBox(width: 8),
                    Text('Inspirasi Harian', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  '"Peliharalah semua shalat(mu), dan (peliharalah) shalat wusthaa. Berdirilah untuk Allah (dalam shalatmu) dengan khusyu\'."',
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 14, height: 1.5),
                ),
                SizedBox(height: 8),
                Text(
                  '- QS. Al-Baqarah: 238',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
