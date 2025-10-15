import { StyleConstants } from '../common/StyleConstants';
import { ModernIconConstants } from '../common/ModernIconConstants';
import { CompatibleIcon } from "./CompatibleIcon";
import { navigationManager, TabChangeData } from '../common/NavigationManager';
import { eventBus } from '../common/EventBus';

interface TabItem {
  icon: string;
  activeIcon: string;
  label: string;
  route: string;
  emojiIcon?: string;  // 表情符号图标（可选）
  emojiActiveIcon?: string;  // 激活状态表情符号（可选）
}

@Component
export struct TabBar {
  @State private currentIndex: number = 0;
  @State private clickedIndex: number = -1;

  aboutToAppear() {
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
        console.log('TabBar: 接收到Tab索引变更事件:', tabData.index);
      }
    }
  }

  build() {
    Row() {
      ForEach(this.getTabItems(), (item: TabItem, index: number) => {
        Column() {
          // 图标容器，添加动画效果和指示器
          Stack() {
            // 活跃状态背景
            if (this.currentIndex === index) {
              Circle()
                .width(40)
                .height(40)
                .fill(StyleConstants.PRIMARY_COLOR + '15')
                .opacity(0.8);
            }

            // 优先使用表情符号图标（如果存在）
            if (item.emojiIcon && item.emojiActiveIcon) {
              Text(this.currentIndex === index ? item.emojiActiveIcon : item.emojiIcon)
                .fontSize(this.currentIndex === index ? 28 : 24)
                .fontColor(this.currentIndex === index ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY);
            } else {
              CompatibleIcon({ name: this.currentIndex === index ? item.activeIcon : item.icon, iconSize: this.currentIndex === index ? ModernIconConstants.ICON_SIZE_LG : ModernIconConstants.ICON_SIZE_MD,
                iconColor: this.currentIndex === index ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY,
                clickable: false
              });
            }
          }
          .width(48)
          .height(48)
          .alignContent(Alignment.Center)
          .margin({ bottom: StyleConstants.SPACING_XS })
          .scale({
            x: this.clickedIndex === index ? 0.9 : 1,
            y: this.clickedIndex === index ? 0.9 : 1
          })
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          });

          Text(item.label)
            .fontSize(StyleConstants.FONT_SIZE_SMALL)
            .fontColor(this.currentIndex === index ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY)
            .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .opacity(this.clickedIndex === index ? 0.7 : 1)
            .animation({
              duration: 200,
              curve: Curve.EaseInOut
            });
        }
        .layoutWeight(1)
        .padding({ top: 8, bottom: 8 })
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.navigateToPage(index);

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

  private async navigateToPage(index: number) {
    const tabItems = navigationManager.getTabItems();
    const targetTab = tabItems[index];

    console.log('TabBar点击:', targetTab.label, '索引:', index);

    // 使用全局导航管理器进行导航
    const success = await navigationManager.navigateToTab(index);

    if (!success) {
      console.error('TabBar导航失败:', targetTab.label);
      // 可以在这里显示错误提示
    }
  }

  // 移除refreshHomePage方法，现在由NavigationManager处理
  // 移除updateCurrentIndex方法，现在由NavigationManager处理

  // 添加获取TabItems方法
  private getTabItems() {
    return navigationManager.getTabItems();
  }
}