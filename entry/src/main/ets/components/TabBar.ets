import { AppIconConstants } from '../common/AppIconConstants';
import { AppColors, AppSpacing } from '../common/AppDesignSystem';
import { navigationManager, TabChangeData } from '../common/NavigationManager';
import { eventBus } from '../common/EventBus';

interface TabItem {
  icon: Resource;
  activeIcon: Resource;
  label: string;
  route: string;
  id: string;
}

@Component
export struct TabBar {
  @State private currentIndex: number = 0;
  @State private clickedIndex: number = -1;

  aboutToAppear() {
    console.log('TabBar: aboutToAppear - 组件即将渲染');
    this.currentIndex = navigationManager.getCurrentIndex();
    console.log('TabBar: 当前索引 =', this.currentIndex);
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
          Image(this.currentIndex === index ? item.activeIcon : item.icon)
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain)
            .margin({ bottom: 4 })
            .scale({
              x: this.clickedIndex === index ? 0.9 : 1,
              y: this.clickedIndex === index ? 0.9 : 1
            })
            .animation({
              duration: 150,
              curve: Curve.EaseInOut
            });

          Text(item.label)
            .fontSize(10)
            .fontColor(this.currentIndex === index ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
            .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
            .maxLines(1);
        }
        .layoutWeight(1)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          console.log('TabBar: onClick 被触发，索引:', index);
          this.navigateToPage(index);
          this.clickedIndex = index;
          setTimeout(() => {
            this.clickedIndex = -1;
          }, 150);
        });
      }, (item: TabItem, index: number) => item.id);
    }
    .width('100%')
    .height(68)
    .padding({ top: 8, bottom: 8 })
    .backgroundColor(AppColors.BG_PRIMARY)
    .border({
      width: { top: 0.5 },
      color: AppColors.BORDER_LIGHT
    })
    .justifyContent(FlexAlign.SpaceEvenly);
  }

  private async navigateToPage(index: number) {
    console.log('TabBar: 点击Tab按钮，索引:', index, '当前索引:', this.currentIndex);
    const success = await navigationManager.navigateToTab(index);
    if (!success) {
      console.error('TabBar导航失败，索引:', index);
    } else {
      console.log('TabBar导航成功，索引:', index);
    }
  }

  private getTabItems(): TabItem[] {
    return [
      {
        id: 'home',
        icon: AppIconConstants.TAB_HOME,
        activeIcon: AppIconConstants.TAB_HOME_ACTIVE,
        label: '首页',
        route: 'pages/Index'
      },
      {
        id: 'items',
        icon: AppIconConstants.TAB_ITEMS,
        activeIcon: AppIconConstants.TAB_ITEMS_ACTIVE,
        label: '物品',
        route: 'pages/ItemList'
      },
      {
        id: 'add',
        icon: AppIconConstants.TAB_ADD,
        activeIcon: AppIconConstants.TAB_ADD_ACTIVE,
        label: '添加',
        route: 'pages/AddItem'
      },
      {
        id: 'stats',
        icon: AppIconConstants.TAB_STATS,
        activeIcon: AppIconConstants.TAB_STATS_ACTIVE,
        label: '统计',
        route: 'pages/Statistics'
      },
      {
        id: 'profile',
        icon: AppIconConstants.TAB_PROFILE,
        activeIcon: AppIconConstants.TAB_PROFILE_ACTIVE,
        label: '我的',
        route: 'pages/Profile'
      }
    ];
  }
}
