import { AppIconConstants } from '../common/AppIconConstants';
import { AppColors, AppSpacing, AppRadius, AppFontSize, AppShadow } from '../common/AppDesignSystem';
import { navigationManager, TabChangeData } from '../common/NavigationManager';
import { eventBus } from '../common/EventBus';

interface TabItem {
  icon: Resource;
  activeIcon: Resource;
  label: string;
  route: string;
}

@Component
export struct TabBar {
  @State private currentIndex: number = 0;
  @State private clickedIndex: number = -1;

  aboutToAppear() {
    this.currentIndex = navigationManager.getCurrentIndex();
    eventBus.on('tabIndexChanged', this.handleTabChange);
    navigationManager.updateCurrentIndexFromRoute();
  }

  aboutToDisappear() {
    eventBus.off('tabIndexChanged', this.handleTabChange);
  }

  private handleTabChange = (data?: Object): void => {
    if (data) {
      const tabData = data as TabChangeData;
      if (typeof tabData.index === 'number') {
        this.currentIndex = tabData.index;
      }
    }
  }

  build() {
    Row() {
      ForEach(this.getTabItems(), (item: TabItem, index: number) => {
        Column() {
          // 图标容器
          Stack() {
            // 活跃状态背景圆
            if (this.currentIndex === index) {
              Circle()
                .width(48)
                .height(48)
                .fill(AppColors.PRIMARY + '15')
            }

            // 图标
            Image(this.currentIndex === index ? item.activeIcon : item.icon)
              .width(24)
              .height(24)
              .objectFit(ImageFit.Contain)
          }
          .width(48)
          .height(48)
          .alignContent(Alignment.Center)
          .margin({ bottom: 4 })
          .scale({
            x: this.clickedIndex === index ? 0.9 : 1,
            y: this.clickedIndex === index ? 0.9 : 1
          })
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          });

          Text(item.label)
            .fontSize(10)
            .fontColor(this.currentIndex === index ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
            .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
            .maxLines(1)
            .opacity(this.clickedIndex === index ? 0.7 : 1)
            .animation({
              duration: 200,
              curve: Curve.EaseInOut
            });
        }
        .layoutWeight(1)
        .padding({ top: 8, bottom: 12 })
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.navigateToPage(index);
          this.clickedIndex = index;
          Promise.resolve().then(() => {
            this.clickedIndex = -1;
          });
        });
      });
    }
    .width('100%')
    .height(65)
    .backgroundColor(AppColors.BG_PRIMARY)
    .border({
      width: { top: 0.5 },
      color: AppColors.BORDER_LIGHT
    })
    .shadow({
      radius: 12,
      color: AppColors.SHADOW_BASE,
      offsetX: 0,
      offsetY: -2
    })
    .justifyContent(FlexAlign.SpaceAround);
  }

  private async navigateToPage(index: number) {
    const success = await navigationManager.navigateToTab(index);
    if (!success) {
      console.error('TabBar导航失败，索引:', index);
    }
  }

  private getTabItems() {
    const tabs = navigationManager.getTabItems();
    // 使用新的图标资源
    return [
      {
        icon: AppIconConstants.TAB_HOME,
        activeIcon: AppIconConstants.TAB_HOME_ACTIVE,
        label: '首页',
        route: 'pages/Index'
      },
      {
        icon: AppIconConstants.TAB_ITEMS,
        activeIcon: AppIconConstants.TAB_ITEMS_ACTIVE,
        label: '物品',
        route: 'pages/ItemList'
      },
      {
        icon: AppIconConstants.TAB_ADD,
        activeIcon: AppIconConstants.TAB_ADD_ACTIVE,
        label: '添加',
        route: 'pages/AddItem'
      },
      {
        icon: AppIconConstants.TAB_STATS,
        activeIcon: AppIconConstants.TAB_STATS_ACTIVE,
        label: '统计',
        route: 'pages/Statistics'
      },
      {
        icon: AppIconConstants.TAB_PROFILE,
        activeIcon: AppIconConstants.TAB_PROFILE_ACTIVE,
        label: '我的',
        route: 'pages/Profile'
      }
    ];
  }
}
