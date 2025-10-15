# Figma设计系统集成规则文档

## 项目概述

这是一个基于OpenHarmony/HarmonyOS的家庭物品管理应用，使用ArkTS/ETS语言开发。本文档定义了如何将Figma设计系统集成到现有项目中的规则和最佳实践。

## 设计系统结构

### 1. Token Definitions (设计令牌)

#### 位置定义
- **主设计系统**: `entry/src/main/ets/common/ModernDesignSystem.ets`
- **传统样式**: `entry/src/main/ets/common/StyleConstants.ets`
- **主题管理**: `entry/src/main/ets/common/ThemeManager.ets`

#### 令牌格式
```typescript
// ModernDesignSystem.ets - 现代设计系统令牌
export class DesignTokens {
  // 颜色令牌
  static readonly Colors = {
    primary: {
      50: '#f0f9ff',
      100: '#e0f2fe',
      500: '#0ea5e9',
      600: '#0284c7',
      700: '#0369a1'
    },
    semantic: {
      success: '#10b981',
      warning: '#f59e0b',
      error: '#ef4444',
      info: '#3b82f6'
    },
    neutral: {
      50: '#f9fafb',
      100: '#f3f4f6',
      500: '#6b7280',
      900: '#111827'
    }
  };

  // 间距令牌
  static readonly Spacing = {
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
    xxl: 48
  };

  // 字体令牌
  static readonly Typography = {
    fontFamily: {
      sans: 'HarmonyOS Sans',
      mono: 'HarmonyOS Sans SC'
    },
    fontSize: {
      xs: 12,
      sm: 14,
      base: 16,
      lg: 18,
      xl: 20,
      '2xl': 24,
      '3xl': 30
    },
    fontWeight: {
      regular: FontWeight.Normal,
      medium: FontWeight.Medium,
      bold: FontWeight.Bold
    }
  };

  // 圆角令牌
  static readonly BorderRadius = {
    sm: 4,
    md: 8,
    lg: 12,
    xl: 16,
    full: 9999
  };

  // 阴影令牌
  static readonly Shadows = {
    sm: {
      radius: 2,
      color: '#00000010',
      offsetX: 0,
      offsetY: 1
    },
    md: {
      radius: 4,
      color: '#00000015',
      offsetX: 0,
      offsetY: 2
    },
    lg: {
      radius: 8,
      color: '#00000020',
      offsetX: 0,
      offsetY: 4
    }
  };
}
```

### 2. Component Library (组件库)

#### 组件架构
```
entry/src/main/ets/components/
├── UIComponents.ets              # 基础UI组件
├── ModernFormComponents.ets      # 现代表单组件
├── ModernItemCard.ets           # 现代物品卡片
├── ModernStatsCard.ets          # 现代统计卡片
├── ItemCard.ets                 # 传统物品卡片
├── StatsCard.ets                # 传统统计卡片
├── IconButton.ets               # 图标按钮
├── PageHeader.ets               # 页面头部
├── TabBar.ets                   # 底部导航栏
└── FilterBar.ets                # 筛选栏
```

#### 组件设计模式
```typescript
// 现代组件基础结构
@Component
export struct ModernCard {
  @Prop content: string;
  @Prop variant: 'elevated' | 'outlined' | 'filled' = 'elevated';
  @State isHovered: boolean = false;

  build() {
    Column() {
      // 内容区域
    }
    .borderRadius(DesignTokens.BorderRadius.md)
    .backgroundColor(this.getBackgroundColor())
    .shadow(this.getShadow())
    .onClick(() => {
      // 交互处理
    })
  }

  private getBackgroundColor() {
    switch (this.variant) {
      case 'elevated': return DesignTokens.Colors.neutral[50];
      case 'outlined': return Color.Transparent;
      case 'filled': return DesignTokens.Colors.primary[50];
    }
  }

  private getShadow() {
    return this.variant === 'elevated' ? DesignTokens.Shadows.md : undefined;
  }
}
```

### 3. Frameworks & Libraries (框架与库)

#### UI框架
- **核心框架**: OpenHarmony ArkTS
- **UI组件**: 自定义组件库
- **状态管理**: Observed装饰器 + @State
- **导航**: Navigation路由系统

#### 样式系统
- **主要方法**: 链式样式API
- **主题系统**: ThemeManager + DesignTokens
- **响应式**: breakpoint系统

#### 构建系统
- **构建工具**: hvigorw
- **包管理**: ohpm
- **调试工具**: DevEco Studio

### 4. Asset Management (资源管理)

#### 图片资源
```typescript
// 资源路径结构
resources/
├── base/
│   ├── media/
│   │   ├── icons/           # 图标资源
│   │   ├── images/          # 图片资源
│   │   └── illustrations/   # 插画资源
│   └── element/            # 字符串资源
└── raw/                    # 原始文件
```

#### 资源引用方式
```typescript
// 图标引用
import { IconConstants } from '../common/IconConstants';

// 使用资源
Image($r('app.media.ic_home'))
  .width(24)
  .height(24)

// 使用图标常量
Image(IconConstants.HOME)
  .width(24)
  .height(24)
```

