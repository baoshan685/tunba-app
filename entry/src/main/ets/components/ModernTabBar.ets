/**
 * 现代化底部导航栏组件
 * 基于新图标系统的重构版本
 * 提供更优雅的视觉效果和交互体验
 */

import { ModernColors, ModernRadius, ModernShadows, ModernSpacing } from '../common/ModernDesignSystem';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "./CompatibleIcon";
import { navigationManager, TabChangeData } from '../common/NavigationManager';
import { eventBus } from '../common/EventBus';

interface ModernTabItem {
  icon: string; // 使用新图标系统名称
  activeIcon?: string; // 激活状态图标（可选）
  label: string;
  route: string;
  emojiIcon?: string;  // 表情符号图标（可选）
  emojiActiveIcon?: string;  // 激活状态表情符号（可选）
  badge?: number; // 徽章数字
  disabled?: boolean; // 是否禁用
}

@Component
export struct ModernTabBar {
  @State private currentIndex: number = 0;
  @State private clickedIndex: number = -1;
  @State private tabItems: ModernTabItem[] = [];

  aboutToAppear() {
    // 初始化Tab数据
    this.initializeTabItems();

    // 从全局导航管理器获取当前状态
    this.currentIndex = navigationManager.getCurrentIndex();

    // 监听全局状态变更事件
    eventBus.on('tabIndexChanged', this.handleTabChange);

    // 强制更新路由状态
    navigationManager.updateCurrentIndexFromRoute();
  }

  aboutToDisappear() {
    // 移除事件监听器
    eventBus.off('tabIndexChanged', this.handleTabChange);
  }

  private handleTabChange = (data?: Object): void => {
    if (data) {
      const tabData = data as TabChangeData;
      if (typeof tabData.index === 'number') {
        this.currentIndex = tabData.index;
        console.log('ModernTabBar: 接收到Tab索引变更事件:', tabData.index);
      }
    }
  }

  /**
   * 初始化Tab数据
   */
  private initializeTabItems() {
    this.tabItems = [
      {
        icon: ModernModernIconConstants.TAB_HOME,
        activeIcon: ModernModernIconConstants.TAB_HOME_ACTIVE,
        label: '首页',
        route: 'pages/Index',
        emojiIcon: '🏠',
        emojiActiveIcon: '🏡'
      },
      {
        icon: ModernModernIconConstants.TAB_LIST,
        activeIcon: ModernModernIconConstants.TAB_LIST_ACTIVE,
        label: '物品',
        route: 'pages/ItemList',
        emojiIcon: '📋',
        emojiActiveIcon: '📝'
      },
      {
        icon: ModernModernIconConstants.TAB_ADD,
        activeIcon: ModernModernIconConstants.TAB_ADD_ACTIVE,
        label: '添加',
        route: 'pages/AddItem',
        emojiIcon: '➕',
        emojiActiveIcon: '✨'
      },
      {
        icon: ModernModernIconConstants.TAB_CHART,
        activeIcon: ModernModernIconConstants.TAB_CHART_ACTIVE,
        label: '统计',
        route: 'pages/Statistics',
        emojiIcon: '📊',
        emojiActiveIcon: '📈'
      },
      {
        icon: ModernModernIconConstants.TAB_PROFILE,
        activeIcon: ModernModernIconConstants.TAB_PROFILE_ACTIVE,
        label: '我的',
        route: 'pages/Profile',
        emojiIcon: '👤',
        emojiActiveIcon: '😊'
      }
    ];
  }

  build() {
    Row() {
      ForEach(this.tabItems, (item: ModernTabItem, index: number) => {
        this.TabItem(item, index);
      });
    }
    .width('100%')
    .height(70) // 增加高度以容纳更优雅的设计
    .backgroundColor(ModernColors.SURFACE_PRIMARY)
    .borderRadius({
      topLeft: ModernRadius.XL,
      topRight: ModernRadius.XL
    })
    .shadow(ModernShadows.MEDIUM)
    .justifyContent(FlexAlign.SpaceAround)
    .alignItems(VerticalAlign.Bottom)
    .padding({ bottom: ModernSpacing.SM, top: ModernSpacing.XS });
  }

