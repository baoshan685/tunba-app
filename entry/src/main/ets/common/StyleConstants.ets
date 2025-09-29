// 移除不支持的environment导入

/**
 * 应用统一样式常量配置
 * 根据产品需求文档定义的设计规范
 */

// 导入主题管理器
import { themeManager, ThemeConfig as ThemeManagerConfig } from './ThemeManager';

// 阴影样式接口
export interface ShadowStyle {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
}

// 主题配置接口
interface ThemeConfig {
  PRIMARY_COLOR: string;
  PRIMARY_LIGHT: string;
  PRIMARY_DARK: string;
  WARNING_COLOR: string;
  DANGER_COLOR: string;
  SUCCESS_COLOR: string;
  INFO_COLOR: string;
  WHITE: string;
  BLACK: string;
  GRAY_50: string;
  GRAY_100: string;
  GRAY_200: string;
  GRAY_300: string;
  GRAY_400: string;
  GRAY_500: string;
  GRAY_600: string;
  GRAY_700: string;
  GRAY_800: string;
  GRAY_900: string;
  BACKGROUND_PRIMARY: string;
  BACKGROUND_SECONDARY: string;
  BACKGROUND_CARD: string;
  BACKGROUND_INPUT: string;
  BACKGROUND_HOVER: string;
  BACKGROUND_SELECTED: string;
  TEXT_PRIMARY: string;
  TEXT_SECONDARY: string;
  TEXT_PLACEHOLDER: string;
  TEXT_WHITE: string;
  SHADOW_SM: ShadowStyle;
  SHADOW_MD: ShadowStyle;
  SHADOW_LG: ShadowStyle;
}

// 深色模式配置
const DARK_THEME: ThemeConfig = {
  // 主色调配置
  PRIMARY_COLOR: '#3B82F6',  // 蓝色系主色
  PRIMARY_LIGHT: '#60A5FA',
  PRIMARY_DARK: '#2563EB',

  // 辅助色配置
  WARNING_COLOR: '#F59E0B',   // 橙色警告
  DANGER_COLOR: '#EF4444',    // 红色过期
  SUCCESS_COLOR: '#10B981',   // 绿色正常
  INFO_COLOR: '#06B6D4',      // 青色信息

  // 中性色配置
  WHITE: '#FFFFFF',
  BLACK: '#000000',
  GRAY_50: '#111827',
  GRAY_100: '#1F2937',
  GRAY_200: '#374151',
  GRAY_300: '#4B5563',
  GRAY_400: '#6B7280',
  GRAY_500: '#9CA3AF',
  GRAY_600: '#D1D5DB',
  GRAY_700: '#E5E7EB',
  GRAY_800: '#F3F4F6',
  GRAY_900: '#F9FAFB',

  // 背景色配置
  BACKGROUND_PRIMARY: '#111827',
  BACKGROUND_SECONDARY: '#1F2937',
  BACKGROUND_CARD: '#374151',
  BACKGROUND_INPUT: '#4B5563',
  BACKGROUND_HOVER: '#2563EB30',
  BACKGROUND_SELECTED: '#3B82F620',

  // 文字颜色配置
  TEXT_PRIMARY: '#F9FAFB',
  TEXT_SECONDARY: '#D1D5DB',
  TEXT_PLACEHOLDER: '#9CA3AF',
  TEXT_WHITE: '#FFFFFF',

  // 阴影配置
  SHADOW_SM: {
    radius: 2,
    color: '#FFFFFF10',
    offsetX: 0,
    offsetY: 1
  } as ShadowStyle,
  
  SHADOW_MD: {
    radius: 4,
    color: '#FFFFFF15',
    offsetX: 0,
    offsetY: 2
  } as ShadowStyle,
  
  SHADOW_LG: {
    radius: 8,
    color: '#FFFFFF20',
    offsetX: 0,
    offsetY: 4
  } as ShadowStyle
};

