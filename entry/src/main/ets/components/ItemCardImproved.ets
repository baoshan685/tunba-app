/**
 * 改进的物品卡片组件
 * 使用新的设计系统，提供更好的视觉效果和用户体验
 */

import { Item, ItemStatus, ConsumptionRate } from '../models/ItemModel';
import { STATUS_OPTIONS, StatusOption } from '../utils/Constants';
import { formatRelativeTime, formatQuantity } from '../utils/DateUtils';
import { StyleConstants } from '../common/StyleConstants';
import { IconConstants } from '../common/IconConstants';
import { StatusIcon, CategoryIcon, Icon } from './IconComponents';
import { UICard } from './UIComponents';
import { themeManager } from '../common/ThemeManager';

@Component
export struct ItemCardImproved {
  @Prop item: Item;
  @State private statusOption: StatusOption | undefined = undefined;

  aboutToAppear() {
    this.statusOption = STATUS_OPTIONS.find(option => option.value === this.item.status);
  }

  build() {
    UICard({
      elevation: 'small',
      clickable: true,
      cardPadding: StyleConstants.SPACING_LG,
      onClick: () => {
        // 可以添加导航到详情页面的逻辑
        console.log('点击物品卡片:', this.item.name);
      }
    }) {
      Column() {
        // 主要信息行
        Row() {
          // 分类图标
          CategoryIcon({
            category: this.item.category,
            iconSize: 'large',
            showLabel: false,
            withBackground: true
          })
          .margin({ right: StyleConstants.SPACING_MD });

          // 物品信息
          Column() {
            // 物品名称
            Text(this.item.name)
              .fontSize(StyleConstants.FONT_SIZE_SUBTITLE)
              .fontWeight(FontWeight.Bold)
              .fontColor(StyleConstants.TEXT_PRIMARY)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
              .margin({ bottom: StyleConstants.SPACING_XS });

            // 品牌信息
            if (this.item.brand) {
              Text(this.item.brand)
                .fontSize(StyleConstants.FONT_SIZE_BODY)
                .fontColor(StyleConstants.TEXT_SECONDARY)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('100%')
                .margin({ bottom: StyleConstants.SPACING_SM });
            }

            // 分类和位置信息
            Row() {
              // 分类标签
              Row() {
                Text(this.item.category)
                  .fontSize(StyleConstants.FONT_SIZE_CAPTION)
                  .fontColor(themeManager.getCategoryColor(this.item.category))
                  .fontWeight(FontWeight.Medium);
              }
              .padding({
                left: StyleConstants.SPACING_SM,
                right: StyleConstants.SPACING_SM,
                top: StyleConstants.SPACING_XS,
                bottom: StyleConstants.SPACING_XS
              })
              .backgroundColor(themeManager.getCategoryColor(this.item.category) + '15')
              .borderRadius(StyleConstants.BORDER_RADIUS_SM)
              .border({
                width: 1,
                color: themeManager.getCategoryColor(this.item.category) + '30',
                style: BorderStyle.Solid
              });

              Blank();

              // 位置和数量
              Row() {
                Icon({
                  icon: IconConstants.ICON_LOCATION,
                  iconSize: 'small',
                  color: StyleConstants.TEXT_PLACEHOLDER
                })
                .margin({ right: StyleConstants.SPACING_XS });

                Text(`${this.item.location} · ${formatQuantity(
                  typeof this.item.quantity === 'string' ? parseFloat(this.item.quantity) : this.item.quantity, 
                  this.item.unit
                )}`)
                  .fontSize(StyleConstants.FONT_SIZE_CAPTION)
                  .fontColor(StyleConstants.TEXT_PLACEHOLDER);
              };
            }
            .width('100%');
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);

          // 状态指示器
          this.StatusIndicator();
        }
        .width('100%')
        .alignItems(VerticalAlign.Top);

        // 详细信息区域
        if (this.hasDetailInfo()) {
          Column() {
            // 分割线
            Divider()
              .strokeWidth(1)
              .color(StyleConstants.BORDER_PRIMARY)
              .margin({
                top: StyleConstants.SPACING_MD,
                bottom: StyleConstants.SPACING_MD
              });

            // 详细信息网格
            this.DetailInfoGrid();
          }
          .width('100%');
        }

        // 备注信息
        if (this.item.notes) {
          Column() {
            Divider()
              .strokeWidth(1)
              .color(StyleConstants.BORDER_PRIMARY)
              .margin({
                top: StyleConstants.SPACING_MD,
                bottom: StyleConstants.SPACING_SM
              });

            Row() {
              Icon({
                icon: IconConstants.ICON_TAG,
                iconSize: 'small',
                color: StyleConstants.TEXT_SECONDARY
              })
              .margin({ right: StyleConstants.SPACING_XS });

              Text(this.item.notes)
                .fontSize(StyleConstants.FONT_SIZE_CAPTION)
                .fontColor(StyleConstants.TEXT_SECONDARY)
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .layoutWeight(1);
            }
            .width('100%')
            .alignItems(VerticalAlign.Top);
          }
          .width('100%');
        }
      }
      .width('100%');
    }
  }

