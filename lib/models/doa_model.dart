class DoaModel {
  final String id;
  final String title;
  final String arabic;
  final String latin;
  final String translation;

  DoaModel({
    required this.id,
    required this.title,
    required this.arabic,
    required this.latin,
    required this.translation,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'arabic': arabic,
      'latin': latin,
      'translation': translation,
    };
  }

  factory DoaModel.fromJson(Map<String, dynamic> json) {
    return DoaModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      arabic: json['arabic'] ?? '',
      latin: json['latin'] ?? '',
      translation: json['translation'] ?? '',
    );
  }

  DoaModel copyWith({
    String? title,
    String? arabic,
    String? latin,
    String? translation,
  }) {
    return DoaModel(
      id: this.id,
      title: title ?? this.title,
      arabic: arabic ?? this.arabic,
      latin: latin ?? this.latin,
      translation: translation ?? this.translation,
    );
  }
}
