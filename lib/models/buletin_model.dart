class BuletinModel {
  final String id;
  final String title;
  final String content;
  final String author;
  final String date;

  BuletinModel({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'author': author,
      'date': date,
    };
  }

  factory BuletinModel.fromJson(Map<String, dynamic> json) {
    return BuletinModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      author: json['author'] ?? '',
      date: json['date'] ?? '',
    );
  }

  BuletinModel copyWith({
    String? title,
    String? content,
    String? author,
    String? date,
  }) {
    return BuletinModel(
      id: this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      author: author ?? this.author,
      date: date ?? this.date,
    );
  }
}
