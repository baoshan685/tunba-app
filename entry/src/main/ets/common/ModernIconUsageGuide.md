# 现代化图标系统使用指南

## 概述

本项目基于 Lucide Icons 免费图标库构建了现代化的图标系统，提供了统一、高效、美观的图标解决方案。

### 特性
- ✅ **完全免费**：基于 MIT 许可证的 Lucide Icons
- ✅ **丰富图标**：700+ 精美图标，覆盖各种使用场景
- ✅ **现代化设计**：一致的视觉风格和线条粗细
- ✅ **高性能**：SVG 渲染，支持多种尺寸和颜色
- ✅ **易于使用**：简单的 API 和丰富的组件
- ✅ **主题支持**：支持多种颜色主题和动画效果

## 快速开始

### 1. 导入组件

```typescript
import { ModernIcon, StatusIcon, CategoryIcon, AnimatedIcon } from '../components/ModernIcon';
import { ModernIconConstants } from '../common/ModernIconConstants';
import { IconSize } from '../common/ModernIconSystem';
```

### 2. 基础使用

```typescript
// 基础图标
ModernIcon({
  name: 'home',
  size: IconSize.MD,
  color: ModernColors.BRAND_PRIMARY
});

// 状态图标
StatusIcon({
  status: 'success',
  size: IconSize.LG,
  showText: true,
  text: '操作成功'
});

// 分类图标
CategoryIcon({
  category: '食品',
  size: IconSize.MD,
  showLabel: true,
  withBackground: true
});

// 动画图标
AnimatedIcon({
  name: 'refresh-cw',
  size: IconSize.LG,
  autoRotate: true
});
```

## 组件详解

### ModernIcon 组件

基础的图标组件，支持所有图标类型和自定义样式。

#### 属性

| 属性名 | 类型 | 默认值 | 描述 |
|--------|------|--------|------|
| name | IconName | 'info' | 图标名称 |
| size | IconSize \| number | IconSize.MD | 图标尺寸 |
| color | string | '' | 图标颜色 |
| strokeWidth | number | 2 | 线条粗细 |
| opacity | number | 1 | 透明度 |
| rotate | number | 0 | 旋转角度 |
| clickable | boolean | false | 是否可点击 |
| enabled | boolean | true | 是否启用 |
| onClick | () => void | - | 点击事件 |

#### 示例

```typescript
// 基础用法
ModernIcon({ name: 'search' });

// 自定义样式
ModernIcon({
  name: 'heart',
  size: IconSize.XL,
  color: '#FF6B6B',
  strokeWidth: 3
});

// 带点击事件
ModernIcon({
  name: 'settings',
  clickable: true,
  onClick: () => {
    console.log('设置图标被点击');
  }
});
```

### StatusIcon 组件

专门用于显示状态的图标组件，自动配置颜色和图标。

#### 状态类型

- `success`: 成功状态 (绿色，勾选图标)
- `warning`: 警告状态 (橙色，警告图标)
- `error`: 错误状态 (红色，错误图标)
- `info`: 信息状态 (蓝色，信息图标)
- `loading`: 加载状态 (蓝色，刷新图标)
- `empty`: 空状态 (灰色，收件箱图标)

#### 示例

```typescript
// 基础状态图标
StatusIcon({ status: 'success' });

// 带文本的状态图标
StatusIcon({
  status: 'warning',
  showText: true,
  text: '即将过期'
});

// 自定义状态文本
StatusIcon({
  status: 'error',
  showText: true,
  text: '网络连接失败'
});
```

### CategoryIcon 组件

用于显示物品分类的图标组件，支持背景和标签显示。

#### 支持的分类

系统内置支持多种物品分类：
- 食品类：食品、水果、蔬菜、肉类、饮料、零食
- 日用品类：日用品、清洁用品、纸制品、卫浴用品
- 药品类：药品、药片、药膏、维生素
- 化妆品类：化妆品、护肤品、彩妆、香水
- 其他类别：电子产品、服装、书籍、工具、其他

#### 示例

```typescript
// 基础分类图标
CategoryIcon({ category: '食品' });

// 带背景的分类图标
CategoryIcon({
  category: '药品',
  withBackground: true
});

// 带标签的分类图标
CategoryIcon({
  category: '化妆品',
  showLabel: true,
  labelPosition: 'bottom'
});

// 不同布局方式
CategoryIcon({
  category: '电子产品',
  showLabel: true,
  labelPosition: 'right'
});
```

### AnimatedIcon 组件

支持动画效果的图标组件。

#### 动画类型