// 浅色模式配置
const LIGHT_THEME: ThemeConfig = {
  // 主色调配置
  PRIMARY_COLOR: '#3B82F6',  // 蓝色系主色
  PRIMARY_LIGHT: '#60A5FA',
  PRIMARY_DARK: '#2563EB',

  // 辅助色配置
  WARNING_COLOR: '#F59E0B',   // 橙色警告
  DANGER_COLOR: '#EF4444',    // 红色过期
  SUCCESS_COLOR: '#10B981',   // 绿色正常
  INFO_COLOR: '#06B6D4',      // 青色信息

  // 中性色配置
  WHITE: '#FFFFFF',
  BLACK: '#000000',
  GRAY_50: '#F9FAFB',
  GRAY_100: '#F3F4F6',
  GRAY_200: '#E5E7EB',
  GRAY_300: '#D1D5DB',
  GRAY_400: '#9CA3AF',
  GRAY_500: '#6B7280',
  GRAY_600: '#4B5563',
  GRAY_700: '#374151',
  GRAY_800: '#1F2937',
  GRAY_900: '#111827',

  // 背景色配置
  BACKGROUND_PRIMARY: '#FFFFFF',
  BACKGROUND_SECONDARY: '#F9FAFB',
  BACKGROUND_CARD: '#FFFFFF',
  BACKGROUND_INPUT: '#F3F4F6',
  BACKGROUND_HOVER: '#F9FAFB',
  BACKGROUND_SELECTED: '#EFF6FF',

  // 文字颜色配置
  TEXT_PRIMARY: '#111827',
  TEXT_SECONDARY: '#6B7280',
  TEXT_PLACEHOLDER: '#9CA3AF',
  TEXT_WHITE: '#FFFFFF',

  // 阴影配置
  SHADOW_SM: {
    radius: 2,
    color: '#00000010',
    offsetX: 0,
    offsetY: 1
  } as ShadowStyle,
  
  SHADOW_MD: {
    radius: 4,
    color: '#00000015',
    offsetX: 0,
    offsetY: 2
  } as ShadowStyle,
  
  SHADOW_LG: {
    radius: 8,
    color: '#00000020',
    offsetX: 0,
    offsetY: 4
  } as ShadowStyle
};


// 获取当前主题
const getCurrentTheme = (): ThemeConfig => {
  return themeManager.getCurrentTheme();
};

export class StyleConstants {
  // 动态获取当前主题下的颜色
  static get PRIMARY_COLOR() { return getCurrentTheme().PRIMARY_COLOR; }
  static get PRIMARY_LIGHT() { return getCurrentTheme().PRIMARY_LIGHT; }
  static get PRIMARY_DARK() { return getCurrentTheme().PRIMARY_DARK; }

  static get WARNING_COLOR() { return getCurrentTheme().WARNING_COLOR; }
  static get DANGER_COLOR() { return getCurrentTheme().DANGER_COLOR; }
  static get SUCCESS_COLOR() { return getCurrentTheme().SUCCESS_COLOR; }
  static get INFO_COLOR() { return getCurrentTheme().INFO_COLOR; }

  static get WHITE() { return getCurrentTheme().WHITE; }
  static get BLACK() { return getCurrentTheme().BLACK; }
  static get GRAY_50() { return getCurrentTheme().GRAY_50; }
  static get GRAY_100() { return getCurrentTheme().GRAY_100; }
  static get GRAY_200() { return getCurrentTheme().GRAY_200; }
  static get GRAY_300() { return getCurrentTheme().GRAY_300; }
  static get GRAY_400() { return getCurrentTheme().GRAY_400; }
  static get GRAY_500() { return getCurrentTheme().GRAY_500; }
  static get GRAY_600() { return getCurrentTheme().GRAY_600; }
  static get GRAY_700() { return getCurrentTheme().GRAY_700; }
  static get GRAY_800() { return getCurrentTheme().GRAY_800; }
  static get GRAY_900() { return getCurrentTheme().GRAY_900; }

  static get BACKGROUND_PRIMARY() { return getCurrentTheme().BACKGROUND_PRIMARY; }
  static get BACKGROUND_SECONDARY() { return getCurrentTheme().BACKGROUND_SECONDARY; }
  static get BACKGROUND_CARD() { return getCurrentTheme().BACKGROUND_CARD; }
  static get BACKGROUND_INPUT() { return getCurrentTheme().BACKGROUND_INPUT; }
  static get BACKGROUND_HOVER() { return getCurrentTheme().BACKGROUND_HOVER; }
  static get BACKGROUND_SELECTED() { return getCurrentTheme().BACKGROUND_SELECTED; }

