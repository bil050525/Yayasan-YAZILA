import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/doa_model.dart';
import '../../models/kajian_model.dart';
import '../../services/doa_service.dart';
import '../../services/kajian_service.dart';
import 'video_player_screen.dart';

class IslamicContentScreen extends StatefulWidget {
  final int initialTabIndex;
  const IslamicContentScreen({super.key, this.initialTabIndex = 0});

  @override
  State<IslamicContentScreen> createState() => _IslamicContentScreenState();
}

class _IslamicContentScreenState extends State<IslamicContentScreen> {
  // === STATE UNTUK DOA HARIAN ===
  final TextEditingController _searchController = TextEditingController();
  final DoaService _doaService = DoaService();
  String _searchQuery = '';
  List<DoaModel> _allDoas = [];
  bool _isLoadingDoa = true;

  // === STATE UNTUK KAJIAN VIDEO ===
  final KajianService _kajianService = KajianService();
  String _selectedKajianCategory = 'Semua';
  final List<String> _kajianCategories = ['Semua', 'Aqidah', 'Fiqih', 'Tanya Jawab', 'Kegiatan Santri', 'Umum'];
  List<KajianModel> _allKajian = [];
  bool _isLoadingKajian = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _loadDoas(),
      _loadKajian(),
    ]);
  }

  Future<void> _loadDoas() async {
    setState(() => _isLoadingDoa = true);
    final data = await _doaService.getDoas();
    setState(() {
      _allDoas = data;
      _isLoadingDoa = false;
    });
  }

  Future<void> _loadKajian() async {
    setState(() => _isLoadingKajian = true);
    final data = await _kajianService.getKajian();
    setState(() {
      _allKajian = data;
      _isLoadingKajian = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTabIndex,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Kajian & Doa'),
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Doa Harian', icon: Icon(Icons.menu_book)),
              Tab(text: 'Kajian Video', icon: Icon(Icons.video_library)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildDoaList(),
            _buildKajianScreen(),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // BAGIAN 1: DOA HARIAN
  // ==========================================
  Widget _buildDoaList() {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isLoadingDoa) {
      return Center(child: CircularProgressIndicator(color: isDark ? Colors.white : Colors.green));
    }

    final filteredDoas = _allDoas.where((doa) {
      final title = doa.title.toLowerCase();
      final translation = doa.translation.toLowerCase();
      final query = _searchQuery.toLowerCase();
      return title.contains(query) || translation.contains(query);
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadDoas,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari doa harian...',
                hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.green),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          
          Expanded(
            child: filteredDoas.isEmpty
                ? _buildEmptySearch()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredDoas.length,
                    itemBuilder: (context, index) {
                      final doa = filteredDoas[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: AppTheme.premiumShadowDecoration(context).copyWith(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            dividerColor: Colors.transparent,
                            textTheme: TextTheme(
                              titleMedium: TextStyle(color: isDark ? Colors.white : Colors.black87),
                            ),
                          ),
                          child: ExpansionTile(
                            iconColor: isDark ? Colors.white70 : Colors.black54,
                            collapsedIconColor: isDark ? Colors.white38 : Colors.black54,
                            title: Text(doa.title, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      doa.arabic,
                                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black),
                                      textAlign: TextAlign.right,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      doa.latin,
                                      style: TextStyle(fontStyle: FontStyle.italic, color: isDark ? Colors.white60 : Colors.grey[600]),
                                      textAlign: TextAlign.left,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '"${doa.translation}"',
                                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.grey[800]),
                                      textAlign: TextAlign.left,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySearch() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Doa tidak ditemukan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Coba gunakan kata kunci lain',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BAGIAN 2: KAJIAN VIDEO
  // ==========================================
  Widget _buildKajianScreen() {
    if (_isLoadingKajian) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_allKajian.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.video_library_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('Belum ada video kajian.', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text('Admin akan segera mengupdate konten.', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadKajian,
              icon: const Icon(Icons.refresh),
              label: const Text('Perbarui'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            )
          ],
        ),
      );
    }

    final hasHero = _allKajian.any((k) => k.isHero);
    KajianModel? heroVideo;
    List<KajianModel> othersList = [];

    if (hasHero) {
      heroVideo = _allKajian.firstWhere((k) => k.isHero);
      othersList = _allKajian.where((k) => k.id != heroVideo!.id).toList();
    } else {
      othersList = _allKajian;
    }

    if (_selectedKajianCategory != 'Semua') {
      othersList = _allKajian.where((k) => k.category == _selectedKajianCategory).toList();
      heroVideo = null; // Sembunyikan hero jika sedang filter kategori tertentu
    }

    return RefreshIndicator(
      onRefresh: _loadKajian,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (heroVideo != null && _selectedKajianCategory == 'Semua') _buildHeroVideoCard(heroVideo),
            _buildCategoryFilterChips(),
            _buildVideoList(othersList),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroVideoCard(KajianModel video) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoPlayerScreen(
              videoId: video.videoId,
              title: video.title,
              speaker: video.speaker,
              date: video.date,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        height: 220,
        decoration: AppTheme.premiumShadowDecoration(context).copyWith(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                video.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: Colors.green[200]),
              ),
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)
                    ]
                  ),
                  child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white.withOpacity(0.9)),
                ),
              ),
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('VIDEO UTAMA', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        video.title,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilterChips() {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: _kajianCategories.map((category) {
          final isSelected = _selectedKajianCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedKajianCategory = category;
                  });
                }
              },
              selectedColor: Colors.green[700],
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.green[800]),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: isDark ? const Color(0xFF2C2C2C) : Colors.green[50],
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildVideoList(List<KajianModel> videos) {
    if (videos.isEmpty) {
      if (_allKajian.length == 1 && _selectedKajianCategory == 'Semua') {
         return const SizedBox.shrink(); // Cuma ada hero video
      }
      return Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Text('Tidak ada video lain untuk kategori ini.', style: TextStyle(color: Colors.grey[600])),
        ),
      );
    }

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VideoPlayerScreen(
                  videoId: video.videoId,
                  title: video.title,
                  speaker: video.speaker,
                  date: video.date,
                ),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.premiumShadowDecoration(context).copyWith(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 120,
                    height: 80,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          video.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(color: Colors.green[100]),
                        ),
                        Center(child: Icon(Icons.play_circle_outline, size: 32, color: Colors.white.withOpacity(0.8))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        video.speaker,
                        style: TextStyle(color: Colors.grey[700], fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        video.category,
                        style: TextStyle(color: Colors.grey[500], fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
