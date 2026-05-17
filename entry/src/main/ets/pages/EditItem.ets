import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { locationStore, LocationOption } from '../store/LocationStore';
import { ITEM_CATEGORIES, ITEM_UNITS, SHELF_LIFE_UNITS, CategoryOption, UnitOption, ShelfLifeUnitOption } from '../utils/Constants';
import { Item, ConsumptionRate, AutoConsumption } from '../models/ItemModel';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants, IconSize } from '../common/AppIconConstants';

interface RouterParams {
  itemId: string;
}

interface EditItemErrors {
  name?: string;
  location?: string;
}

@Entry
@Component
struct EditItem {
  @State item: Item | null = null;
  @State loading: boolean = false;
  @State saving: boolean = false;
  @State errors: EditItemErrors = {};
  @State locationOptions: LocationOption[] = [];
  @State loadingLocations: boolean = false;
  @State subLocationOptions: LocationOption[] = [];

  // 下拉选择字段的独立状态变量 - 确保选择后 UI 实时更新
  @State selectedCategory: string = '';
  @State selectedUnit: string = '';
  @State selectedLocation: string = '';
  @State selectedSubLocation: string = '';
  @State selectedShelfLifeUnit: string = '';

  // 消耗速度相关状态
  @State consumptionQuantity: string = '';
  @State consumptionUnit: string = '';
  @State consumptionPeriod: string = '';

  // 自动消耗状态
  @State autoConsumptionEnabled: boolean = false;

  // 选择器状态
  @State selectPickerVisible: boolean = false;
  @State currentPickerOptions: CategoryOption[] | UnitOption[] | LocationOption[] | ShelfLifeUnitOption[] = [];
  @State currentPickerValue: string = '';
  @State currentPickerField: string = ''; // 标识当前正在编辑的字段

  // 日期选择器状态
  @State datePickerVisible: boolean = false;
  @State currentDatePickerField: string = ''; // 标识当前正在编辑的日期字段
  @State currentDatePickerValue: Date = new Date();

