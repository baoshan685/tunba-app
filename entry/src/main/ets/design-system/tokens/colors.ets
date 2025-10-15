/**
 * 颜色设计令牌
 * 基于Figma设计系统定义的颜色规范
 */

export class ColorTokens {
  // 品牌色
  static readonly brand = {
    primary: {
      50: '#f0f9ff',
      100: '#e0f2fe',
      200: '#bae6fd',
      300: '#7dd3fc',
      400: '#38bdf8',
      500: '#0ea5e9',  // 主品牌色
      600: '#0284c7',
      700: '#0369a1',
      800: '#075985',
      900: '#0c4a6e'
    },
    secondary: {
      50: '#fdf4ff',
      100: '#fae8ff',
      200: '#f5d0fe',
      300: '#f0abfc',
      400: '#e879f9',
      500: '#d946ef',  // 辅助品牌色
      600: '#c026d3',
      700: '#a21caf',
      800: '#86198f',
      900: '#701a75'
    }
  };

  // 语义色
  static readonly semantic = {
    success: {
      50: '#f0fdf4',
      100: '#dcfce7',
      200: '#bbf7d0',
      300: '#86efac',
      400: '#4ade80',
      500: '#22c55e',  // 成功色
      600: '#16a34a',
      700: '#15803d',
      800: '#166534',
      900: '#14532d'
    },
    warning: {
      50: '#fffbeb',
      100: '#fef3c7',
      200: '#fde68a',
      300: '#fcd34d',
      400: '#fbbf24',
      500: '#f59e0b',  // 警告色
      600: '#d97706',
      700: '#b45309',
      800: '#92400e',
      900: '#78350f'
    },
    error: {
      50: '#fef2f2',
      100: '#fee2e2',
      200: '#fecaca',
      300: '#fca5a5',
      400: '#f87171',
      500: '#ef4444',  // 错误色
      600: '#dc2626',
      700: '#b91c1c',
      800: '#991b1b',
      900: '#7f1d1d'
    },
    info: {
      50: '#eff6ff',
      100: '#dbeafe',
      200: '#bfdbfe',
      300: '#93c5fd',
      400: '#60a5fa',
      500: '#3b82f6',  // 信息色
      600: '#2563eb',
      700: '#1d4ed8',
      800: '#1e40af',
      900: '#1e3a8a'
    }
  };

  // 中性色
  static readonly neutral = {
    50: '#f9fafb',
    100: '#f3f4f6',
    200: '#e5e7eb',
    300: '#d1d5db',
    400: '#9ca3af',
    500: '#6b7280',
    600: '#4b5563',
    700: '#374151',
    800: '#1f2937',
    900: '#111827'
  };

  // 背景色
  static readonly background = {
    primary: ColorTokens.neutral[50],
    secondary: ColorTokens.neutral[100],
    tertiary: ColorTokens.neutral[200],
    inverse: ColorTokens.neutral[900],
    overlay: '#00000040',
    modal: '#ffffff'
  };

  // 文本色
  static readonly text = {
    primary: ColorTokens.neutral[900],
    secondary: ColorTokens.neutral[700],
    tertiary: ColorTokens.neutral[500],
    quaternary: ColorTokens.neutral[400],
    inverse: ColorTokens.neutral[50],
    onPrimary: ColorTokens.neutral[50],
    onSecondary: ColorTokens.neutral[900],
    onTertiary: ColorTokens.neutral[900],
    onInverse: ColorTokens.neutral[900]
  };

  // 边框色
  static readonly border = {
    primary: ColorTokens.neutral[200],
    secondary: ColorTokens.neutral[300],
    tertiary: ColorTokens.neutral[400],
    focus: ColorTokens.brand.primary[500],
    error: ColorTokens.semantic.error[500],
    success: ColorTokens.semantic.success[500],
    warning: ColorTokens.semantic.warning[500]
  };

  // 状态色映射
  static readonly status = {
    normal: ColorTokens.brand.primary[500],
    expiring: ColorTokens.semantic.warning[500],
    expired: ColorTokens.semantic.error[500],
    usedUp: ColorTokens.neutral[400],
    expiring_soon: ColorTokens.semantic.warning[400]
  };

  // 阴影色
  static readonly shadow = {
    light: '#00000008',
    medium: '#00000012',
    dark: '#00000020',
    focus: ColorTokens.brand.primary[200]
  };

  // 渐变色
  static readonly gradient = {
    primary: [ColorTokens.brand.primary[400], ColorTokens.brand.primary[600]],
    secondary: [ColorTokens.brand.secondary[400], ColorTokens.brand.secondary[600]],
    success: [ColorTokens.semantic.success[400], ColorTokens.semantic.success[600]],
    error: [ColorTokens.semantic.error[400], ColorTokens.semantic.error[600]],
    warning: [ColorTokens.semantic.warning[400], ColorTokens.semantic.warning[600]],
    info: [ColorTokens.semantic.info[400], ColorTokens.semantic.info[600]]
  };

  // 工具函数
  static getOpacity(color: string, opacity: number): string {
    // 简化版本的透明度处理
    return color;
  }

  static isLight(color: string): boolean {
    // 简化版本的浅色判断
    return color === '#ffffff' || color === '#f9fafb' || color === '#f3f4f6';
  }

  static getContrastColor(backgroundColor: string): string {
    // 根据背景色获取对比色
    return this.isLight(backgroundColor) ? ColorTokens.text.primary : ColorTokens.text.inverse;
  }
}