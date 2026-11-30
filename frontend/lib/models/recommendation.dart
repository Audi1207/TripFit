import '../../models/destination.dart';

class Recommendation {
  final String cityName;
  final Map<String, dynamic> budgetSummary;
  final List<Map<String, dynamic>> itinerary;
  final Map<String, dynamic> recommendationSummary;
  final List<Destination> categoryAlternatives;
  final List<Destination> budgetAlternatives;

  const Recommendation({
    required this.cityName,
    required this.budgetSummary,
    required this.itinerary,
    required this.recommendationSummary,
    required this.categoryAlternatives,
    required this.budgetAlternatives,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    final data = Map<String, dynamic>.from(json['data'] ?? {});

    return Recommendation(
      cityName: data['city_name']?.toString() ?? '',
      budgetSummary: Map<String, dynamic>.from(data['budget_summary'] ?? {}),
      itinerary: (data['itinerary'] as List? ?? [])
          .map((item) => Map<String, dynamic>.from(item))
          .toList(),
      recommendationSummary: Map<String, dynamic>.from(
        data['recommendation_summary'] ?? {},
      ),
      categoryAlternatives: (data['category_alternatives'] as List? ?? [])
          .map((item) => Destination.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      budgetAlternatives: (data['budget_alternatives'] as List? ?? [])
          .map((item) => Destination.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}