- `animateOnClick`: 点击动画效果
- `autoRotate`: 自动旋转动画

#### 示例

```typescript
// 点击动画图标
AnimatedIcon({
  name: 'heart',
  animateOnClick: true,
  onClick: () => console.log('点赞')
});

// 自动旋转图标
AnimatedIcon({
  name: 'refresh-cw',
  autoRotate: true
});

// 组合使用
AnimatedIcon({
  name: 'star',
  size: IconSize.XL,
  color: '#FFD700',
  animateOnClick: true
});
```

## 图标常量

### ModernIconConstants

提供向后兼容的图标常量定义。

#### 主要图标组

```typescript
// 底部导航图标
ModernIconConstants.TAB_HOME        // 'home'
ModernIconConstants.TAB_LIST        // 'menu'
ModernIconConstants.TAB_ADD         // 'plus-circle'
ModernIconConstants.TAB_CHART       // 'bar-chart'
ModernIconConstants.TAB_PROFILE     // 'user'

// 功能图标
ModernIconConstants.ICON_ADD        // 'plus'
ModernIconConstants.ICON_EDIT       // 'edit'
ModernIconConstants.ICON_DELETE     // 'trash'
ModernIconConstants.ICON_SAVE       // 'save'
ModernIconConstants.ICON_SEARCH     // 'search'

// 状态图标
ModernIconConstants.STATUS_SUCCESS  // 'check-circle'
ModernIconConstants.STATUS_WARNING  // 'alert-circle'
ModernIconConstants.STATUS_ERROR    // 'x-circle'
ModernIconConstants.STATUS_INFO     // 'info'
```

#### 工具方法

```typescript
// 根据状态获取图标
const icon = ModernIconConstants.getStatusIcon('success'); // 'check-circle'

// 根据分类获取图标
const icon = ModernIconConstants.getCategoryIcon('食品'); // 'apple'

// 获取图标颜色
const color = ModernIconConstants.getIconColor('primary'); // '#3b82f6'

// 获取图标尺寸
const size = ModernIconConstants.getIconSize('medium'); // IconSize.MD
```

## 图标尺寸系统

### 预定义尺寸

| 尺寸 | 像素值 | 使用场景 |
|------|--------|----------|
| IconSize.XS | 12px | 小按钮、列表项 |
| IconSize.SM | 16px | 表单输入框、小图标 |
| IconSize.MD | 20px | 默认尺寸、按钮图标 |
| IconSize.LG | 24px | 导航栏、重要操作 |
| IconSize.XL | 28px | 底部导航、大按钮 |
| IconSize.XXL | 32px | 卡片标题、特色图标 |
| IconSize.XXXL | 40px | 展示性图标、头像 |

### 尺寸使用建议

```typescript
// 导航栏图标
ModernIcon({ name: 'home', size: IconSize.LG });

// 底部导航图标
ModernIcon({ name: 'home', size: IconSize.XL });

// 按钮图标
ModernIcon({ name: 'plus', size: IconSize.MD });

// 列表项图标
ModernIcon({ name: 'arrow-right', size: IconSize.SM });
```

## 颜色系统

### 主题颜色

```typescript
// 主品牌色
ModernColors.BRAND_PRIMARY     // '#3b82f6'
ModernColors.BRAND_PRIMARY_LIGHT // '#60a5fa'
ModernColors.BRAND_PRIMARY_DARK // '#2563eb'

// 状态色
ModernColors.SUCCESS  // '#22c55e'
ModernColors.WARNING  // '#f97316'
ModernColors.DANGER   // '#f43f5e'
ModernColors.INFO     // '#06b6d4'

// 文本色
ModernColors.TEXT_PRIMARY   // '#1e293b'
ModernColors.TEXT_SECONDARY // '#64748b'
ModernColors.TEXT_TERTIARY  // '#94a3b8'
```

### 颜色使用指南

```typescript
// 主要操作图标
ModernIcon({
  name: 'plus',
  color: ModernColors.BRAND_PRIMARY
});

// 成功状态图标
ModernIcon({
  name: 'check-circle',
  color: ModernColors.SUCCESS
});

// 危险操作图标
ModernIcon({
  name: 'trash',
  color: ModernColors.DANGER
});

// 辅助信息图标
ModernIcon({
  name: 'info',
  color: ModernColors.TEXT_SECONDARY
});
```

## 最佳实践

### 1. 图标选择原则

- **语义化**：选择与功能语义匹配的图标
- **一致性**：相同功能使用相同图标
- **简洁性**：避免使用过于复杂的图标
- **识别性**：选择用户容易识别的图标

