/**
 * 应用图标系统常量配置
 * 统一管理所有图标资源，提供完整的图标设计规范
 */

export class IconConstants {
  // ========== 图标尺寸规范 ==========
  static readonly ICON_SIZE_SMALL = 16;
  static readonly ICON_SIZE_MEDIUM = 24;
  static readonly ICON_SIZE_LARGE = 32;
  static readonly ICON_SIZE_XLARGE = 48;

  // ========== 底部导航图标 ==========
  static readonly TAB_HOME = $r('app.media.ic_home');
  static readonly TAB_HOME_ACTIVE = $r('app.media.ic_home_active');
  static readonly TAB_LIST = $r('app.media.ic_list');
  static readonly TAB_LIST_ACTIVE = $r('app.media.ic_list_active');
  static readonly TAB_ADD = $r('app.media.ic_add_circle');
  static readonly TAB_ADD_ACTIVE = $r('app.media.ic_add_circle_active');
  static readonly TAB_CHART = $r('app.media.ic_chart');
  static readonly TAB_CHART_ACTIVE = $r('app.media.ic_chart_active');
  static readonly TAB_PROFILE = $r('app.media.ic_profile');
  static readonly TAB_PROFILE_ACTIVE = $r('app.media.ic_profile_active');

  // ========== 首页统计卡片专用图标 ==========
// 首页统计卡片专用图标
  static readonly STATS_TOTAL_ITEMS = $r('app.media.ic_home'); // 总物品数量 - 使用房子图标
  static readonly STATS_EXPIRING_SOON = $r('app.media.ic_notification'); // 即将到期 - 使用通知图标
  static readonly STATS_EXPIRED_ITEMS = $r('app.media.ic_settings'); // 已过期物品 - 使用设置图标

  // ========== 统计和数据图标 ==========
  static readonly ICON_CHART = $r('app.media.ic_chart');
  static readonly ICON_ANALYTICS = $r('app.media.ic_chart'); // 使用图表图标替代分析
  static readonly ICON_REPORT = $r('app.media.ic_chart'); // 使用图表图标替代报告
  static readonly ICON_DASHBOARD = $r('app.media.ic_chart'); // 使用图表图标替代仪表板

  // ========== 快速操作专用图标 ==========
  static readonly QUICK_CAMERA = $r('app.media.ic_camera'); // 拍照添加
  static readonly QUICK_EDIT = $r('app.media.ic_edit'); // 订单录入
  static readonly QUICK_SEARCH = $r('app.media.ic_search'); // 搜索物品
  static readonly QUICK_LOCATION = $r('app.media.ic_settings'); // 位置管理

  // ========== 功能图标 ==========
  // 基础操作 - 语义化图标定义
  static readonly ICON_ADD = $r('app.media.ic_add');
  static readonly ICON_EDIT = $r('app.media.ic_edit');
  static readonly ICON_DELETE = $r('app.media.ic_clear');
  static readonly ICON_SAVE = $r('app.media.ic_add'); // 临时使用，建议添加专用保存图标
  static readonly ICON_CANCEL = $r('app.media.ic_clear');
  static readonly ICON_CHECK = $r('app.media.ic_add'); // 临时使用，建议添加专用勾选图标
  static readonly ICON_CLOSE = $r('app.media.ic_clear');

  // 导航类 - 语义化图标定义
  static readonly ICON_BACK = $r('app.media.ic_back');
  static readonly ICON_FORWARD = $r('app.media.ic_arrow_right');
  static readonly ICON_HOME = $r('app.media.ic_home');
  static readonly ICON_MENU = $r('app.media.ic_more');
  static readonly ICON_MORE = $r('app.media.ic_more');
  static readonly ICON_ARROW_RIGHT = $r('app.media.ic_arrow_right');
  static readonly ICON_ARROW_DOWN = $r('app.media.ic_more'); // 临时使用，建议添加专用下箭头图标
  static readonly ICON_ARROW_UP = $r('app.media.ic_more'); // 临时使用，建议添加专用上箭头图标

  // 搜索和筛选 - 使用存在的图标
  static readonly ICON_SEARCH = $r('app.media.ic_search');
  static readonly ICON_FILTER = $r('app.media.ic_settings'); // 使用设置图标替代筛选
  static readonly ICON_SORT = $r('app.media.ic_settings'); // 使用设置图标替代排序
  static readonly ICON_CLEAR = $r('app.media.ic_clear');
  static readonly ICON_REFRESH = $r('app.media.ic_more'); // 使用更多图标替代刷新

