/**
 * 字体设计令牌
 * 基于Figma设计系统定义的字体规范
 */

export class TypographyTokens {
  // 字体族
  static readonly fontFamily = {
    sans: 'HarmonyOS Sans',
    sansSc: 'HarmonyOS Sans SC',
    mono: 'HarmonyOS Sans Mono',
    serif: 'HarmonyOS Serif'
  };

  // 字体大小
  static readonly fontSize = {
    xs: 12,    // 辅助信息
    sm: 14,    // 正文小字
    base: 16,  // 正文
    lg: 18,    // 正文大字
    xl: 20,    // 小标题
    '2xl': 24, // 标题
    '3xl': 30, // 大标题
    '4xl': 36, // 特大标题
    '5xl': 48, // 超大标题
    '6xl': 60, // 巨大标题
    '7xl': 72  // 超巨大标题
  };

  // 字体粗细
  static readonly fontWeight = {
    thin: FontWeight.Thin,
    light: FontWeight.Lighter,
    normal: FontWeight.Normal,
    medium: FontWeight.Medium,
    semibold: FontWeight.Medium,
    bold: FontWeight.Bold,
    extrabold: FontWeight.Bold,
    black: FontWeight.Bold
  };

  // 行高
  static readonly lineHeight = {
    none: 1,
    tight: 1.25,
    snug: 1.375,
    normal: 1.5,
    relaxed: 1.625,
    loose: 2,
    '3xl': 1.8,
    '4xl': 2
  };

  // 字母间距
  static readonly letterSpacing = {
    tighter: -0.75,
    tight: -0.5,
    normal: 0,
    wide: 0.25,
    wider: 0.5,
    widest: 1
  };

  // 文本装饰
  static readonly textDecoration = {
    none: TextDecoration.None,
    underline: TextDecoration.Underline,
    overline: TextDecoration.Overline,
    lineThrough: TextDecoration.LineThrough
  };

  // 文本转换
  static readonly textTransform = {
    none: none,
    uppercase: 'uppercase',
    lowercase: 'lowercase',
    capitalize: 'capitalize'
  };

  // 预定义文本样式
  static readonly styles = {
    // 标题样式
    h1: {
      fontSize: this.fontSize['3xl'],
      fontWeight: this.fontWeight.bold,
      lineHeight: this.lineHeight.tight,
      letterSpacing: this.letterSpacing.tight,
      fontFamily: this.fontFamily.sans
    },
    h2: {
      fontSize: this.fontSize['2xl'],
      fontWeight: this.fontWeight.bold,
      lineHeight: this.lineHeight.tight,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },
    h3: {
      fontSize: this.fontSize.xl,
      fontWeight: this.fontWeight.semibold,
      lineHeight: this.lineHeight.snug,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },
    h4: {
      fontSize: this.fontSize.lg,
      fontWeight: this.fontWeight.semibold,
      lineHeight: this.lineHeight.snug,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },
    h5: {
      fontSize: this.fontSize.base,
      fontWeight: this.fontWeight.medium,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },
    h6: {
      fontSize: this.fontSize.sm,
      fontWeight: this.fontWeight.medium,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },

    // 正文样式
    'body-lg': {
      fontSize: this.fontSize.lg,
      fontWeight: this.fontWeight.normal,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },
    'body-md': {
      fontSize: this.fontSize.base,
      fontWeight: this.fontWeight.normal,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },
    'body-sm': {
      fontSize: this.fontSize.sm,
      fontWeight: this.fontWeight.normal,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },
    'body-xs': {
      fontSize: this.fontSize.xs,
      fontWeight: this.fontWeight.normal,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },

    // 辅助文字样式
    caption: {
      fontSize: this.fontSize.xs,
      fontWeight: this.fontWeight.normal,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },
    'caption-sm': {
      fontSize: 10,
      fontWeight: this.fontWeight.normal,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },

    // 按钮文字样式
    'button-lg': {
      fontSize: this.fontSize.lg,
      fontWeight: this.fontWeight.semibold,
      lineHeight: this.lineHeight.none,
      letterSpacing: this.letterSpacing.wide,
      fontFamily: this.fontFamily.sans
    },
    'button-md': {
      fontSize: this.fontSize.base,
      fontWeight: this.fontWeight.semibold,
      lineHeight: this.lineHeight.none,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },
    'button-sm': {
      fontSize: this.fontSize.sm,
      fontWeight: this.fontWeight.semibold,
      lineHeight: this.lineHeight.none,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },

    // 标签样式
    label: {
      fontSize: this.fontSize.sm,
      fontWeight: this.fontWeight.medium,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },

    // 输入框样式
    input: {
      fontSize: this.fontSize.base,
      fontWeight: this.fontWeight.normal,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    },

    // 链接样式
    link: {
      fontSize: this.fontSize.base,
      fontWeight: this.fontWeight.medium,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans,
      textDecoration: this.textDecoration.underline
    },

    // 代码样式
    code: {
      fontSize: this.fontSize.sm,
      fontWeight: this.fontWeight.normal,
      lineHeight: this.lineHeight.normal,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.mono
    },

    // 引用样式
    blockquote: {
      fontSize: this.fontSize.lg,
      fontWeight: this.fontWeight.normal,
      lineHeight: this.lineHeight.relaxed,
      letterSpacing: this.letterSpacing.normal,
      fontFamily: this.fontFamily.sans
    }
  };

  // 响应式字体大小
  static readonly responsive = {
    xs: {
      mobile: this.fontSize.xs,
      tablet: this.fontSize.sm,
      desktop: this.fontSize.sm
    },
    sm: {
      mobile: this.fontSize.sm,
      tablet: this.fontSize.base,
      desktop: this.fontSize.base
    },
    base: {
      mobile: this.fontSize.base,
      tablet: this.fontSize.lg,
      desktop: this.fontSize.lg
    },
    lg: {
      mobile: this.fontSize.lg,
      tablet: this.fontSize.xl,
      desktop: this.fontSize.xl
    },
    xl: {
      mobile: this.fontSize.xl,
      tablet: this.fontSize['2xl'],
      desktop: this.fontSize['2xl']
    },
    '2xl': {
      mobile: this.fontSize['2xl'],
      tablet: this.fontSize['3xl'],
      desktop: this.fontSize['3xl']
    },
    '3xl': {
      mobile: this.fontSize['3xl'],
      tablet: this.fontSize['4xl'],
      desktop: this.fontSize['4xl']
    }
  };

  // 工具函数
  static getFontSize(size: string | number): number {
    if (typeof size === 'number') {
      return size;
    }
    return this.fontSize[size as keyof typeof this.fontSize] || this.fontSize.base;
  }

  static getFontWeight(weight: string | number): number {
    if (typeof weight === 'number') {
      return weight;
    }
    return this.fontWeight[weight as keyof typeof this.fontWeight] || this.fontWeight.normal;
  }

  static getLineHeight(height: string | number): number {
    if (typeof height === 'number') {
      return height;
    }
    return this.lineHeight[height as keyof typeof this.lineHeight] || this.lineHeight.normal;
  }

  static getFontFamily(family: string): string {
    return this.fontFamily[family as keyof typeof this.fontFamily] || this.fontFamily.sans;
  }

  static getLetterSpacing(spacing: string | number): number {
    if (typeof spacing === 'number') {
      return spacing;
    }
    return this.letterSpacing[spacing as keyof typeof this.letterSpacing] || this.letterSpacing.normal;
  }

  }