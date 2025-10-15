/**
 * 间距设计令牌
 * 基于Figma设计系统定义的间距规范
 */

export class SpacingTokens {
  // 基础间距单位 (4px)
  static readonly base = 4;

  // 间距比例系统 (基于4px网格)
  static readonly scale = {
    0: 0,      // 0px
    px: 1,     // 1px
    0.5: 2,    // 2px
    1: 4,      // 4px   (1 * base)
    1.5: 6,    // 6px   (1.5 * base)
    2: 8,      // 8px   (2 * base)
    2.5: 10,   // 10px  (2.5 * base)
    3: 12,     // 12px  (3 * base)
    3.5: 14,   // 14px  (3.5 * base)
    4: 16,     // 16px  (4 * base)
    5: 20,     // 20px  (5 * base)
    6: 24,     // 24px  (6 * base)
    7: 28,     // 28px  (7 * base)
    8: 32,     // 32px  (8 * base)
    9: 36,     // 36px  (9 * base)
    10: 40,    // 40px  (10 * base)
    11: 44,    // 44px  (11 * base)
    12: 48,    // 48px  (12 * base)
    14: 56,    // 56px  (14 * base)
    16: 64,    // 64px  (16 * base)
    20: 80,    // 80px  (20 * base)
    24: 96,    // 96px  (24 * base)
    28: 112,   // 112px (28 * base)
    32: 128,   // 128px (32 * base)
    36: 144,   // 144px (36 * base)
    40: 160,   // 160px (40 * base)
    44: 176,   // 176px (44 * base)
    48: 192,   // 192px (48 * base)
    52: 208,   // 208px (52 * base)
    56: 224,   // 224px (56 * base)
    60: 240,   // 240px (60 * base)
    64: 256,   // 256px (64 * base)
    72: 288,   // 288px (72 * base)
    80: 320,   // 320px (80 * base)
    96: 384    // 384px (96 * base)
  };

  // 语义化间距
  static readonly semantic = {
    // 基础间距
    none: this.scale[0],      // 0px   - 无间距
    px: this.scale.px,        // 1px   - 1像素间距
    xs: this.scale[1],        // 4px   - 极小间距
    sm: this.scale[2],        // 8px   - 小间距
    md: this.scale[4],        // 16px  - 中等间距
    lg: this.scale[6],        // 24px  - 大间距
    xl: this.scale[8],        // 32px  - 超大间距
    '2xl': this.scale[12],    // 48px  - 2倍超大间距
    '3xl': this.scale[16],    // 64px  - 3倍超大间距
    '4xl': this.scale[20],    // 80px  - 4倍超大间距
    '5xl': this.scale[24],    // 96px  - 5倍超大间距
    '6xl': this.scale[32],    // 128px - 6倍超大间距
    '7xl': this.scale[40],    // 160px - 7倍超大间距
    '8xl': this.scale[48],    // 192px - 8倍超大间距

    // 特殊语义间距
    'icon-sm': this.scale[3],     // 12px  - 小图标间距
    'icon-md': this.scale[4],     // 16px  - 中图标间距
    'icon-lg': this.scale[6],     // 24px  - 大图标间距
    'button-x': this.scale[3],    // 12px  - 按钮横向间距
    'button-y': this.scale[2],    // 8px   - 按钮纵向间距
    'card-x': this.scale[6],      // 24px  - 卡片横向间距
    'card-y': this.scale[6],      // 24px  - 卡片纵向间距
    'section-x': this.scale[8],   // 32px  - 区块横向间距
    'section-y': this.scale[12],  // 48px  - 区块纵向间距
    'container-x': this.scale[6], // 24px  - 容器横向间距
    'container-y': this.scale[8], // 32px  - 容器纵向间距
    'page-x': this.scale[6],      // 24px  - 页面横向间距
    'page-y': this.scale[8],      // 32px  - 页面纵向间距
    'header-y': this.scale[8],    // 32px  - 头部纵向间距
    'footer-y': this.scale[12]    // 48px  - 底部纵向间距
  };

  // 组件间距
  static readonly component = {
    // 内边距 (Padding)
    padding: {
      none: this.scale[0],      // 0px
      xs: this.scale[1],        // 4px
      sm: this.scale[2],        // 8px
      md: this.scale[4],        // 16px
      lg: this.scale[6],        // 24px
      xl: this.scale[8],        // 32px
      '2xl': this.scale[12],    // 48px
      '3xl': this.scale[16],    // 64px
      '4xl': this.scale[20],    // 80px
      '5xl': this.scale[24]     // 96px
    },

    // 外边距 (Margin)
    margin: {
      none: this.scale[0],      // 0px
      xs: this.scale[1],        // 4px
      sm: this.scale[2],        // 8px
      md: this.scale[4],        // 16px
      lg: this.scale[6],        // 24px
      xl: this.scale[8],        // 32px
      '2xl': this.scale[12],    // 48px
      '3xl': this.scale[16],    // 64px
      '4xl': this.scale[20],    // 80px
      '5xl': this.scale[24]     // 96px
    },

    // 间隙 (Gap)
    gap: {
      none: this.scale[0],      // 0px
      xs: this.scale[1],        // 4px
      sm: this.scale[2],        // 8px
      md: this.scale[4],        // 16px
      lg: this.scale[6],        // 24px
      xl: this.scale[8],        // 32px
      '2xl': this.scale[12],    // 48px
      '3xl': this.scale[16],    // 64px
      '4xl': this.scale[20],    // 80px
      '5xl': this.scale[24]     // 96px
    }
  };

