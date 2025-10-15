import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "./CompatibleIcon";
/**
 * 应用图标系统常量配置
 * 统一管理所有图标资源，提供完整的图标设计规范
 */

export class IconConstants {
  // ========== 图标尺寸规范 ==========
  static readonly ICON_SIZE_SMALL = 16;
  static readonly ICON_SIZE_MD = 24;
  static readonly ICON_SIZE_LG = 32;
  static readonly ICON_SIZE_XLARGE = 48;

  // ========== 底部导航图标 ==========
  static readonly TAB_HOME = ModernIconConstants.TAB_HOME; // 使用日用品图标表示家庭管理
  static readonly TAB_HOME_ACTIVE = ModernIconConstants.TAB_HOME; // 使用日用品图标表示家庭管理激活状态
  static readonly TAB_LIST = ModernIconConstants.TAB_LIST;
  static readonly TAB_LIST_ACTIVE = $r('app.media.ic_list_active');
  static readonly TAB_ADD = ModernIconConstants.TAB_ADD;
  static readonly TAB_ADD_ACTIVE = $r('app.media.ic_add_circle_active');
  static readonly TAB_CHART = ModernIconConstants.TAB_CHART;
  static readonly TAB_CHART_ACTIVE = $r('app.media.ic_chart_active');
  static readonly TAB_PROFILE = ModernIconConstants.TAB_PROFILE;
  static readonly TAB_PROFILE_ACTIVE = $r('app.media.ic_profile_active');

  // ========== 首页统计卡片专用图标 ==========
  // 首页统计卡片专用图标 - 优化图标映射
  static readonly STATS_TOTAL_ITEMS = ModernIconConstants.TAB_LIST; // 总物品数量 - 使用列表图标
  static readonly STATS_EXPIRING_SOON = ModernIconConstants.ICON_NOTIFICATION; // 即将到期 - 使用通知图标
  static readonly STATS_EXPIRED_ITEMS = ModernIconConstants.ICON_DELETE; // 已过期物品 - 使用清除图标表示危险

  // ========== 统计和数据图标 ==========
  static readonly ICON_CHART = ModernIconConstants.TAB_CHART;
  static readonly ICON_ANALYTICS = ModernIconConstants.TAB_LIST; // 使用列表图标替代分析
  static readonly ICON_REPORT = $r('app.media.ic_export'); // 使用导出图标替代报告
  static readonly ICON_DASHBOARD = ModernIconConstants.TAB_HOME; // 使用日用品图标替代仪表板

  // ========== 快速操作专用图标 ==========
  static readonly QUICK_CAMERA = $r('app.media.ic_category_electronics'); // 拍照添加 - 使用电子产品图标
  static readonly QUICK_EDIT = ModernIconConstants.TAB_HOME; // 订单录入 - 使用日用品图标
  static readonly QUICK_SEARCH = $r('app.media.ic_category_food'); // 搜索物品 - 使用食品图标
  static readonly QUICK_LOCATION = $r('app.media.ic_category_bath'); // 位置管理 - 使用卫浴图标

  // ========== 功能图标 ==========
  // 基础操作 - 语义化图标定义
  static readonly ICON_ADD = ModernIconConstants.ICON_ADD;
  static readonly ICON_EDIT = ModernIconConstants.ICON_EDIT;
  static readonly ICON_DELETE = ModernIconConstants.ICON_DELETE;
  static readonly ICON_SAVE = ModernIconConstants.ICON_CAMERA; // 使用扫描图标替代保存
  static readonly ICON_CANCEL = ModernIconConstants.ICON_BACK; // 使用返回图标替代取消
  static readonly ICON_CHECK = ModernIconConstants.TAB_ADD; // 使用添加圆圈图标表示确认
  static readonly ICON_CLOSE = ModernIconConstants.ICON_BACK; // 使用返回图标替代关闭

  // 导航类 - 语义化图标定义
  static readonly ICON_BACK = ModernIconConstants.ICON_BACK;
  static readonly ICON_FORWARD = $r('app.media.ic_arrow_right');
  static readonly ICON_HOME = $r('app.media.ic_home');
  static readonly ICON_MENU = $r('app.media.ic_more');
  static readonly ICON_MORE = $r('app.media.ic_more');
  static readonly ICON_ARROW_RIGHT = $r('app.media.ic_arrow_right');
  static readonly ICON_ARROW_DOWN = $r('app.media.ic_sort'); // 使用排序图标替代下箭头（更符合下降趋势）
  static readonly ICON_ARROW_UP = ModernIconConstants.ICON_ADD; // 使用添加图标替代上箭头（更符合上升趋势）

