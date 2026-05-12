/**
 * ModernIconConstants
 * 现代化图标常量别名
 * 重新导出 AppIconConstants 以保持向后兼容
 */

import { AppIconConstants } from './AppIconConstants';

export { AppIconConstants } from './AppIconConstants';

// ========== 类型定义 ==========
export interface ModernIconConstantsInterface {
  // 底栏导航图标
  TAB_HOME: Resource;
  TAB_HOME_ACTIVE: Resource;
  TAB_ITEMS: Resource;
  TAB_ITEMS_ACTIVE: Resource;
  TAB_LIST: Resource;
  TAB_LIST_ACTIVE: Resource;
  TAB_ADD: Resource;
  TAB_ADD_ACTIVE: Resource;
  TAB_STATS: Resource;
  TAB_STATS_ACTIVE: Resource;
  TAB_CHART: Resource;
  TAB_CHART_ACTIVE: Resource;
  TAB_PROFILE: Resource;
  TAB_PROFILE_ACTIVE: Resource;

  // 快捷操作图标
  QUICK_CAMERA: Resource;
  QUICK_SEARCH: Resource;
  QUICK_LOCATION: Resource;
  QUICK_ORDER: Resource;

  // 添加页面图标
  ADD_CAMERA: Resource;
  ADD_PHOTO: Resource;
  ADD_RECOGNIZE: Resource;
  ADD_ORDER: Resource;
  ADD_RECEIPT: Resource;
  ADD_SCREENSHOT: Resource;

  // 物品分类图标
  CATEGORY_FOOD: Resource;
  CATEGORY_DAILY: Resource;
  CATEGORY_CLEANING: Resource;
  CATEGORY_MEDICINE: Resource;
  CATEGORY_SKINCARE: Resource;
  CATEGORY_OTHER: Resource;

  // 位置图标
  LOCATION_KITCHEN: Resource;
  LOCATION_LIVING: Resource;
  LOCATION_MASTER: Resource;
  LOCATION_SECOND: Resource;
  LOCATION_BATH: Resource;
  LOCATION_STORAGE: Resource;

  // 我的页面图标
  PROFILE_LOCATION: Resource;
  PROFILE_REMINDER: Resource;
  PROFILE_EDIT: Resource;
  PROFILE_SETTINGS: Resource;
  PROFILE_HELP: Resource;
  PROFILE_LOGOUT: Resource;

  // 提醒管理图标
  REMINDER_EXPIRY: Resource;
  REMINDER_RESTOCK: Resource;
  REMINDER_EDIT: Resource;
  REMINDER_DELETE: Resource;

  // 今日提醒图标
  ALERT_EXPIRING: Resource;
  ALERT_LOW_STOCK: Resource;

  // 物品详情图标
  DETAIL_INFO: Resource;
  DETAIL_LOCATION: Resource;
  DETAIL_STOCK: Resource;
  DETAIL_DATE: Resource;
  DETAIL_PRICE: Resource;
  DETAIL_CONSUMPTION: Resource;

  // 密码图标
  PASSWORD_SHOW: Resource;
  PASSWORD_HIDE: Resource;

  // 通用操作图标
  ICON_ADD: Resource;
  ICON_BACK: Resource;
  ICON_AVATAR: Resource;
  ICON_EMAIL: Resource;

  // 图标尺寸
  ICON_SIZE_XS: number;
  ICON_SIZE_SM: number;
  ICON_SIZE_MD: number;
  ICON_SIZE_LG: number;
  ICON_SIZE_XL: number;
  ICON_SIZE_XXL: number;

  // 方法
  getCategoryIcon: (category: string) => Resource;
  getLocationIcon: (location: string) => Resource;
  getStatusIcon: (status: string) => Resource;
}

