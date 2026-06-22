import 'package:flutter/material.dart';

class Domain {
  final String id;
  final String name;
  final String description;
  final String iconAsset;
  final Color color;

  Domain({
    required this.id,
    required this.name,
    required this.description,
    required this.iconAsset,
    required this.color,
  });

  factory Domain.fromJson(Map<String, dynamic> json) {
    return Domain(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      iconAsset: json['iconAsset'] as String,
      color: _colorFromHex(json['color'] as String),
    );
  }

  static Color _colorFromHex(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}
