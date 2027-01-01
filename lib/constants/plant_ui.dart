import 'package:flutter/material.dart';

const List<String> allCategories = ['vegetable', 'fruit', 'tree'];

const Map<String, String> categoryDisplayNames = {
  'vegetable': 'Vegetables',
  'fruit': 'Fruits',
  'tree': 'Trees',
};

const Map<String, IconData> categoryIcons = {
  'vegetable': Icons.eco,
  'fruit': Icons.local_florist,
  'tree': Icons.park,
};

const Map<String, List<Color>> categoryGradients = {
  'vegetable': [Color(0xFF81C784), Color(0xFF2E7D32)],
  'fruit': [Color(0xFFFFB74D), Color(0xFFEF6C00)],
  'tree': [Color(0xFFA1887F), Color(0xFF4E342E)],
};

const Map<String, IconData> _plantIconMap = {
  'eco': Icons.eco,
  'local_fire_department': Icons.local_fire_department,
  'grass': Icons.grass,
  'local_florist': Icons.local_florist,
  'spa': Icons.spa,
  'forest': Icons.forest,
  'park': Icons.park,
};

IconData plantIconFor(String key) => _plantIconMap[key] ?? Icons.eco;
