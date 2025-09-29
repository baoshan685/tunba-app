/**
 * 主题管理器
 * 统一管理应用主题，支持深色/浅色模式切换
 */

import { StyleConstants, ShadowStyle } from './StyleConstants';

// 主题类型
export type ThemeType = 'light' | 'dark' | 'auto';

// 分类颜色映射接口
interface CategoryColorMap {
  食品: string;
  日用品: string;
  药品: string;
  电子产品: string;
  服装: string;
  书籍: string;
  化妆品: string;
  清洁用品: string;
  其他: string;
}

// 主题配置接口
export interface ThemeConfig {
  // 主色调
  PRIMARY_COLOR: string;
  PRIMARY_LIGHT: string;
  PRIMARY_DARK: string;
  
  // 语义化颜色
  SUCCESS_COLOR: string;
  WARNING_COLOR: string;
  DANGER_COLOR: string;
  INFO_COLOR: string;
  
  // 中性色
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
  
  // 背景色
  BACKGROUND_PRIMARY: string;
  BACKGROUND_SECONDARY: string;
  BACKGROUND_CARD: string;
  BACKGROUND_INPUT: string;
  BACKGROUND_HOVER: string;
  BACKGROUND_SELECTED: string;
  BACKGROUND_OVERLAY: string;
  
  // 文字颜色
  TEXT_PRIMARY: string;
  TEXT_SECONDARY: string;
  TEXT_PLACEHOLDER: string;
  TEXT_WHITE: string;
  TEXT_INVERSE: string;
  
  // 边框颜色
  BORDER_PRIMARY: string;
  BORDER_SECONDARY: string;
  BORDER_FOCUS: string;
  
  // 阴影
  SHADOW_SM: ShadowStyle;
  SHADOW_MD: ShadowStyle;
  SHADOW_LG: ShadowStyle;
}

// 浅色主题配置
const LIGHT_THEME: ThemeConfig = {
  // 主色调 - 现代蓝色系
  PRIMARY_COLOR: '#2563EB',
  PRIMARY_LIGHT: '#3B82F6',
  PRIMARY_DARK: '#1D4ED8',
  
  // 语义化颜色
  SUCCESS_COLOR: '#059669',
  WARNING_COLOR: '#D97706',
  DANGER_COLOR: '#DC2626',
  INFO_COLOR: '#0891B2',
  
  // 中性色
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
  
  // 背景色
  BACKGROUND_PRIMARY: '#FFFFFF',
  BACKGROUND_SECONDARY: '#F9FAFB',
  BACKGROUND_CARD: '#FFFFFF',
  BACKGROUND_INPUT: '#F9FAFB',
  BACKGROUND_HOVER: '#F3F4F6',
  BACKGROUND_SELECTED: '#EFF6FF',
  BACKGROUND_OVERLAY: 'rgba(0, 0, 0, 0.5)',
  
  // 文字颜色
  TEXT_PRIMARY: '#111827',
  TEXT_SECONDARY: '#6B7280',
  TEXT_PLACEHOLDER: '#9CA3AF',
  TEXT_WHITE: '#FFFFFF',
  TEXT_INVERSE: '#FFFFFF',
  
  // 边框颜色
  BORDER_PRIMARY: '#E5E7EB',
  BORDER_SECONDARY: '#D1D5DB',
  BORDER_FOCUS: '#2563EB',
  
  // 阴影
  SHADOW_SM: {
    radius: 2,
    color: 'rgba(0, 0, 0, 0.05)',
    offsetX: 0,
    offsetY: 1
  },
  SHADOW_MD: {
    radius: 4,
    color: 'rgba(0, 0, 0, 0.1)',
    offsetX: 0,
    offsetY: 2
  },
  SHADOW_LG: {
    radius: 8,
    color: 'rgba(0, 0, 0, 0.15)',
    offsetX: 0,
    offsetY: 4
  }
};

// 深色主题配置
const DARK_THEME: ThemeConfig = {
  // 主色调 - 保持一致的蓝色系
  PRIMARY_COLOR: '#3B82F6',
  PRIMARY_LIGHT: '#60A5FA',
  PRIMARY_DARK: '#2563EB',
  
  // 语义化颜色 - 深色模式下稍微调亮
  SUCCESS_COLOR: '#10B981',
  WARNING_COLOR: '#F59E0B',
  DANGER_COLOR: '#EF4444',
  INFO_COLOR: '#06B6D4',
  
  // 中性色 - 深色模式反转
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
  
  // 背景色
  BACKGROUND_PRIMARY: '#111827',
  BACKGROUND_SECONDARY: '#1F2937',
  BACKGROUND_CARD: '#1F2937',
  BACKGROUND_INPUT: '#374151',
  BACKGROUND_HOVER: '#374151',
  BACKGROUND_SELECTED: 'rgba(59, 130, 246, 0.1)',
  BACKGROUND_OVERLAY: 'rgba(0, 0, 0, 0.7)',
  
  // 文字颜色
  TEXT_PRIMARY: '#F9FAFB',
  TEXT_SECONDARY: '#D1D5DB',
  TEXT_PLACEHOLDER: '#9CA3AF',
  TEXT_WHITE: '#FFFFFF',
  TEXT_INVERSE: '#111827',
  
  // 边框颜色
  BORDER_PRIMARY: '#374151',
  BORDER_SECONDARY: '#4B5563',
  BORDER_FOCUS: '#3B82F6',
  
  // 阴影 - 深色模式下使用更亮的阴影
  SHADOW_SM: {
    radius: 2,
    color: 'rgba(0, 0, 0, 0.3)',
    offsetX: 0,
    offsetY: 1
  },
  SHADOW_MD: {
    radius: 4,
    color: 'rgba(0, 0, 0, 0.4)',
    offsetX: 0,
    offsetY: 2
  },
  SHADOW_LG: {
    radius: 8,
    color: 'rgba(0, 0, 0, 0.5)',
    offsetX: 0,
    offsetY: 4
  }
};