  // UI 渲染触发状态 - 用于强制刷新下拉选择显示
  @State uiRefreshTrigger: number = 0;

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  // 日期选择器回调存储
  private currentDatePickerCallback: ((value: string) => void) | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.initializePage();
  }

  build() {
    Stack() {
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
              // 基本信息卡片
              this.BasicInfoCard();

              // 日期信息卡片
              this.DateInfoCard();

              // 位置信息卡片
              this.LocationInfoCard();

              // 价格信息卡片
              this.PriceInfoCard();

              // 消耗速度卡片
              this.ConsumptionSpeedCard();

              // 底部间距
              Blank()
                .height(80)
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
      Text('编辑物品')
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1)
        .margin({ left: AppSpacing.MD });

      // 右侧：操作按钮
      Row() {
        // 取消按钮
        Button('取消')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.FULL)
          .padding({
            left: AppSpacing.MD,
            right: AppSpacing.MD,
            top: AppSpacing.SM,
            bottom: AppSpacing.SM
          })
          .onClick(() => {
            router.back();
          });

        // 保存按钮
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
          .opacity(this.saving ? 0.6 : 1)
          .onClick(() => {
            if (!this.saving) {
              this.saveItem();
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
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.CATEGORY_OTHER)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.PRIMARY)
            .margin({ right: AppSpacing.SM });

          Text('基本信息')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 表单字段
      Column() {
        // 物品名称
        this.InputField('物品名称', 'name', (value: string) => {
          this.item!.name = value;
          this.errors.name = value.trim() ? '' : '请输入物品名称';
        });

        // 类别和品牌（两列布局）
        Row() {
          Column() {
            this.SelectField('类别', ITEM_CATEGORIES, 'category');
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.InputField('品牌', 'brand', (value: string) => {
              this.item!.brand = value;
            });
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 数量和单位（两列布局）
        Row() {
          Column() {
            this.InputField('数量', 'quantity', (value: string) => {
              const num = parseInt(value) || 1;
              this.item!.quantity = Math.max(1, num);
            });
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.SelectField('单位', ITEM_UNITS, 'unit');
          }
          .layoutWeight(1);
        }
        .width('100%');
      }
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

        // 到期状态标签
        if (this.item!.expiryDate) {
          Text(this.getExpiryStatusText())
            .fontSize(AppFontSize.XS)
            .fontColor(this.getExpiryStatusColor())
            .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 4, bottom: 4 })
            .backgroundColor(this.getExpiryStatusBgColor())
            .borderRadius(AppRadius.FULL);
        }
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 日期字段 - 2x2网格布局
      Column() {
        // 第一行：购买日期 + 生产日期
        Row() {
          Column() {
            this.EnhancedDateField('购买日期', 'purchaseDate', true);
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.EnhancedDateField('生产日期', 'productionDate', false);
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 第二行：保质期组合（保质期+单位） + 到期日期
        Row() {
          Column() {
            Text('保质期')
              .fontSize(AppFontSize.SM)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.TEXT_TERTIARY)
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: AppSpacing.XS });

            Row() {
              // 保质期数值
              TextInput({ placeholder: '0', text: this.item!.shelfLife?.toString() || '' })
                .fontSize(AppFontSize.MD)
                .fontColor(AppColors.TEXT_PRIMARY)
                .backgroundColor(AppColors.BG_TERTIARY)
                .borderRadius(AppRadius.MD)
                .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 8, bottom: 8 })
                .height(44)
                .type(InputType.Number)
                .layoutWeight(3)
                .onChange((value: string) => {
                  const num = parseFloat(value);
                  this.item!.shelfLife = isNaN(num) ? 0 : num;
                });

              // 保质期单位选择器（紧凑版）
              Row() {
                Text(this.getShelfLifeUnitDisplayLabel(SHELF_LIFE_UNITS, this.selectedShelfLifeUnit) || '单位')
                  .fontSize(AppFontSize.SM)
                  .fontColor(this.selectedShelfLifeUnit ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis });
              }
              .height(44)
              .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
              .backgroundColor(AppColors.BG_TERTIARY)
              .borderRadius(AppRadius.MD)
              .margin({ left: AppSpacing.SM })
              .layoutWeight(2)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.showShelfLifeUnitPicker(SHELF_LIFE_UNITS, this.selectedShelfLifeUnit);
              });
            }
            .width('100%')
            .alignItems(VerticalAlign.Center);
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.EnhancedDateField('到期日期', 'expiryDate', false, true);
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 快捷日期操作按钮
        if (!this.item!.expiryDate || this.item!.expiryDate === '') {
          Row() {
            Text('快捷设置:')
              .fontSize(AppFontSize.XS)
              .fontColor(AppColors.TEXT_TERTIARY)
              .margin({ right: AppSpacing.SM });

            this.QuickDateButton('今天', 0);
            this.QuickDateButton('明天', 1);
            this.QuickDateButton('7天后', 7);
            this.QuickDateButton('30天后', 30);
          }
          .width('100%')
          .margin({ top: AppSpacing.SM });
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

  // 获取物品日期字段值 - 直接访问 @State 变量，确保响应式更新
  private getItemDateFieldValue(fieldId: string): string {
    if (!this.item) return '';
    switch (fieldId) {
      case 'purchaseDate': return this.item.purchaseDate || '';
      case 'productionDate': return this.item.productionDate || '';
      case 'expiryDate': return this.item.expiryDate || '';
      default: return '';
    }
  }

  // 获取物品日期字段的 onChange 回调
  private getItemDateFieldCallback(fieldId: string): ((value: string) => void) {
    return (value: string) => {
      if (!this.item) return;
      switch (fieldId) {
        case 'purchaseDate':
          this.item.purchaseDate = value;
          break;
        case 'productionDate':
          this.item.productionDate = value;
          break;
        case 'expiryDate':
          this.item.expiryDate = value;
          break;
      }
    };
  }

  // ========== 增强版日期字段 ==========
  @Builder EnhancedDateField(
    label: string,
    fieldId: string,
    showQuickActions: boolean = false,
    isExpiry: boolean = false
  ) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      // 可点击的日期显示区域
      Row() {
        Text(this.getItemDateFieldValue(fieldId) ? this.formatChineseDate(this.getItemDateFieldValue(fieldId)) : '请选择日期')
          .fontSize(AppFontSize.MD)
          .fontColor(this.getItemDateFieldValue(fieldId) ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .layoutWeight(1);

        // 日历图标
        Image(AppIconConstants.DETAIL_DATE)
          .width(18)
          .height(18)
          .fillColor(this.getItemDateFieldValue(fieldId) ? AppColors.PRIMARY : AppColors.TEXT_TERTIARY)
          .margin({ left: AppSpacing.SM });
      }
      .width('100%')
      .height(44)
      .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
      .backgroundColor(AppColors.BG_TERTIARY)
      .borderRadius(AppRadius.LG)
      .border({
        width: isExpiry && this.getItemDateFieldValue(fieldId) ? 1 : 1,
        color: isExpiry && this.getItemDateFieldValue(fieldId) ? this.getExpiryInputBorderColor(this.getItemDateFieldValue(fieldId)) : AppColors.BORDER_LIGHT
      })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.showDatePicker(label, this.getItemDateFieldValue(fieldId), this.getItemDateFieldCallback(fieldId));
      });

      // 到期日期剩余天数提示
      if (isExpiry && this.getItemDateFieldValue(fieldId)) {
        Text(this.getDaysRemainingText(this.getItemDateFieldValue(fieldId)))
          .fontSize(AppFontSize.XS)
          .fontColor(this.getDaysRemainingColor(this.getItemDateFieldValue(fieldId)))
          .alignSelf(ItemAlign.Start)
          .margin({ top: AppSpacing.XS });
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  // ========== 快捷日期按钮 ==========
  @Builder QuickDateButton(label: string, daysToAdd: number) {
    Text(label)
      .fontSize(AppFontSize.XS)
      .fontColor(AppColors.PRIMARY)
      .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 6, bottom: 6 })
      .backgroundColor(AppColors.PRIMARY + '12')
      .borderRadius(AppRadius.MD)
      .margin({ right: AppSpacing.XS })
      .onClick(() => {
        const targetDate = this.addDays(daysToAdd);
        this.item!.expiryDate = targetDate;
      });
  }

  // ========== 日期状态相关方法 ==========

  // 获取到期状态文本
  private getExpiryStatusText(): string {
    if (!this.item?.expiryDate) return '';

    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const expiryDate = new Date(this.item.expiryDate);
    expiryDate.setHours(0, 0, 0, 0);

    const diffDays = Math.ceil((expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));

    if (diffDays < 0) return '已过期';
    if (diffDays === 0) return '今日到期';
    if (diffDays <= 7) return `剩${diffDays}天`;
    if (diffDays <= 30) return `剩${diffDays}天`;
    return '正常';
  }

  // 获取到期状态颜色
  private getExpiryStatusColor(): string {
    if (!this.item?.expiryDate) return AppColors.TEXT_SECONDARY;

    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const expiryDate = new Date(this.item.expiryDate);
    expiryDate.setHours(0, 0, 0, 0);

    const diffDays = Math.ceil((expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));

    if (diffDays < 0) return AppColors.ERROR;
    if (diffDays <= 7) return AppColors.WARNING;
    return AppColors.SUCCESS;
  }

  // 获取到期状态背景色
  private getExpiryStatusBgColor(): string {
    if (!this.item?.expiryDate) return AppColors.BG_TERTIARY;

    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const expiryDate = new Date(this.item.expiryDate);
    expiryDate.setHours(0, 0, 0, 0);

    const diffDays = Math.ceil((expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));

    if (diffDays < 0) return AppColors.ERROR + '15';
    if (diffDays <= 7) return AppColors.WARNING + '15';
    return AppColors.SUCCESS + '15';
  }

  // 获取到期输入框边框颜色
  private getExpiryInputBorderColor(value: string): string {
    if (!value) return AppColors.BORDER_LIGHT;

    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const expiryDate = new Date(value);
    expiryDate.setHours(0, 0, 0, 0);

    const diffDays = Math.ceil((expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));

    if (diffDays < 0) return AppColors.ERROR;
    if (diffDays <= 7) return AppColors.WARNING;
    return AppColors.SUCCESS;
  }

  // 获取剩余天数文本
  private getDaysRemainingText(value: string): string {
    if (!value) return '';

    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const expiryDate = new Date(value);
    expiryDate.setHours(0, 0, 0, 0);

    const diffDays = Math.ceil((expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));

    if (diffDays < 0) return `已过期 ${Math.abs(diffDays)} 天`;
    if (diffDays === 0) return '今日到期';
    return `剩余 ${diffDays} 天`;
  }

  // 获取剩余天数文本颜色
  private getDaysRemainingColor(value: string): string {
    if (!value) return AppColors.TEXT_TERTIARY;

    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const expiryDate = new Date(value);
    expiryDate.setHours(0, 0, 0, 0);

    const diffDays = Math.ceil((expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));

    if (diffDays < 0) return AppColors.ERROR;
    if (diffDays <= 7) return AppColors.WARNING;
    if (diffDays <= 30) return AppColors.INFO;
    return AppColors.SUCCESS;
  }

  // 添加天数到当前日期
  private addDays(days: number): string {
    const date = new Date();
    date.setDate(date.getDate() + days);
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  // ========== 位置信息卡片 ==========
  @Builder LocationInfoCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.DETAIL_LOCATION)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.WARNING)
            .margin({ right: AppSpacing.SM });

          Text('位置信息')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 位置字段
      Row() {
        Column() {
          if (this.loadingLocations) {
            Column() {
              Text('加载位置中...')
                .fontSize(AppFontSize.MD)
                .fontColor(AppColors.TEXT_SECONDARY);
            }
            .width('100%')
            .height(48)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(AppColors.BG_TERTIARY)
            .borderRadius(AppRadius.LG);
          } else {
            this.SelectField('存放位置', this.locationOptions, 'location');
          }
        }
        .layoutWeight(1)
        .margin({ right: AppSpacing.SM });

        Column() {
          this.DependentSelectField(
            '子位置',
            this.subLocationOptions,
            this.selectedLocation ? '该位置暂无子位置' : '请先选择存放位置',
            'subLocation',
            !!this.selectedLocation
          );
        }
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
          Image(AppIconConstants.DETAIL_PRICE)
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

      // 价格字段
      this.InputField('价格（元）', 'price', (value: string) => {
        this.item!.price = value;
      });
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM);
  }

  // ========== 消耗速度卡片 ==========
  @Builder ConsumptionSpeedCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.DETAIL_CONSUMPTION)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.ERROR)
            .margin({ right: AppSpacing.SM });

          Text('消耗速度')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 消耗速度设置
      Column() {
        Row() {
          Column() {
            this.InputField('消耗速度', 'consumptionQuantity', (value: string) => {
              this.consumptionQuantity = value;
            });
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.SelectField('消耗单位', ITEM_UNITS, 'consumptionUnit');
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.SelectField('消耗周期',
              ['天', '周', '月'].map((period: string): LocationOption => ({ value: period, label: period })),
              'consumptionPeriod');
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 自动消耗开关
        Row() {
          Column() {
            Text('自动消耗')
              .fontSize(AppFontSize.MD)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.TEXT_PRIMARY);

            Text('根据设置的消耗速度自动减少库存')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ top: AppSpacing.XS });
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);

          // 开关组件
          Row() {
            Row() {
              Circle()
                .width(16)
                .height(16)
                .fill(this.autoConsumptionEnabled ? AppColors.BG_CARD : AppColors.TEXT_TERTIARY)
                .offset({ x: this.autoConsumptionEnabled ? 14 : 0 })
                .animation({
                  duration: 200,
                  curve: Curve.EaseInOut
                });
            }
            .width(48)
            .height(28)
            .backgroundColor(this.autoConsumptionEnabled ? AppColors.PRIMARY : AppColors.BG_TERTIARY)
            .borderRadius(AppRadius.FULL)
            .padding({ left: 2, right: 2 })
            .onClick(() => {
              this.autoConsumptionEnabled = !this.autoConsumptionEnabled;
            })
            .animation({
              duration: 200,
              curve: Curve.EaseInOut
            });
          }
        }
        .width('100%')
        .padding(AppSpacing.MD)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.LG)
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .margin({ top: AppSpacing.MD });
      }
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM);
  }

  // ========== 表单组件 ==========

  // 获取输入字段的当前值 - 直接访问 @State 变量，确保响应式更新
  private getInputFieldValue(fieldId: string): string {
    if (!this.item) return '';
    switch (fieldId) {
      case 'name': return this.item.name || '';
      case 'brand': return this.item.brand || '';
      case 'quantity': return this.item.quantity.toString();
      case 'price': return this.item.price?.toString() || '';
      case 'notes': return this.item.notes || '';
      case 'consumptionQuantity': return this.consumptionQuantity || '';
      default: return '';
    }
  }

  // 获取输入字段的错误信息
  private getInputFieldError(fieldId: string): string {
    switch (fieldId) {
      case 'name': return this.errors.name || '';
      case 'location': return this.errors.location || '';
      default: return '';
    }
  }

  @Builder InputField(label: string, fieldId: string, onChange?: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      TextInput({ placeholder: `请输入${label}`, text: this.getInputFieldValue(fieldId) })
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .border({ width: this.getInputFieldError(fieldId) ? 1 : 0, color: AppColors.ERROR })
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 8, bottom: 8 })
        .height(44)
        .onChange((value: string) => {
          if (onChange) {
            onChange(value);
          }
        });

      if (this.getInputFieldError(fieldId)) {
        Text(this.getInputFieldError(fieldId))
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.ERROR)
          .alignSelf(ItemAlign.Start)
          .margin({ top: AppSpacing.XS });
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  // 获取下拉字段当前值 - 直接访问 @State 变量，确保响应式更新
  private getFieldValue(fieldId: string): string {
    switch (fieldId) {
      case 'category': return this.selectedCategory;
      case 'unit': return this.selectedUnit;
      case 'location': return this.selectedLocation;
      case 'subLocation': return this.selectedSubLocation;
      case 'consumptionUnit': return this.consumptionUnit;
      case 'consumptionPeriod': return this.consumptionPeriod;
      case 'shelfLifeUnit': return this.selectedShelfLifeUnit;
      default: return '';
    }
  }

  @Builder SelectField(label: string, options: CategoryOption[] | UnitOption[] | LocationOption[] | ShelfLifeUnitOption[], fieldId: string) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      Row() {
        // 直接通过 getFieldValue 访问 @State 变量，确保响应式更新
        Text(this.getDisplayLabel(options, this.getFieldValue(fieldId)) || '请选择')
          .fontSize(AppFontSize.MD)
          .fontColor(this.getFieldValue(fieldId) ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        // 下拉箭头
        Image(AppIconConstants.ICON_ARROW_DOWN)
          .width(16)
          .height(16)
          .fillColor(this.getFieldValue(fieldId) ? AppColors.PRIMARY : AppColors.TEXT_TERTIARY)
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
        this.showPicker(fieldId, options, this.getFieldValue(fieldId));
      });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  @Builder SelectShelfLifeUnitField(label: string, options: ShelfLifeUnitOption[], fieldId: string) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      Row() {
        Text(this.getShelfLifeUnitDisplayLabel(options, this.selectedShelfLifeUnit) || '请选择')
          .fontSize(AppFontSize.MD)
          .fontColor(this.selectedShelfLifeUnit ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Image(AppIconConstants.ICON_ARROW_DOWN)
          .width(16)
          .height(16)
          .fillColor(this.selectedShelfLifeUnit ? AppColors.PRIMARY : AppColors.TEXT_TERTIARY)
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
        this.showShelfLifeUnitPicker(options, this.selectedShelfLifeUnit);
      });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  @Builder DependentSelectField(
    label: string,
    options: LocationOption[],
    emptyText: string,
    fieldId: string,
    enabled: boolean
  ) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      Row() {
        // 直接通过 getFieldValue 访问 @State 变量，确保响应式更新
        Text(enabled ? (this.getDisplayLabel(options, this.getFieldValue(fieldId)) || '请选择') : emptyText)
          .fontSize(AppFontSize.MD)
          .fontColor(enabled && this.getFieldValue(fieldId) ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Image(AppIconConstants.ICON_ARROW_DOWN)
          .width(16)
          .height(16)
          .fillColor(enabled ? (this.getFieldValue(fieldId) ? AppColors.PRIMARY : AppColors.TEXT_TERTIARY) : AppColors.TEXT_TERTIARY)
          .opacity(enabled ? 1 : 0.6)
          .margin({ left: AppSpacing.SM });
      }
      .width('100%')
      .height(48)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(enabled ? AppColors.BG_TERTIARY : AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.LG)
      .border({ width: 1, color: AppColors.BORDER_LIGHT })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        if (enabled) {
          this.showPicker(fieldId, options, this.getFieldValue(fieldId));
        }
      });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  // ========== 选择器对话框 ==========
  @Builder SelectPickerDialog() {
    Stack() {
      // 半透明背景 - 深色遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.6)')
        .onClick(() => {
          this.selectPickerVisible = false;
        });

      // 底部弹出式选择器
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
              this.selectPickerVisible = false;
            });

          Blank();

          Text('请选择')
            .fontSize(AppFontSize.XL)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);

          Blank();

          // 占位，保持标题居中
          Row()
            .width(60)
            .height(32);
        }
        .width('100%')
        .height(56)
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM });

        // 选项列表
        List({ space: 0 }) {
          ForEach(this.currentPickerOptions, (option: CategoryOption | UnitOption | LocationOption | ShelfLifeUnitOption, index: number) => {
            ListItem() {
              Row() {
                // 左侧选中指示条 - 添加 uiRefreshTrigger 依赖
                if (this.currentPickerValue === option.value) {
                  Column()
                    .width(4)
                    .height(24)
                    .borderRadius(2)
                    .backgroundColor(AppColors.PRIMARY)
                    .margin({ right: AppSpacing.MD })
                    .key(`indicator-${index}-${this.uiRefreshTrigger}`);
                } else {
                  Column()
                    .width(4)
                    .height(24)
                    .margin({ right: AppSpacing.MD })
                    .key(`indicator-${index}-${this.uiRefreshTrigger}`);
                }

                Text(option.label)
                  .fontSize(AppFontSize.LG)
                  .fontColor(this.currentPickerValue === option.value ? AppColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                  .fontWeight(this.currentPickerValue === option.value ? AppFontWeight.MEDIUM : AppFontWeight.REGULAR)
                  .layoutWeight(1)
                  .key(`label-${index}-${this.uiRefreshTrigger}`);

                // 圆圈勾选图标
                Stack() {
                  Circle()
                    .width(20)
                    .height(20)
                    .fill(this.currentPickerValue === option.value ? AppColors.PRIMARY : Color.Transparent)
                    .stroke(this.currentPickerValue === option.value ? AppColors.PRIMARY : AppColors.BORDER_BASE)
                    .strokeWidth(2)
                    .key(`check-circle-${index}-${this.uiRefreshTrigger}`);

                  if (this.currentPickerValue === option.value) {
                    Text('✓')
                      .fontSize(12)
                      .fontColor(AppColors.BG_PRIMARY)
                      .fontWeight(FontWeight.Bold)
                      .key(`check-mark-${index}-${this.uiRefreshTrigger}`);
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
              .key(`option-row-${index}-${this.uiRefreshTrigger}`)
              .onClick(() => {
                // 点击选项直接生效并关闭对话框
                this.currentPickerValue = option.value;
                this.applyPickerSelection(option.value);
                this.selectPickerVisible = false;
              });
            }
          }, (option: CategoryOption | UnitOption | LocationOption): string => {
            return `${this.currentPickerField}-${option.value}-${this.uiRefreshTrigger}`;
          });
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM })
        .backgroundColor(AppColors.BG_SECONDARY)
        .borderRadius({ topLeft: AppRadius.XXL, topRight: AppRadius.XXL });

        // 底部安全区域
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

  private getDisplayLabel(options: CategoryOption[] | UnitOption[] | LocationOption[], value: string): string {
    const option = options.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  private getShelfLifeUnitDisplayLabel(options: ShelfLifeUnitOption[], value: string): string {
    const option = options.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  private showPicker(fieldId: string, options: CategoryOption[] | UnitOption[] | LocationOption[], value: string) {
    this.currentPickerField = fieldId;
    if (fieldId === 'subLocation') {
      this.currentPickerOptions = this.subLocationOptions;
    } else {
      this.currentPickerOptions = options;
    }
    // 立即设置当前值，确保选择器显示正确的选中状态
    this.currentPickerValue = value;
    // 使用 nextTick 确保状态更新后显示选择器
    this.selectPickerVisible = true;
  }

  private showShelfLifeUnitPicker(options: ShelfLifeUnitOption[], value: string) {
    this.currentPickerField = 'shelfLifeUnit';
    this.currentPickerOptions = options;
    this.currentPickerValue = value;
    this.selectPickerVisible = true;
  }

  private applyPickerSelection(selectedValue: string) {
    if (!this.item) return;

    const updatedItem = JSON.parse(JSON.stringify(this.item)) as Item;
    let shouldUpdateItem = true;

    switch (this.currentPickerField) {
      case 'category':
        updatedItem.category = selectedValue;
        this.selectedCategory = selectedValue;
        break;
      case 'unit':
        updatedItem.unit = selectedValue;
        this.selectedUnit = selectedValue;
        break;
      case 'location':
        updatedItem.location = selectedValue;
        updatedItem.subLocation = '';
        this.selectedLocation = selectedValue;
        this.selectedSubLocation = '';
        // 位置改变时加载子位置
        this.loadSubLocations(selectedValue);
        break;
      case 'subLocation':
        updatedItem.subLocation = selectedValue;
        this.selectedSubLocation = selectedValue;
        break;
      case 'consumptionUnit':
        shouldUpdateItem = false;
        this.consumptionUnit = selectedValue;
        break;
      case 'consumptionPeriod':
        shouldUpdateItem = false;
        this.consumptionPeriod = selectedValue;
        break;
      case 'shelfLifeUnit':
        updatedItem.shelfLifeUnit = selectedValue;
        this.selectedShelfLifeUnit = selectedValue;
        break;
      default:
        shouldUpdateItem = false;
        break;
    }

    if (shouldUpdateItem) {
      this.item = updatedItem;
    }

    // 增加刷新触发器，强制 UI 重新渲染下拉显示
    this.uiRefreshTrigger++;
  }

  private loadSubLocations(locationName: string) {
    const location = locationStore.findLocationByName(locationName);
    const optionMap = new Map<string, LocationOption>();
    if (location && location.subLocations && location.subLocations.length > 0) {
      location.subLocations.forEach((sub): void => {
        if (sub.name) {
          optionMap.set(sub.name, {
            value: sub.name,
            label: sub.name
          });
        }
      });
    }
    itemStore.getItems().forEach((item: Item): void => {
      if (item.location === locationName && item.subLocation) {
        optionMap.set(item.subLocation, {
          value: item.subLocation,
          label: item.subLocation
        });
      }
    });
    if (optionMap.size > 0) {
      this.subLocationOptions = Array.from(optionMap.values());
      this.syncSubLocationSelection();
      console.log('EditItem: 加载子位置选项，共', this.subLocationOptions.length, '个');
    } else {
      this.subLocationOptions = [];
      this.syncSubLocationSelection();
      console.log('EditItem: 该位置无子位置');
    }
  }

  private syncSubLocationSelection() {
    if (!this.item?.subLocation) {
      this.selectedSubLocation = '';
      return;
    }

    const matched = this.subLocationOptions.find((option: LocationOption) => option.value === this.item!.subLocation);
    if (!matched) {
      const updatedItem = JSON.parse(JSON.stringify(this.item)) as Item;
      updatedItem.subLocation = '';
      this.item = updatedItem;
      this.selectedSubLocation = '';
    } else {
      this.selectedSubLocation = this.item!.subLocation || '';
    }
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

  // 格式化日期为中文格式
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

  // 显示日期选择器
  private showDatePicker(fieldLabel: string, value: string, onChange: (value: string) => void) {
    this.currentDatePickerField = fieldLabel;
    this.currentDatePickerCallback = onChange;

    // 设置当前选择值
    if (value) {
      try {
        this.currentDatePickerValue = new Date(value);
      } catch (e) {
        this.currentDatePickerValue = new Date();
      }
    } else {
      this.currentDatePickerValue = new Date();
    }

    this.datePickerVisible = true;
  }

  // 应用日期选择
  private applyDateSelection() {
    if (this.currentDatePickerCallback) {
      const year = this.currentDatePickerValue.getFullYear();
      const month = String(this.currentDatePickerValue.getMonth() + 1).padStart(2, '0');
      const day = String(this.currentDatePickerValue.getDate()).padStart(2, '0');
      const dateStr = `${year}-${month}-${day}`;
      this.currentDatePickerCallback(dateStr);
    }
    this.datePickerVisible = false;
  }

  private initializeItemStates() {
    if (this.item) {
      // 初始化下拉选择字段的独立状态变量
      this.selectedCategory = this.item.category || '';
      this.selectedUnit = this.item.unit || '';
      this.selectedLocation = this.item.location || '';
      this.selectedSubLocation = this.item.subLocation || '';
      // 兼容旧数据：将单数形式转换为复数形式（后端 API 要求）
      this.selectedShelfLifeUnit = this.normalizeShelfLifeUnit(this.item.shelfLifeUnit || '');

      this.consumptionQuantity = this.item.consumptionRate?.quantity?.toString() || '';
      this.consumptionUnit = this.item.consumptionRate?.unit || '';
      this.consumptionPeriod = this.item.consumptionRate?.period?.toString() || '';
      this.autoConsumptionEnabled = this.item.autoConsumption?.enabled || false;
    }
  }

  // 将保质期单位标准化为复数形式（兼容旧数据）
  private normalizeShelfLifeUnit(unit: string): string {
    const unitMap: Record<string, string> = {
      'day': 'days',
      'week': 'weeks',
      'month': 'months',
      'year': 'years'
    };
    return unitMap[unit] || unit;
  }

  // ========== 业务逻辑方法 ==========

  private async loadLocations() {
    this.loadingLocations = true;
    try {
      if (itemStore.getItems().length === 0) {
        await itemStore.fetchItems();
      }
      const items = itemStore.getItems();
      const fetchSuccess = await locationStore.fetchLocations();
      this.locationOptions = locationStore.getLocationOptions();

      if (!fetchSuccess || this.locationOptions.length === 0) {
        // API失败时，从现有物品中提取位置
        locationStore.initializeLocationsFromItems(items);
        this.locationOptions = locationStore.getLocationOptions();
        console.log('EditItem: 从物品中提取位置，共', this.locationOptions.length, '个');
      } else {
        console.log('EditItem: 位置选项加载完成，共', this.locationOptions.length, '个');
      }

      if (this.item?.location) {
        this.loadSubLocations(this.item.location);
      }
    } catch (error) {
      console.error('EditItem: 加载位置选项失败:', error);
      // 从现有物品中提取位置
      const items = itemStore.getItems();
      locationStore.initializeLocationsFromItems(items);
      this.locationOptions = locationStore.getLocationOptions();
      if (this.item?.location) {
        this.loadSubLocations(this.item.location);
      }
    } finally {
      this.loadingLocations = false;
    }
  }

  private async loadItem() {
    try {
      this.loading = true;

      const params = router.getParams() as RouterParams;
      if (!params?.itemId) {
        console.error('缺少物品ID参数');
        return;
      }

      const existingItem = itemStore.getItem(params.itemId);
      if (existingItem) {
        this.item = JSON.parse(JSON.stringify(existingItem)) as Item;
        this.initializeItemStates();
        // 子位置加载延迟到 loadLocations() 完成后进行，
        // 避免在 locationStore 尚未获取数据时清空 item.subLocation
      } else {
        await itemStore.fetchItems();
        const storeItem = itemStore.getItem(params.itemId);
        if (storeItem) {
          this.item = JSON.parse(JSON.stringify(storeItem)) as Item;
          this.initializeItemStates();
        }
      }
    } catch (error) {
      console.error('加载物品失败:', error);
    } finally {
      this.loading = false;
    }
  }

  private async saveItem() {
    if (!this.item || this.saving) return;

    if (!this.item.name.trim()) {
      this.errors.name = '请输入物品名称';
      return;
    }

    if (!this.item.location.trim()) {
      this.errors.location = '请输入存放位置';
      return;
    }

    try {
      this.saving = true;

      // 将独立状态变量同步回 item 对象
      this.item.category = this.selectedCategory;
      this.item.unit = this.selectedUnit;
      this.item.location = this.selectedLocation;
      this.item.subLocation = this.selectedSubLocation;
      // 处理保质期单位：空字符串转换为 undefined，符合后端 API 要求
      this.item.shelfLifeUnit = this.selectedShelfLifeUnit.trim() !== ''
        ? this.selectedShelfLifeUnit
        : undefined;

      if (this.consumptionQuantity && this.consumptionUnit && this.consumptionPeriod) {
        this.item.consumptionRate = {
          quantity: parseFloat(this.consumptionQuantity),
          unit: this.consumptionUnit,
          period: parseInt(this.consumptionPeriod)
        };
      }

      this.item.autoConsumption = {
        enabled: this.autoConsumptionEnabled
      };

      await itemStore.updateItem(this.item.id || '', this.item);

      console.log('物品保存成功');
      router.back();
    } catch (error) {
      console.error('保存物品失败:', error);
    } finally {
      this.saving = false;
    }
  }

  private initializeServices() {
    try {
      this.storageService = new StorageService(this.context);
      this.authStore = createAuthStore(this.storageService);
    } catch (error) {
      console.error('初始化服务失败:', error);
    }
  }

  private async initializePage(): Promise<void> {
    const authenticated = await this.checkAuthentication();
    if (!authenticated) {
      return;
    }

    await this.loadItem();
    await this.loadLocations();
  }

  private async checkAuthentication(): Promise<boolean> {
    if (!this.authStore) {
      this.navigateToLogin();
      return false;
    }

    try {
      await this.authStore.restoreSession();

      if (!this.authStore.isAuthenticated()) {
        this.navigateToLogin();
        return false;
      }

      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
        locationStore.setAuthToken(token);
      }
      return true;
    } catch (error) {
      console.error('认证检查失败:', error);
      this.navigateToLogin();
      return false;
    }
  }

  private navigateToLogin() {
    router.replaceUrl({
      url: 'pages/Login'
    }).catch((error: Error) => {
      console.error('导航到登录页面失败:', error);
    });
  }
}
