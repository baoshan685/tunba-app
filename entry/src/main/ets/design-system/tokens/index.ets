/**
 * 设计令牌统一导出
 * 提供所有设计令牌的统一入口
 */

export { ColorTokens } from './colors';
export { TypographyTokens } from './typography';
export { SpacingTokens } from './spacing';

// 设计令牌集合
export class DesignTokens {
  static readonly Colors = ColorTokens;
  static readonly Typography = TypographyTokens;
  static readonly Spacing = SpacingTokens;

  // 快速访问常用令牌
  static readonly Common = {
    // 主色
    primary: ColorTokens.brand.primary[500],
    primaryHover: ColorTokens.brand.primary[600],
    primaryLight: ColorTokens.brand.primary[100],

    // 辅助色
    secondary: ColorTokens.brand.secondary[500],
    secondaryHover: ColorTokens.brand.secondary[600],
    secondaryLight: ColorTokens.brand.secondary[100],

    // 状态色
    success: ColorTokens.semantic.success[500],
    warning: ColorTokens.semantic.warning[500],
    error: ColorTokens.semantic.error[500],
    info: ColorTokens.semantic.info[500],

    // 中性色
    background: ColorTokens.background.primary,
    surface: ColorTokens.background.secondary,
    text: ColorTokens.text.primary,
    textSecondary: ColorTokens.text.secondary,
    border: ColorTokens.border.primary,

    // 间距
    spacing: {
      xs: SpacingTokens.semantic.xs,
      sm: SpacingTokens.semantic.sm,
      md: SpacingTokens.semantic.md,
      lg: SpacingTokens.semantic.lg,
      xl: SpacingTokens.semantic.xl
    },

    // 字体
    fontSizes: TypographyTokens.fontSize,
    fontWeights: TypographyTokens.fontWeight,

    // 圆角
    borderRadius: {
      sm: 4,
      md: 8,
      lg: 12,
      xl: 16,
      full: 9999
    },

    // 阴影
    shadow: {
      sm: {
        radius: 2,
        color: ColorTokens.shadow.light,
        offsetX: 0,
        offsetY: 1
      },
      md: {
        radius: 4,
        color: ColorTokens.shadow.medium,
        offsetX: 0,
        offsetY: 2
      },
      lg: {
        radius: 8,
        color: ColorTokens.shadow.dark,
        offsetX: 0,
        offsetY: 4
      }
    }
  };

  // 主题色彩方案
  static readonly ColorScheme = {
    light: {
      background: ColorTokens.background.primary,
      surface: ColorTokens.background.secondary,
      primary: ColorTokens.brand.primary[500],
      onPrimary: ColorTokens.text.onPrimary,
      secondary: ColorTokens.brand.secondary[500],
      onSecondary: ColorTokens.text.onSecondary,
      text: ColorTokens.text.primary,
      textSecondary: ColorTokens.text.secondary,
      border: ColorTokens.border.primary,
      success: ColorTokens.semantic.success[500],
      warning: ColorTokens.semantic.warning[500],
      error: ColorTokens.semantic.error[500],
      info: ColorTokens.semantic.info[500]
    },
    dark: {
      background: ColorTokens.neutral[900],
      surface: ColorTokens.neutral[800],
      primary: ColorTokens.brand.primary[400],
      onPrimary: ColorTokens.text.primary,
      secondary: ColorTokens.brand.secondary[400],
      onSecondary: ColorTokens.text.primary,
      text: ColorTokens.text.inverse,
      textSecondary: ColorTokens.neutral[300],
      border: ColorTokens.neutral[700],
      success: ColorTokens.semantic.success[400],
      warning: ColorTokens.semantic.warning[400],
      error: ColorTokens.semantic.error[400],
      info: ColorTokens.semantic.info[400]
    }
  };
}