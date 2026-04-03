class TravelPlan {
  final String id;
  final String title;
  final String city;
  final String coverImage;
  final DateTime startDate;
  final int days;
  final PlanStatus status;
  final List<PlanStop> stops;
  final List<PackingItem> packingItems;
  final List<Expense> expenses;
  final String? sourceGuideId;

  const TravelPlan({
    required this.id,
    required this.title,
    required this.city,
    required this.coverImage,
    required this.startDate,
    required this.days,
    this.status = PlanStatus.draft,
    this.stops = const [],
    this.packingItems = const [],
    this.expenses = const [],
    this.sourceGuideId,
  });

  int get completedStops => stops.where((s) => s.isCompleted).length;
  double get progress => stops.isEmpty ? 0 : completedStops / stops.length;
  double get totalExpense => expenses.fold(0, (sum, e) => sum + e.amount);

  TravelPlan copyWith({
    String? title,
    String? city,
    String? coverImage,
    DateTime? startDate,
    int? days,
    PlanStatus? status,
    List<PlanStop>? stops,
    List<PackingItem>? packingItems,
    List<Expense>? expenses,
  }) {
    return TravelPlan(
      id: id,
      title: title ?? this.title,
      city: city ?? this.city,
      coverImage: coverImage ?? this.coverImage,
      startDate: startDate ?? this.startDate,
      days: days ?? this.days,
      status: status ?? this.status,
      stops: stops ?? this.stops,
      packingItems: packingItems ?? this.packingItems,
      expenses: expenses ?? this.expenses,
      sourceGuideId: sourceGuideId,
    );
  }
}

enum PlanStatus { draft, active, completed }

class PlanStop {
  final String id;
  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? note;
  final int dayIndex;
  final bool isCompleted;
  final String? photoUrl;

  const PlanStop({
    required this.id,
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.note,
    required this.dayIndex,
    this.isCompleted = false,
    this.photoUrl,
  });

  PlanStop copyWith({
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? note,
    int? dayIndex,
    bool? isCompleted,
    String? photoUrl,
  }) {
    return PlanStop(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      note: note ?? this.note,
      dayIndex: dayIndex ?? this.dayIndex,
      isCompleted: isCompleted ?? this.isCompleted,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

class PackingItem {
  final String id;
  final String name;
  final String category;
  final bool isPacked;

  const PackingItem({
    required this.id,
    required this.name,
    required this.category,
    this.isPacked = false,
  });

  PackingItem copyWith({bool? isPacked}) {
    return PackingItem(
      id: id,
      name: name,
      category: category,
      isPacked: isPacked ?? this.isPacked,
    );
  }
}

class Expense {
  final String id;
  final String category;
  final double amount;
  final String? note;
  final DateTime date;

  const Expense({
    required this.id,
    required this.category,
    required this.amount,
    this.note,
    required this.date,
  });
}
