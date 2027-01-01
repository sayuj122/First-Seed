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
