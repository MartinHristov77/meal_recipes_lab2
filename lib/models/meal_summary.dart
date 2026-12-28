class MealSummary {
  final String id;
  final String name;
  final String thumbnail;
  final String? category;

  MealSummary({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category,
  });

  factory MealSummary.fromJson(Map<String, dynamic> json) {
    return MealSummary(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumbnail: json['strMealThumb'] ?? '',
      category: json['strCategory'],
    );
  }
}
