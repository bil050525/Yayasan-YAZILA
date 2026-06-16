import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/academic_service.dart';

class StudentGradesScreen extends StatefulWidget {
  const StudentGradesScreen({super.key});

  @override
  State<StudentGradesScreen> createState() => _StudentGradesScreenState();
}

class _StudentGradesScreenState extends State<StudentGradesScreen> {
  Future<List<dynamic>>? _futureRapor;

  @override
  void initState() {
    super.initState();
    _loadGrades();
  }

  Future<void> _loadGrades() async {
    final prefs = await SharedPreferences.getInstance();
    final nis = prefs.getString('nis') ?? '20241220068';
    setState(() {
      _futureRapor = AcademicService().ambilDataRapor(nis);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapor Digital'),
      ),
      body: _futureRapor == null 
          ? const Center(child: CircularProgressIndicator()) 
          : FutureBuilder<List<dynamic>>(
        future: _futureRapor,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat data rapor.'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Data rapor tidak ditemukan.'));
          }

          final listNilai = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            _buildStudentSummary(listNilai.first['semester']),
            const SizedBox(height: 24),
            const Text(
              'Nilai Pengetahuan & Keterampilan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildGradesTable(listNilai),
            const SizedBox(height: 32),
            _buildTeacherNotes(),
          ],
        ),
      );
      },
    ));
  }

  Widget _buildStudentSummary(String semester) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.assignment_ind, color: Colors.blue, size: 32),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tahun Ajaran: 2023/2024', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Semester: $semester', style: const TextStyle(color: Colors.blueGrey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGradesTable(List<dynamic> listNilai) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Table(
        border: TableBorder.all(color: Colors.grey[200]!),
        columnWidths: const {
          0: FlexColumnWidth(3),
          1: FlexColumnWidth(1),
          2: FlexColumnWidth(1),
        },
        children: [
          _tableHeader(),
          ...listNilai.map((item) {
            // Hitung rata-rata
            double avg = (item['nilai_tugas'] + item['nilai_uts'] + item['nilai_uas']) / 3;
            String score = avg.toStringAsFixed(1);
            String grade = avg >= 90 ? 'A' : (avg >= 80 ? 'B' : 'C');
            return _gradeRow(item['mata_pelajaran'], score, grade);
          }),
        ],
      ),
    );
  }

  TableRow _tableHeader() {
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[100]),
      children: const [
        Padding(
          padding: EdgeInsets.all(12),
          child: Text('Mata Pelajaran', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Padding(
          padding: EdgeInsets.all(12),
          child: Text('Nilai', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ),
        Padding(
          padding: EdgeInsets.all(12),
          child: Text('Predikat', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ),
      ],
    );
  }

  TableRow _gradeRow(String subject, String score, String grade) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(subject),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(score, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(grade, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: grade == 'A' ? Colors.green : Colors.orange)),
        ),
      ],
    );
  }

  Widget _buildTeacherNotes() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber[100]!),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Catatan Wali Kelas:', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text(
            'Ahmad menunjukkan perkembangan yang sangat baik dalam hafalan juz 30. Tingkatkan terus kedisiplinan dalam mengumpulkan tugas matematika.',
            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.brown),
          ),
        ],
      ),
    );
  }
}
