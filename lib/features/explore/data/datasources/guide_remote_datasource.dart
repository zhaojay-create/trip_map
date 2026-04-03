import '../../domain/entities/guide.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/footprint.dart';

class GuideRemoteDataSource {
  Future<List<Guide>> fetchGuides({String? city, String? keyword}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    var result = List<Guide>.from(_mockGuides);
    if (city != null && city.isNotEmpty) {
      result = result.where((g) => g.city == city).toList();
    }
    if (keyword != null && keyword.isNotEmpty) {
      result = result.where((g) =>
        g.title.contains(keyword) || g.city.contains(keyword)).toList();
    }
    return result;
  }

  Future<Guide?> fetchGuideById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockGuides.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<Comment>> fetchComments(String guideId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockComments;
  }

  Future<List<Footprint>> fetchFootprints() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockFootprints;
  }

  Future<List<String>> fetchVisitedCities() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return const ['北京', '上海', '成都', '杭州', '南京', '苏州', '厦门', '广州', '深圳', '重庆', '西安', '武汉'];
  }

  // ── Mock Data ──────────────────────────────────────────────────────

  static final List<Guide> _mockGuides = [
    Guide(
      id: 'g001', title: '厦门5日深度游攻略', city: '厦门',
      coverImage: 'https://picsum.photos/seed/guide1/400/500',
      authorId: 'u002', authorName: '旅行家小王',
      authorAvatar: 'https://picsum.photos/seed/author1/100/100',
      days: 5, avgCost: 3000, likeCount: 1234, collectCount: 856,
      commentCount: 328, isFree: true,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      steps: const [
        GuideStep(id: 'gs001', order: 1, name: '鼓浪屿', description: '建议上午去，避开人流高峰。岛上有很多特色小店和老建筑。', address: '福建省厦门市思明区鼓浪屿', latitude: 24.4469, longitude: 118.0647, images: ['https://picsum.photos/seed/gs001a/400/300', 'https://picsum.photos/seed/gs001b/400/300'], estimatedTime: '半天'),
        GuideStep(id: 'gs002', order: 2, name: '南普陀寺', description: '免门票，千年古刹，可以爬到后山俯瞰厦门。', address: '福建省厦门市思明区思明南路515号', latitude: 24.4408, longitude: 118.1001, images: ['https://picsum.photos/seed/gs002a/400/300'], estimatedTime: '2小时'),
        GuideStep(id: 'gs003', order: 3, name: '曾厝垵', description: '文艺渔村，晚上去更有氛围，各种小吃和手工艺品。', address: '福建省厦门市思明区曾厝垵', latitude: 24.4371, longitude: 118.1158, images: ['https://picsum.photos/seed/gs003a/400/300', 'https://picsum.photos/seed/gs003b/400/300'], estimatedTime: '3小时'),
        GuideStep(id: 'gs004', order: 4, name: '环岛路骑行', description: '沿海骑行，风景绝美，建议下午4点左右出发看日落。', address: '福建省厦门市思明区环岛路', latitude: 24.4350, longitude: 118.1500, images: ['https://picsum.photos/seed/gs004a/400/300'], estimatedTime: '3小时'),
        GuideStep(id: 'gs005', order: 5, name: '厦门大学', description: '中国最美大学之一，需提前预约入校。芙蓉隧道必看！', address: '福建省厦门市思明区思明南路422号', latitude: 24.4381, longitude: 118.0993, images: ['https://picsum.photos/seed/gs005a/400/300'], estimatedTime: '2小时'),
      ],
      restaurants: const [
        Restaurant(id: 'r001', name: '阿杰五味面线', images: ['https://picsum.photos/seed/rest1/400/300'], recommendedDishes: ['五味面线', '海蛎煎'], avgPrice: 30, address: '曾厝垵内', reason: '厦门老字号，面线糊一绝'),
        Restaurant(id: 'r002', name: '黄则和花生汤', images: ['https://picsum.photos/seed/rest2/400/300'], recommendedDishes: ['花生汤', '油条'], avgPrice: 15, address: '中山路附近', reason: '百年老店，花生汤香甜浓郁'),
        Restaurant(id: 'r003', name: '佳味再添', images: ['https://picsum.photos/seed/rest3/400/300'], recommendedDishes: ['沙茶面', '炸五香'], avgPrice: 25, address: '民族路', reason: '本地人最爱的沙茶面'),
      ],
      photoSpots: const [
        PhotoSpot(id: 'ps001', location: '鼓浪屿日光岩', backgroundImage: 'https://picsum.photos/seed/ps001/400/300', poseDescription: '侧身回头，看向远方大海', bestTime: '上午9-10点，光线柔和', tip: '站在观景台栏杆旁拍摄'),
        PhotoSpot(id: 'ps002', location: '环岛路木栈道', backgroundImage: 'https://picsum.photos/seed/ps002/400/300', poseDescription: '背对大海，迎风奔跑', bestTime: '下午5-6点，黄金时段', tip: '穿浅色连衣裙效果最佳'),
      ],
      expenseItems: const [
        GuideExpenseItem(category: '交通', description: '往返机票/高铁', amount: 1200),
        GuideExpenseItem(category: '住宿', description: '民宿4晚', amount: 1000),
        GuideExpenseItem(category: '餐饮', description: '5天用餐', amount: 500),
        GuideExpenseItem(category: '门票', description: '船票+景点', amount: 100),
        GuideExpenseItem(category: '购物', description: '伴手礼', amount: 200),
      ],
    ),
    Guide(id: 'g002', title: '成都3天美食之旅', city: '成都', coverImage: 'https://picsum.photos/seed/guide2/400/600', authorId: 'u003', authorName: '吃货小李', authorAvatar: 'https://picsum.photos/seed/author2/100/100', days: 3, avgCost: 2000, likeCount: 2341, collectCount: 1567, commentCount: 456, isFree: true, createdAt: DateTime.now().subtract(const Duration(days: 7)),
      steps: const [GuideStep(id: 'gs101', order: 1, name: '宽窄巷子', description: '成都必去打卡地，感受老成都的悠闲。', images: ['https://picsum.photos/seed/gs101/400/300'], estimatedTime: '3小时'), GuideStep(id: 'gs102', order: 2, name: '春熙路', description: '逛街购物，看国宝熊猫。', images: ['https://picsum.photos/seed/gs102/400/300'], estimatedTime: '2小时'), GuideStep(id: 'gs103', order: 3, name: '大熊猫繁育基地', description: '近距离观看大熊猫，早上去最活跃。', images: ['https://picsum.photos/seed/gs103/400/300'], estimatedTime: '半天')]),
    Guide(id: 'g003', title: '大理4日文艺慢旅行', city: '大理', coverImage: 'https://picsum.photos/seed/guide3/400/550', authorId: 'u004', authorName: '文艺青年阿花', authorAvatar: 'https://picsum.photos/seed/author3/100/100', days: 4, avgCost: 2500, likeCount: 987, collectCount: 654, commentCount: 123, price: 9.9, isFree: false, createdAt: DateTime.now().subtract(const Duration(days: 3)),
      steps: const [GuideStep(id: 'gs201', order: 1, name: '大理古城', description: '漫步古城，感受白族文化。', images: ['https://picsum.photos/seed/gs201/400/300'], estimatedTime: '半天'), GuideStep(id: 'gs202', order: 2, name: '洱海环游', description: '租电动车环洱海，沿途风景绝美。', images: ['https://picsum.photos/seed/gs202/400/300'], estimatedTime: '一天'), GuideStep(id: 'gs203', order: 3, name: '喜洲古镇', description: '品尝喜洲粑粑，看白族建筑。', images: ['https://picsum.photos/seed/gs203/400/300'], estimatedTime: '3小时')]),
    Guide(id: 'g004', title: '三亚5日海岛度假', city: '三亚', coverImage: 'https://picsum.photos/seed/guide4/400/480', authorId: 'u005', authorName: '海岛达人', authorAvatar: 'https://picsum.photos/seed/author4/100/100', days: 5, avgCost: 5000, likeCount: 3456, collectCount: 2345, commentCount: 567, isFree: true, createdAt: DateTime.now().subtract(const Duration(days: 10))),
    Guide(id: 'g005', title: '西安3天历史文化游', city: '西安', coverImage: 'https://picsum.photos/seed/guide5/400/520', authorId: 'u006', authorName: '历史迷小张', authorAvatar: 'https://picsum.photos/seed/author5/100/100', days: 3, avgCost: 1800, likeCount: 1567, collectCount: 987, commentCount: 234, isFree: true, createdAt: DateTime.now().subtract(const Duration(days: 20))),
    Guide(id: 'g006', title: '杭州2日周末小众路线', city: '杭州', coverImage: 'https://picsum.photos/seed/guide6/400/450', authorId: 'u007', authorName: '周末旅人', authorAvatar: 'https://picsum.photos/seed/author6/100/100', days: 2, avgCost: 800, likeCount: 876, collectCount: 543, commentCount: 89, price: 4.9, isFree: false, createdAt: DateTime.now().subtract(const Duration(days: 5))),
  ];

  static final List<Comment> _mockComments = [
    Comment(id: 'c001', userId: 'u010', userName: '快乐旅者', userAvatar: 'https://picsum.photos/seed/cu1/100/100', content: '攻略很详细，已经按照这个路线走了一遍，非常棒！', likeCount: 56, createdAt: DateTime.now().subtract(const Duration(days: 3)), replies: [
      Comment(id: 'c001r1', userId: 'u002', userName: '旅行家小王', userAvatar: 'https://picsum.photos/seed/author1/100/100', content: '谢谢支持！玩得开心就好 😄', likeCount: 12, createdAt: DateTime.now().subtract(const Duration(days: 2))),
    ]),
    Comment(id: 'c002', userId: 'u011', userName: '背包客阿May', userAvatar: 'https://picsum.photos/seed/cu2/100/100', content: '请问环岛路骑行大概需要多久？适合带小孩吗？', likeCount: 8, createdAt: DateTime.now().subtract(const Duration(days: 5)), replies: [
      Comment(id: 'c002r1', userId: 'u002', userName: '旅行家小王', userAvatar: 'https://picsum.photos/seed/author1/100/100', content: '全程大概3小时，有专用自行车道，带小孩也可以，但建议租双人车。', likeCount: 23, createdAt: DateTime.now().subtract(const Duration(days: 4))),
    ]),
    Comment(id: 'c003', userId: 'u012', userName: '摄影小白', userAvatar: 'https://picsum.photos/seed/cu3/100/100', content: '拍照打卡点推荐太实用了！日光岩那个角度绝了', likeCount: 34, createdAt: DateTime.now().subtract(const Duration(days: 1))),
  ];

  static final List<Footprint> _mockFootprints = [
    Footprint(id: 'f001', city: '北京', travelDate: DateTime.now().subtract(const Duration(days: 60)), photos: ['https://picsum.photos/seed/fp1a/400/300', 'https://picsum.photos/seed/fp1b/400/300', 'https://picsum.photos/seed/fp1c/400/300'], totalExpense: 4500, sourceGuideName: '北京5日经典路线', stops: const [FootprintStop(name: '故宫', photoUrl: 'https://picsum.photos/seed/fps1/200/200'), FootprintStop(name: '长城', photoUrl: 'https://picsum.photos/seed/fps2/200/200'), FootprintStop(name: '颐和园', photoUrl: 'https://picsum.photos/seed/fps3/200/200')], summary: '北京之行收获满满，历史文化的厚重感扑面而来。'),
    Footprint(id: 'f002', city: '成都', travelDate: DateTime.now().subtract(const Duration(days: 120)), photos: ['https://picsum.photos/seed/fp2a/400/300', 'https://picsum.photos/seed/fp2b/400/300'], totalExpense: 2800, sourceGuideName: '成都美食3日游', stops: const [FootprintStop(name: '宽窄巷子'), FootprintStop(name: '大熊猫基地')], summary: '成都真的太好吃了，火锅串串吃到撑。'),
    Footprint(id: 'f003', city: '杭州', travelDate: DateTime.now().subtract(const Duration(days: 200)), photos: ['https://picsum.photos/seed/fp3a/400/300'], totalExpense: 1500, stops: const [FootprintStop(name: '西湖'), FootprintStop(name: '灵隐寺')]),
  ];
}
