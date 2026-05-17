import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { formatRelativeTime, formatQuantity } from '../utils/DateUtils';
import { ItemStatus, Item, ConsumptionRate } from '../models/ItemModel';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants, IconSize } from '../common/AppIconConstants';
import { ITEM_CATEGORIES, CategoryOption } from '../utils/Constants';
import { SystemUtils } from '../utils/SystemUtils';
import { PageTransitionType, pageTransitionIn, pageTransitionOut } from '../common/PageTransitionMixin';

interface RouterParams {
  itemId: string;
}

@Entry
@Component
struct ItemDetail {
  @State item: Item | null = null;
  @State loading: boolean = false;
  @State showDeleteDialog: boolean = false;
  @State currentImageIndex: number = 0;
  @State isDeleting: boolean = false;
  @State showUsageRecordDialog: boolean = false;
  @State usageQuantity: string = '1';
  @State usageNotes: string = '';
  @State isAddingRecord: boolean = false;
  @State currentItemId: string = '';
  @State bottomSafeHeight: number = 80; // 默认80vp

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;
  private imageSwiperController: SwiperController = new SwiperController();

  aboutToAppear() {
    this.initializeServices();
    this.checkAuthentication();
    this.loadItem();
    this.initSystemUtils();
  }

  // 页面显示时刷新数据（确保从编辑页面返回后能看到最新数据）
  onPageShow() {
    this.refreshItemOnShow();
  }

  /**
   * 页面转场动效
   * 层级转场 - 左右平移（符合HarmonyOS UX规范）
   */
  pageTransition() {
    PageTransitionEnter({
      duration: 250,
      curve: Curve.FastOutSlowIn
    });

    PageTransitionExit({
      duration: 250,
      curve: Curve.FastOutSlowIn
    });
  }

  private async initSystemUtils() {
    await SystemUtils.init(getContext(this));
    this.bottomSafeHeight = SystemUtils.getBottomSafeArea();
  }

  build() {
    Column() {
      if (this.loading) {
        this.LoadingView();
      } else if (!this.item) {
        this.EmptyView();
      } else {
        Column() {
          // 顶部导航栏
          this.ModernHeader();

          // 主要内容区域
          Scroll() {
            Column() {
              // 基本信息卡片（包含图片）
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
                .height(this.bottomSafeHeight)
            }
            .width('100%')
            .padding({ left: AppSpacing.MD, right: AppSpacing.MD });
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring);
        }
        .width('100%')
        .height('100%')
        .backgroundColor(AppColors.BG_SECONDARY);
      }
    }
    .width('100%')
    .height('100%')
    .bindContentCover($$this.showDeleteDialog, this.DeleteDialog(), {
      modalTransition: ModalTransition.DEFAULT,
      backgroundColor: 'rgba(0, 0, 0, 0.4)'
    })
    .bindContentCover($$this.showUsageRecordDialog, this.UsageRecordDialog(), {
      modalTransition: ModalTransition.DEFAULT,
      backgroundColor: 'rgba(0, 0, 0, 0.4)'
    });
  }

  // ========== 顶部导航栏 ==========
  @Builder ModernHeader() {
    Row() {
      // 左侧：返回按钮
      Button() {
        Row() {
          Image(AppIconConstants.ICON_BACK)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.TEXT_PRIMARY);
        }
      }
      .width(40)
      .height(40)
      .backgroundColor(AppColors.BG_CARD)
      .borderRadius(AppRadius.FULL)
      .shadow(AppShadow.SM)
      .onClick(() => {
        router.back();
      });

      // 标题
      Text('物品详情')
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1)
        .margin({ left: AppSpacing.MD });

