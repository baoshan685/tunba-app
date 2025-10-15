/**
 * 现代化图标常量系统 - 兼容版本
 * 简化版本，避免ArkTS语法限制
 */

import { IconName, IconSize, CompatibleIconManager } from './CompatibleIconSystem';

/**
 * 图标常量映射表
 * 保持与旧版IconConstants的兼容性
 */
export class ModernIconConstants {
  // ========== 图标尺寸规范 ==========
  static readonly ICON_SIZE_XS = IconSize.XS;     // 12px
  static readonly ICON_SIZE_SM = IconSize.SM;     // 16px
  static readonly ICON_SIZE_MD = IconSize.MD;     // 20px
  static readonly ICON_SIZE_LG = IconSize.LG;     // 24px
  static readonly ICON_SIZE_XL = IconSize.XL;     // 28px
  static readonly ICON_SIZE_XXL = IconSize.XXL;   // 32px
  static readonly ICON_SIZE_XXXL = IconSize.XXXL; // 40px

  // ========== 底部导航图标 ==========
  static readonly TAB_HOME = 'home';
  static readonly TAB_HOME_ACTIVE = 'home';
  static readonly TAB_LIST = 'menu';
  static readonly TAB_LIST_ACTIVE = 'menu';
  static readonly TAB_ADD = 'plus-circle';
  static readonly TAB_ADD_ACTIVE = 'plus-circle';
  static readonly TAB_CHART = 'bar-chart';
  static readonly TAB_CHART_ACTIVE = 'bar-chart';
  static readonly TAB_PROFILE = 'user';
  static readonly TAB_PROFILE_ACTIVE = 'user';

  // ========== 首页统计卡片专用图标 ==========
  static readonly STATS_TOTAL_ITEMS = 'home';
  static readonly STATS_EXPIRING_SOON = 'alert-circle';
  static readonly STATS_EXPIRED_ITEMS = 'x-circle';

  // ========== 统计和数据图标 ==========
  static readonly ICON_CHART = 'bar-chart';
  static readonly ICON_ANALYTICS = 'bar-chart';
  static readonly ICON_REPORT = 'info';
  static readonly ICON_DASHBOARD = 'home';

  // ========== 快速操作专用图标 ==========
  static readonly QUICK_CAMERA = 'camera';
  static readonly QUICK_EDIT = 'edit';
  static readonly QUICK_SEARCH = 'search';
  static readonly QUICK_LOCATION = 'home';

  // ========== 功能图标 ==========
  // 基础操作
  static readonly ICON_ADD = 'plus';
  static readonly ICON_EDIT = 'edit';
  static readonly ICON_DELETE = 'trash';
  static readonly ICON_SAVE = 'save';
  static readonly ICON_CANCEL = 'x';
  static readonly ICON_CHECK = 'check-circle';
  static readonly ICON_CLOSE = 'x';

  // 导航类
  static readonly ICON_BACK = 'arrow-left';
  static readonly ICON_FORWARD = 'arrow-left';
  static readonly ICON_HOME = 'home';
  static readonly ICON_MENU = 'menu';
  static readonly ICON_MORE = 'info';
  static readonly ICON_ARROW_RIGHT = 'arrow-left';
  static readonly ICON_ARROW_DOWN = 'arrow-left';
  static readonly ICON_ARROW_UP = 'arrow-left';

  // 搜索和筛选
  static readonly ICON_SEARCH = 'search';
  static readonly ICON_FILTER = 'info';
  static readonly ICON_SORT = 'info';
  static readonly ICON_CLEAR = 'x';
  static readonly ICON_REFRESH = 'refresh-cw';

  // 设置和系统
  static readonly ICON_SETTINGS = 'settings';
  static readonly ICON_NOTIFICATION = 'bell';
  static readonly ICON_HELP = 'info';
  static readonly ICON_INFO = 'info';
  static readonly ICON_LOCK = 'info';
  static readonly ICON_UNLOCK = 'info';

  // 输入相关
  static readonly ICON_CAMERA = 'camera';
  static readonly ICON_GALLERY = 'info';
  static readonly ICON_MICROPHONE = 'info';
  static readonly ICON_KEYBOARD = 'info';

  // 时间和位置
  static readonly ICON_CALENDAR = 'info';
  static readonly ICON_TIME = 'info';
  static readonly ICON_LOCATION = 'home';
  static readonly ICON_MAP = 'home';

  // ========== 状态图标 ==========
  // 成功状态
  static readonly STATUS_SUCCESS = 'check-circle';
  static readonly STATUS_CHECK_CIRCLE = 'check-circle';
  static readonly STATUS_DONE = 'check-circle';
  static readonly ICON_SUCCESS = 'check-circle';

