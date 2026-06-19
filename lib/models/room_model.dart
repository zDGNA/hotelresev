class Room {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final List<String> facilities;
  final int capacity;
  final int bedCount;
  final double size; // m²

  Room({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.facilities,
    required this.capacity,
    required this.bedCount,
    required this.size,
  });
}

// Data dummy untuk 1 hotel
class HotelData {
  static const String hotelName = "Grand Hyatt Jakarta";
  static const String hotelAddress = "Jl. Jend. Sudirman Kav. 28, Jakarta";
  static const String hotelPhone = "+62 21 5788 1234";

  static List<Room> rooms = [
    Room(
      id: "1",
      name: "Deluxe Room",
      description:
          "Kamar nyaman dengan pemandangan kota, cocok untuk perjalanan bisnis.",
      price: 850000,
      imageUrl:
          "https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800",
      rating: 4.5,
      reviewCount: 128,
      facilities: ["WiFi", "AC", "TV", "Minibar", "Safe Box"],
      capacity: 2,
      bedCount: 1,
      size: 32,
    ),
    Room(
      id: "2",
      name: "Deluxe Ocean View",
      description:
          "Kamar deluxe dengan pemandangan laut yang memukau dari balkon pribadi.",
      price: 1200000,
      imageUrl:
          "https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800",
      rating: 4.8,
      reviewCount: 95,
      facilities: ["WiFi", "AC", "TV", "Minibar", "Balkon", "Bathtub"],
      capacity: 2,
      bedCount: 1,
      size: 38,
    ),
    Room(
      id: "3",
      name: "Executive Suite",
      description:
          "Suite mewah dengan ruang tamu terpisah dan layanan butler 24 jam.",
      price: 2500000,
      imageUrl:
          "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800",
      rating: 4.9,
      reviewCount: 67,
      facilities: [
        "WiFi",
        "AC",
        "TV",
        "Minibar",
        "Living Room",
        "Butler",
        "Jacuzzi",
      ],
      capacity: 3,
      bedCount: 2,
      size: 65,
    ),
    Room(
      id: "4",
      name: "Presidential Suite",
      description:
          "Suite terbaik kami dengan pemandangan panorama dan fasilitas premium.",
      price: 5000000,
      imageUrl:
          "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800",
      rating: 5.0,
      reviewCount: 42,
      facilities: [
        "WiFi",
        "AC",
        "TV",
        "Minibar",
        "Living Room",
        "Butler",
        "Jacuzzi",
        "Dining Room",
      ],
      capacity: 4,
      bedCount: 2,
      size: 120,
    ),
    Room(
      id: "5",
      name: "Family Room",
      description:
          "Kamar luas untuk keluarga dengan 2 tempat tidur dan area bermain anak.",
      price: 1500000,
      imageUrl:
          "https://images.unsplash.com/photo-1566665797739-1674de7a421a?w=800",
      rating: 4.7,
      reviewCount: 83,
      facilities: ["WiFi", "AC", "TV", "Minibar", "Kids Area", "Extra Bed"],
      capacity: 4,
      bedCount: 2,
      size: 48,
    ),
  ];
}
