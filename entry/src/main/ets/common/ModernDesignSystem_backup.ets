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

// 阴影接口定义
interface ShadowOptions {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
}

// 组件样式接口定义
interface ComponentStyle {
  backgroundColor: string;
  borderRadius: number;
  shadow: string | ShadowOptions;
  padding?: number;
  fontColor?: string;
  fontSize?: number;
  fontWeight?: FontWeight;
}

// 按钮样式接口定义
interface ButtonStyle {
  backgroundColor: string;
  fontColor: string;
  borderRadius: number;
  padding: number;
  fontSize?: number;
  fontWeight?: FontWeight;
}

// 统计数据接口定义
interface StatItem {
  name: string;
  count: number;
  percentage: number;
  color: string;
}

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
  static readonly ERROR_CONTAINER = this.DANGER_BG;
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
  static readonly SHADOW_STRONG = 'rgba(0, 0, 0, 0.1)';
}

/**
 * 现代化字体系统
 * 基于Figma设计稿的字体规范
 */
export class ModernTypography {
  // 字体大小 - 基于Figma设计
  static readonly FONT_SIZE_XS = 10;   // 极小文字 - 标签文字
  static readonly FONT_SIZE_SM = 12;   // 小文字 - 辅助信息
  static readonly FONT_SIZE_MD = 14;   // 正文 - 按钮文字
  static readonly FONT_SIZE_LG = 16;   // 大正文 - 卡片内容
  static readonly FONT_SIZE_XL = 18;   // 小标题 - 页面标题
  static readonly FONT_SIZE_XXL = 22;  // 大标题 - 页面主标题
  static readonly FONT_SIZE_XXXL = 32; // 统计数字 - 大数字显示

  // 字重
  static readonly FONT_WEIGHT_NORMAL = 400;
  static readonly FONT_WEIGHT_MEDIUM = 500;
  static readonly FONT_WEIGHT_SEMIBOLD = 600;
  static readonly FONT_WEIGHT_BOLD = 700;

  // 行高
  static readonly LINE_HEIGHT_TIGHT = 1.2;
  static readonly LINE_HEIGHT_NORMAL = 1.5;
  static readonly LINE_HEIGHT_RELAXED = 1.75;

  // 字母间距
  static readonly LETTER_SPACING_TIGHT = -0.5;
  static readonly LETTER_SPACING_NORMAL = 0;
  static readonly LETTER_SPACING_WIDE = 0.5;

  // 兼容旧版API
  static readonly DISPLAY_LARGE = this.FONT_SIZE_XXXL;
  static readonly DISPLAY_MEDIUM = this.FONT_SIZE_XXL;
  static readonly DISPLAY_SMALL = this.FONT_SIZE_XL;
  static readonly HEADLINE_LARGE = this.FONT_SIZE_XXL;
  static readonly HEADLINE_MEDIUM = this.FONT_SIZE_XL;
  static readonly HEADLINE_SMALL = this.FONT_SIZE_LG;
  static readonly TITLE_LARGE = this.FONT_SIZE_LG;
  static readonly TITLE_MEDIUM = this.FONT_SIZE_MD;
  static readonly TITLE_SMALL = this.FONT_SIZE_SM;
  static readonly BODY_LARGE = this.FONT_SIZE_LG;
  static readonly BODY_MEDIUM = this.FONT_SIZE_MD;
  static readonly BODY_SMALL = this.FONT_SIZE_SM;
  static readonly LABEL_LARGE = this.FONT_SIZE_MD;
  static readonly LABEL_MEDIUM = this.FONT_SIZE_SM;
  static readonly LABEL_SMALL = this.FONT_SIZE_XS;

  static readonly WEIGHT_LIGHT = 300;
  static readonly WEIGHT_NORMAL = this.FONT_WEIGHT_NORMAL;
  static readonly WEIGHT_MEDIUM = this.FONT_WEIGHT_MEDIUM;
  static readonly WEIGHT_SEMI_BOLD = this.FONT_WEIGHT_SEMIBOLD;
  static readonly WEIGHT_BOLD = this.FONT_WEIGHT_BOLD;
}