  // 状态指示器组件
  @Builder StatusIndicator() {
    Column() {
      // 状态图标背景
      Stack() {
        Circle()
          .width(40)
          .height(40)
          .fill(this.getStatusColor() + '20');

        StatusIcon({
          status: this.getStatusType(),
          iconSize: 'medium',
          showText: false
        });
      }
      .margin({ bottom: StyleConstants.SPACING_XS });

      // 状态文字
      if (this.statusOption) {
        Text(this.statusOption.label)
          .fontSize(StyleConstants.FONT_SIZE_SMALL)
          .fontColor(this.statusOption.color)
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center)
          .maxLines(1);
      }
    }
    .alignItems(HorizontalAlign.Center);
  }

  // 详细信息网格
  @Builder DetailInfoGrid() {
    Column() {
      // 第一行：价格和消耗速度
      if (this.item.price || this.item.consumptionRate) {
        Row() {
          // 价格信息
          if (this.item.price) {
            this.InfoItem(
              IconConstants.ICON_TAG,
              '价格',
              this.formatPrice(this.item.price),
              StyleConstants.SUCCESS_COLOR
            );
          }

          if (this.item.price && this.item.consumptionRate) {
            Blank();
          }

          // 消耗速度
          if (this.item.consumptionRate) {
            this.InfoItem(
              IconConstants.ICON_TIME,
              '消耗速度',
              this.formatConsumptionRate(this.item.consumptionRate),
              StyleConstants.INFO_COLOR
            );
          }
        }
        .width('100%')
        .margin({ bottom: StyleConstants.SPACING_SM });
      }

      // 第二行：购买时间和过期时间
      if (this.item.purchaseDate || this.item.expiryDate) {
        Row() {
          // 购买时间
          if (this.item.purchaseDate) {
            this.InfoItem(
              IconConstants.ICON_CALENDAR,
              '购买时间',
              formatRelativeTime(this.item.purchaseDate),
              StyleConstants.TEXT_SECONDARY
            );
          }

          if (this.item.purchaseDate && this.item.expiryDate) {
            Blank();
          }

          // 过期时间
          if (this.item.expiryDate) {
            this.InfoItem(
              IconConstants.ICON_TIME,
              '过期时间',
              formatRelativeTime(this.item.expiryDate),
              this.getStatusColor()
            );
          }
        }
        .width('100%');
      }
    }
    .width('100%');
  }

  // 信息项组件
  @Builder InfoItem(icon: string, label: string, value: string, color: string) {
    Row() {
      Icon({
        icon: icon,
        iconSize: 'small',
        color: color
      })
      .margin({ right: StyleConstants.SPACING_XS });

      Column() {
        Text(label)
          .fontSize(StyleConstants.FONT_SIZE_SMALL)
          .fontColor(StyleConstants.TEXT_PLACEHOLDER)
          .margin({ bottom: 2 });

        Text(value)
          .fontSize(StyleConstants.FONT_SIZE_CAPTION)
          .fontColor(color)
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);
    }
    .layoutWeight(1)
    .alignItems(VerticalAlign.Top);
  }

  // 判断是否有详细信息需要显示
  private hasDetailInfo(): boolean {
    return !!(this.item.price || this.item.consumptionRate || 
              this.item.purchaseDate || this.item.expiryDate);
  }

  // 获取状态类型
  private getStatusType(): 'success' | 'warning' | 'error' | 'info' {
    switch (this.item.status) {
      case 'normal': return 'success';
      case 'expiring_soon':
      case 'expiring': return 'warning';
      case 'expired': return 'error';
      default: return 'info';
    }
  }

  // 获取状态颜色
  private getStatusColor(): string {
    if (this.statusOption) {
      return this.statusOption.color;
    }
    return themeManager.getStatusColor(this.getStatusType());
  }

  // 格式化价格显示
  private formatPrice(price: number | string): string {
    if (price === null || price === undefined || price === '') {
      return '未设置';
    }
    const numPrice = typeof price === 'string' ? parseFloat(price) : price;
    if (isNaN(numPrice)) {
      return '无效价格';
    }
    return `¥${numPrice.toFixed(2)}`;
  }

  // 格式化消耗速度显示
  private formatConsumptionRate(rate: ConsumptionRate): string {
    if (!rate || !rate.quantity || !rate.unit || !rate.period) {
      return '未设置';
    }
    return `${rate.quantity}${rate.unit}/${rate.period}天`;
  }
}