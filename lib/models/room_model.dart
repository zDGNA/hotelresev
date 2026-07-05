class Room {
  final int id;
  final String name;
  final String category;
  final String description;
  final double price;
  final String imageUrl;
  final List<String> gallery;
  final double rating;
  final int reviewCount;
  final List<String> facilities;
  final int capacity;
  final int bedCount;
  final double size; // m²
  final bool isAvailable;

  Room({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.gallery = const [],
    required this.rating,
    required this.reviewCount,
    required this.facilities,
    required this.capacity,
    required this.bedCount,
    required this.size,
    this.isAvailable = true,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      imageUrl: json['image_url']?.toString() ?? '',
      gallery:
          (json['gallery'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: json['review_count'] is int
          ? json['review_count']
          : int.tryParse(json['review_count']?.toString() ?? '0') ?? 0,
      facilities:
          (json['facilities'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      capacity: json['capacity'] is int
          ? json['capacity']
          : int.tryParse(json['capacity']?.toString() ?? '1') ?? 1,
      bedCount: json['bed_count'] is int
          ? json['bed_count']
          : int.tryParse(json['bed_count']?.toString() ?? '1') ?? 1,
      size: (json['size'] as num?)?.toDouble() ?? 0,
      isAvailable: json['is_available'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'gallery': gallery,
      'rating': rating,
      'review_count': reviewCount,
      'facilities': facilities,
      'capacity': capacity,
      'bed_count': bedCount,
      'size': size,
      'is_available': isAvailable,
    };
  }
}