/**
 * 现代化间距系统
 * 基于Figma设计稿的8px基准网格
 */
export class ModernSpacing {
  static readonly XS = 4;    // 0.25rem
  static readonly SM = 8;    // 0.5rem
  static readonly MD = 16;   // 1rem
  static readonly LG = 24;   // 1.5rem
  static readonly XL = 32;   // 2rem
  static readonly XXL = 48;  // 3rem
  static readonly XXXL = 64; // 4rem

  // 特殊间距 - 基于Figma设计
  static readonly COMPONENT_PADDING = 20;  // 组件内边距
  static readonly CARD_PADDING = 24;       // 卡片内边距
  static readonly SECTION_SPACING = 32;    // 区块间距
  static readonly NAV_HEIGHT = 80;         // 导航栏高度
  static readonly STATUS_BAR_HEIGHT = 44;  // 状态栏高度

  // 兼容旧版API
  static readonly XXXXL = 96;
}

/**
 * 现代化圆角系统
 * 基于iPhone风格的大圆角设计
 */
export class ModernRadius {
  static readonly XS = 8;    // 0.5rem
  static readonly SM = 12;   // 0.75rem
  static readonly MD = 16;   // 1rem - iOS标准圆角
  static readonly LG = 20;   // 1.25rem
  static readonly XL = 24;   // 1.5rem
  static readonly XXL = 28;  // 1.75rem
  static readonly XXXL = 32; // 2rem - 卡片大圆角
  static readonly XXXXL = 48; // 3rem - 容器超大圆角

  // 兼容旧版API
  static readonly NONE = 0;
  static readonly FULL = 9999;
}

/**
 * 现代化阴影系统
 * 基于Material Design 3的现代化阴影
 */
export class ModernShadows {
  static readonly NONE = 'none';
  static readonly SMALL = '0 1px 2px 0 rgba(0, 0, 0, 0.05)';
  static readonly MEDIUM = '0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -2px rgba(0, 0, 0, 0.1)';
  static readonly LARGE = '0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -4px rgba(0, 0, 0, 0.1)';
  static readonly XLARGE = '0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1)';
  static readonly XXLARGE = '0 25px 50px -12px rgba(0, 0, 0, 0.25)';

  // 特殊阴影效果
  static readonly CARD_HOVER = '0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04)';
  static readonly BUTTON_FLOAT = '0 4px 20px rgba(59, 130, 246, 0.4)';
  static readonly STATUS_WARNING = '0 4px 20px rgba(249, 115, 22, 0.3)';
  static readonly STATUS_SUCCESS = '0 4px 20px rgba(34, 197, 94, 0.3)';
  static readonly STATUS_DANGER = '0 4px 20px rgba(244, 63, 94, 0.3)';

  // 兼容旧版API - ArkTS格式
  static readonly LIGHT: ShadowOptions = {
    radius: 4,
    color: 'rgba(0, 0, 0, 0.05)',
    offsetX: 0,
    offsetY: 2
  };

  static readonly MEDIUM_LEGACY: ShadowOptions = {
    radius: 8,
    color: 'rgba(0, 0, 0, 0.08)',
    offsetX: 0,
    offsetY: 4
  };

  static readonly STRONG: ShadowOptions = {
    radius: 12,
    color: 'rgba(0, 0, 0, 0.12)',
    offsetX: 0,
    offsetY: 8
  };

  static readonly HEAVY: ShadowOptions = {
    radius: 16,
    color: 'rgba(0, 0, 0, 0.15)',
    offsetX: 0,
    offsetY: 12
  };
}

// 现代化组件样式
export class ModernComponentStyles {
  // 卡片样式
  static getCardStyle(): ComponentStyle {
    return {
      backgroundColor: ModernColors.SURFACE,
      borderRadius: ModernRadius.MD,
      shadow: ModernShadows.MEDIUM,
      padding: ModernSpacing.MD
    };
  }

  // 按钮样式
  static getPrimaryButtonStyle(): ButtonStyle {
    return {
      backgroundColor: ModernColors.PRIMARY,
      borderRadius: ModernRadius.LG,
      height: 48,
      padding: { horizontal: ModernSpacing.LG }
    };
  }