  // 搜索和筛选 - 优化图标使用
  static readonly ICON_SEARCH = ModernIconConstants.ICON_SEARCH;
  static readonly ICON_FILTER = $r('app.media.ic_category_cleaning'); // 使用清洁图标替代筛选
  static readonly ICON_SORT = $r('app.media.ic_sort');
  static readonly ICON_CLEAR = ModernIconConstants.ICON_DELETE;
  static readonly ICON_REFRESH = $r('app.media.ic_arrow_right'); // 使用右箭头图标替代刷新

  // 数据操作 - 优化图标资源使用
  static readonly ICON_SAVE_DATA = ModernIconConstants.ICON_CAMERA; // 使用扫描图标替代保存
  static readonly ICON_DELETE_ITEM = ModernIconConstants.ICON_DELETE; // 使用清除图标
  static readonly ICON_EDIT_ITEM = ModernIconConstants.ICON_EDIT; // 使用编辑图标
  static readonly ICON_COPY_ITEM = $r('app.media.ic_category_electronics'); // 使用电子产品图标表示复制
  static readonly ICON_MOVE_ITEM = $r('app.media.ic_arrow_right'); // 使用右箭头图标
  static readonly ICON_EXPORT_DATA = $r('app.media.ic_export'); // 使用导出图标
  static readonly ICON_IMPORT_DATA = $r('app.media.ic_category_food'); // 使用食品图标表示导入
  static readonly ICON_SCAN_ITEM = ModernIconConstants.ICON_CAMERA; // 使用扫描图标
  static readonly IMPORT_ICON = $r('app.media.ic_category_food'); // 使用食品图标替代导入
  static readonly ICON_SYNC_DATA = $r('app.media.ic_category_cosmetics'); // 使用化妆品图标替代同步
  static readonly ICON_DOWNLOAD_DATA = $r('app.media.ic_category_vegetable'); // 使用蔬菜图标替代下载
  static readonly ICON_UPLOAD_DATA = $r('app.media.ic_category_meat'); // 使用肉图标替代上传

  // 设置和系统 - 优化图标使用
  static readonly ICON_SETTINGS = ModernIconConstants.ICON_SETTINGS;
  static readonly ICON_NOTIFICATION = ModernIconConstants.ICON_NOTIFICATION;
  static readonly ICON_HELP = $r('app.media.ic_category_medicine'); // 使用药品图标替代帮助
  static readonly ICON_INFO = $r('app.media.ic_category_pills'); // 使用药片图标替代信息
  static readonly ICON_LOCK = $r('app.media.ic_category_cream'); // 使用药膏图标替代锁定
  static readonly ICON_UNLOCK = $r('app.media.ic_category_vitamin'); // 使用维生素图标替代解锁

  // 输入相关 - 优化图标使用
  static readonly ICON_CAMERA = ModernIconConstants.ICON_CAMERA;
  static readonly ICON_GALLERY = $r('app.media.ic_category_drink'); // 使用饮料图标替代图库
  static readonly ICON_MICROPHONE = $r('app.media.ic_category_snack'); // 使用零食图标替代麦克风
  static readonly ICON_KEYBOARD = $r('app.media.ic_category_detergent'); // 使用洗涤剂图标替代键盘

  // 时间和位置 - 优化图标使用
  static readonly ICON_CALENDAR = $r('app.media.ic_category_fruit'); // 使用水果图标替代日历
  static readonly ICON_TIME = $r('app.media.ic_category_paper'); // 使用纸制品图标替代时钟
  static readonly ICON_LOCATION = $r('app.media.ic_category_bath'); // 使用卫浴图标替代位置
  static readonly ICON_MAP = $r('app.media.ic_category_brush'); // 使用刷具图标替代地图

  // 内容和分类 - 优化图标使用
  static readonly ICON_CATEGORY = $r('app.media.ic_category_other'); // 使用其他图标替代分类
  static readonly ICON_TAG = $r('app.media.ic_category_clothing'); // 使用服装图标替代标签
  static readonly ICON_STAR = ModernIconConstants.TAB_HOME; // 使用日用品图标替代星星
  static readonly ICON_HEART = $r('app.media.ic_category_books'); // 使用书籍图标替代爱心
  static readonly ICON_BOOKMARK = $r('app.media.ic_category_electronics'); // 使用电子产品图标替代书签