// 为了向后兼容，也导出为 ModernIconConstants
export const ModernIconConstants: ModernIconConstantsInterface = {
  // ========== 底栏导航图标 ==========
  TAB_HOME: AppIconConstants.TAB_HOME,
  TAB_HOME_ACTIVE: AppIconConstants.TAB_HOME_ACTIVE,
  TAB_ITEMS: AppIconConstants.TAB_ITEMS,
  TAB_ITEMS_ACTIVE: AppIconConstants.TAB_ITEMS_ACTIVE,
  TAB_LIST: AppIconConstants.TAB_ITEMS,
  TAB_LIST_ACTIVE: AppIconConstants.TAB_ITEMS_ACTIVE,
  TAB_ADD: AppIconConstants.TAB_ADD,
  TAB_ADD_ACTIVE: AppIconConstants.TAB_ADD_ACTIVE,
  TAB_STATS: AppIconConstants.TAB_STATS,
  TAB_STATS_ACTIVE: AppIconConstants.TAB_STATS_ACTIVE,
  TAB_CHART: AppIconConstants.TAB_STATS,
  TAB_CHART_ACTIVE: AppIconConstants.TAB_STATS_ACTIVE,
  TAB_PROFILE: AppIconConstants.TAB_PROFILE,
  TAB_PROFILE_ACTIVE: AppIconConstants.TAB_PROFILE_ACTIVE,

  // ========== 快捷操作图标 ==========
  QUICK_CAMERA: AppIconConstants.QUICK_CAMERA,
  QUICK_SEARCH: AppIconConstants.QUICK_SEARCH,
  QUICK_LOCATION: AppIconConstants.QUICK_LOCATION,
  QUICK_ORDER: AppIconConstants.QUICK_ORDER,

  // ========== 添加页面图标 ==========
  ADD_CAMERA: AppIconConstants.ADD_CAMERA,
  ADD_PHOTO: AppIconConstants.ADD_PHOTO,
  ADD_RECOGNIZE: AppIconConstants.ADD_RECOGNIZE,
  ADD_ORDER: AppIconConstants.ADD_ORDER,
  ADD_RECEIPT: AppIconConstants.ADD_RECEIPT,
  ADD_SCREENSHOT: AppIconConstants.ADD_SCREENSHOT,

  // ========== 物品分类图标 ==========
  CATEGORY_FOOD: AppIconConstants.CATEGORY_FOOD,
  CATEGORY_DAILY: AppIconConstants.CATEGORY_DAILY,
  CATEGORY_CLEANING: AppIconConstants.CATEGORY_CLEANING,
  CATEGORY_MEDICINE: AppIconConstants.CATEGORY_MEDICINE,
  CATEGORY_SKINCARE: AppIconConstants.CATEGORY_SKINCARE,
  CATEGORY_OTHER: AppIconConstants.CATEGORY_OTHER,

  // ========== 位置图标 ==========
  LOCATION_KITCHEN: AppIconConstants.LOCATION_KITCHEN,
  LOCATION_LIVING: AppIconConstants.LOCATION_LIVING,
  LOCATION_MASTER: AppIconConstants.LOCATION_MASTER,
  LOCATION_SECOND: AppIconConstants.LOCATION_SECOND,
  LOCATION_BATH: AppIconConstants.LOCATION_BATH,
  LOCATION_STORAGE: AppIconConstants.LOCATION_STORAGE,

  // ========== 我的页面图标 ==========
  PROFILE_LOCATION: AppIconConstants.PROFILE_LOCATION,
  PROFILE_REMINDER: AppIconConstants.PROFILE_REMINDER,
  PROFILE_EDIT: AppIconConstants.PROFILE_EDIT,
  PROFILE_SETTINGS: AppIconConstants.PROFILE_SETTINGS,
  PROFILE_HELP: AppIconConstants.PROFILE_HELP,
  PROFILE_LOGOUT: AppIconConstants.PROFILE_LOGOUT,

  // ========== 提醒管理图标 ==========
  REMINDER_EXPIRY: AppIconConstants.REMINDER_EXPIRY,
  REMINDER_RESTOCK: AppIconConstants.REMINDER_RESTOCK,
  REMINDER_EDIT: AppIconConstants.REMINDER_EDIT,
  REMINDER_DELETE: AppIconConstants.REMINDER_DELETE,

  // ========== 今日提醒图标 ==========
  ALERT_EXPIRING: AppIconConstants.ALERT_EXPIRING,
  ALERT_LOW_STOCK: AppIconConstants.ALERT_LOW_STOCK,

  // ========== 物品详情图标 ==========
  DETAIL_INFO: AppIconConstants.DETAIL_INFO,
  DETAIL_LOCATION: AppIconConstants.DETAIL_LOCATION,
  DETAIL_STOCK: AppIconConstants.DETAIL_STOCK,
  DETAIL_DATE: AppIconConstants.DETAIL_DATE,
  DETAIL_PRICE: AppIconConstants.DETAIL_PRICE,
  DETAIL_CONSUMPTION: AppIconConstants.DETAIL_CONSUMPTION,

  // ========== 密码图标 ==========
  PASSWORD_SHOW: AppIconConstants.PASSWORD_SHOW,
  PASSWORD_HIDE: AppIconConstants.PASSWORD_HIDE,

  // ========== 通用操作图标 ==========
  ICON_ADD: AppIconConstants.ICON_ADD,
  ICON_BACK: AppIconConstants.ICON_BACK,
  ICON_AVATAR: AppIconConstants.ICON_AVATAR,
  ICON_EMAIL: AppIconConstants.ICON_EMAIL,

  // ========== 图标尺寸 ==========
  ICON_SIZE_XS: 12,
  ICON_SIZE_SM: 16,
  ICON_SIZE_MD: 20,
  ICON_SIZE_LG: 24,
  ICON_SIZE_XL: 28,
  ICON_SIZE_XXL: 32,

  // ========== 方法 ==========
  getCategoryIcon: AppIconConstants.getCategoryIcon.bind(AppIconConstants),
  getLocationIcon: AppIconConstants.getLocationIcon.bind(AppIconConstants),
  getStatusIcon: (status: string): Resource => {
    const map: Record<string, Resource> = {
      'normal': AppIconConstants.CATEGORY_FOOD,
      'expiring': AppIconConstants.ALERT_EXPIRING,
      'expired': AppIconConstants.REMINDER_DELETE,
      'used': AppIconConstants.ALERT_LOW_STOCK,
      'expiring_soon': AppIconConstants.ALERT_EXPIRING
    };
    return map[status] || AppIconConstants.CATEGORY_FOOD;
  }
};
