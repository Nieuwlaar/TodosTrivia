import 'package:flutter/material.dart';

class Genre {
  final String id;
  final String name;
  final String description;
  final String iconAsset;
  final String quizFile;
  final Color color;

  Genre({
    required this.id,
    required this.name,
    required this.description,
    required this.iconAsset,
    required this.quizFile,
    required this.color,
  });

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      iconAsset: json['iconAsset'] as String,
      quizFile: json['quizFile'] as String,
      color: _colorFromHex(json['color'] as String),
    );
  }

  static Color _colorFromHex(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}
