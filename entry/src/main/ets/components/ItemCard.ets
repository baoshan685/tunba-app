import { Item, ItemStatus, ConsumptionRate } from '../models/ItemModel';
import { STATUS_OPTIONS, StatusOption } from '../utils/Constants';
import { formatRelativeTime, formatQuantity } from '../utils/DateUtils';
import { StyleConstants } from '../common/StyleConstants';
import { IconConstants } from '../common/IconConstants';
import { StatusIcon, CategoryIcon, Icon } from './IconComponents';
import { UICard } from './UIComponents';
import { themeManager } from '../common/ThemeManager';

@Component
export struct ItemCard {
  @Prop item: Item;
  private statusOption: StatusOption | undefined;

  build() {
    Column() {
      // 物品信息
      Row() {
        // 分类图标
        CategoryIcon({
          category: this.item.category,
          iconSize: 'large',
          showLabel: false,
          withBackground: true
        })
        .margin({ right: StyleConstants.SPACING_MD });

        Column() {
          Text(this.item.name)
            .fontSize(StyleConstants.FONT_SIZE_SUBTITLE)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .margin({ bottom: StyleConstants.SPACING_XS });

          if (this.item.brand) {
            Text(this.item.brand)
              .fontSize(StyleConstants.FONT_SIZE_BODY)
              .fontColor(StyleConstants.TEXT_SECONDARY)
              .margin({ bottom: StyleConstants.SPACING_XS });
          }

          Row() {
            CategoryIcon({
              category: this.item.category,
              iconSize: 'small',
              showLabel: true,
              labelPosition: 'right'
            });

            Blank();

            Text(`${this.item.location} · ${formatQuantity(typeof this.item.quantity === 'string' ? parseFloat(this.item.quantity) : this.item.quantity, this.item.unit)}`)
              .fontSize(StyleConstants.FONT_SIZE_CAPTION)
              .fontColor(StyleConstants.TEXT_PLACEHOLDER);
          }
          .width('100%')
          .justifyContent(FlexAlign.Start);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 状态标签
        this.StatusTag(this.item.status);
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Top);

      // 价格
      if (this.item.price) {
        Row() {
          Icon({
            icon: IconConstants.ICON_TAG,
            iconSize: 'small',
            color: StyleConstants.TEXT_SECONDARY
          })
          .margin({ right: StyleConstants.SPACING_XS });

          Text('价格:')
            .fontSize(StyleConstants.FONT_SIZE_CAPTION)
            .fontColor(StyleConstants.TEXT_SECONDARY);

          Blank();

          Text(this.formatPrice(this.item.price))
            .fontSize(StyleConstants.FONT_SIZE_CAPTION)
            .fontWeight(FontWeight.Medium)
            .fontColor(StyleConstants.PRIMARY_COLOR);
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .margin({ top: StyleConstants.SPACING_MD });
      }

      // 消耗速度
      if (this.item.consumptionRate) {
        Row() {
          Icon({
            icon: IconConstants.ICON_TIME,
            iconSize: 'small',
            color: StyleConstants.TEXT_SECONDARY
          })
          .margin({ right: StyleConstants.SPACING_XS });

          Text('消耗速度:')
            .fontSize(StyleConstants.FONT_SIZE_CAPTION)
            .fontColor(StyleConstants.TEXT_SECONDARY);

          Blank();

          Text(this.formatConsumptionRate(this.item.consumptionRate))
            .fontSize(StyleConstants.FONT_SIZE_CAPTION)
            .fontWeight(FontWeight.Medium)
            .fontColor(StyleConstants.TEXT_SECONDARY);
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .margin({ top: StyleConstants.SPACING_SM });
      }

      // 到期日期
      if (this.item.expiryDate) {
        Row() {
          Icon({
            icon: IconConstants.ICON_CALENDAR,
            iconSize: 'small',
            color: StyleConstants.TEXT_SECONDARY
          })
          .margin({ right: StyleConstants.SPACING_XS });

          Text('到期时间:')
            .fontSize(StyleConstants.FONT_SIZE_CAPTION)
            .fontColor(StyleConstants.TEXT_SECONDARY);

          Blank();

          Text(formatRelativeTime(this.item.expiryDate))
            .fontSize(StyleConstants.FONT_SIZE_CAPTION)
            .fontWeight(FontWeight.Medium)
            .fontColor(StyleConstants.getStatusColor(this.item.status));
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .margin({ top: StyleConstants.SPACING_MD });
      }

      // 备注
      if (this.item.notes) {
        Row() {
          Icon({
            icon: IconConstants.ICON_TAG,
            iconSize: 'small',
            color: StyleConstants.TEXT_SECONDARY
          })
          .margin({ right: StyleConstants.SPACING_XS });

          Text(this.item.notes)
            .fontSize(StyleConstants.FONT_SIZE_CAPTION)
            .fontColor(StyleConstants.TEXT_PLACEHOLDER)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .margin({ top: StyleConstants.SPACING_SM });
      }
    }
    .width('100%')
    .padding(StyleConstants.SPACING_MD)
    .backgroundColor(StyleConstants.BACKGROUND_CARD)
    .borderRadius(StyleConstants.BORDER_RADIUS_MD)
    .border({ width: 1, color: StyleConstants.GRAY_200 })
    .shadow(StyleConstants.SHADOW_SM)
    .onClick(() => {
      // 点击事件可以在这里处理
    });
  }

  aboutToAppear() {
    this.statusOption = STATUS_OPTIONS.find(option => option.value === this.item.status);
  }

  @Builder StatusTag(status: ItemStatus | string) {
    Row() {
        Icon({
          icon: this.getStatusIcon(status),
          iconSize: 'small',
          color: StyleConstants.TEXT_WHITE
        });

      Text(this.statusOption?.label || status)
        .fontSize(StyleConstants.FONT_SIZE_SMALL)
        .fontWeight(FontWeight.Medium)
        .fontColor(StyleConstants.TEXT_WHITE);
    }
    .padding({ left: 4, right: 4, top: 2, bottom: 2 })
    .backgroundColor(this.statusOption?.color || StyleConstants.GRAY_500)
    .borderRadius(StyleConstants.BORDER_RADIUS_SM);
  }

  // 获取状态图标
  private getStatusIcon(status: ItemStatus | string): Resource {
    const statusIconMap: Record<string, Resource> = {
      'normal': IconConstants.ICON_SUCCESS,
      'expiring_soon': IconConstants.ICON_WARNING,
      'expired': IconConstants.ICON_ERROR,
      'used_up': IconConstants.ICON_INFO,
      'expiring': IconConstants.ICON_WARNING
    };
    return statusIconMap[status as string] || IconConstants.ICON_INFO;
  }

  // 格式化价格显示
  private formatPrice(price: number | string): string {
    if (price === null || price === undefined || price === '') {
      return '';
    }
    const numPrice = typeof price === 'string' ? parseFloat(price) : price;
    if (isNaN(numPrice)) {
      return '';
    }
    return `¥${numPrice.toFixed(2)}`;
  }

  // 格式化消耗速度显示
  private formatConsumptionRate(rate: ConsumptionRate): string {
    if (!rate || !rate.quantity || !rate.unit || !rate.period) {
      return '';
    }
    return `${rate.quantity}${rate.unit}/${rate.period}天`;
  }

  }