  // 数据操作 - 使用不同图标资源
  static readonly ICON_SAVE_DATA = $r('app.media.ic_add'); // 使用添加图标
  static readonly ICON_DELETE_ITEM = $r('app.media.ic_clear'); // 使用清除图标
  static readonly ICON_EDIT_ITEM = $r('app.media.ic_edit'); // 使用编辑图标
  static readonly ICON_COPY_ITEM = $r('app.media.ic_notification'); // 使用通知图标
  static readonly ICON_MOVE_ITEM = $r('app.media.ic_arrow_right'); // 使用右箭头图标
  static readonly ICON_EXPORT_DATA = $r('app.media.ic_notification'); // 使用通知图标
  static readonly ICON_IMPORT_DATA = $r('app.media.ic_camera'); // 使用相机图标
  static readonly ICON_SCAN_ITEM = $r('app.media.ic_camera'); // 使用相机图标替代扫描
  static readonly IMPORT_ICON = $r('app.media.ic_add'); // 使用添加图标替代导入
  static readonly ICON_SYNC_DATA = $r('app.media.ic_notification'); // 使用通知图标替代同步
  static readonly ICON_DOWNLOAD_DATA = $r('app.media.ic_add'); // 使用添加图标替代下载
  static readonly ICON_UPLOAD_DATA = $r('app.media.ic_arrow_right'); // 使用右箭头替代上传

  // 设置和系统 - 使用存在的图标
  static readonly ICON_SETTINGS = $r('app.media.ic_settings');
  static readonly ICON_NOTIFICATION = $r('app.media.ic_notification');
  static readonly ICON_HELP = $r('app.media.ic_settings'); // 使用设置图标替代帮助
  static readonly ICON_INFO = $r('app.media.ic_notification'); // 使用通知图标替代信息
  static readonly ICON_LOCK = $r('app.media.ic_settings'); // 使用设置图标替代锁定
  static readonly ICON_UNLOCK = $r('app.media.ic_settings'); // 使用设置图标替代解锁

  // 输入相关 - 使用存在的图标
  static readonly ICON_CAMERA = $r('app.media.ic_camera');
  static readonly ICON_GALLERY = $r('app.media.ic_camera'); // 使用相机图标替代图库
  static readonly ICON_MICROPHONE = $r('app.media.ic_settings'); // 使用设置图标替代麦克风
  static readonly ICON_KEYBOARD = $r('app.media.ic_settings'); // 使用设置图标替代键盘

  // 时间和位置 - 使用存在的图标
  static readonly ICON_CALENDAR = $r('app.media.ic_settings'); // 使用设置图标替代日历
  static readonly ICON_TIME = $r('app.media.ic_notification'); // 使用通知图标替代时钟
  static readonly ICON_LOCATION = $r('app.media.ic_search'); // 使用搜索图标替代位置
  static readonly ICON_MAP = $r('app.media.ic_search'); // 使用搜索图标替代地图

  // 内容和分类 - 使用存在的图标
  static readonly ICON_CATEGORY = $r('app.media.ic_settings'); // 使用设置图标替代分类
  static readonly ICON_TAG = $r('app.media.ic_edit'); // 使用编辑图标替代标签
  static readonly ICON_STAR = $r('app.media.ic_add'); // 使用添加图标替代星星
  static readonly ICON_HEART = $r('app.media.ic_add'); // 使用添加图标替代爱心
  static readonly ICON_BOOKMARK = $r('app.media.ic_edit'); // 使用编辑图标替代书签

  // ========== 状态图标 ==========
  // 成功状态 - 使用现有图标
  static readonly STATUS_SUCCESS = $r('app.media.ic_add'); // 临时用添加图标
  static readonly STATUS_CHECK_CIRCLE = $r('app.media.ic_add'); // 临时用添加图标
  static readonly STATUS_DONE = $r('app.media.ic_add'); // 临时用添加图标
  static readonly ICON_SUCCESS = $r('app.media.ic_add'); // 临时用添加图标

  // 警告状态 - 使用现有图标
  static readonly STATUS_WARNING = $r('app.media.ic_notification'); // 使用通知图标
  static readonly STATUS_ALERT = $r('app.media.ic_notification'); // 使用通知图标
  static readonly STATUS_EXPIRING = $r('app.media.ic_notification'); // 使用通知图标
  static readonly ICON_WARNING = $r('app.media.ic_notification'); // 使用通知图标

