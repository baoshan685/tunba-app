import router from '@ohos.router';
import { StyleConstants } from '../common/StyleConstants';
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
  private tabItems: TabItem[] = [
    {
      icon: $r('app.media.ic_home'),
      activeIcon: $r('app.media.ic_home_active'),
      label: '首页',
      route: 'pages/Index'
    },
    {
      icon: $r('app.media.ic_list'),
      activeIcon: $r('app.media.ic_list_active'),
      label: '物品',
      route: 'pages/ItemList'
    },
    {
      icon: $r('app.media.ic_add_circle'),
      activeIcon: $r('app.media.ic_add_circle_active'),
      label: '添加',
      route: 'pages/AddItem'
    },
    {
      icon: $r('app.media.ic_chart'),
      activeIcon: $r('app.media.ic_chart_active'),
      label: '统计',
      route: 'pages/Statistics'
    },
    {
      icon: $r('app.media.ic_profile'),
      activeIcon: $r('app.media.ic_profile_active'),
      label: '我的',
      route: 'pages/Profile'
    }
  ];

  aboutToAppear() {
    // 根据当前路由设置选中状态
    this.updateCurrentIndex();
  }

  build() {
    Row() {
      ForEach(this.tabItems, (item: TabItem, index: number) => {
        Column() {
          Image(this.currentIndex === index ? item.activeIcon : item.icon)
            .width(24)
            .height(24)
            .margin({ bottom: 4 })
            .scale({
              x: this.clickedIndex === index ? 0.8 : 1,
              y: this.clickedIndex === index ? 0.8 : 1
            })
            .animation({
              duration: 150,
              curve: Curve.EaseInOut
            });

          Text(item.label)
            .fontSize(10)
            .fontColor(this.currentIndex === index ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY)
            .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
            .opacity(this.clickedIndex === index ? 0.7 : 1)
            .animation({
              duration: 150,
              curve: Curve.EaseInOut
            });
        }
        .layoutWeight(1)
        .padding({ top: 8, bottom: 8 })
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.navigateToPage(index, item.route);

          // 添加点击动画效果
          this.clickedIndex = index;
          // 使用Promise替代setTimeout
          Promise.resolve().then(() => {
            this.clickedIndex = -1;
          });
        });
      });
    }
    .width('100%')
    .height(60)
    .backgroundColor(StyleConstants.BACKGROUND_CARD)
    .border({ width: { top: 1 }, color: StyleConstants.GRAY_200 })
    .justifyContent(FlexAlign.SpaceAround);
  }

  private navigateToPage(index: number, route: string) {
    // 如果点击的是首页按钮
    if (index === 0) {
      this.currentIndex = index;
      // 首页始终刷新数据，提供用户反馈
      this.refreshHomePage();
      // 如果不在首页，则跳转到首页
      if (this.currentIndex !== index || !router.getState()?.path?.includes('Index')) {
        router.pushUrl({
          url: route
        }).catch((error: Error) => {
          console.error('导航失败:', error);
        });
      }
      return;
    }

    // 其他Tab的逻辑保持不变
    if (this.currentIndex === index) {
      return; // 已经在当前页面，不需要跳转
    }

    this.currentIndex = index;

    router.pushUrl({
      url: route
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  private refreshHomePage() {
    // 刷新首页数据
    console.log('刷新首页数据');
    eventBus.emit('refreshHome');
  }

  private updateCurrentIndex() {
    // 根据当前路由更新选中状态
    const currentRoute = router.getState()?.path || '';

    this.tabItems.forEach((item, index: number) => {
      if (currentRoute.includes(item.route.split('/').pop() || '')) {
        this.currentIndex = index;
      }
    });
  }
}