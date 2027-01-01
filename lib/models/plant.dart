class Plant {
  const Plant({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.description,
    required this.steps,
  });

  final String id;
  final String name;
  final String category;
  final String icon;
  final String description;
  final List<String> steps;

  factory Plant.fromJson(Map<String, dynamic> json) {
    for (final field in [
      'id',
      'name',
      'category',
      'icon',
      'description',
      'steps',
    ]) {
      if (!json.containsKey(field)) {
        throw FormatException('Plant json missing required field: $field');
      }
    }
    return Plant(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      icon: json['icon'] as String,
      description: json['description'] as String,
      steps: List<String>.from(json['steps'] as List),
    );
  }
}
