class KajianModel {
  final String id;
  final String title;
  final String speaker;
  final String date;
  final String category;
  final String videoId;
  final bool isHero;

  KajianModel({
    required this.id,
    required this.title,
    required this.speaker,
    required this.date,
    required this.category,
    required this.videoId,
    this.isHero = false,
  });

  // Otomatis mendapatkan thumbnail dari YouTube ID
  String get imageUrl => 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'speaker': speaker,
      'date': date,
      'category': category,
      'videoId': videoId,
      'isHero': isHero,
    };
  }

  factory KajianModel.fromJson(Map<String, dynamic> json) {
    return KajianModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      speaker: json['speaker'] ?? '',
      date: json['date'] ?? '',
      category: json['category'] ?? 'Umum',
      videoId: json['videoId'] ?? '',
      isHero: json['isHero'] ?? false,
    );
  }

  KajianModel copyWith({
    String? title,
    String? speaker,
    String? date,
    String? category,
    String? videoId,
    bool? isHero,
  }) {
    return KajianModel(
      id: this.id,
      title: title ?? this.title,
      speaker: speaker ?? this.speaker,
      date: date ?? this.date,
      category: category ?? this.category,
      videoId: videoId ?? this.videoId,
      isHero: isHero ?? this.isHero,
    );
  }
}
