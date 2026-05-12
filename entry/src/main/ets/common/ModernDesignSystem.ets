/**
 * ModernDesignSystem
 * 现代化设计系统别名
 * 重新导出 AppDesignSystem 以保持向后兼容
 */

import {
  AppColors as Colors,
  AppSpacing as Spacing,
  AppRadius as Radius,
  AppFontSize as FontSize,
  AppFontWeight as FontWeight,
  AppShadow as Shadows
} from './AppDesignSystem';

// 重新导出所有 AppDesignSystem 的导出
export {
  AppColors,
  AppSpacing,
  AppRadius,
  AppFontSize,
  AppFontWeight,
  AppShadow,
  CardStyle,
  ButtonStyle,
  InputStyleClass,
  ShadowConfig,
  BaseCardStyle,
  ElevatedCardStyle,
  BorderConfig,
  BaseButtonStyle,
  OutlineButtonStyle,
  PaddingConfig,
  InputStyleConfig
} from './AppDesignSystem';

// ========== 现代化颜色接口 ==========
export interface ModernColorsInterface {
  // 基础颜色
  PRIMARY: string;
  PRIMARY_LIGHT: string;
  PRIMARY_DARK: string;
  ACCENT: string;
  ACCENT_LIGHT: string;
  ACCENT_DARK: string;

  // 语义颜色
  SUCCESS: string;
  SUCCESS_BG: string;
  WARNING: string;
  WARNING_BG: string;
  ERROR: string;
  ERROR_BG: string;
  DANGER: string;
  DANGER_BG: string;
  DANGER_CONTAINER: string;
  INFO: string;
  INFO_BG: string;

  // 文本颜色
  ON_SURFACE: string;
  ON_SURFACE_VARIANT: string;
  ON_SURFACE_VARIANT_MEDIUM: string;
  ON_PRIMARY: string;
  ON_BACKGROUND: string;

  // 背景颜色
  BACKGROUND: string;
  BACKGROUND_ALT: string;
  SURFACE: string;
  SURFACE_CONTAINER: string;
  PRIMARY_CONTAINER: string;
  SECONDARY_CONTAINER: string;
  SUCCESS_CONTAINER: string;
  WARNING_CONTAINER: string;

  // 边框颜色
  OUTLINE: string;
  OUTLINE_VARIANT: string;

  // 其他
  EXPIRING_BG: string;
  EXPIRING_BORDER: string;
  EXPIRED_BG: string;
  EXPIRED_BORDER: string;
  BRAND_ACCENT: string;
}

// ========== 现代化颜色系统 ==========
export const ModernColors: ModernColorsInterface = {
  // 基础颜色
  PRIMARY: Colors.PRIMARY,
  PRIMARY_LIGHT: Colors.PRIMARY_LIGHT,
  PRIMARY_DARK: Colors.PRIMARY_DARK,
  ACCENT: Colors.ACCENT,
  ACCENT_LIGHT: Colors.ACCENT_LIGHT,
  ACCENT_DARK: Colors.ACCENT_DARK,

  // 语义颜色
  SUCCESS: Colors.SUCCESS,
  SUCCESS_BG: Colors.SUCCESS_BG,
  WARNING: Colors.WARNING,
  WARNING_BG: Colors.WARNING_BG,
  ERROR: Colors.ERROR,
  ERROR_BG: Colors.ERROR_BG,
  DANGER: Colors.ERROR,
  DANGER_BG: Colors.ERROR_BG,
  DANGER_CONTAINER: Colors.ERROR_BG,
  INFO: '#4A90E2',
  INFO_BG: '#E6F7FF',

  // 文本颜色
  ON_SURFACE: Colors.TEXT_PRIMARY,
  ON_SURFACE_VARIANT: Colors.TEXT_SECONDARY,
  ON_SURFACE_VARIANT_MEDIUM: Colors.TEXT_TERTIARY,
  ON_PRIMARY: Colors.BG_PRIMARY,
  ON_BACKGROUND: Colors.TEXT_PRIMARY,

  // 背景颜色
  BACKGROUND: Colors.BG_PRIMARY,
  BACKGROUND_ALT: Colors.BG_SECONDARY,
  SURFACE: Colors.BG_CARD,
  SURFACE_CONTAINER: Colors.BG_SECONDARY,
  PRIMARY_CONTAINER: Colors.PRIMARY_LIGHT,
  SECONDARY_CONTAINER: Colors.BG_TERTIARY,
  SUCCESS_CONTAINER: Colors.SUCCESS_BG,
  WARNING_CONTAINER: Colors.WARNING_BG,

  // 边框颜色
  OUTLINE: Colors.BORDER_BASE,
  OUTLINE_VARIANT: Colors.BORDER_LIGHT,

  // 其他
  EXPIRING_BG: Colors.EXPIRING_BG,
  EXPIRING_BORDER: Colors.EXPIRING_BORDER,
  EXPIRED_BG: Colors.EXPIRED_BG,
  EXPIRED_BORDER: Colors.EXPIRED_BORDER,
  BRAND_ACCENT: Colors.ACCENT
};

