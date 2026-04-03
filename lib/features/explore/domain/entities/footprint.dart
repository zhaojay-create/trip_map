class Footprint {
  final String id;
  final String city;
  final DateTime travelDate;
  final List<String> photos;
  final double totalExpense;
  final String? sourcePlanId;
  final String? sourceGuideName;
  final List<FootprintStop> stops;
  final String? summary;

  const Footprint({
    required this.id,
    required this.city,
    required this.travelDate,
    this.photos = const [],
    this.totalExpense = 0,
    this.sourcePlanId,
    this.sourceGuideName,
    this.stops = const [],
    this.summary,
  });
}

class FootprintStop {
  final String name;
  final String? photoUrl;
  final DateTime? visitedAt;

  const FootprintStop({
    required this.name,
    this.photoUrl,
    this.visitedAt,
  });
}