### 5. Icon System (图标系统)

#### 图标定义位置
- **主图标常量**: `entry/src/main/ets/common/IconConstants.ets`
- **图标组件**: `entry/src/main/ets/components/IconComponents.ets`

#### 图标命名规范
```typescript
// IconConstants.ets
export class IconConstants {
  // 导航图标
  static readonly HOME = $r('app.media.ic_home');
  static readonly ITEMS = $r('app.media.ic_items');
  static readonly ADD = $r('app.media.ic_add');
  static readonly STATS = $r('app.media.ic_stats');
  static readonly PROFILE = $r('app.media.ic_profile');

  // 功能图标
  static readonly CAMERA = $r('app.media.ic_camera');
  static readonly SEARCH = $r('app.media.ic_search');
  static readonly FILTER = $r('app.media.ic_filter');
  static readonly SETTINGS = $r('app.media.ic_settings');
}
```

#### 图标使用模式
```typescript
@Component
export struct IconWrapper {
  @Prop icon: Resource;
  @Prop size: number = 24;
  @Prop color?: Resource;

  build() {
    Image(this.icon)
      .width(this.size)
      .height(this.size)
      .fillColor(this.color || DesignTokens.Colors.neutral[600])
  }
}
```

### 6. Styling Approach (样式方法)

#### 样式架构
- **设计系统**: ModernDesignSystem.ets
- **样式常量**: StyleConstants.ets
- **主题管理**: ThemeManager.ets

#### 样式应用模式
```typescript
// 链式样式API
Column() {
  Text('标题')
    .fontSize(DesignTokens.Typography.fontSize.xl)
    .fontWeight(DesignTokens.Typography.fontWeight.bold)
    .fontColor(DesignTokens.Colors.neutral[900])
    .margin({ bottom: DesignTokens.Spacing.sm })

  Text('内容')
    .fontSize(DesignTokens.Typography.fontSize.base)
    .fontColor(DesignTokens.Colors.neutral[600])
    .lineHeight(1.5)
}
.padding(DesignTokens.Spacing.md)
.borderRadius(DesignTokens.BorderRadius.lg)
.backgroundColor(DesignTokens.Colors.neutral[50])
```

#### 响应式设计
```typescript
// 响应式断点系统
export class Breakpoints {
  static readonly sm = 600;
  static readonly md = 768;
  static readonly lg = 1024;
  static readonly xl = 1280;
}

// 响应式使用示例
@Component
export struct ResponsiveLayout {
  @State currentWidth: number = 0;

  aboutAppear() {
    this.currentWidth = display.getDefaultDisplaySync().width;
  }

  build() {
    Column() {
      if (this.currentWidth < Breakpoints.md) {
        // 移动端布局
        this.buildMobileLayout()
      } else {
        // 桌面端布局
        this.buildDesktopLayout()
      }
    }
  }
}
```

### 7. Project Structure (项目结构)

#### 整体架构
```
entry/src/main/ets/
├── entryability/              # 应用入口
├── models/                    # 数据模型
├── services/                  # 业务服务
├── pages/                     # 页面组件
├── components/                # 可复用组件
├── utils/                     # 工具函数
├── common/                    # 公共资源
│   ├── ModernDesignSystem.ets # 现代设计系统
│   ├── StyleConstants.ets     # 样式常量
│   ├── ThemeManager.ets       # 主题管理
│   ├── IconConstants.ets      # 图标常量
│   └── NavigationManager.ets  # 导航管理
└── store/                     # 状态管理
```

#### 特性组织模式
```
pages/
├── Index.ets                  # 主页
├── IndexModern.ets           # 现代主页
├── IndexLite.ets             # 简化主页
├── ItemList.ets              # 物品列表
├── ItemListModern.ets        # 现代物品列表
├── AddItem.ets               # 添加物品
├── AddItemModern.ets         # 现代添加物品
├── Statistics.ets            # 统计页面
├── StatisticsModern.ets      # 现代统计页面
├── Login.ets                 # 登录页面
├── LoginModern.ets           # 现代登录页面
└── Profile.ets               # 用户资料
```

## Figma集成规则

### 1. 设计令牌映射

#### 颜色映射
- Figma Primary Colors → DesignTokens.Colors.primary
- Figma Semantic Colors → DesignTokens.Colors.semantic
- Figma Neutral Colors → DesignTokens.Colors.neutral

#### 间距映射
- Figma Spacing Scale → DesignTokens.Spacing
- 保持4px基础网格系统

#### 字体映射
- Figma Typography → DesignTokens.Typography
- 保持字体层级一致性

### 2. 组件转换规则

#### 卡片组件
```typescript
// Figma Card Component → ModernCard Component
@Component
export struct ModernCard {
  @BuilderParam content: () => void;
  @Prop variant: 'elevated' | 'outlined' | 'filled' = 'elevated';
  @Prop padding: number = DesignTokens.Spacing.md;

  build() {
    Column() {
      this.content()
    }
    .padding(this.padding)
    .borderRadius(DesignTokens.BorderRadius.md)
    .backgroundColor(this.getBackgroundColor())
    .shadow(this.getShadow())
  }
}
```