  // ========== 快速操作专用图标（保留一份定义） ==========
  // 快速操作图标在前面已经定义，这里删除重复定义

  // 错误状态 - 使用现有图标
  static readonly STATUS_ERROR = $r('app.media.ic_clear'); // 使用清除图标
  static readonly STATUS_CANCEL = $r('app.media.ic_clear'); // 使用清除图标
  static readonly STATUS_FAILED = $r('app.media.ic_clear'); // 使用清除图标
  static readonly ICON_ERROR = $r('app.media.ic_clear'); // 使用清除图标

  // 加载状态 - 使用现有图标
  static readonly STATUS_LOADING = $r('app.media.ic_more'); // 使用更多图标
  static readonly STATUS_SPINNER = $r('app.media.ic_more'); // 使用更多图标
  static readonly STATUS_PROGRESS = $r('app.media.ic_more'); // 使用更多图标

  // 空状态 - 使用现有图标
  static readonly STATUS_EMPTY = $r('app.media.ic_search'); // 使用搜索图标
  static readonly STATUS_NO_DATA = $r('app.media.ic_search'); // 使用搜索图标
  static readonly STATUS_INBOX = $r('app.media.ic_search'); // 使用搜索图标

  // ========== 物品状态图标 ==========
  // 正常状态 - 使用现有图标
  static readonly ITEM_NORMAL = $r('app.media.ic_add'); // 使用添加图标
  static readonly ITEM_SUFFICIENT = $r('app.media.ic_add'); // 使用添加图标
  static readonly ITEM_GOOD = $r('app.media.ic_add'); // 使用添加图标

  // 警告状态 - 使用现有图标
  static readonly ITEM_LOW = $r('app.media.ic_notification'); // 使用通知图标
  static readonly ITEM_WARNING = $r('app.media.ic_notification'); // 使用通知图标
  static readonly ITEM_EXPIRING_SOON = $r('app.media.ic_notification'); // 使用通知图标

  // 危险状态 - 使用现有图标
  static readonly ITEM_EXPIRED = $r('app.media.ic_clear'); // 使用清除图标
  static readonly ITEM_OUT_OF_STOCK = $r('app.media.ic_clear'); // 使用清除图标
  static readonly ITEM_DANGER = $r('app.media.ic_clear'); // 使用清除图标

  // ========== 物品分类图标 ==========
  // 食品类
  static readonly CATEGORY_FOOD = $r('app.media.ic_category_food');
  static readonly CATEGORY_FRUIT = $r('app.media.ic_category_fruit');
  static readonly CATEGORY_VEGETABLE = $r('app.media.ic_category_vegetable');
  static readonly CATEGORY_MEAT = $r('app.media.ic_category_meat');
  static readonly CATEGORY_DRINK = $r('app.media.ic_category_drink');
  static readonly CATEGORY_SNACK = $r('app.media.ic_category_snack');

  // 日用品类
  static readonly CATEGORY_DAILY_USE = $r('app.media.ic_category_daily_use');
  static readonly CATEGORY_CLEANING = $r('app.media.ic_category_cleaning');
  static readonly CATEGORY_PAPER = $r('app.media.ic_category_paper');
  static readonly CATEGORY_BATH = $r('app.media.ic_category_bath');

  // 药品类
  static readonly CATEGORY_MEDICINE = $r('app.media.ic_category_medicine');
  static readonly CATEGORY_PILLS = $r('app.media.ic_category_pills');
  static readonly CATEGORY_CREAM = $r('app.media.ic_category_cream');
  static readonly CATEGORY_VITAMIN = $r('app.media.ic_category_vitamin');

  // 化妆品类
  static readonly CATEGORY_COSMETICS = $r('app.media.ic_category_cosmetics');
  static readonly CATEGORY_SKINCARE = $r('app.media.ic_category_cosmetics');
  static readonly CATEGORY_MAKEUP = $r('app.media.ic_category_cosmetics');
  static readonly CATEGORY_PERFUME = $r('app.media.ic_category_cosmetics');

  // 清洁用品类
  static readonly CATEGORY_DETERGENT = $r('app.media.ic_category_detergent');
  static readonly CATEGORY_DISINFECTANT = $r('app.media.ic_category_disinfectant');
  static readonly CATEGORY_BRUSH = $r('app.media.ic_category_brush');

