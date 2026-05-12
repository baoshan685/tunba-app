/**
 * 图标系统 - 统一入口
 * 重构后使用 AppIconConstants 作为底层图标源
 * 保持向后兼容性
 */

import { AppIconConstants } from './AppIconConstants';

/**
 * IconConstants - 向后兼容的图标常量类
 * 所有图标现在来自 tubiao 文件夹的资源
 */
export class IconConstants {
  // ========== 图标尺寸规范 ==========
  static readonly ICON_SIZE_SMALL = 16;
  static readonly ICON_SIZE_MD = 24;
  static readonly ICON_SIZE_LG = 32;
  static readonly ICON_SIZE_XLARGE = 48;

  // ========== 底部导航图标 ==========
  static readonly TAB_HOME = AppIconConstants.TAB_HOME;
  static readonly TAB_HOME_ACTIVE = AppIconConstants.TAB_HOME_ACTIVE;
  static readonly TAB_LIST = AppIconConstants.TAB_ITEMS;
  static readonly TAB_LIST_ACTIVE = AppIconConstants.TAB_ITEMS_ACTIVE;
  static readonly TAB_ADD = AppIconConstants.TAB_ADD;
  static readonly TAB_ADD_ACTIVE = AppIconConstants.TAB_ADD_ACTIVE;
  static readonly TAB_CHART = AppIconConstants.TAB_STATS;
  static readonly TAB_CHART_ACTIVE = AppIconConstants.TAB_STATS_ACTIVE;
  static readonly TAB_PROFILE = AppIconConstants.TAB_PROFILE;
  static readonly TAB_PROFILE_ACTIVE = AppIconConstants.TAB_PROFILE_ACTIVE;

  // ========== 快速操作图标 ==========
  static readonly QUICK_CAMERA = AppIconConstants.QUICK_CAMERA;
  static readonly QUICK_SEARCH = AppIconConstants.QUICK_SEARCH;
  static readonly QUICK_LOCATION = AppIconConstants.QUICK_LOCATION;
  static readonly QUICK_EDIT = AppIconConstants.QUICK_ORDER;

  // ========== 功能图标 ==========
  static readonly ICON_ADD = AppIconConstants.ICON_ADD;
  static readonly ICON_BACK = AppIconConstants.ICON_BACK;
  static readonly ICON_CAMERA = AppIconConstants.QUICK_CAMERA;
  static readonly ICON_DELETE = AppIconConstants.REMINDER_DELETE;
  static readonly ICON_EDIT = AppIconConstants.REMINDER_EDIT;
  static readonly ICON_SAVE = AppIconConstants.ICON_ADD;
  static readonly ICON_CANCEL = AppIconConstants.ICON_BACK;
  static readonly ICON_CHECK = AppIconConstants.TAB_ADD;
  static readonly ICON_CLOSE = AppIconConstants.ICON_BACK;
  static readonly ICON_ERROR = AppIconConstants.REMINDER_DELETE;

  // ========== 添加页面图标 ==========
  static readonly ICON_GALLERY = AppIconConstants.ADD_PHOTO;
  static readonly IMPORT_ICON = AppIconConstants.ADD_ORDER;