  @Builder TabItem(item: ModernTabItem, index: number) {
    Column() {
      Stack() {
        // 活跃状态背景
        if (this.currentIndex === index) {
          this.ActiveBackground();
        }

        // 图标内容
        this.IconContent(item, index);

        // 徽章显示
        if (item.badge && item.badge > 0) {
          this.Badge(item.badge);
        }
      }
      .width(50)
      .height(50)
      .alignContent(Alignment.Center)
      .scale({
        x: this.clickedIndex === index ? 0.9 : 1,
        y: this.clickedIndex === index ? 0.9 : 1
      })
      .animation({
        duration: 200,
        curve: Curve.EaseInOut
      });

      // 标签文字
      Text(item.label)
        .fontSize(10)
        .fontColor(this.getLabelColor(item, index))
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .opacity(this.getOpacity(item, index))
        .animation({
          duration: 200,
          curve: Curve.EaseInOut
        });
    }
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      if (!item.disabled) {
        this.navigateToPage(index);
      }
    });
  }

  @Builder ActiveBackground() {
    Circle()
      .width(45)
      .height(45)
      .fill(ModernColors.BRAND_PRIMARY + '15')
      .stroke(ModernColors.BRAND_PRIMARY + '30')
      .strokeWidth(1)
      .opacity(0.8);
  }

  @Builder IconContent(item: ModernTabItem, index: number) {
    // 优先使用表情符号图标（如果存在）
    if (item.emojiIcon && item.emojiActiveIcon) {
      Text(this.currentIndex === index ? item.emojiActiveIcon : item.emojiIcon)
        .fontSize(this.currentIndex === index ? 26 : 22)
        .fontColor(this.getIconColor(item, index));
    } else {
      CompatibleIcon({
        name: this.currentIndex === index ?
          (item.activeIcon || item.icon) :
          item.icon,
        size: this.currentIndex === index ? IconSize.XL : IconSize.LG,
        color: this.getIconColor(item, index),
        opacity: this.getOpacity(item, index)
      });
    }
  }

  @Builder Badge(count: number) {
    if (count > 0) {
      Stack() {
        Circle()
          .width(16)
          .height(16)
          .fill(ModernColors.DANGER);

        Text(count > 99 ? '99+' : count.toString())
          .fontSize(10)
          .fontColor(ModernColors.TEXT_WHITE)
          .fontWeight(FontWeight.Bold);
      }
      .position({ x: 15, y: -2 })
      .zIndex(1);
    }
  }

  /**
   * 获取图标颜色
   */
  private getIconColor(item: ModernTabItem, index: number): string {
    if (item.disabled) {
      return ModernColors.TEXT_TERTIARY;
    }

    if (this.currentIndex === index) {
      return ModernColors.BRAND_PRIMARY;
    }

    return ModernColors.TEXT_SECONDARY;
  }

  /**
   * 获取标签颜色
   */
  private getLabelColor(item: ModernTabItem, index: number): string {
    if (item.disabled) {
      return ModernColors.TEXT_TERTIARY;
    }

    if (this.currentIndex === index) {
      return ModernColors.BRAND_PRIMARY;
    }

    return ModernColors.TEXT_SECONDARY;
  }

  /**
   * 获取透明度
   */
  private getOpacity(item: ModernTabItem, index: number): number {
    if (item.disabled) {
      return 0.4;
    }

    return this.clickedIndex === index ? 0.7 : 1;
  }

  /**
   * 导航到指定页面
   */
  private async navigateToPage(index: number) {
    const targetTab = this.tabItems[index];

    console.log('ModernTabBar点击:', targetTab.label, '索引:', index);

    // 添加点击动画效果
    this.clickedIndex = index;

    // 使用Promise替代setTimeout
    Promise.resolve().then(() => {
      this.clickedIndex = -1;
    });

    // 使用全局导航管理器进行导航
    const success = await navigationManager.navigateToTab(index);

    if (!success) {
      console.error('ModernTabBar导航失败:', targetTab.label);
      // 可以在这里显示错误提示
    }
  }

  /**
   * 更新徽章数量
   */
  public updateBadge(index: number, count: number) {
    if (index >= 0 && index < this.tabItems.length) {
      this.tabItems[index].badge = count;
    }
  }

  /**
   * 获取当前选中的索引
   */
  public getCurrentIndex(): number {
    return this.currentIndex;
  }

  /**
   * 设置当前选中的索引
   */
  public setCurrentIndex(index: number) {
    if (index >= 0 && index < this.tabItems.length) {
      this.currentIndex = index;
    }
  }

  /**
   * 禁用/启用指定Tab
   */
  public setTabEnabled(index: number, enabled: boolean) {
    if (index >= 0 && index < this.tabItems.length) {
      this.tabItems[index].disabled = !enabled;
    }
  }
}

/**
 * 现代化浮动操作按钮组件
 * 用于快速添加物品等操作
 */
@Component
export struct ModernFloatingActionButton {
  @Prop icon: string = 'plus';
  @Prop size: number = 56;
  @Prop backgroundColor: string = ModernColors.BRAND_PRIMARY;
  @Prop iconColor: string = ModernColors.TEXT_WHITE;
  @Prop showShadow: boolean = true;
  @Prop position: 'bottom-right' | 'bottom-left' | 'bottom-center' = 'bottom-right';

  private onClick?: () => void;

  build() {
    Button() {
      CompatibleIcon({
        name: this.icon,
        size: IconSize.XL,
        color: this.iconColor
      });
    }
    .width(this.size)
    .height(this.size)
    .backgroundColor(this.backgroundColor)
    .borderRadius(this.size / 2)
    .shadow(this.showShadow ? ModernShadows.STRONG : 'none')
    .position(this.getPosition())
    .margin({ bottom: 80, right: 16, left: 16 })
    .onClick(() => {
      if (this.onClick) {
        this.onClick();
      }
    })
    .gesture(
      TapGesture()
        .onAction(() => {
          if (this.onClick) {
            this.onClick();
          }
        })
    )
    .animation({
      duration: 200,
      curve: Curve.EaseInOut
    });
  }

  /**
   * 获取按钮位置
   */
  private getPosition(): { x?: number, y?: number } {
    switch (this.position) {
      case 'bottom-right':
        return { x: '100%', y: '100%' };
      case 'bottom-left':
        return { x: 0, y: '100%' };
      case 'bottom-center':
        return { x: '50%', y: '100%' };
      default:
        return { x: '100%', y: '100%' };
    }
  }

  /**
   * 设置点击事件
   */
  onClick(callback: () => void): ModernFloatingActionButton {
    this.onClick = callback;
    return this;
  }
}