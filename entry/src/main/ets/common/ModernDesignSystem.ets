/**
 * File Name: ModernDesignSystem.ets
 * Description: 现代化设计系统 - 基于Figma设计稿的UI规范
 *    实现iPhone风格的现代化设计语言，包括颜色、间距、圆角、阴影等
 *
 * Design Inspiration:
 * - iPhone风格的圆角设计
 * - 渐变蓝紫色系主题
 * - 现代化玻璃拟态效果
 * - 优雅的动画过渡
 */

import { StyleConstants } from './StyleConstants';

/**
 * 现代化颜色系统
 * 基于Figma设计稿的颜色变量
 */
export class ModernColors {
  // 主品牌色系 - 渐变蓝紫色
  static readonly BRAND_PRIMARY = '#3b82f6';      // Vibrant Blue
  static readonly BRAND_PRIMARY_LIGHT = '#60a5fa'; // Light Blue
  static readonly BRAND_PRIMARY_DARK = '#2563eb';  // Deep Blue
  static readonly BRAND_ACCENT = '#8b5cf6';       // Purple accent
  static readonly BRAND_SECONDARY = '#f0f9ff';     // Blue-50

  // 渐变色组合
  static readonly GRADIENT_PRIMARY = 'linear-gradient(135deg, #3b82f6 0%, #8b5cf6 100%)';
  static readonly GRADIENT_BRAND = 'linear-gradient(to bottom right, #3b82f6, #8b5cf6)';
  static readonly GRADIENT_HOME_BG = 'linear-gradient(to bottom right, #f8fafc, #f0f9ff)';
  static readonly GRADIENT_CARD_HOVER = 'linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%)';

  // 表面色系 - 柔和背景
  static readonly SURFACE_PRIMARY = '#ffffff';
  static readonly SURFACE_SECONDARY = '#f8fafc';   // Slate-50
  static readonly SURFACE_TERTIARY = '#f1f5f9';    // Slate-100
  static readonly BACKGROUND = '#fafafa';          // Warmer white
  static readonly BACKGROUND_PAGE = '#f8fafc';     // Page background

  // 文本色系 - 优化对比度
  static readonly TEXT_PRIMARY = '#1e293b';        // Slate-800
  static readonly TEXT_SECONDARY = '#64748b';      // Slate-500
  static readonly TEXT_TERTIARY = '#94a3b8';       // Slate-400
  static readonly TEXT_SUBTLE = '#cbd5e1';         // Slate-300
  static readonly TEXT_WHITE = '#ffffff';

  // 状态色系 - 鲜艳活跃
  static readonly SUCCESS = '#22c55e';             // Green-500
  static readonly SUCCESS_LIGHT = '#dcfce7';       // Green-100
  static readonly SUCCESS_BG = '#f0fdf4';          // Green-50
  static readonly SUCCESS_DARK = '#16a34a';        // Green-600

  static readonly WARNING = '#f97316';             // Orange-500
  static readonly WARNING_LIGHT = '#fed7aa';       // Orange-200
  static readonly WARNING_BG = '#fff7ed';          // Orange-50
  static readonly WARNING_DARK = '#ea580c';        // Orange-600

  static readonly DANGER = '#f43f5e';              // Rose-500
  static readonly DANGER_LIGHT = '#fecdd3';        // Rose-200
  static readonly DANGER_BG = '#fff1f2';           // Rose-50
  static readonly DANGER_DARK = '#e11d48';         // Rose-600

  static readonly INFO = '#06b6d4';                // Cyan-500
  static readonly INFO_LIGHT = '#a5f3fc';          // Cyan-200
  static readonly INFO_BG = '#ecfeff';             // Cyan-50

  // 语义化颜色
  static readonly NORMAL = this.SUCCESS;
  static readonly EXPIRING_SOON = this.WARNING;
  static readonly EXPIRED = this.DANGER;
  static readonly LOW_STOCK = this.INFO;

  // 兼容旧版API
  static readonly PRIMARY = this.BRAND_PRIMARY;
  static readonly PRIMARY_CONTAINER = this.BRAND_SECONDARY;
  static readonly ON_PRIMARY = this.TEXT_WHITE;
  static readonly ON_PRIMARY_CONTAINER = this.BRAND_PRIMARY_DARK;

  static readonly SECONDARY = this.BRAND_ACCENT;
  static readonly SECONDARY_CONTAINER = '#f3e8ff';
  static readonly ON_SECONDARY = this.TEXT_WHITE;
  static readonly ON_SECONDARY_CONTAINER = '#2D1B69';

  static readonly SUCCESS_CONTAINER = this.SUCCESS_BG;
  static readonly WARNING_CONTAINER = this.WARNING_BG;
  static readonly DANGER_CONTAINER = this.DANGER_BG;
  static readonly INFO_CONTAINER = this.INFO_BG;