// 主题管理器类
export class ThemeManager {
  private static instance: ThemeManager;
  private currentTheme: ThemeType = 'light';
  private themeConfig: ThemeConfig = LIGHT_THEME;
  private listeners: Array<(theme: ThemeConfig) => void> = [];

  private constructor() {}

  // 获取单例实例
  static getInstance(): ThemeManager {
    if (!ThemeManager.instance) {
      ThemeManager.instance = new ThemeManager();
    }
    return ThemeManager.instance;
  }

  // 获取当前主题配置
  getCurrentTheme(): ThemeConfig {
    return this.themeConfig;
  }

  // 获取当前主题类型
  getCurrentThemeType(): ThemeType {
    return this.currentTheme;
  }

  // 设置主题
  setTheme(theme: ThemeType): void {
    this.currentTheme = theme;
    
    switch (theme) {
      case 'light':
        this.themeConfig = LIGHT_THEME;
        break;
      case 'dark':
        this.themeConfig = DARK_THEME;
        break;
      case 'auto':
        // 根据系统设置自动选择
        this.themeConfig = this.getSystemTheme();
        break;
    }
    
    // 通知所有监听器
    this.notifyListeners();
  }

  // 切换主题
  toggleTheme(): void {
    const newTheme = this.currentTheme === 'light' ? 'dark' : 'light';
    this.setTheme(newTheme);
  }

  // 添加主题变更监听器
  addThemeListener(listener: (theme: ThemeConfig) => void): void {
    this.listeners.push(listener);
  }

  // 移除主题变更监听器
  removeThemeListener(listener: (theme: ThemeConfig) => void): void {
    const index = this.listeners.indexOf(listener);
    if (index > -1) {
      this.listeners.splice(index, 1);
    }
  }

  // 通知所有监听器
  private notifyListeners(): void {
    this.listeners.forEach(listener => {
      listener(this.themeConfig);
    });
  }

  // 获取系统主题（简化实现）
  private getSystemTheme(): ThemeConfig {
    // 这里可以根据系统API获取当前系统主题
    // 暂时返回浅色主题
    return LIGHT_THEME;
  }

  // 主题相关的工具方法
  
  // 获取状态颜色
  getStatusColor(status: 'success' | 'warning' | 'danger' | 'info'): string {
    switch (status) {
      case 'success': return this.themeConfig.SUCCESS_COLOR;
      case 'warning': return this.themeConfig.WARNING_COLOR;
      case 'danger': return this.themeConfig.DANGER_COLOR;
      case 'info': return this.themeConfig.INFO_COLOR;
      default: return this.themeConfig.TEXT_SECONDARY;
    }
  }

  // 获取分类颜色（基于主题调整）
  getCategoryColor(category: string): string {
    const baseColors: CategoryColorMap = {
      食品: '#F59E0B',
      日用品: this.themeConfig.PRIMARY_COLOR,
      药品: this.themeConfig.DANGER_COLOR,
      电子产品: '#8B5CF6',
      服装: '#EC4899',
      书籍: this.themeConfig.SUCCESS_COLOR,
      化妆品: this.themeConfig.INFO_COLOR,
      清洁用品: '#6366F1',
      其他: this.themeConfig.TEXT_SECONDARY
    };

    switch (category) {
      case '食品': return baseColors.食品;
      case '日用品': return baseColors.日用品;
      case '药品': return baseColors.药品;
      case '电子产品': return baseColors.电子产品;
      case '服装': return baseColors.服装;
      case '书籍': return baseColors.书籍;
      case '化妆品': return baseColors.化妆品;
      case '清洁用品': return baseColors.清洁用品;
      default: return baseColors.其他;
    }
  }

  // 获取对比色（用于确保可读性）
  getContrastColor(backgroundColor: string): string {
    // 简化的对比色计算
    // 实际应用中可以使用更复杂的算法
    return backgroundColor.includes('F') || backgroundColor.includes('E') || backgroundColor.includes('D') 
      ? this.themeConfig.TEXT_PRIMARY 
      : this.themeConfig.TEXT_WHITE;
  }

  // 获取透明度颜色
  getColorWithOpacity(color: string, opacity: number): string {
    const alpha = Math.round(opacity * 255).toString(16).padStart(2, '0');
    return color + alpha;
  }

  // 判断是否为深色主题
  isDarkTheme(): boolean {
    return this.currentTheme === 'dark' || 
           (this.currentTheme === 'auto' && this.themeConfig === DARK_THEME);
  }

  // 获取适应性颜色（根据主题自动调整）
  getAdaptiveColor(lightColor: string, darkColor: string): string {
    return this.isDarkTheme() ? darkColor : lightColor;
  }
}

// 导出全局主题管理器实例
export const themeManager = ThemeManager.getInstance();