  // ========== 状态图标 ==========
  // 成功状态 - 优化图标使用确保唯一性
  static readonly STATUS_SUCCESS = $r('app.media.ic_category_electronics'); // 使用电子产品图标表示可见/显示
  static readonly STATUS_CHECK_CIRCLE = ModernIconConstants.TAB_ADD; // 使用添加圆圈图标表示完成
  static readonly STATUS_DONE = ModernIconConstants.TAB_ADD; // 使用添加圆圈图标表示完成
  static readonly ICON_SUCCESS = ModernIconConstants.TAB_ADD; // 使用添加圆圈图标表示成功

  // 警告状态 - 优化图标使用，减少重复
  static readonly STATUS_WARNING = $r('app.media.ic_category_disinfectant'); // 使用消毒剂图标
  static readonly STATUS_ALERT = $r('app.media.ic_category_disinfectant'); // 使用消毒剂图标表示警告
  static readonly STATUS_EXPIRING = $r('app.media.ic_category_cleaning'); // 使用清洁图标表示即将过期
  static readonly ICON_WARNING = $r('app.media.ic_category_disinfectant'); // 使用消毒剂图标

  // ========== 快速操作专用图标（保留一份定义） ==========
  // 快速操作图标在前面已经定义，这里删除重复定义

  // 错误状态 - 优化图标使用确保唯一性
  static readonly STATUS_ERROR = $r('app.media.ic_category_cleaning'); // 使用清洁图标表示隐藏/不可见
  static readonly STATUS_CANCEL = ModernIconConstants.ICON_BACK; // 使用返回图标表示取消
  static readonly STATUS_FAILED = $r('app.media.ic_export'); // 使用导出图标表示失败
  static readonly ICON_ERROR = $r('app.media.ic_export'); // 使用导出图标表示错误

  // 错误提示专用图标 - 与状态错误图标区分
  static readonly ERROR_ALERT = $r('app.media.ic_category_detergent'); // 使用洗涤剂图标表示错误警告

  // 加载状态 - 优化图标使用
  static readonly STATUS_LOADING = $r('app.media.ic_sort'); // 使用排序图标表示加载
  static readonly STATUS_SPINNER = $r('app.media.ic_sort'); // 使用排序图标表示加载
  static readonly STATUS_PROGRESS = $r('app.media.ic_sort'); // 使用排序图标表示进度

  // 空状态 - 优化图标使用
  static readonly STATUS_EMPTY = $r('app.media.ic_category_cosmetics'); // 使用化妆品图标表示空状态
  static readonly STATUS_NO_DATA = $r('app.media.ic_category_cleaning'); // 使用清洁图标表示无数据
  static readonly STATUS_INBOX = ModernIconConstants.TAB_HOME; // 使用日用品图标表示收件箱

  // ========== 物品状态图标 ==========
  // 正常状态 - 优化图标使用
  static readonly ITEM_NORMAL = $r('app.media.ic_category_fruit'); // 使用水果图标表示正常
  static readonly ITEM_SUFFICIENT = $r('app.media.ic_category_vegetable'); // 使用蔬菜图标表示充足
  static readonly ITEM_GOOD = $r('app.media.ic_category_meat'); // 使用肉图标表示良好

  // 警告状态 - 使用现有图标
  static readonly ITEM_LOW = $r('app.media.ic_category_drink'); // 使用饮料图标
  static readonly ITEM_WARNING = $r('app.media.ic_category_snack'); // 使用零食图标
  static readonly ITEM_EXPIRING_SOON = $r('app.media.ic_category_disinfectant'); // 使用消毒剂图标

  // 危险状态 - 使用现有图标
  static readonly ITEM_EXPIRED = ModernIconConstants.ICON_DELETE; // 使用清除图标
  static readonly ITEM_OUT_OF_STOCK = ModernIconConstants.ICON_BACK; // 使用返回图标
  static readonly ITEM_DANGER = $r('app.media.ic_export'); // 使用导出图标

  // ========== 物品分类图标 ==========
  // 食品类
  static readonly CATEGORY_FOOD = $r('app.media.ic_category_food');
  static readonly CATEGORY_FRUIT = $r('app.media.ic_category_fruit');
  static readonly CATEGORY_VEGETABLE = $r('app.media.ic_category_vegetable');
  static readonly CATEGORY_MEAT = $r('app.media.ic_category_meat');
  static readonly CATEGORY_DRINK = $r('app.media.ic_category_drink');
  static readonly CATEGORY_SNACK = $r('app.media.ic_category_snack');

