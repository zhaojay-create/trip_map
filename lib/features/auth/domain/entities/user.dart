class User {
  final String id;
  final String nickname;
  final String avatar;
  final String? phone;
  final String? bio;
  final String? city;
  final int level;
  final int citiesVisited;
  final int guidesCount;
  final int followersCount;
  final int followingCount;
  final double walletBalance;
  final List<String> travelTags;
  final bool isVerified;

  const User({
    required this.id,
    required this.nickname,
    required this.avatar,
    this.phone,
    this.bio,
    this.city,
    this.level = 1,
    this.citiesVisited = 0,
    this.guidesCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.walletBalance = 0.0,
    this.travelTags = const [],
    this.isVerified = false,
  });

  User copyWith({
    String? nickname,
    String? avatar,
    String? phone,
    String? bio,
    String? city,
    int? level,
    int? citiesVisited,
    int? guidesCount,
    int? followersCount,
    int? followingCount,
    double? walletBalance,
    List<String>? travelTags,
    bool? isVerified,
  }) {
    return User(
      id: id,
      nickname: nickname ?? this.nickname,
      avatar: avatar ?? this.avatar,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      city: city ?? this.city,
      level: level ?? this.level,
      citiesVisited: citiesVisited ?? this.citiesVisited,
      guidesCount: guidesCount ?? this.guidesCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      walletBalance: walletBalance ?? this.walletBalance,
      travelTags: travelTags ?? this.travelTags,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
