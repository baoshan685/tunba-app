import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { ItemCard } from '../components/ItemCard';
import { formatRelativeTime, formatQuantity } from '../utils/DateUtils';
import { ItemStatus, Item, ConsumptionRate } from '../models/ItemModel';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';

interface RouterParams {
  itemId: string;
}

@Entry
@Component
struct ItemDetail {
  @State item: Item | null = null;
  @State loading: boolean = false;
  @State showDeleteDialog: boolean = false;

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    // 初始化服务和认证检查
    this.initializeServices();
    this.checkAuthentication();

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
                // 导航到编辑页面
                router.pushUrl({
                  url: 'pages/EditItem',
                  params: { itemId: this.item!.id }
                }).catch((error: Error) => {
                  console.error('导航到编辑页面失败:', error);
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

                // 价格
                if (this.item!.price) {
                  this.DetailRow('价格', this.formatPrice(this.item!.price));
                }

                // 数量
                this.DetailRow('数量', formatQuantity(typeof this.item!.quantity === 'string' ? parseFloat(this.item!.quantity) : this.item!.quantity, this.item!.unit));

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

                // 消耗速度信息
                if (this.item!.consumptionRate) {
                  this.DetailRow('消耗速度', this.formatConsumptionRate(this.item!.consumptionRate));
                }

                // 自动消耗状态
                if (this.item!.autoConsumption) {
                  this.DetailRow('自动消耗', this.item!.autoConsumption.enabled ? '已启用' : '已禁用');
                  if (this.item!.autoConsumption.enabled && this.item!.autoConsumption.lastProcessedAt) {
                    this.DetailRow('上次处理', this.item!.autoConsumption.lastProcessedAt);
                  }
                }

                // 条码信息
                if (this.item!.barcode) {
                  this.DetailRow('条码', this.item!.barcode);
                }

                // 标签
                if (this.item!.tags && this.item!.tags.length > 0) {
                  this.DetailRow('标签', this.item!.tags.join(', '));
                }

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
      // 获取路由参数中的物品ID
      const params = router.getParams();
      if (params && (params as RouterParams).itemId) {
        const paramsObj = params as RouterParams;
        const itemId = paramsObj.itemId;

        console.log('加载物品详情，物品ID:', itemId);

        // 首先尝试从本地Store获取
        const item = itemStore.getItem(itemId);
        if (item) {
          this.item = item;
          console.log('从本地Store找到物品:', item.name);
        } else {
          // 如果本地没有，从服务器重新获取所有物品
          console.log('本地未找到物品，从服务器获取...');
          await itemStore.fetchItems();
          this.item = itemStore.getItem(itemId) || null;

          if (this.item) {
            console.log('从服务器找到物品:', this.item.name);
          } else {
            console.log('服务器中未找到物品:', itemId);
          }
        }
      } else {
        console.error('未找到物品ID参数:', params);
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
      // 暂时注释掉，因为API已弃用
      // router.back();
    } catch (error) {
      console.error('删除物品失败:', error);
    }
  }

  private getStatusText(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal':
        return '正常';
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon':
        return '即将到期';
      case ItemStatus.EXPIRED:
      case 'expired':
        return '已过期';
      case ItemStatus.USED_UP:
      case 'used_up':
        return '已用完';
      case ItemStatus.EXPIRING:
      case 'expiring':
        return '即将到期';
      default:
        return '未知';
    }
  }

  private getStatusColor(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal':
        return '#10B981';
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon':
      case ItemStatus.EXPIRING:
      case 'expiring':
        return '#F59E0B';
      case ItemStatus.EXPIRED:
      case 'expired':
        return '#EF4444';
      case ItemStatus.USED_UP:
      case 'used_up':
        return '#6B7280';
      default:
        return '#6B7280';
    }
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = createAuthStore(this.storageService);
  }

  private async checkAuthentication() {
    if (!this.authStore) {
      this.navigateToLogin();
      return;
    }

    try {
      await this.authStore.restoreSession();
      const isAuthenticated = this.authStore.isAuthenticated();
      if (!isAuthenticated) {
        this.navigateToLogin();
        return;
      }

      // 已认证，设置ItemStore的认证令牌
      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
      }
    } catch (error) {
      console.error('认证检查失败:', error);
      this.navigateToLogin();
    }
  }

  private navigateToLogin() {
    router.replaceUrl({
      url: 'pages/Login'
    }).catch((error: Error) => {
      console.error('导航到登录页面失败:', error);
    });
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