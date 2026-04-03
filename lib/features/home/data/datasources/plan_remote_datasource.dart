import '../../domain/entities/travel_plan.dart';

class PlanRemoteDataSource {
  Future<TravelPlan?> fetchActivePlan() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return TravelPlan(
      id: 'p001',
      title: '厦门5日深度游',
      city: '厦门',
      coverImage: 'https://picsum.photos/seed/xiamen/800/400',
      startDate: DateTime.now().subtract(const Duration(days: 2)),
      days: 5,
      status: PlanStatus.active,
      stops: [
        const PlanStop(id: 's001', name: '鼓浪屿', address: '福建省厦门市思明区鼓浪屿', latitude: 24.4469, longitude: 118.0647, note: '建议上午去，避开人流高峰', dayIndex: 1, isCompleted: true),
        const PlanStop(id: 's002', name: '南普陀寺', address: '福建省厦门市思明区思明南路515号', latitude: 24.4408, longitude: 118.1001, note: '免门票，烧香需排队', dayIndex: 2, isCompleted: true),
        const PlanStop(id: 's003', name: '曾厝垵', address: '福建省厦门市思明区曾厝垵', latitude: 24.4371, longitude: 118.1158, note: '晚上去更有氛围', dayIndex: 3, isCompleted: true),
        const PlanStop(id: 's004', name: '环岛路骑行', address: '福建省厦门市思明区环岛路', latitude: 24.4350, longitude: 118.1500, note: '租自行车大约30元/小时', dayIndex: 4),
        const PlanStop(id: 's005', name: '厦门大学', address: '福建省厦门市思明区思明南路422号', latitude: 24.4381, longitude: 118.0993, note: '需要提前预约入校', dayIndex: 4),
        const PlanStop(id: 's006', name: '中山路步行街', address: '福建省厦门市思明区中山路', latitude: 24.4534, longitude: 118.0842, note: '最后一天逛逛买伴手礼', dayIndex: 5),
        const PlanStop(id: 's007', name: '沙坡尾', address: '福建省厦门市思明区沙坡尾', latitude: 24.4430, longitude: 118.0850, note: '文艺打卡圣地', dayIndex: 5),
      ],
      packingItems: const [
        PackingItem(id: 'pk001', name: '身份证', category: '证件类', isPacked: true),
        PackingItem(id: 'pk002', name: '手机', category: '电子设备', isPacked: true),
        PackingItem(id: 'pk003', name: '充电宝', category: '电子设备', isPacked: true),
        PackingItem(id: 'pk004', name: '相机', category: '电子设备'),
        PackingItem(id: 'pk005', name: '防晒霜', category: '洗漱用品', isPacked: true),
        PackingItem(id: 'pk006', name: '牙刷', category: '洗漱用品', isPacked: true),
        PackingItem(id: 'pk007', name: '换洗内衣', category: '衣物', isPacked: true),
        PackingItem(id: 'pk008', name: '外套', category: '衣物'),
        PackingItem(id: 'pk009', name: '运动鞋', category: '衣物', isPacked: true),
        PackingItem(id: 'pk010', name: '雨伞', category: '其他'),
      ],
      expenses: [
        Expense(id: 'e001', category: '交通', amount: 580, note: '上海→厦门高铁', date: DateTime(2025, 3, 28)),
        Expense(id: 'e002', category: '住宿', amount: 320, note: '民宿第一晚', date: DateTime(2025, 3, 28)),
        Expense(id: 'e003', category: '餐饮', amount: 85, note: '海鲜大排档', date: DateTime(2025, 3, 28)),
        Expense(id: 'e004', category: '门票', amount: 35, note: '鼓浪屿船票', date: DateTime(2025, 3, 28)),
        Expense(id: 'e005', category: '住宿', amount: 320, note: '民宿第二晚', date: DateTime(2025, 3, 29)),
        Expense(id: 'e006', category: '餐饮', amount: 120, note: '沙茶面+土笋冻', date: DateTime(2025, 3, 29)),
        Expense(id: 'e007', category: '购物', amount: 65, note: '鼓浪屿纪念品', date: DateTime(2025, 3, 29)),
      ],
    );
  }

  Future<TravelPlan> toggleStopComplete(TravelPlan plan, String stopId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final updatedStops = plan.stops.map((s) {
      if (s.id == stopId) return s.copyWith(isCompleted: !s.isCompleted);
      return s;
    }).toList();
    return plan.copyWith(stops: updatedStops);
  }

  Future<TravelPlan> togglePackingItem(TravelPlan plan, String itemId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final updatedItems = plan.packingItems.map((item) {
      if (item.id == itemId) return item.copyWith(isPacked: !item.isPacked);
      return item;
    }).toList();
    return plan.copyWith(packingItems: updatedItems);
  }

  Future<TravelPlan> addExpense(TravelPlan plan, Expense expense) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return plan.copyWith(expenses: [...plan.expenses, expense]);
  }
}