      // 右侧：编辑按钮
      Button() {
        Image(AppIconConstants.DETAIL_EDIT_ACTION)
          .width(IconSize.MD)
          .height(IconSize.MD)
          .fillColor(AppColors.TEXT_SECONDARY);
      }
      .width(36)
      .height(36)
      .backgroundColor(AppColors.BG_CARD)
      .borderRadius(AppRadius.FULL)
      .shadow(AppShadow.SM)
      .onClick(() => {
        router.pushUrl({
          url: 'pages/EditItem',
          params: { itemId: this.item!.id }
        }).catch((error: Error) => {
          console.error('导航到编辑页面失败:', error);
        });
      });
    }
    .width('100%')
    .height(AppSpacing.HEADER_HEIGHT)
    .padding({
      left: AppSpacing.LG,
      right: AppSpacing.LG
    })
    .backgroundColor(AppColors.BG_CARD);
  }

  // ========== 加载视图 ==========
  @Builder LoadingView() {
    Column() {
      LoadingProgress()
        .width(40)
        .height(40)
        .color(AppColors.PRIMARY);

      Text('加载中...')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.MD });
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  // ========== 空视图 ==========
  @Builder EmptyView() {
    Column() {
      Text('📦')
        .fontSize(80)
        .opacity(0.3);

      Text('物品不存在')
        .fontSize(AppFontSize.XL)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.MD });

      Button('返回')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.PRIMARY)
        .backgroundColor(Color.Transparent)
        .margin({ top: AppSpacing.LG })
        .onClick(() => {
          router.back();
        });
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  // ========== 基本信息卡片 ==========
  @Builder BasicInfoCard() {
    Column() {
      // 图片展示区
      if (this.item!.images && this.item!.images.length > 0) {
        Stack() {
          Swiper(this.imageSwiperController) {
            ForEach(this.item!.images, (image: string, index: number) => {
              Image(image)
                .width('100%')
                .height(200)
                .objectFit(ImageFit.Cover)
                .borderRadius({ topLeft: AppRadius.XXL, topRight: AppRadius.XXL });
            }, (image: string, index: number) => `${image}_${index}`);
          }
          .width('100%')
          .height(200)
          .loop(this.item!.images.length > 1)
          .autoPlay(false)
          .indicator(false)
          .onChange((index: number) => {
            this.currentImageIndex = index;
          });

          // 图片计数器
          if (this.item!.images.length > 1) {
            Row() {
              ForEach(this.item!.images, (_: string, index: number) => {
                Circle()
                  .width(6)
                  .height(6)
                  .fill(index === this.currentImageIndex ? AppColors.BG_CARD : AppColors.BG_CARD + '80')
                  .opacity(index === this.currentImageIndex ? 1 : 0.5)
                  .margin({ left: index === 0 ? 0 : 4 });
              }, (_: string, index: number) => `dot_${index}`);
            }
            .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 4, bottom: 4 })
            .backgroundColor('rgba(0, 0, 0, 0.3)')
            .borderRadius(AppRadius.FULL)
            .margin({ bottom: AppSpacing.SM });
          }
        }
      }

      // 物品信息
      Column() {
        // 标题行
        Row() {
          Column() {
            Text(this.item!.name)
              .fontSize(AppFontSize.XXL)
              .fontWeight(AppFontWeight.BOLD)
              .fontColor(AppColors.TEXT_PRIMARY);

            Row() {
              Text(this.item!.brand || '未知品牌')
                .fontSize(AppFontSize.SM)
                .fontColor(AppColors.TEXT_SECONDARY);

              if (this.item!.brand) {
                Text(' · ')
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.TEXT_TERTIARY);
              }

              Text(this.getCategoryLabel(this.item!.category))
                .fontSize(AppFontSize.SM)
                .fontColor(AppColors.TEXT_SECONDARY);
            }
            .margin({ top: 4 });
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1);

          // 状态标签
          this.StatusBadge();
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: AppSpacing.MD });

        // 标签展示（如果有）
        if (this.item!.tags && this.item!.tags.length > 0) {
          Row() {
            ForEach(this.item!.tags.slice(0, 3), (tag: string) => {
              Text(tag)
                .fontSize(AppFontSize.XS)
                .fontColor(AppColors.PRIMARY)
                .padding({
                  left: AppSpacing.SM,
                  right: AppSpacing.SM,
                  top: 2,
                  bottom: 2
                })
                .backgroundColor(AppColors.PRIMARY + '15')
                .borderRadius(AppRadius.SM)
                .margin({ right: AppSpacing.XS });
            }, (tag: string) => tag);

            if (this.item!.tags.length > 3) {
              Text(`+${this.item!.tags.length - 3}`)
                .fontSize(AppFontSize.XS)
                .fontColor(AppColors.TEXT_TERTIARY);
            }
          }
          .width('100%');
        }

        // 条形码信息（如果有）
        if (this.item!.barcode) {
          Row() {
            Text('📊')
              .fontSize(IconSize.SM)
              .margin({ right: AppSpacing.XS });

            Text(this.item!.barcode)
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_TERTIARY);
          }
          .margin({ top: AppSpacing.SM });
        }
      }
      .width('100%')
      .padding(AppSpacing.LG)
      .backgroundColor(AppColors.BG_CARD)
      .borderRadius({
        bottomLeft: AppRadius.XXL,
        bottomRight: AppRadius.XXL,
        topLeft: this.item!.images && this.item!.images.length > 0 ? 0 : AppRadius.XXL,
        topRight: this.item!.images && this.item!.images.length > 0 ? 0 : AppRadius.XXL
      })
      .margin({ bottom: AppSpacing.MD });
    }
    .width('100%');
  }

  // ========== 状态标签 ==========
  @Builder StatusBadge() {
    Row() {
      Text(this.getStatusText(this.item!.status))
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(this.getStatusColor(this.item!.status))
        .padding({
          left: AppSpacing.SM,
          right: AppSpacing.SM,
          top: AppSpacing.XS,
          bottom: AppSpacing.XS
        })
        .backgroundColor(this.getStatusBgColor(this.item!.status))
        .borderRadius(AppRadius.FULL);
    }
  }

  // ========== 库存价值卡片 ==========
  @Builder InventoryValueCard() {
    Column() {
      Row() {
        // 当前库存
        Row() {
          Image(AppIconConstants.DETAIL_STOCK)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.SUCCESS)
            .margin({ right: AppSpacing.XS });

          Column() {
            Text('当前库存')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_TERTIARY);

            Text(formatQuantity(
              typeof this.item!.quantity === 'string' ? parseFloat(this.item!.quantity) : this.item!.quantity,
              this.item!.unit
            ))
              .fontSize(AppFontSize.XL)
              .fontWeight(AppFontWeight.BOLD)
              .fontColor(AppColors.TEXT_PRIMARY)
              .margin({ top: 2 });
          }
          .alignItems(HorizontalAlign.Start);
        }
        .layoutWeight(1)
        .padding(AppSpacing.MD)
        .backgroundColor(AppColors.SUCCESS_BG)
        .borderRadius(AppRadius.LG);

        // 总价值
        Row() {
          Image(AppIconConstants.DETAIL_PRICE)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.WARNING)
            .margin({ right: AppSpacing.XS });

          Column() {
            Text('总价值')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_TERTIARY);

            Text(this.calculateTotalValue())
              .fontSize(AppFontSize.XL)
              .fontWeight(AppFontWeight.BOLD)
              .fontColor(AppColors.TEXT_PRIMARY)
              .margin({ top: 2 });
          }
          .alignItems(HorizontalAlign.Start);
        }
        .layoutWeight(1)
        .padding(AppSpacing.MD)
        .backgroundColor(AppColors.WARNING_BG)
        .borderRadius(AppRadius.LG)
        .margin({ left: AppSpacing.SM });
      }
      .width('100%');
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM);
  }

  // ========== 存放位置卡片 ==========
  @Builder LocationCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.DETAIL_LOCATION)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.PRIMARY)
            .margin({ right: AppSpacing.SM });

          Text('存放位置')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 位置信息
      Row() {
        Column() {
          Text('主位置')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Row() {
            Text(this.item!.location)
              .fontSize(AppFontSize.LG)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.TEXT_PRIMARY);
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        Column() {
          Text('子位置')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Text(this.item!.subLocation || '无')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(this.item!.subLocation ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);
      }
      .width('100%');
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM);
  }

  // ========== 日期信息卡片 ==========
  @Builder DateInfoCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.DETAIL_DATE)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.ACCENT)
            .margin({ right: AppSpacing.SM });

          Text('日期信息')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 第一行：购买日期和过期日期
      Row() {
        Column() {
          Text('购买日期')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Text(this.formatDate(this.item!.purchaseDate) || '未知')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        Column() {
          Text('到期日期')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Text(this.formatDate(this.item!.expiryDate) || '未设置')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(this.item!.expiryDate ? this.getExpiryDateColor() : AppColors.TEXT_TERTIARY);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 第二行：生产日期和保质期
      Row() {
        Column() {
          Text('生产日期')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Text(this.formatDate(this.item!.productionDate) || '未设置')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        Column() {
          Text('保质期')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Text(this.formatShelfLife())
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 第三行：剩余天数（如果有到期日期）
      if (this.item!.expiryDate) {
        Row() {
          Text('⏰')
            .fontSize(IconSize.SM)
            .margin({ right: AppSpacing.XS });

          Text(`剩余 ${formatRelativeTime(this.item!.expiryDate)}`)
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(this.getExpiryDateColor());
        }
      }
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM);
  }

  // ========== 消耗统计卡片 ==========
  @Builder ConsumptionStatsCard() {
    Column() {
      // 标题行
      Row() {
        Row() {
          Image(AppIconConstants.DETAIL_CONSUMPTION)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.ERROR)
            .margin({ right: AppSpacing.SM });

          Text('消耗统计')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);

        // 历史记录按钮
        Button() {
          Row() {
            Text('历史记录')
              .fontSize(AppFontSize.SM)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.PRIMARY);

            Text('→')
              .fontSize(14)
              .fontColor(AppColors.PRIMARY)
              .margin({ left: 2 });
          }
        }
        .backgroundColor(Color.Transparent)
        .padding(0)
        .onClick(() => {
          router.pushUrl({
            url: 'pages/UsageHistory',
            params: {
              itemId: this.item!.id,
              itemName: this.item!.name,
              itemUnit: this.item!.unit
            }
          }).catch((error: Error) => {
            console.error('导航到使用历史页面失败:', error);
          });
        });
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 统计信息
      Row() {
        // 平均日消耗
        Column() {
          Text('平均日消耗')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          if (this.item!.consumptionRate) {
            Text(this.formatConsumptionRate(this.item!.consumptionRate))
              .fontSize(AppFontSize.LG)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.TEXT_PRIMARY);
          } else {
            Text('—')
              .fontSize(AppFontSize.LG)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.TEXT_TERTIARY);
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 预计用完
        Column() {
          Text('预计用完')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Text(this.calculateExhaustionDate())
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 自动消耗
        Column() {
          Text('自动消耗')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Row() {
            Circle()
              .width(6)
              .height(6)
              .fill(this.item!.autoConsumption?.enabled ? AppColors.SUCCESS : AppColors.TEXT_TERTIARY)
              .margin({ right: 4 });

            Text(this.item!.autoConsumption?.enabled ? '已开启' : '已关闭')
              .fontSize(AppFontSize.LG)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(this.item!.autoConsumption?.enabled ? AppColors.SUCCESS : AppColors.TEXT_TERTIARY);
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);
      }
      .width('100%');
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM);
  }

  // ========== 价格信息卡片 ==========
  @Builder PriceInfoCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.DETAIL_INFO)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.INFO)
            .margin({ right: AppSpacing.SM });

          Text('价格信息')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 价格信息行
      Row() {
        Column() {
          Text('单价')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Text(this.item!.price ? `¥${this.item!.price}/${this.item!.unit}` : '未设置')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        Column() {
          Text('总价值')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ bottom: AppSpacing.XS });

          Text(this.calculateTotalValue())
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);
      }
      .width('100%');
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM);
  }

  // ========== 操作按钮 ==========
  @Builder ActionButtons() {
    Column() {
      // 使用记录按钮
      Button() {
        Row() {
          Image(AppIconConstants.DETAIL_CONSUMPTION_SPEED)
            .width(IconSize.SM)
            .height(IconSize.SM)
            .fillColor(AppColors.BG_CARD)
            .margin({ right: AppSpacing.XS });

          Text('添加使用记录')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.BG_CARD);
        }
      }
      .width('100%')
      .height(50)
      .backgroundColor(AppColors.PRIMARY)
      .borderRadius(AppRadius.LG)
      .margin({ bottom: AppSpacing.SM })
      .enabled(!this.isAddingRecord)
      .shadow(AppShadow.SM)
      .onClick(() => {
        this.showUsageRecordDialog = true;
      });

      // 删除按钮
      Button() {
        Row() {
          Image(AppIconConstants.ICON_ERROR)
            .width(IconSize.SM)
            .height(IconSize.SM)
            .fillColor(AppColors.ERROR)
            .margin({ right: AppSpacing.XS });

          Text('删除物品')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.ERROR);
        }
      }
      .width('100%')
      .height(50)
      .backgroundColor(AppColors.ERROR_BG)
      .borderRadius(AppRadius.LG)
      .onClick(() => {
        this.showDeleteDialog = true;
      });
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.SM);
  }

  // ========== 删除确认对话框 ==========
  @Builder DeleteDialog() {
    Column() {
      // 警告图标
      Row() {
        Image(AppIconConstants.ICON_ERROR)
          .width(IconSize.XXL)
          .height(IconSize.XXL)
          .fillColor(AppColors.ERROR);
      }
      .width(64)
      .height(64)
      .backgroundColor(AppColors.ERROR_BG)
      .borderRadius(AppRadius.FULL)
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: AppSpacing.LG });

      // 标题
      Text('确认删除')
        .fontSize(AppFontSize.XXL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.XS });

      // 提示信息
      Text('确定要删除这个物品吗？此操作不可恢复。')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY)
        .textAlign(TextAlign.Center)
        .margin({ bottom: AppSpacing.LG });

      // 物品名称卡片
      if (this.item) {
        Row() {
          Image(AppIconConstants.DETAIL_INFO)
            .width(IconSize.SM)
            .height(IconSize.SM)
            .fillColor(AppColors.TEXT_TERTIARY)
            .margin({ right: AppSpacing.XS });

          Text(this.item.name)
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1);
        }
        .width('100%')
        .padding(AppSpacing.MD)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.LG)
        .margin({ bottom: AppSpacing.XL });
      }

      // 操作按钮
      Row() {
        Button('取消')
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.LG)
          .layoutWeight(1)
          .height(48)
          .onClick(() => {
            this.showDeleteDialog = false;
          });

        Button('删除')
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.BG_CARD)
          .backgroundColor(AppColors.ERROR)
          .borderRadius(AppRadius.LG)
          .layoutWeight(1)
          .height(48)
          .margin({ left: AppSpacing.MD })
          .onClick(() => {
            this.deleteItem();
          });
      }
      .width('100%');

      // 加载状态
      if (this.isDeleting) {
        Row() {
          LoadingProgress()
            .width(18)
            .height(18)
            .color(AppColors.ERROR)
            .margin({ right: AppSpacing.XS });

          Text('删除中...')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY);
        }
        .margin({ top: AppSpacing.MD });
      }
    }
    .width('90%')
    .constraintSize({ maxWidth: 360 })
    .padding(AppSpacing.XXL)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.LG);
  }

  // ========== 使用记录对话框 ==========
  @Builder UsageRecordDialog() {
    Column() {
      // 顶部图标和标题
      Column() {
        // 图标背景
        Row() {
          Image(AppIconConstants.DETAIL_CONSUMPTION)
            .width(IconSize.LG)
            .height(IconSize.LG)
            .fillColor(AppColors.PRIMARY);
        }
        .width(56)
        .height(56)
        .backgroundColor(AppColors.PRIMARY + '15')
        .borderRadius(AppRadius.FULL)
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: AppSpacing.MD });

        // 标题
        Text('添加使用记录')
          .fontSize(AppFontSize.XXL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ bottom: AppSpacing.XS });

        // 物品名称
        if (this.item) {
          Text(this.item.name)
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.TEXT_SECONDARY);
        }
      }
      .width('100%')
      .margin({ bottom: AppSpacing.LG });

      // 当前库存卡片
      if (this.item) {
        Row() {
          Image(AppIconConstants.DETAIL_STOCK)
            .width(IconSize.SM)
            .height(IconSize.SM)
            .fillColor(AppColors.SUCCESS)
            .margin({ right: AppSpacing.XS });

          Text('当前库存: ')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY);

          Text(`${typeof this.item.quantity === 'string' ? this.item.quantity : this.item.quantity}${this.item.unit}`)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.SUCCESS)
            .fontWeight(AppFontWeight.MEDIUM)
            .margin({ left: AppSpacing.XS });
        }
        .width('100%')
        .padding(AppSpacing.MD)
        .backgroundColor(AppColors.SUCCESS_BG)
        .borderRadius(AppRadius.LG)
        .margin({ bottom: AppSpacing.LG });
      }

      // 使用数量输入
      Column() {
        Row() {
          Text('使用数量')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_PRIMARY)
            .fontWeight(AppFontWeight.MEDIUM);

          Text('*')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.ERROR)
            .margin({ left: 2 });
        }
        .width('100%')
        .margin({ bottom: AppSpacing.SM });

        Row() {
          // 减少按钮
          Button() {
            Image(AppIconConstants.ICON_BACK)
              .width(IconSize.SM)
              .height(IconSize.SM)
              .fillColor(AppColors.PRIMARY)
              .rotate({ angle: 180 });
          }
          .width(44)
          .height(44)
          .backgroundColor(AppColors.PRIMARY + '15')
          .borderRadius(AppRadius.MD)
          .onClick(() => {
            const currentQty = parseInt(this.usageQuantity) || 0;
            if (currentQty > 1) {
              this.usageQuantity = String(currentQty - 1);
            }
          })
          .enabled(!this.isAddingRecord);

          // 数量输入框
          TextInput({ placeholder: '1', text: this.usageQuantity })
            .type(InputType.Number)
            .fontSize(AppFontSize.XL)
            .fontWeight(AppFontWeight.BOLD)
            .fontColor(AppColors.TEXT_PRIMARY)
            .textAlign(TextAlign.Center)
            .backgroundColor(AppColors.BG_TERTIARY)
            .borderRadius(AppRadius.LG)
            .layoutWeight(1)
            .margin({ left: AppSpacing.MD, right: AppSpacing.MD })
            .enabled(!this.isAddingRecord)
            .onChange((value: string) => {
              this.usageQuantity = value;
            });

          // 增加按钮
          Button() {
            Image(AppIconConstants.ICON_ADD)
              .width(IconSize.SM)
              .height(IconSize.SM)
              .fillColor(AppColors.PRIMARY);
          }
          .width(44)
          .height(44)
          .backgroundColor(AppColors.PRIMARY + '15')
          .borderRadius(AppRadius.MD)
          .onClick(() => {
            const currentQty = parseInt(this.usageQuantity) || 0;
            const maxQty = this.item ? (typeof this.item.quantity === 'string' ? parseFloat(this.item.quantity) : this.item.quantity) : 100;
            if (currentQty < maxQty) {
              this.usageQuantity = String(currentQty + 1);
            }
          })
          .enabled(!this.isAddingRecord);
        }
        .width('100%');
      }
      .width('100%')
      .margin({ bottom: AppSpacing.LG });

      // 备注输入
      Column() {
        Text('备注')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(AppFontWeight.MEDIUM)
          .margin({ bottom: AppSpacing.SM });

        TextArea({ placeholder: '添加备注（可选）...', text: this.usageNotes })
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.LG)
          .height(80)
          .padding(AppSpacing.MD)
          .placeholderColor(AppColors.TEXT_TERTIARY)
          .enabled(!this.isAddingRecord)
          .onChange((value: string) => {
            this.usageNotes = value;
          });
      }
      .width('100%')
      .margin({ bottom: AppSpacing.XL });

      // 操作按钮
      Row() {
        Button('取消')
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.LG)
          .layoutWeight(1)
          .height(48)
          .enabled(!this.isAddingRecord)
          .onClick(() => {
            this.showUsageRecordDialog = false;
            this.usageQuantity = '1';
            this.usageNotes = '';
          });

        Button('确定')
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.BG_CARD)
          .backgroundColor(AppColors.PRIMARY)
          .borderRadius(AppRadius.LG)
          .layoutWeight(1)
          .height(48)
          .margin({ left: AppSpacing.MD })
          .enabled(!this.isAddingRecord)
          .onClick(() => {
            this.addUsageRecord();
          });
      }
      .width('100%');

      // 加载状态
      if (this.isAddingRecord) {
        Row() {
          LoadingProgress()
            .width(18)
            .height(18)
            .color(AppColors.PRIMARY)
            .margin({ right: AppSpacing.XS });

          Text('添加中...')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY);
        }
        .margin({ top: AppSpacing.MD });
      }
    }
    .width('90%')
    .constraintSize({ maxWidth: 360 })
    .padding(AppSpacing.XXL)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.LG);
  }

  // ========== 辅助方法 ==========

  private async loadItem() {
    this.loading = true;
    try {
      const params = router.getParams();
      const routeItemId = params && (params as RouterParams).itemId ? (params as RouterParams).itemId : '';
      const itemId = routeItemId || this.currentItemId;

      if (itemId) {
        this.currentItemId = itemId;

        console.log('加载物品详情，物品ID:', itemId);

        // 首先尝试从本地Store获取
        const item = itemStore.getItem(itemId);
        if (item) {
          this.item = JSON.parse(JSON.stringify(item)) as Item;
          console.log('从本地Store找到物品:', item.name);
        } else {
          // 如果本地没有，从服务器重新获取所有物品
          console.log('本地未找到物品，从服务器获取...');
          await itemStore.fetchItems();
          const fetchedItem = itemStore.getItem(itemId);
          this.item = fetchedItem ? JSON.parse(JSON.stringify(fetchedItem)) as Item : null;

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

  private async refreshItemOnShow() {
    const params = router.getParams();
    const routeItemId = params && (params as RouterParams).itemId ? (params as RouterParams).itemId : '';
    const itemId = routeItemId || this.currentItemId || (this.item && this.item.id ? this.item.id : '');

    if (!itemId) {
      return;
    }

    this.currentItemId = itemId;
    const updatedItem = itemStore.getItem(itemId);

    if (updatedItem) {
      // 返回页面时重新创建对象引用，确保界面按最新数据重渲染
      this.item = JSON.parse(JSON.stringify(updatedItem)) as Item;
      console.log('ItemDetail: 页面显示时刷新物品数据:', updatedItem.name);
      return;
    }

    await this.loadItem();
  }

  private async deleteItem() {
    if (this.isDeleting) {
      return;
    }

    this.isDeleting = true;
    try {
      await itemStore.deleteItem(this.item!.id);
      this.showDeleteDialog = false;
      router.back();
    } catch (error) {
      console.error('删除物品失败:', error);
    } finally {
      this.isDeleting = false;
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
        return AppColors.SUCCESS;
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon':
      case ItemStatus.EXPIRING:
      case 'expiring':
        return AppColors.WARNING;
      case ItemStatus.EXPIRED:
      case 'expired':
        return AppColors.ERROR;
      case ItemStatus.USED_UP:
      case 'used_up':
        return AppColors.TEXT_TERTIARY;
      default:
        return AppColors.TEXT_TERTIARY;
    }
  }

  private getStatusBgColor(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal':
        return AppColors.SUCCESS_BG;
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon':
      case ItemStatus.EXPIRING:
      case 'expiring':
        return AppColors.WARNING_BG;
      case ItemStatus.EXPIRED:
      case 'expired':
        return AppColors.ERROR_BG;
      case ItemStatus.USED_UP:
      case 'used_up':
        return AppColors.BG_TERTIARY;
      default:
        return AppColors.BG_TERTIARY;
    }
  }

  private getExpiryDateColor(): string {
    if (!this.item!.expiryDate) {
      return AppColors.TEXT_TERTIARY;
    }

    const statusStr = typeof this.item!.status === 'string' ? this.item!.status : String(this.item!.status);
    switch (statusStr) {
      case ItemStatus.EXPIRED:
      case 'expired':
        return AppColors.ERROR;
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon':
      case ItemStatus.EXPIRING:
      case 'expiring':
        return AppColors.WARNING;
      default:
        return AppColors.TEXT_PRIMARY;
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

  private formatConsumptionRate(rate: ConsumptionRate): string {
    if (!rate || !rate.quantity || !rate.unit || !rate.period) {
      return '—';
    }
    return `${rate.quantity}${rate.unit}/${rate.period}天`;
  }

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

  // 格式化日期为年月日格式
  private formatDate(dateStr: string | undefined): string {
    if (!dateStr) {
      return '';
    }

    try {
      const date = new Date(dateStr);
      const year = date.getFullYear();
      const month = String(date.getMonth() + 1).padStart(2, '0');
      const day = String(date.getDate()).padStart(2, '0');
      return `${year}-${month}-${day}`;
    } catch (e) {
      return dateStr;
    }
  }

  private formatShelfLife(): string {
    if (!this.item!.shelfLife) {
      return '未设置';
    }

    const shelfLife = parseFloat(this.item!.shelfLife.toString());
    if (isNaN(shelfLife) || shelfLife === 0) {
      return '未设置';
    }

    const unitMap: Record<string, string> = {
      'day': '天',
      'week': '周',
      'month': '月',
      'year': '年'
    };

    const unit = unitMap[this.item!.shelfLifeUnit || 'day'] || '天';
    return `${shelfLife} ${unit}`;
  }

  // 获取分类中文标签
  private getCategoryLabel(categoryValue: string): string {
    const category = ITEM_CATEGORIES.find((cat: CategoryOption) => cat.value === categoryValue);
    return category ? category.label : categoryValue;
  }

  // 添加使用记录
  private async addUsageRecord() {
    if (!this.item) {
      return;
    }

    const quantity = parseInt(this.usageQuantity) || 0;
    if (quantity <= 0) {
      console.error('使用数量必须大于0');
      return;
    }

    const currentQuantity = typeof this.item.quantity === 'string'
      ? parseFloat(this.item.quantity)
      : this.item.quantity;

    if (quantity > currentQuantity) {
      console.error('使用数量不能超过当前库存');
      return;
    }

    this.isAddingRecord = true;
    try {
      await itemStore.addUsageRecord(
        this.item.id,
        quantity,
        this.usageNotes.trim() || undefined
      );

      // 刷新物品数据
      await this.loadItem();

      // 关闭对话框并重置表单
      this.showUsageRecordDialog = false;
      this.usageQuantity = '1';
      this.usageNotes = '';

      console.log('使用记录添加成功');
    } catch (error) {
      console.error('添加使用记录失败:', error);
    } finally {
      this.isAddingRecord = false;
    }
  }
}