  // 布局间距
  static readonly layout = {
    // 栅格系统
    grid: {
      gutter: this.scale[4],        // 16px  - 栅格间距
      margin: this.scale[6],        // 24px  - 栅格边距
      container: 1200,              // 1200px - 最大容器宽度
      'container-sm': 640,          // 640px  - 小容器宽度
      'container-md': 768,          // 768px  - 中容器宽度
      'container-lg': 1024,         // 1024px - 大容器宽度
      'container-xl': 1280          // 1280px - 超大容器宽度
    },

    // 导航间距
    navigation: {
      header: this.scale[16],       // 64px  - 头部高度
      sidebar: this.scale[48],      // 192px - 侧边栏宽度
      tab: this.scale[12],          // 48px  - 标签页高度
      breadcrumb: this.scale[6],    // 24px  - 面包屑间距
      pagination: this.scale[8]     // 32px  - 分页间距
    },

    // 表单间距
    form: {
      field: this.scale[6],         // 24px  - 表单字段间距
      group: this.scale[8],         // 32px  - 表单组间距
      section: this.scale[12],      // 48px  - 表单区块间距
      button: this.scale[4],        // 16px  - 按钮间距
      input: this.scale[3]          // 12px  - 输入框内边距
    },

    // 列表间距
    list: {
      item: this.scale[3],          // 12px  - 列表项间距
      group: this.scale[8],         // 32px  - 列表组间距
      section: this.scale[12],      // 48px  - 列表区块间距
      card: this.scale[4]           // 16px  - 卡片间距
    },

    // 模态框间距
    modal: {
      overlay: this.scale[4],       // 16px  - 模态框边距
      content: this.scale[8],       // 32px  - 模态框内容间距
      header: this.scale[6],        // 24px  - 模态框头部间距
      body: this.scale[8],          // 32px  - 模态框主体间距
      footer: this.scale[6],        // 24px  - 模态框底部间距
      button: this.scale[3]         // 12px  - 模态框按钮间距
    }
  };

  // 响应式间距
  static readonly responsive = {
    mobile: {
      xs: this.scale[1],        // 4px
      sm: this.scale[2],        // 8px
      md: this.scale[3],        // 12px
      lg: this.scale[4],        // 16px
      xl: this.scale[6],        // 24px
      '2xl': this.scale[8]      // 32px
    },
    tablet: {
      xs: this.scale[2],        // 8px
      sm: this.scale[3],        // 12px
      md: this.scale[4],        // 16px
      lg: this.scale[6],        // 24px
      xl: this.scale[8],        // 32px
      '2xl': this.scale[12]     // 48px
    },
    desktop: {
      xs: this.scale[2],        // 8px
      sm: this.scale[4],        // 16px
      md: this.scale[6],        // 24px
      lg: this.scale[8],        // 32px
      xl: this.scale[12],       // 48px
      '2xl': this.scale[16]     // 64px
    }
  };

  // 工具函数
  static getSpacing(value: string | number): number {
    if (typeof value === 'number') {
      return value;
    }

    // 检查语义化间距
    if (this.semantic[value as keyof typeof this.semantic]) {
      return this.semantic[value as keyof typeof this.semantic];
    }

    // 检查组件间距
    if (this.component.padding[value as keyof typeof this.component.padding]) {
      return this.component.padding[value as keyof typeof this.component.padding];
    }

    // 检查比例间距
    if (this.scale[value as keyof typeof this.scale]) {
      return this.scale[value as keyof typeof this.scale];
    }

    return this.scale[4]; // 默认16px
  }

  static getPadding(value: string | number): number {
    if (typeof value === 'number') {
      return value;
    }
    return this.component.padding[value as keyof typeof this.component.padding] || this.getSpacing(value);
  }

  static getMargin(value: string | number): number {
    if (typeof value === 'number') {
      return value;
    }
    return this.component.margin[value as keyof typeof this.component.margin] || this.getSpacing(value);
  }

  static getGap(value: string | number): number {
    if (typeof value === 'number') {
      return value;
    }
    return this.component.gap[value as keyof typeof this.component.gap] || this.getSpacing(value);
  }

  // 创建边距对象
  static createMargin(all?: string | number, top?: string | number, right?: string | number, bottom?: string | number, left?: string | number): EdgeInsets {
    const marginAll = all !== undefined ? this.getMargin(all) : 0;
    const marginTop = top !== undefined ? this.getMargin(top) : marginAll;
    const marginRight = right !== undefined ? this.getMargin(right) : marginAll;
    const marginBottom = bottom !== undefined ? this.getMargin(bottom) : marginAll;
    const marginLeft = left !== undefined ? this.getMargin(left) : marginAll;

    return {
      top: marginTop,
      right: marginRight,
      bottom: marginBottom,
      left: marginLeft
    };
  }

  // 创建内边距对象
  static createPadding(all?: string | number, top?: string | number, right?: string | number, bottom?: string | number, left?: string | number): EdgeInsets {
    const paddingAll = all !== undefined ? this.getPadding(all) : 0;
    const paddingTop = top !== undefined ? this.getPadding(top) : paddingAll;
    const paddingRight = right !== undefined ? this.getPadding(right) : paddingAll;
    const paddingBottom = bottom !== undefined ? this.getPadding(bottom) : paddingAll;
    const paddingLeft = left !== undefined ? this.getPadding(left) : paddingAll;

    return {
      top: paddingTop,
      right: paddingRight,
      bottom: paddingBottom,
      left: paddingLeft
    };
  }

  // 响应式间距获取
  static getResponsiveSpacing(breakpoint: 'mobile' | 'tablet' | 'desktop', value: string): number {
    return this.responsive[breakpoint][value as keyof typeof this.responsive.mobile] || this.getSpacing(value);
  }
}