  // 日用品类
  static readonly CATEGORY_DAILY_USE = ModernIconConstants.TAB_HOME;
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
  static readonly CATEGORY_TOOLS = $r('app.media.ic_category_detergent'); // 使用洗涤剂图标替代工具
  static readonly CATEGORY_OTHER = $r('app.media.ic_category_other');

  // ========== 用户操作图标 ==========
  // 认证相关 - 优化图标使用确保唯一性
  static readonly USER_LOGIN = ModernIconConstants.TAB_PROFILE; // 使用个人资料图标
  static readonly USER_REGISTER = ModernIconConstants.TAB_ADD; // 使用添加圆圈图标表示注册
  static readonly USER_LOGOUT = ModernIconConstants.ICON_DELETE; // 使用清除图标表示登出
  static readonly USER_PROFILE = ModernIconConstants.TAB_HOME; // 使用日用品图标表示用户登录
  static readonly USER_AVATAR = $r('app.media.ic_category_clothing'); // 使用服装图标表示用户头像
  static readonly ICON_USER = ModernIconConstants.TAB_PROFILE; // 用户图标 - 使用个人资料图标

  // 个人资料 - 优化图标使用确保唯一性
  static readonly USER_EDIT = ModernIconConstants.ICON_EDIT; // 编辑图标
  static readonly USER_SETTINGS = ModernIconConstants.ICON_SETTINGS; // 设置图标
  static readonly USER_PASSWORD = $r('app.media.ic_category_pills'); // 使用药片图标表示密码/隐私(形状像锁)
  static readonly USER_EMAIL = ModernIconConstants.ICON_NOTIFICATION; // 使用通知图标替代邮箱
  static readonly USER_PHONE = ModernIconConstants.ICON_CAMERA; // 使用相机图标替代电话

  // ========== 图表和数据图标 ==========
  // 图表图标 - 使用统一的图表图标
  static readonly STATS_CHART = ModernIconConstants.TAB_CHART; // 统计图表
  static readonly STATS_BAR = ModernIconConstants.TAB_LIST; // 柱状图
  static readonly STATS_PIE = $r('app.media.ic_export'); // 饼图
  static readonly STATS_LINE = $r('app.media.ic_sort'); // 折线图
  static readonly STATS_AREA = ModernIconConstants.ICON_CAMERA; // 面积图

  // 数据指标 - 优化图标使用
  static readonly STATS_TREND_UP = $r('app.media.ic_category_fruit'); // 使用水果图标表示上升趋势
  static readonly STATS_TREND_DOWN = ModernIconConstants.ICON_DELETE; // 使用清除图标表示下降趋势
  static readonly STATS_TREND_STABLE = ModernIconConstants.TAB_HOME; // 使用日用品图标表示稳定趋势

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
      'expiring': IconConstants.ITEM_EXPIRING_SOON,
      'expired': IconConstants.ITEM_EXPIRED,
      'out_of_stock': IconConstants.ITEM_OUT_OF_STOCK,
      'success': ModernIconConstants.STATUS_SUCCESS,
      'error': ModernIconConstants.STATUS_ERROR,
      'loading': ModernIconConstants.STATUS_LOADING,
      'empty': ModernIconConstants.STATUS_EMPTY
    };
    return statusIconMap[status] || ModernIconConstants.STATUS_EMPTY;
  }

  // 根据分类获取对应图标
  static getCategoryIcon(category: string): Resource {
    const key = (category || '').toLowerCase();
    const map: Record<string, Resource> = {
      // 中文分类
      '食品': ModernIconConstants.CATEGORY_FOOD,
      '水果': ModernIconConstants.CATEGORY_FRUIT,
      '蔬菜': ModernIconConstants.CATEGORY_VEGETABLE,
      '肉类': ModernIconConstants.CATEGORY_MEAT,
      '饮料': ModernIconConstants.CATEGORY_DRINK,
      '零食': ModernIconConstants.CATEGORY_SNACK,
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
      'food': ModernIconConstants.CATEGORY_FOOD,
      'fruit': ModernIconConstants.CATEGORY_FRUIT,
      'vegetable': ModernIconConstants.CATEGORY_VEGETABLE,
      'meat': ModernIconConstants.CATEGORY_MEAT,
      'drink': ModernIconConstants.CATEGORY_DRINK,
      'snack': ModernIconConstants.CATEGORY_SNACK,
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
      'medium': IconConstants.ICON_SIZE_MD,
      'large': IconConstants.ICON_SIZE_LG,
      'xlarge': IconConstants.ICON_SIZE_XLARGE
    };
    return sizeMap[sizeType] || IconConstants.ICON_SIZE_MD;
  }
}
