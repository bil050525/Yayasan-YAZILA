import 'package:flutter/material.dart';
import '../../services/academic_service.dart';

class AcademicCalendarScreen extends StatefulWidget {
  const AcademicCalendarScreen({super.key});

  @override
  State<AcademicCalendarScreen> createState() => _AcademicCalendarScreenState();
}

class _AcademicCalendarScreenState extends State<AcademicCalendarScreen> {
  late Future<List<dynamic>> _futureKalender;

  @override
  void initState() {
    super.initState();
    _futureKalender = AcademicService().ambilKalenderAkademik();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Akademik'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _futureKalender,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat kalender.'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada agenda mendatang.'));
          }

          final listAgenda = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: listAgenda.length,
            itemBuilder: (context, index) {
              final agenda = listAgenda[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  leading: const Icon(Icons.event, color: Colors.orange, size: 36),
                  title: Text(agenda['nama_kegiatan'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('${agenda['tanggal_mulai']} s.d ${agenda['tanggal_selesai']}', style: const TextStyle(color: Colors.blueGrey)),
                      const SizedBox(height: 4),
                      Text(agenda['keterangan']),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
