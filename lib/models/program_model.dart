import 'package:flutter/material.dart';

class ProgramModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String imageUrl;
  final double targetAmount;
  final double collectedAmount;
  final IconData icon;

  ProgramModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.targetAmount,
    required this.collectedAmount,
    required this.icon,
  });

  double get progress => (collectedAmount / targetAmount).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'targetAmount': targetAmount,
      'collectedAmount': collectedAmount,
      'iconCode': icon.codePoint,
    };
  }

  factory ProgramModel.fromJson(Map<String, dynamic> json) {
    return ProgramModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      targetAmount: (json['targetAmount'] ?? 0).toDouble(),
      collectedAmount: (json['collectedAmount'] ?? 0).toDouble(),
      icon: IconData(json['iconCode'] ?? Icons.volunteer_activism.codePoint, fontFamily: 'MaterialIcons'),
    );
  }
}
