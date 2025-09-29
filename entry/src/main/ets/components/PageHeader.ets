/**
 * 页面头部组件
 * 提供统一的页面标题栏样式和功能
 */

import { StyleConstants } from '../common/StyleConstants';
import { IconConstants } from '../common/IconConstants';
import { IconButton, BackButton, SearchButton, MoreButton } from './IconButton';
import { themeManager } from '../common/ThemeManager';

// 头部动作按钮类型
export interface HeaderAction {
  icon: string | Resource;
  tooltip?: string;
  badge?: string | number;
  onClick: () => void;
}

// 页面头部属性接口
export interface PageHeaderProps {
  title: string;
  subtitle?: string;
  showBack?: boolean;
  showSearch?: boolean;
  actions?: HeaderAction[];
  backgroundColor?: string;
  elevation?: boolean;
  onBack?: () => void;
  onSearch?: () => void;
}

@Component
export struct PageHeader {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop showBack: boolean = false;
  @Prop showSearch: boolean = false;
  @Prop actions: HeaderAction[] = [];
  @Prop backgroundColor: string = StyleConstants.BACKGROUND_CARD;
  @Prop elevation: boolean = true;

  onBack?: () => void;
  onSearch?: () => void;

  build() {
    Column() {
      Row() {
        // 左侧区域
        Row() {
          // 返回按钮
          if (this.showBack) {
            BackButton({
              size: 'medium',
              onClick: () => {
                if (this.onBack) {
                  this.onBack();
                }
              }
            })
            .margin({ right: StyleConstants.SPACING_SM });
          }

          // 标题区域
          Column() {
            Text(this.title)
              .fontSize(StyleConstants.FONT_SIZE_TITLE)
              .fontWeight(FontWeight.Bold)
              .fontColor(StyleConstants.TEXT_PRIMARY)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis });

            if (this.subtitle) {
              Text(this.subtitle)
                .fontSize(StyleConstants.FONT_SIZE_BODY)
                .fontColor(StyleConstants.TEXT_SECONDARY)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 2 });
            }
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1);
        }
        .layoutWeight(1)
        .alignItems(VerticalAlign.Center);

        // 右侧操作区域
        Row() {
          // 搜索按钮
          if (this.showSearch) {
            SearchButton({
              size: 'medium',
              onClick: () => {
                if (this.onSearch) {
                  this.onSearch();
                }
              }
            })
            .margin({ right: StyleConstants.SPACING_SM });
          }

          // 自定义操作按钮
          ForEach(this.actions, (action: HeaderAction, index: number) => {
            IconButton({
              icon: action.icon,
              variant: 'ghost',
              size: 'medium',
              badge: action.badge,
              tooltip: action.tooltip,
              onClick: action.onClick
            })
            .margin({ 
              right: index < this.actions.length - 1 ? StyleConstants.SPACING_SM : 0 
            });
          });
        }
        .alignItems(VerticalAlign.Center);
      }
      .width('100%')
      .height(56)
      .padding({
        left: StyleConstants.SPACING_LG,
        right: StyleConstants.SPACING_LG
      })
      .backgroundColor(this.backgroundColor)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center);

      // 分割线
      if (this.elevation) {
        Divider()
          .strokeWidth(1)
          .color(StyleConstants.BORDER_PRIMARY)
          .opacity(0.5);
      }
    }
    .width('100%')
    .shadow(this.elevation ? {
      radius: StyleConstants.SHADOW_SM.radius,
      color: StyleConstants.SHADOW_SM.color,
      offsetX: StyleConstants.SHADOW_SM.offsetX,
      offsetY: StyleConstants.SHADOW_SM.offsetY
    } : {});
  }
}

// 预定义的常用页面头部
@Component
export struct SimplePageHeader {
  @Prop title: string = '';
  @Prop showBack: boolean = true;

  onBack?: () => void;

  build() {
    PageHeader({
      title: this.title,
      showBack: this.showBack,
      onBack: this.onBack
    });
  }
}

@Component
export struct SearchPageHeader {
  @Prop title: string = '';
  @Prop showBack: boolean = true;

  onBack?: () => void;
  onSearch?: () => void;

  build() {
    PageHeader({
      title: this.title,
      showBack: this.showBack,
      showSearch: true,
      onBack: this.onBack,
      onSearch: this.onSearch
    });
  }
}

@Component
export struct HomePageHeader {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop notificationCount: number = 0;

  onNotification?: () => void;
  onSettings?: () => void;

  build() {
    PageHeader({
      title: this.title,
      subtitle: this.subtitle,
      showSearch: true,
      actions: [
        {
          icon: IconConstants.ICON_NOTIFICATION,
          badge: this.notificationCount > 0 ? this.notificationCount.toString() : '',
          tooltip: '通知',
          onClick: () => {
            if (this.onNotification) {
              this.onNotification();
            }
          }
        },
        {
          icon: IconConstants.ICON_SETTINGS,
          tooltip: '设置',
          onClick: () => {
            if (this.onSettings) {
              this.onSettings();
            }
          }
        }
      ]
    });
  }
}