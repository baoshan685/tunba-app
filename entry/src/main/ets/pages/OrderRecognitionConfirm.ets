import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { locationStore, LocationOption } from '../store/LocationStore';
import { ITEM_CATEGORIES, ITEM_UNITS, CategoryOption, UnitOption } from '../utils/Constants';
import { Item, ConsumptionRate } from '../models/ItemModel';
import { AIOrderItem, OrderRecognitionData } from '../models/ApiModels';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants, IconSize } from '../common/AppIconConstants';

// 路由参数接口
interface OrderRecognitionConfirmParams {
  orderData: OrderRecognitionData;
  imageUri: string;
}

// 订单物品项状态
interface OrderItemState {
  aiItem: AIOrderItem;
  selected: boolean;          // 是否选中保存
  expanded: boolean;          // 是否展开编辑区域
  name: string;
  category: string;
  quantity: number;
  unit: string;
  brand: string;
  price: number;
  location: string;
  purchaseDate: string;
  expiryDate: string;
}

// 表单错误接口
interface OrderConfirmErrors {
  location?: string;
}

/**
 * 订单识别结果确认页面
 *
 * 功能：
 * - 接收订单识别结果（可能包含多个物品）
 * - 显示订单截图预览
 * - 显示识别出的所有物品列表
 * - 允许用户选择要保存的物品
 * - 允许用户编辑每个物品的信息
 * - 批量保存物品到库存
 */
@Entry
@Component
struct OrderRecognitionConfirm {
  // 订单识别结果
  @State orderData: OrderRecognitionData | null = null;
  @State imageUri: string = '';
  @State totalAmount: number = 0;

  // 物品列表状态
  @State itemStates: OrderItemState[] = [];

  // 加载和保存状态
  @State loading: boolean = false;
  @State saving: boolean = false;
  @State locationOptions: LocationOption[] = [];
  @State loadingLocations: boolean = false;

  // 全局位置设置（应用于所有选中物品）
  @State globalLocation: string = '';

  // 选择器状态
  @State selectPickerVisible: boolean = false;
  @State currentPickerOptions: CategoryOption[] | UnitOption[] | LocationOption[] = [];
  @State currentPickerValue: string = '';
  @State currentPickerField: string = '';
  @State currentEditIndex: number = -1; // 当前编辑的物品索引

  // 日期选择器状态
  @State datePickerVisible: boolean = false;
  @State currentDatePickerField: string = '';
  @State currentDatePickerValue: Date = new Date();

  // 日期选择器回调存储
  private currentDatePickerCallback: ((value: string) => void) | null = null;

  async aboutToAppear() {
    await this.loadParams();
    await this.loadLocations();
  }

  build() {
    Stack() {
      if (this.loading) {
        this.LoadingView();
      } else if (!this.orderData || this.itemStates.length === 0) {
        this.EmptyView();
      } else {
        Column() {
          // 顶部导航栏
          this.ModernHeader();

          // 主要内容区域
          Scroll() {
            Column() {
              // 订单概览卡片
              this.OrderOverviewCard();

              // 全局设置卡片
              this.GlobalSettingsCard();

              // 物品列表卡片
              this.ItemListCard();

              // 底部间距
              Blank()
                .height(100);
            }
            .width('100%')
            .padding({ left: AppSpacing.MD, right: AppSpacing.MD });
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring);

          // 底部保存按钮
          this.BottomActionBar();
        }
        .width('100%')
        .height('100%')
        .backgroundColor(AppColors.BG_SECONDARY);
      }

      // 选择器对话框
      if (this.selectPickerVisible) {
        this.SelectPickerDialog();
      }

      // 日期选择器对话框
      if (this.datePickerVisible) {
        this.DatePickerDialog();
      }
    }
    .width('100%')
    .height('100%');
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
      .width(36)
      .height(36)
      .backgroundColor(AppColors.BG_CARD)
      .borderRadius(AppRadius.FULL)
      .shadow(AppShadow.SM)
      .onClick(() => {
        router.back();
      });

      // 标题
      Text('订单识别结果')
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1)
        .margin({ left: AppSpacing.MD });

