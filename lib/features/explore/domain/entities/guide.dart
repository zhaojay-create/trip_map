class Guide {
  final String id;
  final String title;
  final String city;
  final String coverImage;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final int days;
  final double avgCost;
  final int likeCount;
  final int collectCount;
  final int commentCount;
  final int purchaseCount;
  final double? price;
  final bool isFree;
  final List<GuideStep> steps;
  final List<Restaurant> restaurants;
  final List<PhotoSpot> photoSpots;
  final List<GuideExpenseItem> expenseItems;
  final DateTime createdAt;
  final GuideStatus status;

  const Guide({
    required this.id,
    required this.title,
    required this.city,
    required this.coverImage,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.days,
    required this.avgCost,
    this.likeCount = 0,
    this.collectCount = 0,
    this.commentCount = 0,
    this.purchaseCount = 0,
    this.price,
    this.isFree = true,
    this.steps = const [],
    this.restaurants = const [],
    this.photoSpots = const [],
    this.expenseItems = const [],
    required this.createdAt,
    this.status = GuideStatus.published,
  });
}

enum GuideStatus { draft, reviewing, published, rejected }

class GuideStep {
  final String id;
  final int order;
  final String name;
  final String? description;
  final String? address;
  final double? latitude;
  final double? longitude;
  final List<String> images;
  final String? estimatedTime;

  const GuideStep({
    required this.id,
    required this.order,
    required this.name,
    this.description,
    this.address,
    this.latitude,
    this.longitude,
    this.images = const [],
    this.estimatedTime,
  });
}

class Restaurant {
  final String id;
  final String name;
  final List<String> images;
  final List<String> recommendedDishes;
  final double avgPrice;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? reason;

  const Restaurant({
    required this.id,
    required this.name,
    this.images = const [],
    this.recommendedDishes = const [],
    required this.avgPrice,
    this.address,
    this.latitude,
    this.longitude,
    this.reason,
  });
}

class PhotoSpot {
  final String id;
  final String location;
  final String? backgroundImage;
  final String? poseDescription;
  final String? poseImage;
  final String? bestTime;
  final String? tip;

  const PhotoSpot({
    required this.id,
    required this.location,
    this.backgroundImage,
    this.poseDescription,
    this.poseImage,
    this.bestTime,
    this.tip,
  });
}

class GuideExpenseItem {
  final String category;
  final String description;
  final double amount;

  const GuideExpenseItem({
    required this.category,
    required this.description,
    required this.amount,
  });
}