  // 其他类别
  static readonly CATEGORY_ELECTRONICS = $r('app.media.ic_category_electronics');
  static readonly CATEGORY_CLOTHING = $r('app.media.ic_category_clothing');
  static readonly CATEGORY_BOOKS = $r('app.media.ic_category_books');
  static readonly CATEGORY_TOOLS = $r('app.media.ic_settings'); // 暂用设置图标
  static readonly CATEGORY_OTHER = $r('app.media.ic_category_other');

  // ========== 用户操作图标 ==========
  // 认证相关 - 使用存在的图标
  static readonly USER_LOGIN = $r('app.media.ic_profile'); // 使用个人资料图标替代登录
  static readonly USER_REGISTER = $r('app.media.ic_add'); // 使用添加图标替代注册
  static readonly USER_LOGOUT = $r('app.media.ic_clear'); // 使用清除图标替代登出
  static readonly USER_PROFILE = $r('app.media.ic_profile');
  static readonly USER_AVATAR = $r('app.media.ic_profile'); // 使用个人资料图标替代头像
  static readonly ICON_USER = $r('app.media.ic_profile'); // 用户图标

  // 个人资料 - 使用存在的图标
  static readonly USER_EDIT = $r('app.media.ic_edit');
  static readonly USER_SETTINGS = $r('app.media.ic_settings');
  static readonly USER_PASSWORD = $r('app.media.ic_settings'); // 使用设置图标替代密码
  static readonly USER_EMAIL = $r('app.media.ic_notification'); // 使用通知图标替代邮箱
  static readonly USER_PHONE = $r('app.media.ic_notification'); // 使用通知图标替代电话

  // ========== 图表和数据图标 ==========
  // 图表图标 - 使用存在的图标
  static readonly STATS_CHART = $r('app.media.ic_chart'); // 使用图表图标替代统计图表
  static readonly STATS_BAR = $r('app.media.ic_chart'); // 使用图表图标替代柱状图
  static readonly STATS_PIE = $r('app.media.ic_chart'); // 使用图表图标替代饼图
  static readonly STATS_LINE = $r('app.media.ic_chart'); // 使用图表图标替代折线图
  static readonly STATS_AREA = $r('app.media.ic_chart'); // 使用图表图标替代面积图

  // 数据指标 - 使用存在的图标
  static readonly STATS_TREND_UP = $r('app.media.ic_add'); // 使用添加图标替代上升趋势
  static readonly STATS_TREND_DOWN = $r('app.media.ic_clear'); // 使用清除图标替代下降趋势
  static readonly STATS_TREND_STABLE = $r('app.media.ic_notification'); // 使用通知图标替代稳定趋势

  // ========== 表情符号图标（用于快速操作和装饰） ==========
  // 快速操作
  static readonly EMOJI_CAMERA = '📷';
  static readonly EMOJI_LIST = '📋';
  static readonly EMOJI_SEARCH = '🔍';
  static readonly EMOJI_LOCATION = '📍';
  static readonly EMOJI_BOX = '📦';
  static readonly EMOJI_CART = '🛒';
  static readonly EMOJI_TIME = '⏰';
  static readonly EMOJI_STAR = '⭐';
  static readonly EMOJI_HEART = '❤️';

  // 状态反馈
  static readonly EMOJI_SUCCESS = '✅';
  static readonly EMOJI_ERROR = '❌';
  static readonly EMOJI_WARNING = '⚠️';
  static readonly EMOJI_PARTY = '🎉';
  static readonly EMOJI_THUMBS_UP = '👍';
  static readonly EMOJI_THUMBS_DOWN = '👎';

  // ========== 图标选择器 ==========
  // 根据状态获取对应图标
  static getStatusIcon(status: string): Resource {
    const statusIconMap: Record<string, Resource> = {
      'normal': IconConstants.ITEM_NORMAL,
      'sufficient': IconConstants.ITEM_SUFFICIENT,
      'warning': IconConstants.ITEM_WARNING,
      'low': IconConstants.ITEM_LOW,
      'expiring_soon': IconConstants.ITEM_EXPIRING_SOON,
      'expired': IconConstants.ITEM_EXPIRED,
      'out_of_stock': IconConstants.ITEM_OUT_OF_STOCK,
      'success': IconConstants.STATUS_SUCCESS,
      'error': IconConstants.STATUS_ERROR,
      'loading': IconConstants.STATUS_LOADING,
      'empty': IconConstants.STATUS_EMPTY
    };
    return statusIconMap[status] || IconConstants.STATUS_EMPTY;
  }

