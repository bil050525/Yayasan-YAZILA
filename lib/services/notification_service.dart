import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Inisialisasi Zona Waktu
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta')); // Default zona waktu WIB

    // Konfigurasi icon notifikasi (menggunakan icon bawaan aplikasi)
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Logika saat donatur menekan notifikasi adzan di status bar
        print("Notifikasi ditekan: ${response.payload}");
      },
    );
  }

  Future<void> scheduleAdzan({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String soundFileName = 'adzan',
  }) async {
    // Konfigurasi khusus untuk membunyikan file mp3 yang dipilih
    final AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
      'adzan_channel_$soundFileName', // ID Channel dibedakan berdasarkan jenis suara
      'Adzan Sholat', // Nama Channel yang muncul di setting HP
      channelDescription: 'Alarm adzan otomatis saat waktu sholat tiba',
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound(soundFileName), // Memanggil file mp3 kustom
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm, // Dikategorikan sebagai suara alarm
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
    );

    // Filter agar hanya menjadwalkan jika waktunya belum lewat
    if (scheduledTime.isAfter(DateTime.now())) {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledTime, tz.local),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // Bisa bunyi saat layar HP tertidur/mati
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
      print("📅 [ALARM] Berhasil menjadwalkan $title alarm jam ${scheduledTime.hour}:${scheduledTime.minute.toString().padLeft(2, '0')}");
    }
  }

  Future<void> cancelAll() async {
    await flutterLocalNotificationsPlugin.cancelAll();
    print("🧹 [ALARM] Menghapus semua antrean alarm Adzan yang lama.");
  }
}
