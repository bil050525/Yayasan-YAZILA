import 'package:flutter/material.dart';
import '../models/jadwal_model.dart';
import '../models/buletin_model.dart';
import '../services/jadwal_service.dart';
import '../services/buletin_service.dart';

class DakwahScreen extends StatefulWidget {
  const DakwahScreen({super.key});

  @override
  State<DakwahScreen> createState() => _DakwahScreenState();
}

class _DakwahScreenState extends State<DakwahScreen> {
  final JadwalService _jadwalService = JadwalService();
  final BuletinService _buletinService = BuletinService();
  
  List<JadwalModel> _jadwalKajian = [];
  List<BuletinModel> _buletinDakwah = [];
  
  bool _isLoadingJadwal = true;
  bool _isLoadingBuletin = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _loadJadwal(),
      _loadBuletin(),
    ]);
  }

  Future<void> _loadJadwal() async {
    setState(() => _isLoadingJadwal = true);
    final data = await _jadwalService.getJadwal();
    setState(() {
      _jadwalKajian = data;
      _isLoadingJadwal = false;
    });
  }

  Future<void> _loadBuletin() async {
    setState(() => _isLoadingBuletin = true);
    final data = await _buletinService.getBuletin();
    setState(() {
      _buletinDakwah = data;
      _isLoadingBuletin = false;
    });
  }

  void _bukaDetailKajian(String tema) {
    print("Detail kajian: $tema");
  }

  void _bukaDetailBuletin(BuletinModel buletin) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          final bool isDarkModal = Theme.of(context).brightness == Brightness.dark;
          return Container(
            color: Theme.of(context).cardColor,
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(buletin.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDarkModal ? Colors.white : Colors.black)),
                  const SizedBox(height: 8),
                  Text('Oleh: ${buletin.author} • ${buletin.date}', style: TextStyle(color: isDarkModal ? Colors.white60 : Colors.grey[600], fontSize: 13)),
                  Divider(height: 32, color: isDarkModal ? Colors.white10 : Colors.grey[200]),
                  Text(buletin.content, style: TextStyle(fontSize: 16, height: 1.6, color: isDarkModal ? Colors.white70 : Colors.black87)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text("Pusat Dakwah", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
          elevation: 0,
          leading: const BackButton(color: Colors.white),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.white,
            indicatorWeight: 4,
            tabs: [
              Tab(text: "Jadwal Kajian", icon: Icon(Icons.event_note)),
              Tab(text: "Buletin Islami", icon: Icon(Icons.article)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // --- ISI TAB 1: JADWAL KAJIAN ---
            _isLoadingJadwal 
              ? const Center(child: CircularProgressIndicator())
              : _jadwalKajian.isEmpty
                ? Center(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text('Belum ada jadwal kajian terbaru.', style: TextStyle(color: Colors.grey)),
                    ],
                  ))
                : RefreshIndicator(
                    onRefresh: _loadJadwal,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _jadwalKajian.length,
                      itemBuilder: (context, index) {
                        final item = _jadwalKajian[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 2,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF1B5E20).withOpacity(0.1),
                              child: const Icon(Icons.calendar_month, color: Color(0xFF1B5E20)),
                            ),
                            title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.person, size: 14, color: Colors.grey),
                                      const SizedBox(width: 5),
                                      Text(item.speaker, style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey[800])),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time, size: 14, color: Colors.grey),
                                      const SizedBox(width: 5),
                                      Text(item.time, style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey[800])),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on, size: 14, color: Colors.grey),
                                      const SizedBox(width: 5),
                                      Text(item.location, style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey[800])),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            onTap: () => _bukaDetailKajian(item.title),
                          ),
                        );
                      },
                    ),
                  ),

            // --- ISI TAB 2: BULETIN ISLAMI ---
            _isLoadingBuletin
              ? const Center(child: CircularProgressIndicator())
              : _buletinDakwah.isEmpty
                ? Center(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.article_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text('Belum ada artikel buletin.', style: TextStyle(color: Colors.grey)),
                    ],
                  ))
                : RefreshIndicator(
                    onRefresh: _loadBuletin,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _buletinDakwah.length,
                      itemBuilder: (context, index) {
                        final item = _buletinDakwah[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Oleh: ${item.author}", style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey[600])),
                                    Text(item.date, style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey[600])),
                                  ],
                                ),
                                Divider(height: 24, thickness: 1, color: isDark ? Colors.white10 : Colors.grey[200]),
                                SizedBox(
                                  width: double.infinity,
                                  child: TextButton.icon(
                                    onPressed: () => _bukaDetailBuletin(item),
                                    icon: const Icon(Icons.chrome_reader_mode, size: 18, color: Color(0xFF1B5E20)),
                                    label: const Text("Baca Artikel", style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
                                    style: TextButton.styleFrom(
                                      backgroundColor: const Color(0xFF1B5E20).withOpacity(0.1),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