  // ========== 分类图标 ==========
  static readonly CATEGORY_FOOD = AppIconConstants.CATEGORY_FOOD;
  static readonly CATEGORY_FRUIT = AppIconConstants.CATEGORY_FOOD;
  static readonly CATEGORY_VEGETABLE = AppIconConstants.TYPE_VEGETABLE;
  static readonly CATEGORY_MEAT = AppIconConstants.TYPE_MEAT;
  static readonly CATEGORY_DRINK = AppIconConstants.TYPE_DAIRY;
  static readonly CATEGORY_SNACK = AppIconConstants.TYPE_SNACK;
  static readonly CATEGORY_DAILY_USE = AppIconConstants.CATEGORY_DAILY;
  static readonly CATEGORY_CLEANING = AppIconConstants.CATEGORY_CLEANING;
  static readonly CATEGORY_PAPER = AppIconConstants.CATEGORY_DAILY;
  static readonly CATEGORY_BATH = AppIconConstants.TYPE_BODY;
  static readonly CATEGORY_MEDICINE = AppIconConstants.CATEGORY_MEDICINE;
  static readonly CATEGORY_PILLS = AppIconConstants.CATEGORY_MEDICINE;
  static readonly CATEGORY_CREAM = AppIconConstants.CATEGORY_SKINCARE;
  static readonly CATEGORY_VITAMIN = AppIconConstants.CATEGORY_MEDICINE;
  static readonly CATEGORY_COSMETICS = AppIconConstants.CATEGORY_SKINCARE;
  static readonly CATEGORY_SKINCARE = AppIconConstants.CATEGORY_SKINCARE;
  static readonly CATEGORY_MAKEUP = AppIconConstants.TYPE_COSMETICS;
  static readonly CATEGORY_PERFUME = AppIconConstants.CATEGORY_SKINCARE;
  static readonly CATEGORY_DETERGENT = AppIconConstants.CATEGORY_CLEANING;
  static readonly CATEGORY_DISINFECTANT = AppIconConstants.CATEGORY_CLEANING;
  static readonly CATEGORY_BRUSH = AppIconConstants.CATEGORY_DAILY;
  static readonly CATEGORY_ELECTRONICS = AppIconConstants.CATEGORY_OTHER;
  static readonly CATEGORY_CLOTHING = AppIconConstants.CATEGORY_OTHER;
  static readonly CATEGORY_BOOKS = AppIconConstants.CATEGORY_OTHER;
  static readonly CATEGORY_TOOLS = AppIconConstants.CATEGORY_OTHER;
  static readonly CATEGORY_OTHER = AppIconConstants.CATEGORY_OTHER;

  // ========== 状态图标 ==========
  static readonly STATUS_SUCCESS = AppIconConstants.TAB_ADD;
  static readonly STATUS_WARNING = AppIconConstants.ALERT_EXPIRING;
  static readonly STATUS_ERROR = AppIconConstants.REMINDER_DELETE;
  static readonly STATUS_LOADING = AppIconConstants.CATEGORY_DAILY;
  static readonly STATUS_EMPTY = AppIconConstants.CATEGORY_OTHER;

  // ========== 物品状态图标 ==========
  static readonly ITEM_NORMAL = AppIconConstants.CATEGORY_FOOD;
  static readonly ITEM_SUFFICIENT = AppIconConstants.TYPE_VEGETABLE;
  static readonly ITEM_WARNING = AppIconConstants.ALERT_EXPIRING;
  static readonly ITEM_EXPIRING_SOON = AppIconConstants.ALERT_EXPIRING;
  static readonly ITEM_EXPIRED = AppIconConstants.REMINDER_DELETE;
  static readonly ITEM_OUT_OF_STOCK = AppIconConstants.ALERT_LOW_STOCK;

  // ========== 用户操作图标 ==========
  static readonly USER_LOGIN = AppIconConstants.TAB_PROFILE;
  static readonly USER_REGISTER = AppIconConstants.TAB_ADD;
  static readonly USER_LOGOUT = AppIconConstants.PROFILE_LOGOUT;
  static readonly USER_PROFILE = AppIconConstants.TAB_HOME;
  static readonly USER_AVATAR = AppIconConstants.ICON_AVATAR;
  static readonly ICON_USER = AppIconConstants.TAB_PROFILE;
  static readonly ICON_PASSWORD = AppIconConstants.ICON_PASSWORD;

  // ========== 获取分类图标（兼容方法）==========
  static getCategoryIcon(category: string): Resource {
    return AppIconConstants.getCategoryIcon(category);
  }

  // ========== 获取状态图标 ==========
  static getStatusIcon(status: string): Resource {
    const map: Record<string, Resource> = {
      'normal': IconConstants.ITEM_NORMAL,
      'expiring': IconConstants.ITEM_WARNING,
      'expired': IconConstants.ITEM_EXPIRED,
      'used': IconConstants.ITEM_OUT_OF_STOCK,
      'expiring_soon': IconConstants.ITEM_WARNING
    };
    return map[status] || IconConstants.ITEM_NORMAL;
  }

  // ========== 获取图标颜色 ==========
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

  // ========== 获取图标尺寸 ==========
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
