class ServiceImage {
  final int id;
  final String imageUrl;
  final bool isPrimary;

  ServiceImage({required this.id, required this.imageUrl, required this.isPrimary});

  factory ServiceImage.fromJson(Map<String, dynamic> json) {
    return ServiceImage(
      id: json['id'],
      imageUrl: json['image_url'],
      isPrimary: json['is_primary'],
    );
  }
}

class TouristService {
  final int id;
  final String name;
  final String description;
  final double basePrice;
  final List<ServiceImage> images;

  TouristService({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.images,
  });

  factory TouristService.fromJson(Map<String, dynamic> json) {
    var imagesFromJson = json['images'] as List;
    List<ServiceImage> imageList = imagesFromJson.map((i) => ServiceImage.fromJson(i)).toList();

    return TouristService(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      basePrice: double.parse(json['base_price'].toString()),
      images: imageList,
    );
  }

  String? get primaryImageUrl {
    if (images.isEmpty) return null;
    try {
      return images.firstWhere((img) => img.isPrimary).imageUrl;
    } catch (e) {
      return images.first.imageUrl;
    }
  }

  int get imageCount => images.length;

}