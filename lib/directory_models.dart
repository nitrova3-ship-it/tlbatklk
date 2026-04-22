class DirectoryBusiness {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final String phone;
  final String whatsapp;
  final String address;
  final String? website;
  final String? workingHours;
  final double? rating;
  final int? reviewCount;
  final List<String> tags;
  final bool isVerified;
  final bool isFeatured;

  const DirectoryBusiness({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.phone,
    required this.whatsapp,
    required this.address,
    this.website,
    this.workingHours,
    this.rating,
    this.reviewCount,
    this.tags = const [],
    this.isVerified = false,
    this.isFeatured = false,
  });
}

class DirectorySubcategory {
  final String id;
  final String name;
  final String emoji;
  final List<DirectoryBusiness> businesses;

  const DirectorySubcategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.businesses,
  });
}

class DirectoryCategory {
  final String id;
  final String name;
  final String emoji;
  final String color;
  final List<DirectorySubcategory> subcategories;
  final List<DirectoryBusiness> directBusinesses;

  const DirectoryCategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    this.subcategories = const [],
    this.directBusinesses = const [],
  });

  bool get hasSubcategories => subcategories.isNotEmpty;
}
