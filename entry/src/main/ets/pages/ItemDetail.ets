import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { formatRelativeTime, formatQuantity } from '../utils/DateUtils';
import { ItemStatus, Item, ConsumptionRate } from '../models/ItemModel';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { ModernColors, ModernTypography, ModernSpacing, ModernRadius, ModernShadows } from '../common/ModernDesignSystem';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "../components/CompatibleIcon";
import { Icon } from '../components/IconComponents';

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
        this.LoadingView();
      } else if (!this.item) {
        this.EmptyView();
      } else {
        Column() {
          // 顶部导航栏 - 按Figma设计
          this.ModernHeader();

          // 主要内容区域
          Scroll() {
            Column() {
              // 基本信息卡片
              this.BasicInfoCard();

              // 库存价值卡片
              this.InventoryValueCard();

              // 存放位置卡片
              this.LocationCard();

              // 日期信息卡片
              this.DateInfoCard();

              // 消耗统计卡片
              this.ConsumptionStatsCard();

              // 价格信息卡片
              this.PriceInfoCard();

              // 操作按钮区域
              this.ActionButtons();

              // 底部间距
              Blank()
                .height(80)
            }
            .width('100%')
            .padding({ left: ModernSpacing.MD, right: ModernSpacing.MD });
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off);
        }
        .width('100%')
        .height('100%')
        .backgroundColor(ModernColors.BACKGROUND_ALT);
      }
    }
    .width('100%')
    .height('100%');
  }

  @Builder ModernHeader() {
    Row() {
      // 左侧：返回按钮和标题
      Row() {
        Button() {
          Text('←')
            .fontSize(20)
            .fontColor(ModernColors.ON_SURFACE)
        }
        .width(28)
        .height(28)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          router.back();
        });

        Text('物品详情')
          .fontSize(ModernTypography.TITLE_MEDIUM)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .layoutWeight(1);

      // 右侧：操作按钮
      Row() {
        // 消耗按钮
        Button('消耗')
          .fontSize(ModernTypography.BODY_SMALL)
          .fontColor(ModernColors.PRIMARY)
          .backgroundColor(ModernColors.PRIMARY_CONTAINER)
          .borderRadius(ModernRadius.FULL)
          .padding({
            left: ModernSpacing.MD,
            right: ModernSpacing.MD,
            top: ModernSpacing.SM,
            bottom: ModernSpacing.SM
          })
          .onClick(() => {
            // TODO: 实现消耗功能
          });

        // 编辑按钮
        Button('编辑')
          .fontSize(ModernTypography.BODY_SMALL)
          .fontColor(ModernColors.ON_SURFACE_VARIANT)
          .backgroundColor(ModernColors.SURFACE_CONTAINER)
          .borderRadius(ModernRadius.FULL)
          .padding({
            left: ModernSpacing.MD,
            right: ModernSpacing.MD,
            top: ModernSpacing.SM,
            bottom: ModernSpacing.SM
          })
          .margin({ left: ModernSpacing.SM })
          .onClick(() => {
            router.pushUrl({
              url: 'pages/EditItem',
              params: { itemId: this.item!.id }
            }).catch((error: Error) => {
              console.error('导航到编辑页面失败:', error);
            });
          });
      }
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.1)', offsetX: 0, offsetY: 2 });
  }

  @Builder LoadingView() {
    Column() {
      LoadingProgress()
        .width(32)
        .height(32)
        .color(ModernColors.PRIMARY);

      Text('加载中...')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT)
        .margin({ top: ModernSpacing.SM });
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center);
  }

  @Builder EmptyView() {
    Column() {
      Text('物品不存在')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT);

      Button('返回')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.PRIMARY)
        .backgroundColor(Color.Transparent)
        .margin({ top: ModernSpacing.MD })
        .onClick(() => {
          router.back();
        });
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center);
  }

  @Builder BasicInfoCard() {
    Column() {
      // 标题行
      Row() {
        Column() {
          Text(this.item!.name)
            .fontSize(ModernTypography.HEADLINE_SMALL)
            .fontWeight(ModernTypography.WEIGHT_BOLD)
            .fontColor(ModernColors.ON_SURFACE);

          Text(`${this.item!.brand || '未知品牌'} · ${this.item!.category}`)
            .fontSize(ModernTypography.BODY_LARGE)
            .fontColor(ModernColors.ON_SURFACE_VARIANT)
            .margin({ top: ModernSpacing.XS });
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 状态标签
        this.StatusBadge();
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .margin({ bottom: ModernSpacing.MD });
  }

  @Builder StatusBadge() {
    Row() {
      Text(this.getStatusText(this.item!.status))
        .fontSize(ModernTypography.BODY_SMALL)
        .fontWeight(ModernTypography.WEIGHT_MEDIUM)
        .fontColor(this.getStatusColor(this.item!.status))
        .padding({
          left: ModernSpacing.SM,
          right: ModernSpacing.SM,
          top: ModernSpacing.XS,
          bottom: ModernSpacing.XS
        })
        .backgroundColor(this.getStatusBgColor(this.item!.status))
        .borderRadius(ModernRadius.FULL);
    }
  }

  @Builder InventoryValueCard() {
    Column() {
      Row() {
        // 当前库存
        Column() {
          Row() {
            Text('📦')
              .fontSize(16)
              .fontColor(ModernColors.ON_SURFACE_VARIANT);

            Text('当前库存')
              .fontSize(ModernTypography.BODY_SMALL)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.ON_SURFACE_VARIANT)
              .margin({ left: ModernSpacing.XS });
          }
          .width('100%')
          .margin({ bottom: ModernSpacing.XS });

          Text(formatQuantity(
            typeof this.item!.quantity === 'string' ? parseFloat(this.item!.quantity) : this.item!.quantity,
            this.item!.unit
          ))
            .fontSize(ModernTypography.TITLE_MEDIUM)
            .fontWeight(ModernTypography.WEIGHT_BOLD)
            .fontColor(ModernColors.ON_SURFACE);
        }
        .width('50%')
        .alignItems(HorizontalAlign.Start);

        // 总价值
        Column() {
          Row() {
            Text('💰')
              .fontSize(16)
              .fontColor(ModernColors.ON_SURFACE_VARIANT);

            Text('总价值')
              .fontSize(ModernTypography.BODY_SMALL)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.ON_SURFACE_VARIANT)
              .margin({ left: ModernSpacing.XS });
          }
          .width('100%')
          .margin({ bottom: ModernSpacing.XS });

          Text(this.calculateTotalValue())
            .fontSize(ModernTypography.TITLE_MEDIUM)
            .fontWeight(ModernTypography.WEIGHT_BOLD)
            .fontColor(ModernColors.ON_SURFACE);
        }
        .width('50%')
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%')
      .padding(ModernSpacing.MD)
      .backgroundColor(ModernColors.SURFACE_CONTAINER)
      .borderRadius(ModernRadius.LG);
    }
    .width('100%')
    .margin({ bottom: ModernSpacing.MD });
  }

  @Builder LocationCard() {
    Column() {
      // 标题
      Row() {
        Column() {
          Text('📍')
            .fontSize(20)
            .fontColor(ModernColors.WARNING)
        }
        .width(32)
        .height(32)
        .backgroundColor(ModernColors.WARNING_BG)
        .borderRadius(ModernRadius.MD)
        .justifyContent(FlexAlign.Center);

        Text('存放位置')
          .fontSize(ModernTypography.TITLE_SMALL)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 位置信息
      Row() {
        Column() {
          Text('主位置')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ bottom: ModernSpacing.XS });

          Text(this.item!.location)
            .fontSize(ModernTypography.BODY_LARGE)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE);
        }
        .width('50%')
        .alignItems(HorizontalAlign.Start);

        Column() {
          Text('备注')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ bottom: ModernSpacing.XS });

          Text('未设置')
            .fontSize(ModernTypography.BODY_LARGE)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE);
        }
        .width('50%')
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%');
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .margin({ bottom: ModernSpacing.MD });
  }

  @Builder DateInfoCard() {
    Column() {
      // 标题
      Row() {
        Column() {
          Text('✅')
            .fontSize(20)
            .fontColor(ModernColors.SUCCESS)
        }
        .width(32)
        .height(32)
        .backgroundColor(ModernColors.SUCCESS_BG)
        .borderRadius(ModernRadius.MD)
        .justifyContent(FlexAlign.Center);

        Text('日期信息')
          .fontSize(ModernTypography.TITLE_SMALL)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 日期信息行
      Row() {
        Column() {
          Text('购买日期')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ bottom: ModernSpacing.XS });

          Text(this.item!.purchaseDate || '未知')
            .fontSize(ModernTypography.BODY_LARGE)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE);
        }
        .width('50%')
        .alignItems(HorizontalAlign.Start);

        Column() {
          Text('购买日期')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ bottom: ModernSpacing.XS });

          Text(this.item!.purchaseDate || '未知')
            .fontSize(ModernTypography.BODY_LARGE)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE);
        }
        .width('50%')
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 第二行日期信息
      if (this.item!.expiryDate) {
        Row() {
          Column() {
            Text('到期日期')
              .fontSize(ModernTypography.BODY_SMALL)
              .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
              .margin({ bottom: ModernSpacing.XS });

            Text(this.item!.expiryDate)
              .fontSize(ModernTypography.BODY_LARGE)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.DANGER);
          }
          .width('50%')
          .alignItems(HorizontalAlign.Start);

          Column() {
            Text('剩余天数')
              .fontSize(ModernTypography.BODY_SMALL)
              .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
              .margin({ bottom: ModernSpacing.XS });

            Text(formatRelativeTime(this.item!.expiryDate))
              .fontSize(ModernTypography.BODY_LARGE)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.WARNING);
          }
          .width('50%')
          .alignItems(HorizontalAlign.Start);
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .margin({ bottom: ModernSpacing.MD });
  }

  @Builder ConsumptionStatsCard() {
    Column() {
      // 标题行
      Row() {
        Row() {
          Column() {
            Text('📊')
              .fontSize(20)
              .fontColor(ModernColors.DANGER)
          }
          .width(32)
          .height(32)
          .backgroundColor(ModernColors.DANGER_BG)
          .borderRadius(ModernRadius.MD)
          .justifyContent(FlexAlign.Center);

          Text('消耗统计')
            .fontSize(ModernTypography.TITLE_SMALL)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE)
            .margin({ left: ModernSpacing.SM });
        }
        .layoutWeight(1);

        // 历史记录按钮
        Button() {
          Row() {
            Text('→')
              .fontSize(16)
              .fontColor(ModernColors.PRIMARY);

            Text('历史记录')
              .fontSize(ModernTypography.BODY_SMALL)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.PRIMARY)
              .margin({ left: ModernSpacing.XS });
          }
        }
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          // TODO: 导航到历史记录页面
        });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 统计信息
      Row() {
        // 平均日消耗
        Column() {
          Text('平均日消耗')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ bottom: ModernSpacing.XS });

          if (this.item!.consumptionRate) {
            Text(this.formatConsumptionRate(this.item!.consumptionRate))
              .fontSize(ModernTypography.BODY_LARGE)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.ON_SURFACE);
          } else {
            Text('未设置')
              .fontSize(ModernTypography.BODY_LARGE)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.ON_SURFACE_VARIANT);
          }
        }
        .width('33%')
        .alignItems(HorizontalAlign.Start);

        // 预计用完
        Column() {
          Text('预计用完')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ bottom: ModernSpacing.XS });

          Text(this.calculateExhaustionDate())
            .fontSize(ModernTypography.BODY_LARGE)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE);
        }
        .width('33%')
        .alignItems(HorizontalAlign.Start);

        // 自动消耗
        Column() {
          Text('自动消耗')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ bottom: ModernSpacing.XS });

          Text(this.item!.autoConsumption?.enabled ? '已开启' : '已关闭')
            .fontSize(ModernTypography.BODY_LARGE)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(this.item!.autoConsumption?.enabled ? ModernColors.SUCCESS : ModernColors.ON_SURFACE_VARIANT);
        }
        .width('33%')
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%');
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .margin({ bottom: ModernSpacing.MD });
  }

  @Builder PriceInfoCard() {
    Column() {
      // 标题
      Row() {
        Column() {
          Text('💡')
            .fontSize(20)
            .fontColor(ModernColors.INFO)
        }
        .width(32)
        .height(32)
        .backgroundColor(ModernColors.INFO_BG)
        .borderRadius(ModernRadius.MD)
        .justifyContent(FlexAlign.Center);

        Text('价格信息')
          .fontSize(ModernTypography.TITLE_SMALL)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 价格信息行
      Row() {
        Column() {
          Text('单价')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ bottom: ModernSpacing.XS });

          Text(this.item!.price ? `¥${this.item!.price}/${this.item!.unit}` : '未设置')
            .fontSize(ModernTypography.BODY_LARGE)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE);
        }
        .width('50%')
        .alignItems(HorizontalAlign.Start);

        Column() {
          Text('总价值')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ bottom: ModernSpacing.XS });

          Text(this.calculateTotalValue())
            .fontSize(ModernTypography.BODY_LARGE)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE);
        }
        .width('50%')
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%');
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .margin({ bottom: ModernSpacing.MD });
  }

  @Builder ActionButtons() {
    Column() {
      // 使用记录按钮
      Button('添加使用记录')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_PRIMARY)
        .backgroundColor(ModernColors.PRIMARY)
        .borderRadius(ModernRadius.MD)
        .padding({
          left: ModernSpacing.MD,
          right: ModernSpacing.MD,
          top: ModernSpacing.SM,
          bottom: ModernSpacing.SM
        })
        .width('100%')
        .margin({ bottom: ModernSpacing.SM })
        .onClick(() => {
          // TODO: 实现使用记录功能
        });

      // 删除按钮
      Button('删除物品')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_PRIMARY)
        .backgroundColor(ModernColors.DANGER)
        .borderRadius(ModernRadius.MD)
        .padding({
          left: ModernSpacing.MD,
          right: ModernSpacing.MD,
          top: ModernSpacing.SM,
          bottom: ModernSpacing.SM
        })
        .width('100%')
        .onClick(() => {
          this.showDeleteDialog = true;
        });
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL);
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

  // 获取状态背景颜色
  private getStatusBgColor(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal':
        return ModernColors.SUCCESS_BG;
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon':
      case ItemStatus.EXPIRING:
      case 'expiring':
        return ModernColors.WARNING_BG;
      case ItemStatus.EXPIRED:
      case 'expired':
        return ModernColors.DANGER_BG;
      case ItemStatus.USED_UP:
      case 'used_up':
        return ModernColors.SURFACE_CONTAINER;
      default:
        return ModernColors.SURFACE_CONTAINER;
    }
  }

  // 计算预计用完日期
  private calculateExhaustionDate(): string {
    if (!this.item!.consumptionRate || !this.item!.quantity) {
      return '未设置';
    }

    const currentQuantity = typeof this.item!.quantity === 'string'
      ? parseFloat(this.item!.quantity)
      : this.item!.quantity;

    const dailyConsumption = this.item!.consumptionRate.quantity;
    const daysLeft = Math.floor(currentQuantity / dailyConsumption);

    if (daysLeft <= 0) {
      return '已用完';
    }

    const today = new Date();
    const exhaustionDate = new Date(today.getTime() + daysLeft * 24 * 60 * 60 * 1000);
    return exhaustionDate.toLocaleDateString('zh-CN');
  }

  // 计算总价值
  private calculateTotalValue(): string {
    if (!this.item!.price || !this.item!.quantity) {
      return '未设置';
    }

    const price = typeof this.item!.price === 'string'
      ? parseFloat(this.item!.price)
      : this.item!.price;

    const quantity = typeof this.item!.quantity === 'string'
      ? parseFloat(this.item!.quantity)
      : this.item!.quantity;

    if (isNaN(price) || isNaN(quantity)) {
      return '未设置';
    }

    return `¥${(price * quantity).toFixed(2)}`;
  }
}