  static getSecondaryButtonStyle() {
    return {
      backgroundColor: ModernColors.SURFACE,
      borderRadius: ModernRadius.LG,
      borderWidth: 1,
      borderColor: ModernColors.OUTLINE,
      height: 48,
      padding: { horizontal: ModernSpacing.LG }
    };
  }

  // 输入框样式
  static getInputStyle() {
    return {
      backgroundColor: ModernColors.SURFACE_CONTAINER,
      borderRadius: ModernRadius.MD,
      borderWidth: 1,
      borderColor: ModernColors.OUTLINE,
      padding: { horizontal: ModernSpacing.MD, vertical: ModernSpacing.SM }
    };
  }

  // 导航栏样式
  static getNavigationBarStyle() {
    return {
      backgroundColor: ModernColors.SURFACE,
      shadow: ModernShadows.LIGHT,
      height: 56
    };
  }

  // 标签栏样式
  static getTabBarStyle() {
    return {
      backgroundColor: ModernColors.SURFACE,
      borderTopColor: ModernColors.OUTLINE_VARIANT,
      borderTopWidth: 1,
      height: 80
    };
  }

  // 状态标签样式映射
  static getStatusStyle(status: string) {
    const statusStyles = {
      normal: {
        backgroundColor: ModernColors.SUCCESS_CONTAINER,
        color: ModernColors.SUCCESS,
        borderRadius: ModernRadius.FULL
      },
      expiring_soon: {
        backgroundColor: ModernColors.WARNING_CONTAINER,
        color: ModernColors.WARNING,
        borderRadius: ModernRadius.FULL
      },
      expired: {
        backgroundColor: ModernColors.ERROR_CONTAINER,
        color: ModernColors.ERROR,
        borderRadius: ModernRadius.FULL
      },
      used_up: {
        backgroundColor: ModernColors.SURFACE_CONTAINER_HIGH,
        color: ModernColors.ON_SURFACE_VARIANT,
        borderRadius: ModernRadius.FULL
      },
      low: {
        backgroundColor: ModernColors.WARNING_CONTAINER,
        color: ModernColors.WARNING,
        borderRadius: ModernRadius.FULL
      }
    };
    return statusStyles[status] || statusStyles.normal;
  }

  // 分类颜色映射
  static getCategoryColor(category: string) {
    const categoryColors = {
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
      '肉类': '#F97316'
    };
    return categoryColors[category] || ModernColors.ON_SURFACE_VARIANT;
  }
}

// 现代化动画配置
export class ModernAnimations {
  static readonly DURATION_FAST = 150;
  static readonly DURATION_NORMAL = 300;
  static readonly DURATION_SLOW = 500;

  static readonly EASING_EASE_IN_OUT = 'cubic-bezier(0.4, 0.0, 0.2, 1)';
  static readonly EASING_EASE_OUT = 'cubic-bezier(0.0, 0.0, 0.2, 1)';
  static readonly EASING_EASE_IN = 'cubic-bezier(0.4, 0.0, 1, 1)';

  static getSpringAnimation() {
    return {
      duration: ModernAnimations.DURATION_NORMAL,
      curve: Curve.EaseInOut
    };
  }

  static getFadeAnimation() {
    return {
      duration: ModernAnimations.DURATION_FAST,
      curve: Curve.EaseInOut
    };
  }
}

// 响应式设计系统
export class ModernResponsive {
  static readonly BREAKPOINT_SM = 600;   // 手机竖屏
  static readonly BREAKPOINT_MD = 840;   // 手机横屏/小平板
  static readonly BREAKPOINT_LG = 1200;  // 大平板

  // 响应式间距
  static getResponsiveSpacing(baseSize: number) {
    return {
      xs: baseSize * 0.75,
      sm: baseSize,
      md: baseSize * 1.25,
      lg: baseSize * 1.5
    };
  }

  // 响应式字体大小
  static getResponsiveFontSize(baseSize: number) {
    return {
      xs: baseSize * 0.875,
      sm: baseSize,
      md: baseSize * 1.125,
      lg: baseSize * 1.25
    };
  }
}