      // 右侧：操作按钮
      Row() {
        // 全选/取消全选
        Button(this.allSelected ? '取消全选' : '全选')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.PRIMARY)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.FULL)
          .padding({
            left: AppSpacing.MD,
            right: AppSpacing.MD,
            top: AppSpacing.SM,
            bottom: AppSpacing.SM
          })
          .onClick(() => {
            this.toggleSelectAll();
          });

        // 确认保存按钮
        Button('保存')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.BG_CARD)
          .backgroundColor(AppColors.PRIMARY)
          .borderRadius(AppRadius.FULL)
          .shadow(AppShadow.SM)
          .padding({
            left: AppSpacing.MD,
            right: AppSpacing.MD,
            top: AppSpacing.SM,
            bottom: AppSpacing.SM
          })
          .margin({ left: AppSpacing.SM })
          .opacity(this.saving || this.selectedCount === 0 ? 0.6 : 1)
          .enabled(!this.saving && this.selectedCount > 0)
          .onClick(() => {
            if (!this.saving && this.selectedCount > 0) {
              this.saveSelectedItems();
            }
          });
      }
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
        .margin({ top: AppSpacing.SM });
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  // ========== 空视图 ==========
  @Builder EmptyView() {
    Column() {
      Text('📄')
        .fontSize(80)
        .opacity(0.3);

      Text('订单识别结果加载失败')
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

  // ========== 订单概览卡片 ==========
  @Builder OrderOverviewCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.ICON_GALLERY)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.SUCCESS)
            .margin({ right: AppSpacing.SM });

          Text('订单概览')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 订单截图预览和统计信息
      Row() {
        // 图片预览
        Image(this.imageUri)
          .width(80)
          .height(80)
          .borderRadius(AppRadius.LG)
          .objectFit(ImageFit.Cover)
          .backgroundColor(AppColors.BG_TERTIARY);

        // 订单统计信息
        Column() {
          Row() {
            Text('识别物品数')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_SECONDARY);

            Blank();

            Text(`${this.itemStates.length} 件`)
              .fontSize(AppFontSize.MD)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.TEXT_PRIMARY);
          }
          .width('100%')
          .margin({ bottom: AppSpacing.XS });

          Row() {
            Text('已选择')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_SECONDARY);

            Blank();

            Text(`${this.selectedCount} 件`)
              .fontSize(AppFontSize.MD)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.PRIMARY);
          }
          .width('100%')
          .margin({ bottom: AppSpacing.XS });

          Row() {
            Text('预估总额')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_SECONDARY);

            Blank();

            Text(`¥${this.totalAmount.toFixed(2)}`)
              .fontSize(AppFontSize.MD)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.WARNING);
          }
          .width('100%');
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: AppSpacing.MD });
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

  // ========== 全局设置卡片 ==========
  @Builder GlobalSettingsCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.DETAIL_LOCATION)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.INFO)
            .margin({ right: AppSpacing.SM });

          Text('批量设置')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 全局位置设置
      Row() {
        Column() {
          Text('统一存放位置')
            .fontSize(AppFontSize.SM)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: AppSpacing.XS });

          Text('选中此选项后，所有物品将使用同一位置')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY)
            .alignSelf(ItemAlign.Start);
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);

        if (this.loadingLocations) {
          LoadingProgress()
            .width(20)
            .height(20)
            .color(AppColors.PRIMARY);
        } else {
          Row() {
            Text(this.globalLocation ? '已设置' : '设置')
              .fontSize(AppFontSize.SM)
              .fontColor(this.globalLocation ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY);

            if (this.globalLocation) {
              Image(AppIconConstants.ICON_BACK)
                .width(12)
                .height(12)
                .fillColor(AppColors.PRIMARY)
                .margin({ left: AppSpacing.XS })
                .rotate({ angle: 180 });
            }
          }
          .padding({
            left: AppSpacing.MD,
            right: AppSpacing.MD,
            top: AppSpacing.SM,
            bottom: AppSpacing.SM
          })
          .backgroundColor(this.globalLocation ? AppColors.PRIMARY + '15' : AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.MD)
          .onClick(() => {
            this.showLocationPicker();
          });
        }
      }
      .width('100%')
      .padding(AppSpacing.MD)
      .backgroundColor(AppColors.BG_TERTIARY)
      .borderRadius(AppRadius.LG);

      if (this.globalLocation) {
        Row() {
          Image(AppIconConstants.DETAIL_LOCATION)
            .width(14)
            .height(14)
            .fillColor(AppColors.PRIMARY)
            .margin({ right: AppSpacing.XS });

          Text(`所有物品将保存至：${this.getLocationLabel(this.globalLocation)}`)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.PRIMARY)
            .layoutWeight(1);

          Button('清除')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.ERROR)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.globalLocation = '';
            });
        }
        .width('100%')
        .margin({ top: AppSpacing.SM });
      }
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM);
  }

  // ========== 物品列表卡片 ==========
  @Builder ItemListCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.TAB_ITEMS)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.PRIMARY)
            .margin({ right: AppSpacing.SM });

          Text(`物品列表 (${this.selectedCount}/${this.itemStates.length})`)
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 物品列表
      Column() {
        ForEach(this.itemStates, (itemState: OrderItemState, index: number) => {
          this.ItemCard(itemState, index);
        });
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

  // ========== 单个物品卡片 ==========
  @Builder ItemCard(itemState: OrderItemState, index: number) {
    Column() {
      Row() {
        // 选择框
        Row() {
          if (itemState.selected) {
            Image(AppIconConstants.ICON_BACK)
              .width(12)
              .height(12)
              .fillColor(AppColors.BG_CARD)
              .rotate({ angle: -45 });
          }
        }
        .width(20)
        .height(20)
        .backgroundColor(itemState.selected ? AppColors.PRIMARY : AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.SM)
        .border({
          width: 2,
          color: itemState.selected ? AppColors.PRIMARY : AppColors.BORDER_BASE
        })
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.itemStates[index].selected = !itemState.selected;
        });

        // 物品信息
        Column() {
          Text(itemState.name)
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });

          Row() {
            if (itemState.brand) {
              Text(itemState.brand)
                .fontSize(AppFontSize.SM)
                .fontColor(AppColors.TEXT_SECONDARY);
            }

            if (itemState.brand && itemState.category !== 'uncategorized') {
              Text(' · ')
                .fontSize(AppFontSize.SM)
                .fontColor(AppColors.TEXT_TERTIARY);
            }

            if (itemState.category !== 'uncategorized') {
              Text(this.getCategoryLabel(itemState.category))
                .fontSize(AppFontSize.SM)
                .fontColor(AppColors.TEXT_SECONDARY);
            }
          }
          .margin({ top: 2 });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: AppSpacing.MD });

        // 数量和价格
        Column() {
          Text(`${itemState.quantity}${itemState.unit}`)
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);

          if (itemState.price > 0) {
            Text(`¥${itemState.price.toFixed(2)}`)
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ top: 2 });
          }
        }
        .alignItems(HorizontalAlign.End);

        // 展开/编辑按钮
        Button() {
          Image(AppIconConstants.ICON_BACK)
            .width(14)
            .height(14)
            .fillColor(AppColors.TEXT_TERTIARY)
            .rotate({ angle: -90 });
        }
        .width(32)
        .height(32)
        .backgroundColor(Color.Transparent)
        .margin({ left: AppSpacing.SM })
        .onClick(() => {
          this.toggleItemExpand(index);
        });
      }
      .width('100%')
      .padding(AppSpacing.MD);

      // 展开的编辑区域
      if (itemState.expanded) {
        Column() {
          Divider()
            .color(AppColors.BORDER_LIGHT)
            .margin({ bottom: AppSpacing.MD });

          // 编辑表单
          Column() {
            // 物品名称
            this.InputFieldForItem('物品名称', itemState.name, index, 'name');

            // 品牌
            this.InputFieldForItem('品牌', itemState.brand, index, 'brand');

            // 分类选择
            this.SelectFieldForItem('分类', ITEM_CATEGORIES, index, 'category');

            // 数量和单位
            Row() {
              Column() {
                Text('数量')
                  .fontSize(AppFontSize.SM)
                  .fontWeight(AppFontWeight.MEDIUM)
                  .fontColor(AppColors.TEXT_TERTIARY)
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: AppSpacing.XS });

                Row() {
                  Button('-')
                    .fontSize(AppFontSize.MD)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .backgroundColor(AppColors.BG_TERTIARY)
                    .borderRadius(AppRadius.SM)
                    .width(32)
                    .height(32)
                    .onClick(() => {
                      if (this.itemStates[index].quantity > 1) {
                        this.itemStates[index].quantity--;
                      }
                    });

                  Text(this.itemStates[index].quantity.toString())
                    .fontSize(AppFontSize.MD)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .width(50)
                    .textAlign(TextAlign.Center);

                  Button('+')
                    .fontSize(AppFontSize.MD)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .backgroundColor(AppColors.BG_TERTIARY)
                    .borderRadius(AppRadius.SM)
                    .width(32)
                    .height(32)
                    .onClick(() => {
                      this.itemStates[index].quantity++;
                    });
                }
                .justifyContent(FlexAlign.Center);
              }
              .layoutWeight(1)
              .margin({ right: AppSpacing.SM });

              Column() {
                this.SelectFieldForItem('单位', ITEM_UNITS, index, 'unit');
              }
              .layoutWeight(1);
            }
            .width('100%');

            // 价格
            this.InputFieldForItem('价格（元）', itemState.price?.toString() || '', index, 'price');

            // 位置（如果未设置全局位置）
            if (!this.globalLocation) {
              this.SelectFieldForItem('存放位置', this.locationOptions, index, 'location');
            }

            // 购买日期
            this.DateFieldForItem('购买日期', itemState.purchaseDate, index, 'purchaseDate');

            // 到期日期
            this.DateFieldForItem('到期日期', itemState.expiryDate, index, 'expiryDate');
          }
          .width('100%');
        }
        .width('100%')
        .padding({ left: AppSpacing.MD, right: AppSpacing.MD, bottom: AppSpacing.MD });
      }
    }
    .width('100%')
    .backgroundColor(itemState.selected ? AppColors.PRIMARY + '05' : AppColors.BG_TERTIARY)
    .borderRadius(AppRadius.LG)
    .margin({ bottom: AppSpacing.SM });
  }

  // ========== 底部操作栏 ==========
  @Builder BottomActionBar() {
    Column() {
      // 统计信息
      Row() {
        Text(`已选择 ${this.selectedCount} 件物品`)
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_SECONDARY)
          .layoutWeight(1);

        Text(`总计：¥${this.calculateSelectedTotal().toFixed(2)}`)
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.PRIMARY);
      }
      .width('100%')
      .padding(AppSpacing.MD)
      .backgroundColor(AppColors.BG_CARD)
      .borderRadius(AppRadius.LG)
      .margin({ bottom: AppSpacing.MD });

      // 保存按钮
      Button(this.saving ? '保存中...' : `保存 ${this.selectedCount} 件物品`)
        .fontSize(AppFontSize.LG)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.BG_CARD)
        .backgroundColor(this.selectedCount > 0 ? AppColors.PRIMARY : AppColors.TEXT_TERTIARY)
        .borderRadius(AppRadius.MD)
        .width('100%')
        .height(48)
        .enabled(!this.saving && this.selectedCount > 0)
        .onClick(() => {
          if (!this.saving && this.selectedCount > 0) {
            this.saveSelectedItems();
          }
        });
    }
    .width('100%')
    .padding({ left: AppSpacing.LG, right: AppSpacing.LG, bottom: AppSpacing.LG })
    .backgroundColor(AppColors.BG_CARD);
  }

  // ========== 表单组件 ==========

  @Builder InputFieldForItem(label: string, value: string | number, index: number, field: string) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      TextInput({
        placeholder: `请输入${label}`,
        text: value?.toString() || ''
      })
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 8, bottom: 8 })
        .height(44)
        .onChange((value: string) => {
          this.updateItemField(index, field, value);
        });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: AppSpacing.SM });
  }

  // 获取物品字段当前值 - 直接访问 @State 数组，确保响应式更新
  private getItemFieldValue(index: number, field: string): string {
    if (index < 0 || index >= this.itemStates.length) return '';
    const item = this.itemStates[index];
    switch (field) {
      case 'category': return item.category || '';
      case 'unit': return item.unit || '';
      case 'location': return item.location || '';
      default: return '';
    }
  }

  // 获取物品日期字段当前值 - 直接访问 @State 数组，确保响应式更新
  private getItemDateFieldValue(index: number, field: string): string {
    if (index < 0 || index >= this.itemStates.length) return '';
    const item = this.itemStates[index];
    switch (field) {
      case 'purchaseDate': return item.purchaseDate || '';
      case 'expiryDate': return item.expiryDate || '';
      default: return '';
    }
  }

  @Builder SelectFieldForItem(
    label: string,
    options: CategoryOption[] | UnitOption[] | LocationOption[],
    index: number,
    field: string
  ) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      Row() {
        Text(this.getDisplayLabel(options, this.getItemFieldValue(index, field)) || '请选择')
          .fontSize(AppFontSize.MD)
          .fontColor(this.getItemFieldValue(index, field) ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        // 下拉箭头 - 与 EditItem 一致
        Image(AppIconConstants.ICON_ARROW_DOWN)
          .width(16)
          .height(16)
          .fillColor(this.getItemFieldValue(index, field) ? AppColors.PRIMARY : AppColors.TEXT_TERTIARY)
          .margin({ left: AppSpacing.SM });
      }
      .width('100%')
      .height(48)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(AppColors.BG_TERTIARY)
      .borderRadius(AppRadius.LG)
      .border({ width: 1, color: AppColors.BORDER_LIGHT })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.showPickerForItem(index, field, options, this.getItemFieldValue(index, field));
      });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: AppSpacing.SM });
  }

  @Builder DateFieldForItem(label: string, value: string, index: number, field: string) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      // 可点击的日期显示区域 - 与 EditItem 一致
      Row() {
        Text(this.getItemDateFieldValue(index, field) ? this.formatChineseDate(this.getItemDateFieldValue(index, field)) : '请选择日期')
          .fontSize(AppFontSize.MD)
          .fontColor(this.getItemDateFieldValue(index, field) ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .layoutWeight(1);

        // 日历图标
        Image(AppIconConstants.DETAIL_DATE)
          .width(18)
          .height(18)
          .fillColor(this.getItemDateFieldValue(index, field) ? AppColors.PRIMARY : AppColors.TEXT_TERTIARY)
          .margin({ left: AppSpacing.SM });
      }
      .width('100%')
      .height(44)
      .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
      .backgroundColor(AppColors.BG_TERTIARY)
      .borderRadius(AppRadius.LG)
      .border({ width: 1, color: AppColors.BORDER_LIGHT })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.showDatePickerForItem(label, index, field);
      });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: AppSpacing.SM });
  }

  // ========== 选择器对话框 ==========
  @Builder SelectPickerDialog() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.6)')
        .onClick(() => {
          this.selectPickerVisible = false;
        });

      Column() {
        Row() {
          Column()
            .width(36)
            .height(4)
            .borderRadius(2)
            .backgroundColor(AppColors.TEXT_TERTIARY)
            .margin({ top: 8, bottom: 8 });
        }
        .width('100%')
        .justifyContent(FlexAlign.Center);

        Row() {
          Text('取消')
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.TEXT_SECONDARY)
            .padding({
              left: AppSpacing.LG,
              right: AppSpacing.LG,
              top: AppSpacing.SM,
              bottom: AppSpacing.SM
            })
            .borderRadius(AppRadius.MD)
            .onClick(() => {
              this.selectPickerVisible = false;
            });

          Blank();

          Text('请选择')
            .fontSize(AppFontSize.XL)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);

          Blank();

          Text('确定')
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.PRIMARY)
            .padding({
              left: AppSpacing.LG,
              right: AppSpacing.LG,
              top: AppSpacing.SM,
              bottom: AppSpacing.SM
            })
            .borderRadius(AppRadius.MD)
            .onClick(() => {
              this.applyPickerSelection();
              this.selectPickerVisible = false;
            });
        }
        .width('100%')
        .height(56)
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM });

        List({ space: 0 }) {
          ForEach(this.currentPickerOptions, (option: CategoryOption | UnitOption | LocationOption, index: number) => {
            ListItem() {
              Row() {
                if (this.currentPickerValue === option.value) {
                  Column()
                    .width(4)
                    .height(24)
                    .borderRadius(2)
                    .backgroundColor(AppColors.PRIMARY)
                    .margin({ right: AppSpacing.MD });
                } else {
                  Column()
                    .width(4)
                    .height(24)
                    .margin({ right: AppSpacing.MD });
                }

                Text(option.label)
                  .fontSize(AppFontSize.LG)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .fontWeight(this.currentPickerValue === option.value ? AppFontWeight.MEDIUM : AppFontWeight.REGULAR)
                  .layoutWeight(1);

                Stack() {
                  Circle()
                    .width(20)
                    .height(20)
                    .fill(this.currentPickerValue === option.value ? AppColors.PRIMARY : Color.Transparent)
                    .stroke(this.currentPickerValue === option.value ? AppColors.PRIMARY : AppColors.BORDER_BASE)
                    .strokeWidth(2);

                  if (this.currentPickerValue === option.value) {
                    Text('✓')
                      .fontSize(12)
                      .fontColor(AppColors.BG_PRIMARY)
                      .fontWeight(FontWeight.Bold);
                  }
                }
                .width(24)
                .height(24);
              }
              .width('100%')
              .height(52)
              .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
              .backgroundColor(this.currentPickerValue === option.value ? AppColors.PRIMARY + '08' : AppColors.BG_PRIMARY)
              .borderRadius(AppRadius.MD)
              .margin({ top: index === 0 ? AppSpacing.SM : 0, bottom: AppSpacing.SM })
              .onClick(() => {
                this.currentPickerValue = option.value;
              });
            }
          });
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM })
        .backgroundColor(AppColors.BG_SECONDARY)
        .borderRadius({ topLeft: AppRadius.XXL, topRight: AppRadius.XXL });

        Row()
          .width('100%')
          .height(34)
          .backgroundColor(AppColors.BG_PRIMARY)
          .justifyContent(FlexAlign.Center);
      }
      .width('100%')
      .constraintSize({ maxHeight: '70%' })
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius({ topLeft: AppRadius.XXXL, topRight: AppRadius.XXXL })
      .padding({ bottom: 8 })
      .shadow({
        radius: 24,
        color: 'rgba(0, 0, 0, 0.15)',
        offsetX: 0,
        offsetY: -8
      })
      .position({ x: 0, y: 0 })
      .align(Alignment.Bottom);
    }
    .width('100%')
    .height('100%');
  }

  // ========== 日期选择器对话框 ==========
  @Builder DatePickerDialog() {
    Stack() {
      // 半透明背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.6)')
        .onClick(() => {
          this.datePickerVisible = false;
        });

      // 底部弹出式日期选择器
      Column() {
        // 拖拽指示器
        Row() {
          Column()
            .width(36)
            .height(4)
            .borderRadius(2)
            .backgroundColor(AppColors.TEXT_TERTIARY)
            .margin({ top: 8, bottom: 8 });
        }
        .width('100%')
        .justifyContent(FlexAlign.Center);

        // 标题栏
        Row() {
          Text('取消')
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.TEXT_SECONDARY)
            .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: AppSpacing.SM, bottom: AppSpacing.SM })
            .borderRadius(AppRadius.MD)
            .onClick(() => {
              this.datePickerVisible = false;
            });

          Blank();

          Text('选择日期')
            .fontSize(AppFontSize.XL)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);

          Blank();

          Text('确定')
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.PRIMARY)
            .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: AppSpacing.SM, bottom: AppSpacing.SM })
            .borderRadius(AppRadius.MD)
            .onClick(() => {
              this.applyDateSelection();
            });
        }
        .width('100%')
        .height(56)
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM });

        // 日期选择器
        DatePicker({
          start: new Date('2000-1-1'),
          end: new Date('2050-12-31'),
          selected: this.currentDatePickerValue
        })
          .onChange((value: DatePickerResult) => {
            const year = value.year ?? this.currentDatePickerValue.getFullYear();
            const month = (value.month ?? this.currentDatePickerValue.getMonth() + 1) - 1;
            const day = value.day ?? this.currentDatePickerValue.getDate();
            this.currentDatePickerValue = new Date(year, month, day);
          })
          .backgroundColor(AppColors.BG_SECONDARY)
          .layoutWeight(1);

        // 底部安全区域
        Row()
          .width('100%')
          .height(34)
          .backgroundColor(AppColors.BG_PRIMARY)
          .justifyContent(FlexAlign.Center);
      }
      .width('100%')
      .constraintSize({ maxHeight: '50%' })
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius({ topLeft: AppRadius.XXXL, topRight: AppRadius.XXXL })
      .padding({ bottom: 8 })
      .shadow({
        radius: 24,
        color: 'rgba(0, 0, 0, 0.15)',
        offsetX: 0,
        offsetY: -8
      })
      .position({ x: 0, y: 0 })
      .align(Alignment.Bottom);
    }
    .width('100%')
    .height('100%');
  }

  // ========== 辅助方法 ==========

  private get allSelected(): boolean {
    return this.itemStates.length > 0 && this.itemStates.every(item => item.selected);
  }

  private get selectedCount(): number {
    return this.itemStates.filter(item => item.selected).length;
  }

  private getDisplayLabel(options: CategoryOption[] | UnitOption[] | LocationOption[], value: string): string {
    const option = options.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  private getCategoryLabel(value: string): string {
    const option = ITEM_CATEGORIES.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  private getLocationLabel(value: string): string {
    const option = this.locationOptions.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  private toggleSelectAll() {
    const newState = !this.allSelected;
    this.itemStates = this.itemStates.map((item: OrderItemState) => {
      const updatedItem: OrderItemState = {
        aiItem: item.aiItem,
        selected: newState,
        expanded: item.expanded,
        name: item.name,
        category: item.category,
        quantity: item.quantity,
        unit: item.unit,
        brand: item.brand,
        price: item.price,
        purchaseDate: item.purchaseDate,
        expiryDate: item.expiryDate,
        location: item.location
      };
      return updatedItem;
    });
  }

  private toggleItemExpand(index: number) {
    this.itemStates[index].expanded = !this.itemStates[index].expanded;
  }

  private calculateSelectedTotal(): number {
    return this.itemStates
      .filter(item => item.selected)
      .reduce((sum, item) => sum + (item.price || 0) * item.quantity, 0);
  }

  private updateItemField(index: number, field: string, value: string) {
    switch (field) {
      case 'name':
        this.itemStates[index].name = value;
        break;
      case 'brand':
        this.itemStates[index].brand = value;
        break;
      case 'category':
        this.itemStates[index].category = value;
        break;
      case 'unit':
        this.itemStates[index].unit = value;
        break;
      case 'location':
        this.itemStates[index].location = value;
        break;
      case 'price':
        this.itemStates[index].price = parseFloat(value) || 0;
        break;
      case 'purchaseDate':
        this.itemStates[index].purchaseDate = value;
        break;
      case 'expiryDate':
        this.itemStates[index].expiryDate = value;
        break;
    }

    // 深拷贝数组元素确保 ArkUI 检测到变化并触发重渲染（参考 ItemDetail.ets 修复方案）
    const updatedStates = [...this.itemStates];
    this.itemStates = updatedStates;
  }

  private showPickerForItem(
    index: number,
    field: string,
    options: CategoryOption[] | UnitOption[] | LocationOption[],
    value: string
  ) {
    this.currentEditIndex = index;
    this.currentPickerField = field;
    this.currentPickerOptions = options;
    this.currentPickerValue = value;
    this.selectPickerVisible = true;
  }

  private showLocationPicker() {
    this.currentPickerField = 'globalLocation';
    this.currentPickerOptions = this.locationOptions;
    this.currentPickerValue = this.globalLocation;
    this.selectPickerVisible = true;
  }

  // 格式化日期为中文格式 - 与 EditItem 一致
  private formatChineseDate(dateStr: string | undefined): string {
    if (!dateStr) {
      return '';
    }

    try {
      const date = new Date(dateStr);
      const year = date.getFullYear();
      const month = String(date.getMonth() + 1).padStart(2, '0');
      const day = String(date.getDate()).padStart(2, '0');
      return `${year}年${month}月${day}日`;
    } catch (e) {
      return dateStr;
    }
  }

  // 显示日期选择器 - 与 EditItem 一致
  private showDatePickerForItem(fieldLabel: string, index: number, field: string) {
    this.currentDatePickerField = field;
    this.currentEditIndex = index;

    // 设置当前选择值
    const currentValue = this.getItemDateFieldValue(index, field);
    if (currentValue) {
      try {
        this.currentDatePickerValue = new Date(currentValue);
      } catch (e) {
        this.currentDatePickerValue = new Date();
      }
    } else {
      this.currentDatePickerValue = new Date();
    }

    this.datePickerVisible = true;
  }

  // 应用日期选择 - 与 EditItem 一致
  private applyDateSelection() {
    const year = this.currentDatePickerValue.getFullYear();
    const month = String(this.currentDatePickerValue.getMonth() + 1).padStart(2, '0');
    const day = String(this.currentDatePickerValue.getDate()).padStart(2, '0');
    const dateStr = `${year}-${month}-${day}`;

    if (this.currentPickerField && this.currentEditIndex >= 0) {
      this.updateItemField(this.currentEditIndex, this.currentPickerField, dateStr);
    }

    this.datePickerVisible = false;
  }

  private applyPickerSelection() {
    if (this.currentPickerField === 'globalLocation') {
      this.globalLocation = this.currentPickerValue;
      return;
    }

    if (this.currentEditIndex >= 0) {
      // 通过重新赋值整个数组元素来触发 @State 响应式更新
      const updatedStates = [...this.itemStates];
      const idx = this.currentEditIndex;
      const updatedItem: OrderItemState = {
        aiItem: updatedStates[idx].aiItem,
        selected: updatedStates[idx].selected,
        expanded: updatedStates[idx].expanded,
        name: updatedStates[idx].name,
        category: updatedStates[idx].category,
        quantity: updatedStates[idx].quantity,
        unit: updatedStates[idx].unit,
        brand: updatedStates[idx].brand,
        price: updatedStates[idx].price,
        location: updatedStates[idx].location,
        purchaseDate: updatedStates[idx].purchaseDate,
        expiryDate: updatedStates[idx].expiryDate
      };

      switch (this.currentPickerField) {
        case 'category':
          updatedItem.category = this.currentPickerValue;
          break;
        case 'unit':
          updatedItem.unit = this.currentPickerValue;
          break;
        case 'location':
          updatedItem.location = this.currentPickerValue;
          break;
      }

      updatedStates[idx] = updatedItem;
      this.itemStates = updatedStates;
    }
  }

  // ========== 业务逻辑方法 ==========

  private async loadParams() {
    try {
      this.loading = true;
      const params = router.getParams() as OrderRecognitionConfirmParams;

      if (!params?.orderData) {
        console.error('缺少订单识别结果参数');
        return;
      }

      this.orderData = params.orderData;
      this.imageUri = params.imageUri || '';

      // 初始化物品状态
      this.initializeItemStates();
    } catch (error) {
      console.error('加载参数失败:', error);
    } finally {
      this.loading = false;
    }
  }

  private initializeItemStates() {
    if (!this.orderData?.items) return;

    const today = new Date().toISOString().split('T')[0];

    this.itemStates = this.orderData.items.map((aiItem: AIOrderItem): OrderItemState => {
      const itemState: OrderItemState = {
        aiItem: aiItem,
        selected: true,
        expanded: false,
        name: aiItem.name || '',
        category: aiItem.category || ITEM_CATEGORIES[0].value,
        quantity: aiItem.quantity || 1,
        unit: aiItem.unit || ITEM_UNITS[0].value,
        brand: aiItem.brand || '',
        price: aiItem.price || 0,
        location: '',
        purchaseDate: aiItem.purchaseDate || today,
        expiryDate: aiItem.expiryDate || ''
      };
      return itemState;
    });

    // 计算总金额
    this.totalAmount = this.itemStates.reduce((sum, item) => sum + (item.price || 0) * item.quantity, 0);
  }

  private async loadLocations() {
    this.loadingLocations = true;
    try {
      const fetchSuccess = await locationStore.fetchLocations();
      this.locationOptions = locationStore.getLocationOptions();

      if (!fetchSuccess || this.locationOptions.length === 0) {
        const items = itemStore.getItems();
        locationStore.initializeLocationsFromItems(items);
        this.locationOptions = locationStore.getLocationOptions();
      }
    } catch (error) {
      console.error('加载位置选项失败:', error);
      const items = itemStore.getItems();
      locationStore.initializeLocationsFromItems(items);
      this.locationOptions = locationStore.getLocationOptions();
    } finally {
      this.loadingLocations = false;
    }
  }

  private async saveSelectedItems() {
    // 验证是否有选中的物品
    const selectedItems = this.itemStates.filter(item => item.selected);
    if (selectedItems.length === 0) {
      return;
    }

    // 验证位置
    if (!this.globalLocation) {
      const hasEmptyLocation = selectedItems.some(item => !item.location.trim());
      if (hasEmptyLocation) {
        // 显示提示：请设置存放位置
        console.error('请为所有物品设置存放位置');
        return;
      }
    }

    try {
      this.saving = true;

      // 逐个保存物品
      for (const itemState of selectedItems) {
        const item: Item = {
          id: '',
          name: itemState.name,
          category: itemState.category,
          quantity: itemState.quantity,
          unit: itemState.unit,
          location: this.globalLocation || itemState.location,
          brand: itemState.brand || '',
          price: itemState.price?.toString() || '',
          purchaseDate: itemState.purchaseDate,
          expiryDate: itemState.expiryDate,
          status: 'normal',
          createdAt: new Date().toISOString(),
          updatedAt: new Date().toISOString(),
          userId: ''
        };

        await itemStore.addItem(item);
      }

      console.log(`成功保存 ${selectedItems.length} 件物品`);

      // 返回上一页
      router.back();
    } catch (error) {
      console.error('保存物品失败:', error);
    } finally {
      this.saving = false;
    }
  }
}