  static get TEXT_PRIMARY() { return getCurrentTheme().TEXT_PRIMARY; }
  static get TEXT_SECONDARY() { return getCurrentTheme().TEXT_SECONDARY; }
  static get TEXT_PLACEHOLDER() { return getCurrentTheme().TEXT_PLACEHOLDER; }
  static get TEXT_WHITE() { return getCurrentTheme().TEXT_WHITE; }

  static get SHADOW_SM() { return getCurrentTheme().SHADOW_SM; }
  static get SHADOW_MD() { return getCurrentTheme().SHADOW_MD; }
  static get SHADOW_LG() { return getCurrentTheme().SHADOW_LG; }

  // 固定值配置（不随主题变化）
  static readonly FONT_SIZE_LARGE = 20;     // 大标题
  static readonly FONT_SIZE_TITLE = 18;     // 标题
  static readonly FONT_SIZE_SUBTITLE = 16;  // 副标题
  static readonly FONT_SIZE_BODY = 14;      // 正文
  static readonly FONT_SIZE_CAPTION = 12;   // 辅助信息
  static readonly FONT_SIZE_SMALL = 10;     // 小字

  static readonly SPACING_XS = 4;
  static readonly SPACING_SM = 8;
  static readonly SPACING_MD = 12;
  static readonly SPACING_LG = 16;
  static readonly SPACING_XL = 20;
  static readonly SPACING_XXL = 24;
  static readonly SPACING_XXXL = 32;

  static readonly BORDER_RADIUS_SM = 4;
  static readonly BORDER_RADIUS_MD = 8;
  static readonly BORDER_RADIUS_LG = 12;
  static readonly BORDER_RADIUS_XL = 16;
  static readonly BORDER_RADIUS_FULL = 9999;

  // 按钮样式配置
  static readonly BUTTON_HEIGHT_SM = 32;
  static readonly BUTTON_HEIGHT_MD = 40;
  static readonly BUTTON_HEIGHT_LG = 48;

  // 最小触摸区域
  static readonly MIN_TOUCH_SIZE = 44;

  // 状态颜色映射
  static getStatusColor(status: string): string {
    switch (status) {
      case 'normal':
      case 'sufficient':
        return StyleConstants.SUCCESS_COLOR;
      case 'warning':
      case 'low':
        return StyleConstants.WARNING_COLOR;
      case 'expired':
      case 'danger':
        return StyleConstants.DANGER_COLOR;
      default:
        return StyleConstants.GRAY_500;
    }
  }

  // 分类颜色映射
  static getCategoryColor(category: string): string {
    const key = (category || '').toLowerCase();
    const colorMap: Record<string, string> = {
      // 中文
      '食品': '#F59E0B',
      '日用品': '#3B82F6',
      '药品': '#EF4444',
      '电子产品': '#8B5CF6',
      '服装': '#EC4899',
      '书籍': '#10B981',
      '其他': '#6B7280',
      '化妆品': '#06B6D4',
      '清洁用品': '#6366F1',
      '饮料': '#22C55E',
      '零食': '#FB923C',
      '水果': '#F43F5E',
      '蔬菜': '#84CC16',
      '肉类': '#F97316',
      // 英文
      'food': '#F59E0B',
      'daily_use': '#3B82F6',
      'medicine': '#EF4444',
      'electronics': '#8B5CF6',
      'clothing': '#EC4899',
      'books': '#10B981',
      'other': '#6B7280',
      'cosmetics': '#06B6D4',
      'cleaning': '#6366F1',
      'drink': '#22C55E',
      'snack': '#FB923C',
      'fruit': '#F43F5E',
      'vegetable': '#84CC16',
      'meat': '#F97316'
    };
    return colorMap[category] || colorMap[key] || StyleConstants.GRAY_500;
  }
}