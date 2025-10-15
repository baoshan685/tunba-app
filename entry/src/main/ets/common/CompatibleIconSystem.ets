/**
 * 兼容的图标系统
 * 专门为ArkTS严格语法设计，解决编译问题
 */

// 图标名称类型定义
export type IconName = string;

// 图标尺寸
export enum IconSize {
  XS = 12,
  SM = 16,
  MD = 20,
  LG = 24,
  XL = 28,
  XXL = 32,
  XXXL = 40
}

// 图标颜色接口
export interface IconColors {
  primary: string;
  secondary: string;
  success: string;
  warning: string;
  error: string;
  info: string;
}

// 图标配置接口
export interface IconConfig {
  name: IconName;
  size?: number;
  color?: string;
}

// 图标数据类
export class IconData {
  // 基础图标路径
  private static readonly ICON_PATHS: Record<string, string> = {
    // 底部导航
    'home': 'M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z',
    'menu': 'M3 12h18M3 6h18M3 18h18',
    'plus-circle': 'M12 8v8M8 12h8',
    'bar-chart': 'M3 3v18h18',
    'user': 'M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2',

    // 功能图标
    'plus': 'M12 5v14M5 12h14',
    'edit': 'M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7',
    'trash': 'M3 6h18M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2m3 0v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6h14zM10 11v6M14 11v6',
    'save': 'M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z',
    'arrow-left': 'M19 12H5M12 19l-7-7 7-7',
    'search': 'M21 21l-6-6m2-5a7 7 0 1 1-14 0 7 7 0 0 1 14 0',
    'settings': 'M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l-.15-.09a2 2 0 0 0-.73-2.73l.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z',
    'bell': 'M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9',
    'camera': 'M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z',
    'check-circle': 'M22 11.08V12a10 10 0 1 1-5.93-9.14',
    'alert-circle': 'M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z',
    'x-circle': 'M22 11.08V12a10 10 0 1 1-5.93-9.14',
    'refresh-cw': 'M1 4v6h6M23 20v-6h-6',
    'inbox': 'M22 12h-4l-3 9L9 3l-3 9H2',
    'apple': 'M12 20.94a1 1 0 0 1-.71-.29 11 11 0 1 1 0-15.8 1 1 0 0 1 1.42 0A11 11 0 1 1 12 20.94z',
    'info': 'M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-6h2v6zm0-8h-2V7h2v2z'
  };

  static getPath(name: IconName): string {
    return IconData.ICON_PATHS[name] || IconData.ICON_PATHS['info'];
  }

  static getDefaultStyle(name: IconName): IconConfig {
    return {
      name: name,
      size: IconSize.MD,
      color: '#333333'
    };
  }
}

// 图标管理器类
export class CompatibleIconManager {
  static getStatusIcon(status: string): IconName {
    const statusMap: Record<string, IconName> = {
      'success': 'check-circle',
      'warning': 'alert-circle',
      'error': 'x-circle',
      'loading': 'refresh-cw',
      'empty': 'inbox',
      'info': 'info'
    };
    return statusMap[status] || 'info';
  }

  static getCategoryIcon(category: string): IconName {
    const categoryMap: Record<string, IconName> = {
      '食品': 'apple',
      '水果': 'apple',
      '蔬菜': 'apple',
      '肉类': 'apple',
      '饮料': 'apple',
      '零食': 'apple',
      '日用品': 'home',
      '清洁用品': 'apple',
      '药品': 'apple',
      '化妆品': 'apple',
      '其他': 'info'
    };
    return categoryMap[category] || 'info';
  }

  static getIconColor(type: string): string {
    const colorMap: Record<string, string> = {
      'success': '#00A63E',
      'warning': '#E17100',
      'error': '#E7000B',
      'info': '#155DFC',
      'primary': '#155DFC',
      'secondary': '#62748E'
    };
    return colorMap[type] || '#333333';
  }
}

// 图标常量映射表接口
export interface IconConstantsType {
  // 图标尺寸
  ICON_SIZE_XS: number;
  ICON_SIZE_SM: number;
  ICON_SIZE_MD: number;
  ICON_SIZE_LG: number;
  ICON_SIZE_XL: number;
  ICON_SIZE_XXL: number;
  ICON_SIZE_XXXL: number;

  // 底部导航
  TAB_HOME: string;
  TAB_LIST: string;
  TAB_ADD: string;
  TAB_CHART: string;
  TAB_PROFILE: string;

  // 功能图标
  ICON_ADD: string;
  ICON_EDIT: string;
  ICON_DELETE: string;
  ICON_SAVE: string;
  ICON_BACK: string;
  ICON_SEARCH: string;
  ICON_SETTINGS: string;
  ICON_NOTIFICATION: string;
  ICON_CAMERA: string;

  // 状态图标
  STATUS_SUCCESS: string;
  STATUS_WARNING: string;
  STATUS_ERROR: string;
  STATUS_LOADING: string;
  STATUS_EMPTY: string;

  // 分类图标
  CATEGORY_FOOD: string;
  CATEGORY_FRUIT: string;
  CATEGORY_VEGETABLE: string;
  CATEGORY_MEAT: string;
  CATEGORY_DRINK: string;
  CATEGORY_SNACK: string;

  // 用户相关
  USER_PROFILE: string;

  // 导出相关
  ICON_EXPORT_DATA: string;

  // 快速操作
  QUICK_CAMERA: string;
  QUICK_EDIT: string;
  QUICK_SEARCH: string;
  QUICK_LOCATION: string;
}

// 兼容的图标常量
export const IconConstants: IconConstantsType = {
  // 图标尺寸
  ICON_SIZE_XS: IconSize.XS,
  ICON_SIZE_SM: IconSize.SM,
  ICON_SIZE_MD: IconSize.MD,
  ICON_SIZE_LG: IconSize.LG,
  ICON_SIZE_XL: IconSize.XL,
  ICON_SIZE_XXL: IconSize.XXL,
  ICON_SIZE_XXXL: IconSize.XXXL,

  // 底部导航
  TAB_HOME: 'home',
  TAB_LIST: 'menu',
  TAB_ADD: 'plus-circle',
  TAB_CHART: 'bar-chart',
  TAB_PROFILE: 'user',

  // 功能图标
  ICON_ADD: 'plus',
  ICON_EDIT: 'edit',
  ICON_DELETE: 'trash',
  ICON_SAVE: 'save',
  ICON_BACK: 'arrow-left',
  ICON_SEARCH: 'search',
  ICON_SETTINGS: 'settings',
  ICON_NOTIFICATION: 'bell',
  ICON_CAMERA: 'camera',

  // 状态图标
  STATUS_SUCCESS: 'check-circle',
  STATUS_WARNING: 'alert-circle',
  STATUS_ERROR: 'x-circle',
  STATUS_LOADING: 'refresh-cw',
  STATUS_EMPTY: 'inbox',

  // 分类图标
  CATEGORY_FOOD: 'apple',
  CATEGORY_FRUIT: 'apple',
  CATEGORY_VEGETABLE: 'apple',
  CATEGORY_MEAT: 'apple',
  CATEGORY_DRINK: 'apple',
  CATEGORY_SNACK: 'apple',

  // 用户相关
  USER_PROFILE: 'user',

  // 导出相关
  ICON_EXPORT_DATA: 'save',

  // 快速操作
  QUICK_CAMERA: 'camera',
  QUICK_EDIT: 'edit',
  QUICK_SEARCH: 'search',
  QUICK_LOCATION: 'home'
};