#### 按钮组件
```typescript
// Figma Button Component → ModernButton Component
@Component
export struct ModernButton {
  @Prop text: string;
  @Prop variant: 'primary' | 'secondary' | 'outline' = 'primary';
  @Prop size: 'sm' | 'md' | 'lg' = 'md';
  @Prop disabled: boolean = false;
  @Prop onClick?: () => void;

  build() {
    Button(this.text)
      .fontSize(this.getFontSize())
      .fontColor(this.getFontColor())
      .backgroundColor(this.getBackgroundColor())
      .borderRadius(DesignTokens.BorderRadius.md)
      .padding({
        left: this.getHorizontalPadding(),
        right: this.getHorizontalPadding(),
        top: this.getVerticalPadding(),
        bottom: this.getVerticalPadding()
      })
      .enabled(!this.disabled)
      .onClick(() => {
        this.onClick?.();
      })
  }
}
```

### 3. 布局系统

#### 网格系统
```typescript
export class GridSystem {
  static readonly columns = 12;
  static readonly gutter = DesignTokens.Spacing.md;
  static readonly maxWidth = 1200;

  static getColumnWidth(span: number): number {
    return (this.maxWidth - (this.columns - 1) * this.gutter) / this.columns * span;
  }
}
```

#### Flexbox布局
```typescript
@Component
export struct FlexContainer {
  @Prop direction: FlexDirection = FlexDirection.Row;
  @Prop justify: FlexAlign = FlexAlign.Start;
  @Prop align: ItemAlign = ItemAlign.Start;
  @Prop gap: number = DesignTokens.Spacing.md;
  @BuilderParam content: () => void;

  build() {
    Flex({
      direction: this.direction,
      justifyContent: this.justify,
      alignItems: this.align
    }) {
      this.content()
    }
    .gap(this.gap)
  }
}
```

### 4. 状态管理

#### 主题状态
```typescript
@Observed
export class ThemeState {
  isDarkMode: boolean = false;
  primaryColor: string = DesignTokens.Colors.primary[500];

  toggleTheme() {
    this.isDarkMode = !this.isDarkMode;
  }
}
```

#### 组件状态
```typescript
@Component
export struct StatefulComponent {
  @State isLoading: boolean = false;
  @State hasError: boolean = false;
  @State data: any[] = [];

  async loadData() {
    this.isLoading = true;
    try {
      // 加载数据
      this.data = await ApiService.fetchData();
    } catch (error) {
      this.hasError = true;
    } finally {
      this.isLoading = false;
    }
  }
}
```

## 最佳实践

### 1. 命名规范
- 组件名使用PascalCase：`ModernCard`
- 文件名使用PascalCase：`ModernCard.ets`
- 变量名使用camelCase：`primaryColor`
- 常量使用UPPER_SNAKE_CASE：`PRIMARY_COLOR`

### 2. 代码组织
- 每个组件一个文件
- 使用export导出组件
- 使用import导入依赖
- 保持单一职责原则

### 3. 性能优化
- 使用lazyForEach处理大列表
- 合理使用@State和@Prop
- 避免不必要的重新渲染

### 4. 可访问性
- 提供语义化组件
- 支持屏幕阅读器
- 保持合适的颜色对比度
- 支持键盘导航

### 5. 测试策略
- 单元测试覆盖核心逻辑
- 组件测试验证UI行为
- 集成测试确保功能完整

## 迁移指南

### 从传统组件迁移到现代组件
1. **分析现有组件功能**
2. **映射到现代设计系统**
3. **逐步替换组件实现**
4. **保持向后兼容性**
5. **更新测试用例**

### 示例迁移过程
```typescript
// 传统实现
@Component
export struct OldCard {
  @Prop title: string;
  @Prop content: string;

  build() {
    Column() {
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
      Text(this.content)
        .fontSize(14)
    }
    .padding(16)
    .borderRadius(8)
    .backgroundColor('#ffffff')
  }
}

// 现代实现
@Component
export struct ModernCard {
  @Prop title: string;
  @Prop content: string;
  @Prop variant: 'elevated' | 'outlined' | 'filled' = 'elevated';

  build() {
    Column() {
      Text(this.title)
        .fontSize(DesignTokens.Typography.fontSize.lg)
        .fontWeight(DesignTokens.Typography.fontWeight.bold)
        .fontColor(DesignTokens.Colors.neutral[900])
        .margin({ bottom: DesignTokens.Spacing.sm })

      Text(this.content)
        .fontSize(DesignTokens.Typography.fontSize.base)
        .fontColor(DesignTokens.Colors.neutral[600])
        .lineHeight(1.5)
    }
    .padding(DesignTokens.Spacing.md)
    .borderRadius(DesignTokens.BorderRadius.md)
    .backgroundColor(this.getBackgroundColor())
    .shadow(this.getShadow())
  }
}
```

## 总结

本设计系统规则文档为将Figma设计集成到OpenHarmony/HarmonyOS应用提供了完整的指导框架。通过遵循这些规则，可以确保设计的一致性、代码的可维护性和开发效率。