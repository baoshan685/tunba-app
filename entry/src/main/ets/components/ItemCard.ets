import { Item, ItemStatus } from '../models/ItemModel';
import { STATUS_OPTIONS } from '../utils/Constants';
import { formatRelativeTime, formatQuantity } from '../utils/DateUtils';

@Component
export struct ItemCard {
  @Prop item: Item;

  build() {
    Column() {
      // 物品信息
      Row() {
        Column() {
          Text(this.item.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .margin({ bottom: 4 });

          if (this.item.brand) {
            Text(this.item.brand)
              .fontSize(14)
              .fontColor('#6B7280')
              .margin({ bottom: 4 });
          }

          Text(`${this.item.location} · ${formatQuantity(this.item.quantity, this.item.unit)}`)
            .fontSize(12)
            .fontColor('#9CA3AF');
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 状态标签
        this.StatusTag(this.item.status);
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Top);

      // 到期日期
      if (this.item.expiryDate) {
        Row() {
          Text('到期时间:')
            .fontSize(12)
            .fontColor('#6B7280');
          
          Text(formatRelativeTime(this.item.expiryDate))
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getStatusColor(this.item.status));
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .margin({ top: 8 });
      }

      // 备注
      if (this.item.notes) {
        Text(this.item.notes)
          .fontSize(12)
          .fontColor('#9CA3AF')
          .margin({ top: 4 })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .border({ width: 1, color: '#E5E7EB' })
    .onClick(() => {
      // 点击事件可以在这里处理
    });
  }

  @Builder StatusTag(status: ItemStatus) {
    Row() {
      if (STATUS_OPTIONS[0] && STATUS_OPTIONS[0].value === status) {
        Text(STATUS_OPTIONS[0].label)
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .backgroundColor(STATUS_OPTIONS[0].color)
          .borderRadius(4);
      } else if (STATUS_OPTIONS[1] && STATUS_OPTIONS[1].value === status) {
        Text(STATUS_OPTIONS[1].label)
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .backgroundColor(STATUS_OPTIONS[1].color)
          .borderRadius(4);
      } else if (STATUS_OPTIONS[2] && STATUS_OPTIONS[2].value === status) {
        Text(STATUS_OPTIONS[2].label)
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .backgroundColor(STATUS_OPTIONS[2].color)
          .borderRadius(4);
      } else if (STATUS_OPTIONS[3] && STATUS_OPTIONS[3].value === status) {
        Text(STATUS_OPTIONS[3].label)
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .backgroundColor(STATUS_OPTIONS[3].color)
          .borderRadius(4);
      }
    }
  }

  getStatusColor(status: ItemStatus): string {
    switch (status) {
      case ItemStatus.NORMAL:
        return '#10B981';
      case ItemStatus.EXPIRING_SOON:
        return '#F59E0B';
      case ItemStatus.EXPIRED:
        return '#EF4444';
      case ItemStatus.USED_UP:
        return '#6B7280';
      default:
        return '#6B7280';
    }
  }
}