import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { ItemCard } from '../components/ItemCard';
import { formatRelativeTime, formatQuantity } from '../utils/DateUtils';
import { ItemStatus, Item } from '../models/ItemModel';

interface RouterParams {
  itemId: string;
}

@Entry
@Component
struct ItemDetail {
  @State item: Item | null = null;
  @State loading: boolean = false;
  @State showDeleteDialog: boolean = false;

  aboutToAppear() {
    this.loadItem();
  }

  build() {
    Column() {
      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(32)
            .height(32);

          Text('加载中...')
            .fontSize(14)
            .fontColor('#6B7280')
            .margin({ top: 8 });
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center);
      } else if (!this.item) {
        Column() {
          Text('物品不存在')
            .fontSize(16)
            .fontColor('#6B7280');

          Button('返回')
            .fontSize(14)
            .fontColor('#3B82F6')
            .backgroundColor('transparent')
            .margin({ top: 16 })
            .onClick(() => {
              router.back();
            });
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center);
      } else {
        Column() {
          // 顶部标题栏
          Row() {
            Button('返回')
              .fontSize(14)
              .fontColor('#3B82F6')
              .backgroundColor('transparent')
              .onClick(() => {
                router.back();
              });

            Text('物品详情')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
              .layoutWeight(1)
              .textAlign(TextAlign.Center);

            Button('编辑')
              .fontSize(14)
              .fontColor('#3B82F6')
              .backgroundColor('transparent')
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/EditItem',
                  params: { itemId: this.item!.id }
                });
              });
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF');

          Scroll() {
            Column() {
              // 物品卡片
              ItemCard({ item: this.item! })
                .margin({ left: 16, right: 16, top: 16 });

              // 详细信息
              Column() {
                Text('详细信息')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2937')
                  .margin({ bottom: 12 });

                // 分类
                this.DetailRow('分类', this.item!.category);

                // 品牌
                if (this.item!.brand) {
                  this.DetailRow('品牌', this.item!.brand);
                }

                // 数量
                this.DetailRow('数量', formatQuantity(this.item!.quantity, this.item!.unit));

                // 位置
                this.DetailRow('存储位置', this.item!.location);

                // 购买日期
                this.DetailRow('购买日期', this.item!.purchaseDate);

                // 到期日期
                if (this.item!.expiryDate) {
                  this.DetailRow('到期日期', `${this.item!.expiryDate} (${formatRelativeTime(this.item!.expiryDate)})`);
                }

                // 状态
                this.DetailRow('状态', this.getStatusText(this.item!.status), this.getStatusColor(this.item!.status));

                // 创建时间
                this.DetailRow('添加时间', this.item!.createdAt);

                // 更新时间
                if (this.item!.updatedAt !== this.item!.createdAt) {
                  this.DetailRow('更新时间', this.item!.updatedAt);
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .margin({ left: 16, right: 16, top: 16 });

              // 备注
              if (this.item!.notes) {
                Column() {
                  Text('备注')
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1F2937')
                    .margin({ bottom: 12 });

                  Text(this.item!.notes)
                    .fontSize(14)
                    .fontColor('#374151')
                    .lineHeight(20);
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#FFFFFF')
                .borderRadius(8)
                .margin({ left: 16, right: 16, top: 16 });
              }

              // 操作按钮
              Column() {
                // 使用记录按钮
                Button('添加使用记录')
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#3B82F6')
                  .borderRadius(8)
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .width('100%')
                  .margin({ bottom: 8 })
                  .onClick(() => {
                    // TODO: 实现使用记录功能
                  });

                // 删除按钮
                Button('删除物品')
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#EF4444')
                  .borderRadius(8)
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .width('100%')
                  .onClick(() => {
                    this.showDeleteDialog = true;
                  });
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .margin({ left: 16, right: 16, top: 16, bottom: 32 });
            }
            .width('100%');
          }
          .layoutWeight(1);
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F9FAFB');
      }
    }
    .width('100%')
    .height('100%');
  }

  @Builder DetailRow(label: string, value: string, valueColor?: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#6B7280')
        .width(80);

      Text(value)
        .fontSize(14)
        .fontColor(valueColor || '#374151')
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1);
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
    .margin({ bottom: 8 });
  }

  @Builder DeleteDialog() {
    Column() {
      Text('确认删除')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .margin({ bottom: 8 });

      Text('确定要删除这个物品吗？此操作不可恢复。')
        .fontSize(14)
        .fontColor('#6B7280')
        .textAlign(TextAlign.Center)
        .margin({ bottom: 24 });

      Row() {
        Button('取消')
          .fontSize(14)
          .fontColor('#6B7280')
          .backgroundColor('#F3F4F6')
          .borderRadius(6)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .layoutWeight(1)
          .onClick(() => {
            this.showDeleteDialog = false;
          });

        Button('删除')
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#EF4444')
          .borderRadius(6)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .layoutWeight(1)
          .onClick(() => {
            this.deleteItem();
          });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width(280)
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 10,
      color: '#000000',
      offsetX: 0,
      offsetY: 2
    });
  }

  private async loadItem() {
    this.loading = true;
    try {
      const params = router.getParams();
      if (params && (params as RouterParams).itemId) {
        const paramsObj = params as RouterParams;
        const item = itemStore.getItem(paramsObj.itemId);
        if (item) {
          this.item = item;
        } else {
          // 如果本地没有，从服务器获取
          await itemStore.fetchItems();
          this.item = itemStore.getItem(paramsObj.itemId) || null;
        }
      }
    } catch (error) {
      console.error('加载物品失败:', error);
    } finally {
      this.loading = false;
    }
  }

  private async deleteItem() {
    try {
      await itemStore.deleteItem(this.item!.id);
      this.showDeleteDialog = false;
      router.back();
    } catch (error) {
      console.error('删除物品失败:', error);
    }
  }

  private getStatusText(status: ItemStatus): string {
    switch (status) {
      case ItemStatus.NORMAL:
        return '正常';
      case ItemStatus.EXPIRING_SOON:
        return '即将到期';
      case ItemStatus.EXPIRED:
        return '已过期';
      case ItemStatus.USED_UP:
        return '已用完';
      default:
        return '未知';
    }
  }

  private getStatusColor(status: ItemStatus): string {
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