  // 警告状态
  static readonly STATUS_WARNING = 'alert-circle';
  static readonly STATUS_ALERT = 'alert-circle';
  static readonly STATUS_EXPIRING = 'alert-circle';
  static readonly ICON_WARNING = 'alert-circle';

  // 错误状态
  static readonly STATUS_ERROR = 'x-circle';
  static readonly STATUS_CANCEL = 'x-circle';
  static readonly STATUS_FAILED = 'x-circle';
  static readonly ICON_ERROR = 'x-circle';

  // 错误提示专用图标
  static readonly ERROR_ALERT = 'alert-circle';

  // 加载状态
  static readonly STATUS_LOADING = 'refresh-cw';
  static readonly STATUS_SPINNER = 'refresh-cw';
  static readonly STATUS_PROGRESS = 'refresh-cw';

  // 空状态
  static readonly STATUS_EMPTY = 'inbox';
  static readonly STATUS_NO_DATA = 'inbox';
  static readonly STATUS_INBOX = 'inbox';

  // ========== 物品分类图标 ==========
  // 食品类
  static readonly CATEGORY_FOOD = 'apple';
  static readonly CATEGORY_FRUIT = 'apple';
  static readonly CATEGORY_VEGETABLE = 'apple';
  static readonly CATEGORY_MEAT = 'apple';
  static readonly CATEGORY_DRINK = 'apple';
  static readonly CATEGORY_SNACK = 'apple';

  // 日用品类
  static readonly CATEGORY_DAILY_USE = 'home';
  static readonly CATEGORY_CLEANING = 'apple';
  static readonly CATEGORY_PAPER = 'info';
  static readonly CATEGORY_BATH = 'apple';

  // 药品类
  static readonly CATEGORY_MEDICINE = 'apple';
  static readonly CATEGORY_PILLS = 'apple';
  static readonly CATEGORY_CREAM = 'apple';
  static readonly CATEGORY_VITAMIN = 'apple';

  // 化妆品类
  static readonly CATEGORY_COSMETICS = 'apple';
  static readonly CATEGORY_SKINCARE = 'apple';
  static readonly CATEGORY_MAKEUP = 'apple';
  static readonly CATEGORY_PERFUME = 'apple';

  // 清洁用品类
  static readonly CATEGORY_DETERGENT = 'apple';
  static readonly CATEGORY_DISINFECTANT = 'apple';
  static readonly CATEGORY_BRUSH = 'info';

  // 其他类别
  static readonly CATEGORY_ELECTRONICS = 'info';
  static readonly CATEGORY_CLOTHING = 'info';
  static readonly CATEGORY_BOOKS = 'info';
  static readonly CATEGORY_TOOLS = 'info';
  static readonly CATEGORY_OTHER = 'info';

  // ========== 用户操作图标 ==========
  // 认证相关
  static readonly USER_LOGIN = 'arrow-left';
  static readonly USER_REGISTER = 'user';
  static readonly USER_LOGOUT = 'arrow-left';
  static readonly USER_PROFILE = 'user';
  static readonly USER_AVATAR = 'user';
  static readonly ICON_USER = 'user';

  // 个人资料
  static readonly USER_EDIT = 'edit';
  static readonly USER_SETTINGS = 'settings';
  static readonly USER_PASSWORD = 'info';
  static readonly USER_EMAIL = 'info';
  static readonly USER_PHONE = 'info';

  // ========== 图表和数据图标 ==========
  // 图表图标
  static readonly STATS_CHART = 'bar-chart';
  static readonly STATS_BAR = 'bar-chart';
  static readonly STATS_PIE = 'info';
  static readonly STATS_LINE = 'info';
  static readonly STATS_AREA = 'info';

  // 数据指标
  static readonly STATS_TREND_UP = 'info';
  static readonly STATS_TREND_DOWN = 'info';
  static readonly STATS_TREND_STABLE = 'info';

  // ========== 图标选择器（向后兼容） ==========
  // 根据状态获取对应图标
  static getStatusIcon(status: string): IconName {
    return CompatibleIconManager.getStatusIcon(status);
  }

  // 根据分类获取对应图标
  static getCategoryIcon(category: string): IconName {
    return CompatibleIconManager.getCategoryIcon(category);
  }

  // 获取图标颜色
  static getIconColor(iconType: string): string {
    return CompatibleIconManager.getIconColor(iconType);
  }

  // 获取图标尺寸
  static getIconSize(sizeType: string): IconSize {
    const sizeMap: Record<string, IconSize> = {
      'small': IconSize.SM,
      'medium': IconSize.MD,
      'large': IconSize.LG,
      'xlarge': IconSize.XL
    };
    return sizeMap[sizeType] || IconSize.MD;
  }
}

/**
 * 向后兼容的IconConstants别名
 * 保持与旧代码的兼容性
 */
// 为了保持兼容性，直接导出ModernIconConstants作为IconConstants
export { ModernIconConstants as IconConstants };