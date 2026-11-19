class City {
  final int id;
  final String cityName;
  final String province;
  final String? imageUrl;

  const City({
    required this.id,
    required this.cityName,
    required this.province,
    this.imageUrl,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] as int,
      cityName: json['city_name'] ?? '',
      province: json['province'] ?? '',
      imageUrl: json['image_url'],
    );
  }
}