  static readonly SURFACE = this.SURFACE_PRIMARY;
  static readonly SURFACE_VARIANT = this.SURFACE_TERTIARY;
  static readonly SURFACE_CONTAINER = this.SURFACE_SECONDARY;
  static readonly SURFACE_CONTAINER_HIGH = '#E2E8F0';
  static readonly SURFACE_CONTAINER_HIGHEST = '#CBD5E1';

  static readonly OUTLINE = '#e2e8f0';
  static readonly OUTLINE_VARIANT = '#f1f5f9';

  static readonly ON_SURFACE = this.TEXT_PRIMARY;
  static readonly ON_SURFACE_VARIANT = this.TEXT_SECONDARY;
  static readonly ON_SURFACE_VARIANT_LOW = this.TEXT_TERTIARY;
  static readonly ON_SURFACE_VARIANT_MEDIUM = this.TEXT_SUBTLE;

  static readonly BACKGROUND_ALT = this.BACKGROUND_PAGE;
  static readonly SHADOW = 'rgba(0, 0, 0, 0.05)';
}

/**
 * 现代化字体系统
 * 基于Figma设计稿的字体规范
 */
export class ModernTypography {
  // 字重
  static readonly WEIGHT_LIGHT = 300;
  static readonly WEIGHT_REGULAR = 400;
  static readonly WEIGHT_MEDIUM = 500;
  static readonly WEIGHT_BOLD = 700;
  static readonly WEIGHT_BLACK = 900;

  // 字体大小
  static readonly DISPLAY_LARGE = 64;
  static readonly DISPLAY_MEDIUM = 48;
  static readonly DISPLAY_SMALL = 36;

  static readonly HEADLINE_LARGE = 32;
  static readonly HEADLINE_MEDIUM = 28;
  static readonly HEADLINE_SMALL = 24;

  static readonly TITLE_LARGE = 22;
  static readonly TITLE_MEDIUM = 18;
  static readonly TITLE_SMALL = 16;

  static readonly BODY_LARGE = 16;
  static readonly BODY_MEDIUM = 14;
  static readonly BODY_SMALL = 12;

  static readonly LABEL_LARGE = 14;
  static readonly LABEL_MEDIUM = 12;
  static readonly LABEL_SMALL = 10;
}

/**
 * 现代化间距系统
 * 基于Figma设计稿的间距规范
 */
export class ModernSpacing {
  static readonly XS = 4;   // 最小间距
  static readonly SM = 8;   // 小间距
  static readonly MD = 16;  // 中等间距
  static readonly LG = 24;  // 大间距
  static readonly XL = 32;  // 超大间距
  static readonly XXL = 48; // 特大间距
  static readonly XXXL = 64; // 最大间距
}

/**
 * 现代化圆角系统
 * 基于Figma设计稿的圆角规范
 */
export class ModernRadius {
  static readonly XS = 4;   // 最小圆角
  static readonly SM = 6;   // 小圆角
  static readonly MD = 8;   // 中等圆角
  static readonly LG = 12;  // 大圆角
  static readonly XL = 16;  // 超大圆角
  static readonly XXL = 20; // 特大圆角
  static readonly FULL = 999; // 完全圆角
}

/**
 * 现代化阴影系统
 * 基于Figma设计稿的阴影规范
 */
export class ModernShadows {
  static readonly LIGHT = '0 2px 8px rgba(0, 0, 0, 0.1)';
  static readonly MEDIUM = '0 4px 16px rgba(0, 0, 0, 0.12)';
  static readonly STRONG = '0 8px 24px rgba(0, 0, 0, 0.15)';
  static readonly HEAVY = '0 12px 32px rgba(0, 0, 0, 0.18)';
}

// 现代化组件样式 - 简化版本
export class ModernComponentStyles {
  // 获取分类颜色映射
  static getCategoryColor(categoryName: string): string {
    const colorMap: Record<string, string> = {
      '食品': ModernColors.SUCCESS,
      '药品': ModernColors.PRIMARY,
      '化妆品': ModernColors.WARNING,
      '清洁用品': ModernColors.DANGER,
      '日用品': ModernColors.INFO,
      '其他': ModernColors.TEXT_SECONDARY
    };
    return colorMap[categoryName] || ModernColors.TEXT_SECONDARY;
  }

  // 获取状态颜色映射
  static getStatusColor(status: string): string {
    const statusColorMap: Record<string, string> = {
      'normal': ModernColors.SUCCESS,
      'expiring': ModernColors.WARNING,
      'expired': ModernColors.DANGER,
      'low_stock': ModernColors.INFO,
      'used_up': ModernColors.TEXT_SECONDARY
    };
    return statusColorMap[status] || ModernColors.TEXT_SECONDARY;
  }
}