export const ModernSpacing = Spacing;

// ========== 现代化圆角系统 ==========
interface ModernRadiusInterface {
  XS: number;
  SM: number;
  MD: number;
  LG: number;
  XL: number;
  XXL: number;
  XXXL: number;
  ROUND: number;
  FULL: number;
}

export const ModernRadius: ModernRadiusInterface = {
  XS: Radius.XS,
  SM: Radius.SM,
  MD: Radius.MD,
  LG: Radius.LG,
  XL: Radius.XL,
  XXL: Radius.XXL,
  XXXL: Radius.XXXL,
  ROUND: Radius.ROUND,
  FULL: Radius.ROUND
};

export const ModernFontSize = FontSize;
export const ModernFontWeight = FontWeight;
export const ModernShadows = Shadows;

// ========== 现代化排版系统接口 ==========
interface ModernTypographyInterface {
  HEADLINE_LARGE: number;
  HEADLINE_MEDIUM: number;
  HEADLINE_SMALL: number;
  TITLE_LARGE: number;
  TITLE_MEDIUM: number;
  TITLE_SMALL: number;
  BODY_LARGE: number;
  BODY_MEDIUM: number;
  BODY_SMALL: number;
  LABEL_LARGE: number;
  LABEL_MEDIUM: number;
  LABEL_SMALL: number;
  WEIGHT_LIGHT: number;
  WEIGHT_REGULAR: number;
  WEIGHT_MEDIUM: number;
  WEIGHT_SEMIBOLD: number;
  WEIGHT_BOLD: number;
}

// ========== 现代化排版系统 ==========
export const ModernTypography: ModernTypographyInterface = {
  // 字体大小
  HEADLINE_LARGE: FontSize.DISPLAY,
  HEADLINE_MEDIUM: FontSize.XXL,
  HEADLINE_SMALL: FontSize.XL,
  TITLE_LARGE: FontSize.XL,
  TITLE_MEDIUM: FontSize.LG,
  TITLE_SMALL: FontSize.MD,
  BODY_LARGE: FontSize.LG,
  BODY_MEDIUM: FontSize.MD,
  BODY_SMALL: FontSize.SM,
  LABEL_LARGE: FontSize.MD,
  LABEL_MEDIUM: FontSize.SM,
  LABEL_SMALL: FontSize.XS,

  // 字体粗细
  WEIGHT_LIGHT: 300,
  WEIGHT_REGULAR: FontWeight.REGULAR,
  WEIGHT_MEDIUM: FontWeight.MEDIUM,
  WEIGHT_SEMIBOLD: FontWeight.SEMIBOLD,
  WEIGHT_BOLD: FontWeight.BOLD
};
