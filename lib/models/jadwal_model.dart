class JadwalModel {
  final String id;
  final String title;
  final String speaker;
  final String time;
  final String location;
  final String type; // Rutin, Akbar, dll

  JadwalModel({
    required this.id,
    required this.title,
    required this.speaker,
    required this.time,
    required this.location,
    this.type = 'Umum',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'speaker': speaker,
      'time': time,
      'location': location,
      'type': type,
    };
  }

  factory JadwalModel.fromJson(Map<String, dynamic> json) {
    return JadwalModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      speaker: json['speaker'] ?? '',
      time: json['time'] ?? '',
      location: json['location'] ?? '',
      type: json['type'] ?? 'Umum',
    );
  }

  JadwalModel copyWith({
    String? title,
    String? speaker,
    String? time,
    String? location,
    String? type,
  }) {
    return JadwalModel(
      id: this.id,
      title: title ?? this.title,
      speaker: speaker ?? this.speaker,
      time: time ?? this.time,
      location: location ?? this.location,
      type: type ?? this.type,
    );
  }
}
