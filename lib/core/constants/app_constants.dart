class AppConstants {
  static const String appName = 'TripMap';
  static const String appVersion = '0.1.0';

  // API
  static const String baseUrl = 'https://api.tripmap.com/v1';
  static const int connectTimeout = 15000;
  static const int receiveTimeout = 15000;

  // Pagination
  static const int pageSize = 20;

  // Expense categories
  static const List<String> expenseCategories = [
    '交通',
    '住宿',
    '餐饮',
    '门票',
    '购物',
    '其他',
  ];

  // Travel style tags
  static const List<String> travelStyleTags = [
    '深度游',
    '打卡型',
    '穷游',
    '摄影团',
    '美食之旅',
    '亲子游',
    '情侣游',
  ];

  // Hot cities
  static const List<String> hotCities = [
    '北京',
    '上海',
    '成都',
    '厦门',
    '大理',
    '三亚',
    '杭州',
    '重庆',
    '西安',
    '丽江',
  ];

  // Packing list templates
  static const Map<String, List<String>> packingTemplates = {
    '证件类': ['身份证', '护照', '驾照', '学生证'],
    '电子设备': ['手机', '充电器', '充电宝', '耳机', '相机'],
    '洗漱用品': ['牙刷', '牙膏', '毛巾', '洗面奶', '防晒霜'],
    '衣物': ['换洗内衣', '外套', '运动鞋', '拖鞋'],
    '药品': ['感冒药', '创可贴', '肠胃药', '晕车药'],
    '其他': ['雨伞', '水杯', '零食', '现金'],
  };
}