  // 根据分类获取对应图标
  static getCategoryIcon(category: string): Resource {
    const key = (category || '').toLowerCase();
    const map: Record<string, Resource> = {
      // 中文分类
      '食品': IconConstants.CATEGORY_FOOD,
      '水果': IconConstants.CATEGORY_FRUIT,
      '蔬菜': IconConstants.CATEGORY_VEGETABLE,
      '肉类': IconConstants.CATEGORY_MEAT,
      '饮料': IconConstants.CATEGORY_DRINK,
      '零食': IconConstants.CATEGORY_SNACK,
      '日用品': IconConstants.CATEGORY_DAILY_USE,
      '清洁用品': IconConstants.CATEGORY_CLEANING,
      '纸制品': IconConstants.CATEGORY_PAPER,
      '卫浴用品': IconConstants.CATEGORY_BATH,
      '药品': IconConstants.CATEGORY_MEDICINE,
      '药片': IconConstants.CATEGORY_PILLS,
      '药膏': IconConstants.CATEGORY_CREAM,
      '维生素': IconConstants.CATEGORY_VITAMIN,
      '化妆品': IconConstants.CATEGORY_COSMETICS,
      '护肤品': IconConstants.CATEGORY_SKINCARE,
      '彩妆': IconConstants.CATEGORY_MAKEUP,
      '香水': IconConstants.CATEGORY_PERFUME,
      '洗涤剂': IconConstants.CATEGORY_DETERGENT,
      '消毒剂': IconConstants.CATEGORY_DISINFECTANT,
      '刷具': IconConstants.CATEGORY_BRUSH,
      '电子产品': IconConstants.CATEGORY_ELECTRONICS,
      '服装': IconConstants.CATEGORY_CLOTHING,
      '书籍': IconConstants.CATEGORY_BOOKS,
      '工具': IconConstants.CATEGORY_TOOLS,
      '其他': IconConstants.CATEGORY_OTHER,
      // 英文分类
      'food': IconConstants.CATEGORY_FOOD,
      'fruit': IconConstants.CATEGORY_FRUIT,
      'vegetable': IconConstants.CATEGORY_VEGETABLE,
      'meat': IconConstants.CATEGORY_MEAT,
      'drink': IconConstants.CATEGORY_DRINK,
      'snack': IconConstants.CATEGORY_SNACK,
      'daily_use': IconConstants.CATEGORY_DAILY_USE,
      'cleaning': IconConstants.CATEGORY_CLEANING,
      'paper': IconConstants.CATEGORY_PAPER,
      'bath': IconConstants.CATEGORY_BATH,
      'medicine': IconConstants.CATEGORY_MEDICINE,
      'pills': IconConstants.CATEGORY_PILLS,
      'cream': IconConstants.CATEGORY_CREAM,
      'vitamin': IconConstants.CATEGORY_VITAMIN,
      'cosmetics': IconConstants.CATEGORY_COSMETICS,
      'skincare': IconConstants.CATEGORY_SKINCARE,
      'makeup': IconConstants.CATEGORY_MAKEUP,
      'perfume': IconConstants.CATEGORY_PERFUME,
      'detergent': IconConstants.CATEGORY_DETERGENT,
      'disinfectant': IconConstants.CATEGORY_DISINFECTANT,
      'brush': IconConstants.CATEGORY_BRUSH,
      'electronics': IconConstants.CATEGORY_ELECTRONICS,
      'clothing': IconConstants.CATEGORY_CLOTHING,
      'books': IconConstants.CATEGORY_BOOKS,
      'tools': IconConstants.CATEGORY_TOOLS,
      'other': IconConstants.CATEGORY_OTHER
    };
    return map[category] || map[key] || IconConstants.CATEGORY_OTHER;
  }

  // 获取图标颜色
  static getIconColor(iconType: string): string {
    const colorMap: Record<string, string> = {
      'success': '#10B981',
      'warning': '#F59E0B',
      'error': '#EF4444',
      'info': '#06B6D4',
      'primary': '#3B82F6',
      'secondary': '#6B7280'
    };
    return colorMap[iconType] || '#6B7280';
  }

  // 获取图标尺寸
  static getIconSize(sizeType: string): number {
    const sizeMap: Record<string, number> = {
      'small': IconConstants.ICON_SIZE_SMALL,
      'medium': IconConstants.ICON_SIZE_MEDIUM,
      'large': IconConstants.ICON_SIZE_LARGE,
      'xlarge': IconConstants.ICON_SIZE_XLARGE
    };
    return sizeMap[sizeType] || IconConstants.ICON_SIZE_MEDIUM;
  }
}