### 2. 尺寸使用原则

```typescript
// ✅ 正确使用
ModernIcon({ name: 'search', size: IconSize.MD }); // 搜索按钮
ModernIcon({ name: 'home', size: IconSize.LG });  // 导航栏
ModernIcon({ name: 'arrow-right', size: IconSize.SM }); // 列表项

// ❌ 错误使用
ModernIcon({ name: 'search', size: IconSize.XXXL }); // 过大的搜索图标
ModernIcon({ name: 'home', size: IconSize.XS });    // 过小的导航图标
```

### 3. 颜色使用原则

```typescript
// ✅ 正确使用
ModernIcon({ name: 'check', color: ModernColors.SUCCESS });     // 成功操作
ModernIcon({ name: 'alert-triangle', color: ModernColors.WARNING }); // 警告信息
ModernIcon({ name: 'x-circle', color: ModernColors.DANGER });   // 危险操作

// ❌ 错误使用
ModernIcon({ name: 'check', color: ModernColors.DANGER });       // 语义不符
ModernIcon({ name: 'delete', color: ModernColors.SUCCESS });     // 颜色误导
```

### 4. 性能优化建议

```typescript
// ✅ 推荐做法
// 使用预定义尺寸
ModernIcon({ name: 'home', size: IconSize.MD });

// 使用主题色
ModernIcon({ name: 'plus', color: ModernColors.BRAND_PRIMARY });

// 避免频繁切换图标
@State iconState: 'normal' | 'active' = 'normal';
ModernIcon({ name: iconState === 'active' ? 'heart' : 'heart-outline' });

// ❌ 避免做法
// 动态计算尺寸
ModernIcon({ name: 'home', size: width * 0.05 });

// 过度动画
AnimatedIcon({ name: 'refresh-cw', animateOnClick: true, autoRotate: true });
```

## 迁移指南

### 从旧版 IconConstants 迁移

1. **替换导入**
```typescript
// 旧版
import { IconConstants } from '../common/IconConstants';

// 新版
import { ModernIconConstants } from '../common/ModernIconConstants';
import { ModernIcon } from '../components/ModernIcon';
```

2. **替换图标使用**
```typescript
// 旧版
Image(IconConstants.TAB_HOME)
  .width(24)
  .height(24);

// 新版
ModernIcon({
  name: ModernIconConstants.TAB_HOME,
  size: IconSize.LG
});
```

3. **替换状态图标**
```typescript
// 旧版
Image(IconConstants.STATUS_SUCCESS)
  .width(24)
  .height(24)
  .fillColor('#22c55e');

// 新版
StatusIcon({
  status: 'success',
  size: IconSize.LG
});
```

### 兼容性处理

系统提供了向后兼容的别名：

```typescript
// 仍然可以使用旧的导入方式
import { IconConstants } from '../common/ModernIconConstants';

// 旧的常量仍然可用
const homeIcon = IconConstants.TAB_HOME;
```

## 常见问题

### Q: 如何添加新的图标？

A: 新图标需要添加到 `ModernIconSystem.ets` 文件中的 `IconName` 类型定义和 `IconData` 类中。

### Q: 图标显示不正常怎么办？

A: 检查以下几点：
1. 图标名称是否正确
2. SVG路径是否存在
3. 颜色设置是否正确
4. 尺寸是否合适

### Q: 如何自定义图标的 SVG 路径？

A: 可以在 `IconData` 类中添加自定义路径，或者使用第三方 SVG 转换工具。

### Q: 图标动画影响性能怎么办？

A: 建议限制同时播放动画的图标数量，使用硬件加速，避免过于复杂的动画效果。

## 更新日志

### v2.0.0 (2025-10-11)
- 🎉 基于 Lucide Icons 重构图标系统
- ✨ 新增 ModernIcon、StatusIcon、CategoryIcon、AnimatedIcon 组件
- 🎨 统一的现代化设计风格
- 📱 完整的 HarmonyOS 支持
- 📚 详细的使用文档

### v1.0.0 (历史版本)
- 基础图标系统
- 本地图片资源支持

## 许可证

本图标系统基于 MIT 许可证，可自由使用和修改。

Lucide Icons: https://lucide.dev/
许可证: https://github.com/lucide-icons/lucide/blob/main/LICENSE

## 贡献指南

欢迎提交图标使用反馈和建议：

1. 图标需求反馈
2. 使用问题报告
3. 性能优化建议
4. 新功能建议

---

*最后更新: 2025-10-11*