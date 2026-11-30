import 'city.dart';

class Destination {
  final int id;
  final int cityId;
  final String destinationName;
  final String? description;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;
  final String administrativeCityRegency;
  final int? ticketPrice;
  final int? mainFoodPriceMin;
  final int? mainFoodPriceMax;
  final double? rating;
  final int? googleReviewCount;
  final String? foodSpecialty;
  final String? reviewSummary;
  final String? dataNotes;
  final String? dataSourceStatus;
  final City? city;
  final List<String> categories;

  const Destination({
    required this.id,
    required this.cityId,
    required this.destinationName,
    this.description,
    this.address,
    this.latitude,
    this.longitude,
    this.imageUrl,
    required this.administrativeCityRegency,
    this.ticketPrice,
    this.mainFoodPriceMin,
    this.mainFoodPriceMax,
    this.rating,
    this.googleReviewCount,
    this.foodSpecialty,
    this.reviewSummary,
    this.dataNotes,
    this.dataSourceStatus,
    this.city,
    this.categories = const [],
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    final cityData = json['city'];
    final categoryData = json['categories'] as List? ?? [];

    return Destination(
      id: (json['id'] as num?)?.toInt() ?? 0,
      cityId: (json['city_id'] as num?)?.toInt() ?? 0,
      destinationName: json['destination_name'] ?? '',
      description: json['description'],
      address: json['address'],
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
      imageUrl: json['image_url'],
      administrativeCityRegency: json['administrative_city_regency'] ?? '',
      ticketPrice: (json['ticket_price_rp'] as num?)?.toInt(),
      mainFoodPriceMin: (json['main_food_price_min_rp'] as num?)?.toInt(),
      mainFoodPriceMax: (json['main_food_price_max_rp'] as num?)?.toInt(),
      rating: double.tryParse(json['rating']?.toString() ?? ''),
      googleReviewCount: (json['google_review_count'] as num?)?.toInt(),
      foodSpecialty: json['food_specialty'],
      reviewSummary: json['review_summary'],
      dataNotes: json['data_notes'],
      dataSourceStatus: json['data_source_status'],
      city: cityData != null
          ? City.fromJson(cityData as Map<String, dynamic>)
          : null,
      categories: categoryData
          .map<String>((item) => item['category_name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList(),
    );
  }
}
