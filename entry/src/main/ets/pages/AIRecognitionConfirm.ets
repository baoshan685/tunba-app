import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { locationStore, LocationOption } from '../store/LocationStore';
import { ITEM_CATEGORIES, ITEM_UNITS, SHELF_LIFE_UNITS, CategoryOption, UnitOption, ShelfLifeUnitOption } from '../utils/Constants';
import { Item, ConsumptionRate, AutoConsumption, AIRecognitionInfo } from '../models/ItemModel';
import { AIItem } from '../models/ApiModels';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants, IconSize } from '../common/AppIconConstants';

// 路由参数接口
interface AIRecognitionConfirmParams {
  aiItem: AIItem;
  imageUri: string;
}

// 表单错误接口
interface ConfirmItemErrors {
  name?: string;
  location?: string;
}

/**
 * 实物识别结果确认页面
 *
 * 功能：
 * - 接收AI识别结果
 * - 显示识别的图片预览
 * - 允许用户编辑识别出的信息
 * - 保存物品到库存
 */
@Entry
@Component
struct AIRecognitionConfirm {
  // AI识别结果
  @State aiItem: AIItem | null = null;
  @State imageUri: string = '';
  @State confidence: number = 0;

  // 表单数据
  @State formData: Item = this.createEmptyItem();
  @State errors: ConfirmItemErrors = {};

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

  // 加载和保存状态
  @State loading: boolean = false;
  @State saving: boolean = false;
  @State locationOptions: LocationOption[] = [];
  @State loadingLocations: boolean = false;
  @State subLocationOptions: LocationOption[] = [];

  // 选择器状态
  @State selectPickerVisible: boolean = false;
  @State currentPickerOptions: CategoryOption[] | UnitOption[] | LocationOption[] | ShelfLifeUnitOption[] = [];
  @State currentPickerValue: string = '';
  @State currentPickerField: string = '';
  @State uiRefreshTrigger: number = 0;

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
      } else if (!this.aiItem) {
        this.EmptyView();
      } else {
        Column() {
          // 顶部导航栏
          this.ModernHeader();

          // 主要内容区域
          Scroll() {
            Column() {
              // 识别结果卡片
              this.RecognitionResultCard();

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
                .height(80);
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
      Text('确认识别结果')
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

        // 确认保存按钮
        Button('确认')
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
      Text('📷')
        .fontSize(80)
        .opacity(0.3);

      Text('识别结果加载失败')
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

  // ========== 识别结果卡片 ==========
  @Builder RecognitionResultCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.ICON_CAMERA)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.SUCCESS)
            .margin({ right: AppSpacing.SM });

          Text('识别结果')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);

        // 置信度标签
        Text(`${Math.round(this.confidence * 100)}%`)
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.BG_CARD)
          .backgroundColor(this.getConfidenceColor())
          .borderRadius(AppRadius.FULL)
          .padding({
            left: AppSpacing.SM,
            right: AppSpacing.SM,
            top: 2,
            bottom: 2
          });
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 图片预览和基本信息
      Row() {
        // 图片预览
        Image(this.imageUri)
          .width(80)
          .height(80)
          .borderRadius(AppRadius.LG)
          .objectFit(ImageFit.Cover)
          .backgroundColor(AppColors.BG_TERTIARY);

        // 识别出的基本信息
        Column() {
          Text(this.aiItem?.name || '未知物品')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis });

          if (this.aiItem?.brand) {
            Text(`品牌：${this.aiItem.brand}`)
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ top: AppSpacing.XS });
          }

          Row() {
            if (this.aiItem?.category) {
              Text(`${this.getCategoryLabel(this.aiItem.category)}`)
                .fontSize(AppFontSize.SM)
                .fontColor(AppColors.TEXT_TERTIARY)
                .padding({
                  left: AppSpacing.SM,
                  right: AppSpacing.SM,
                  top: 2,
                  bottom: 2
                })
                .backgroundColor(AppColors.BG_TERTIARY)
                .borderRadius(AppRadius.SM);
            }

            if (this.aiItem?.quantity) {
              Text(`${this.aiItem.quantity}${this.aiItem.unit}`)
                .fontSize(AppFontSize.SM)
                .fontColor(AppColors.TEXT_TERTIARY)
                .padding({
                  left: AppSpacing.SM,
                  right: AppSpacing.SM,
                  top: 2,
                  bottom: 2
                })
                .backgroundColor(AppColors.BG_TERTIARY)
                .borderRadius(AppRadius.SM)
                .margin({ left: AppSpacing.XS });
            }
          }
          .margin({ top: AppSpacing.XS });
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
        this.InputField('物品名称', this.formData.name, (value: string) => {
          this.formData.name = value;
          this.errors.name = value.trim() ? '' : '请输入物品名称';
        }, this.errors.name);

        // 类别和品牌（两列布局）
        Row() {
          Column() {
            this.SelectField('类别', ITEM_CATEGORIES, 'category');
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.InputField('品牌', this.formData.brand || '', (value: string) => {
              this.formData.brand = value;
            });
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 数量和单位（两列布局）
        Row() {
          Column() {
            this.InputField('数量', this.formData.quantity.toString(), (value: string) => {
              const num = parseInt(value) || 1;
              this.formData.quantity = Math.max(1, num);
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
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 日期字段
      Column() {
        // 购买日期和到期日期（两列布局）
        Row() {
          Column() {
            this.DateField('购买日期', 'purchaseDate');
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.DateField('到期日期', 'expiryDate');
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 生产日期
        this.DateField('生产日期', 'productionDate');

        // 保质期和保质期单位（两列布局）
        Row() {
          Column() {
            this.InputField('保质期', this.formData.shelfLife?.toString() || '', (value: string) => {
              const num = parseFloat(value);
              this.formData.shelfLife = isNaN(num) ? 0 : num;
            });
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.SelectShelfLifeUnitField('保质期单位', SHELF_LIFE_UNITS);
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
      this.InputField('价格（元）', this.formData.price?.toString() || '', (value: string) => {
        this.formData.price = value;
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
            this.InputField('消耗速度', this.consumptionQuantity, (value: string) => {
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

  @Builder InputField(label: string, value: string, onChange: (value: string) => void, error?: string) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      TextInput({ placeholder: `请输入${label}`, text: value || '' })
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .border({ width: error ? 1 : 0, color: AppColors.ERROR })
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 8, bottom: 8 })
        .height(44)
        .onChange((value: string) => {
          onChange(value);
        });

      if (error) {
        Text(error)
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

  // 获取日期字段当前值 - 直接访问 formData，确保响应式更新
  private getDateFieldValue(fieldId: string): string {
    if (!this.formData) return '';
    switch (fieldId) {
      case 'purchaseDate': return this.formData.purchaseDate || '';
      case 'productionDate': return this.formData.productionDate || '';
      case 'expiryDate': return this.formData.expiryDate || '';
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
        Text(this.getDisplayLabel(options, this.getFieldValue(fieldId)) || '请选择')
          .fontSize(AppFontSize.MD)
          .fontColor(this.getFieldValue(fieldId) ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        // 下拉箭头 - 与 EditItem 一致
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

  @Builder SelectShelfLifeUnitField(label: string, options: ShelfLifeUnitOption[]) {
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

  @Builder DateField(label: string, fieldId: string) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      // 可点击的日期显示区域 - 与 EditItem 一致
      Row() {
        Text(this.getDateFieldValue(fieldId) ? this.formatChineseDate(this.getDateFieldValue(fieldId)) : '请选择日期')
          .fontSize(AppFontSize.MD)
          .fontColor(this.getDateFieldValue(fieldId) ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .layoutWeight(1);

        // 日历图标
        Image(AppIconConstants.DETAIL_DATE)
          .width(18)
          .height(18)
          .fillColor(this.getDateFieldValue(fieldId) ? AppColors.PRIMARY : AppColors.TEXT_TERTIARY)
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
        this.showDatePickerByFieldId(label, fieldId);
      });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  // ========== 选择器对话框 ==========
  @Builder SelectPickerDialog() {
    Stack() {
      // 半透明背景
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

          Text('确定')
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.PRIMARY)
            .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: AppSpacing.SM, bottom: AppSpacing.SM })
            .borderRadius(AppRadius.MD)
            .onClick(() => {
              this.applyPickerSelection();
              this.selectPickerVisible = false;
            });
        }
        .width('100%')
        .height(56)
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM });

        // 选项列表
        List({ space: 0 }) {
          ForEach(this.currentPickerOptions, (option: CategoryOption | UnitOption | LocationOption | ShelfLifeUnitOption, index: number) => {
            ListItem() {
              Row() {
                // 左侧选中指示条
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
                  .fontColor(this.currentPickerValue === option.value ? AppColors.TEXT_PRIMARY : AppColors.TEXT_PRIMARY)
                  .fontWeight(this.currentPickerValue === option.value ? AppFontWeight.MEDIUM : AppFontWeight.REGULAR)
                  .layoutWeight(1);

                // 圆圈勾选图标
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
          }, (option: CategoryOption | UnitOption | LocationOption | ShelfLifeUnitOption) => {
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

  private createEmptyItem(): Item {
    return {
      id: '',
      name: '',
      category: ITEM_CATEGORIES[0].value,
      quantity: 1,
      unit: ITEM_UNITS[0].value,
      location: '',
      purchaseDate: new Date().toISOString().split('T')[0],
      productionDate: '',
      shelfLife: 0,
      shelfLifeUnit: '',
      status: 'normal',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      userId: ''
    };
  }

  private getDisplayLabel(options: CategoryOption[] | UnitOption[] | LocationOption[], value: string): string {
    const option = options.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  private getShelfLifeUnitDisplayLabel(options: ShelfLifeUnitOption[], value: string): string {
    const option = options.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  private getCategoryLabel(value: string): string {
    const option = ITEM_CATEGORIES.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  private getConfidenceColor(): string {
    if (this.confidence >= 0.8) {
      return AppColors.SUCCESS;
    } else if (this.confidence >= 0.5) {
      return AppColors.WARNING;
    } else {
      return AppColors.ERROR;
    }
  }

  private showPicker(
    fieldId: string,
    options: CategoryOption[] | UnitOption[] | LocationOption[] | ShelfLifeUnitOption[],
    value: string
  ) {
    this.currentPickerField = fieldId;
    this.currentPickerOptions = fieldId === 'subLocation' ? this.cloneLocationOptions(this.subLocationOptions) : options;
    this.currentPickerValue = value;
    this.uiRefreshTrigger++;
    this.selectPickerVisible = true;
  }

  private showShelfLifeUnitPicker(options: ShelfLifeUnitOption[], value: string) {
    this.currentPickerField = 'shelfLifeUnit';
    this.currentPickerOptions = options;
    this.currentPickerValue = value;
    this.selectPickerVisible = true;
  }

  private cloneLocationOptions(options: LocationOption[]): LocationOption[] {
    const clonedOptions: LocationOption[] = [];
    options.forEach((option: LocationOption): void => {
      clonedOptions.push({
        value: option.value,
        label: option.label
      });
    });
    return clonedOptions;
  }

  private applyPickerSelection() {
    switch (this.currentPickerField) {
      case 'category':
        this.formData.category = this.currentPickerValue;
        this.selectedCategory = this.currentPickerValue;
        break;
      case 'unit':
        this.formData.unit = this.currentPickerValue;
        this.selectedUnit = this.currentPickerValue;
        break;
      case 'location':
        this.formData.location = this.currentPickerValue;
        this.formData.subLocation = '';
        this.selectedLocation = this.currentPickerValue;
        this.selectedSubLocation = '';
        // 位置改变时加载子位置
        this.loadSubLocations(this.currentPickerValue);
        break;
      case 'subLocation':
        this.formData.subLocation = this.currentPickerValue;
        this.selectedSubLocation = this.currentPickerValue;
        break;
      case 'consumptionUnit':
        this.consumptionUnit = this.currentPickerValue;
        break;
      case 'consumptionPeriod':
        this.consumptionPeriod = this.currentPickerValue;
        break;
      case 'shelfLifeUnit':
        this.formData.shelfLifeUnit = this.currentPickerValue;
        this.selectedShelfLifeUnit = this.currentPickerValue;
        break;
    }

    // 深拷贝 formData 确保 ArkUI 检测到对象变化并触发重渲染
    // 注意：仅当修改了 formData 时才需要深拷贝
    if (['category', 'unit', 'location', 'subLocation', 'shelfLifeUnit'].includes(this.currentPickerField)) {
      this.formData = JSON.parse(JSON.stringify(this.formData)) as Item;
    }
    this.uiRefreshTrigger++;
  }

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

  // 显示日期选择器 - 通过 fieldId 直接更新 formData
  private showDatePickerByFieldId(fieldLabel: string, fieldId: string) {
    this.currentDatePickerField = fieldId;
    this.currentDatePickerCallback = null; // 清空回调，使用 applyDateSelectionByFieldId

    // 设置当前选择值
    const currentValue = this.getDateFieldValue(fieldId);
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
    if (this.currentDatePickerCallback) {
      const year = this.currentDatePickerValue.getFullYear();
      const month = String(this.currentDatePickerValue.getMonth() + 1).padStart(2, '0');
      const day = String(this.currentDatePickerValue.getDate()).padStart(2, '0');
      const dateStr = `${year}-${month}-${day}`;
      this.currentDatePickerCallback(dateStr);
    } else {
      // 使用 fieldId 直接更新 formData
      this.applyDateSelectionByFieldId();
    }
    this.datePickerVisible = false;
  }

  // 应用日期选择 - 通过 fieldId 直接更新 formData
  // 使用深拷贝确保 ArkUI 触发重渲染（参考 ItemDetail.ets 修复方案）
  private applyDateSelectionByFieldId() {
    const year = this.currentDatePickerValue.getFullYear();
    const month = String(this.currentDatePickerValue.getMonth() + 1).padStart(2, '0');
    const day = String(this.currentDatePickerValue.getDate()).padStart(2, '0');
    const dateStr = `${year}-${month}-${day}`;

    if (!this.formData) return;

    switch (this.currentDatePickerField) {
      case 'purchaseDate':
        this.formData.purchaseDate = dateStr;
        break;
      case 'productionDate':
        this.formData.productionDate = dateStr;
        break;
      case 'expiryDate':
        this.formData.expiryDate = dateStr;
        break;
    }

    // 深拷贝 formData 确保 ArkUI 检测到对象变化并触发重渲染
    this.formData = JSON.parse(JSON.stringify(this.formData)) as Item;
  }

  // ========== 业务逻辑方法 ==========

  private async loadParams() {
    try {
      this.loading = true;
      const params = router.getParams() as AIRecognitionConfirmParams;

      if (!params?.aiItem) {
        console.error('缺少AI识别结果参数');
        return;
      }

      this.aiItem = params.aiItem;
      this.imageUri = params.imageUri || '';
      this.confidence = params.aiItem.confidence || 0;

      // 填充表单数据
      this.populateFormData();
    } catch (error) {
      console.error('加载参数失败:', error);
    } finally {
      this.loading = false;
    }
  }

  // 将 AI 识别返回的中文保质期单位转换为 API 要求的英文值
  private normalizeShelfLifeUnit(unit: string | undefined): string {
    if (!unit) return '';

    // 如果已经是正确的英文格式，直接返回
    if (['days', 'weeks', 'months', 'years'].includes(unit)) {
      return unit;
    }

    // 中文到英文的映射
    const unitMap: Record<string, string> = {
      '天': 'days',
      '周': 'weeks',
      '月': 'months',
      '年': 'years',
      'day': 'days',
      'week': 'weeks',
      'month': 'months',
      'year': 'years'
    };

    return unitMap[unit] || '';
  }

  private populateFormData() {
    if (!this.aiItem) return;

    this.formData = {
      id: '',
      name: this.aiItem.name || '',
      category: this.aiItem.category || ITEM_CATEGORIES[0].value,
      quantity: this.aiItem.quantity || 1,
      unit: this.aiItem.unit || ITEM_UNITS[0].value,
      location: this.aiItem.location || '',
      subLocation: this.aiItem.subLocation || '',
      brand: this.aiItem.brand || '',
      price: this.aiItem.suggestedPrice || this.aiItem.price || '',
      purchaseDate: this.aiItem.purchaseDate || this.aiItem.productionDate || new Date().toISOString().split('T')[0],
      expiryDate: this.aiItem.expiryDate || '',
      productionDate: this.aiItem.productionDate || '',
      shelfLife: this.aiItem.shelfLife || 0,
      shelfLifeUnit: this.normalizeShelfLifeUnit(this.aiItem.shelfLifeUnit),
      status: 'normal',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      userId: ''
    };

    // 初始化下拉选择字段的独立状态变量
    this.selectedCategory = this.formData.category;
    this.selectedUnit = this.formData.unit;
    this.selectedLocation = this.formData.location;
    this.selectedSubLocation = this.formData.subLocation || '';
    this.selectedShelfLifeUnit = this.formData.shelfLifeUnit || '';

    // 填充消耗速度
    if (this.aiItem.consumptionRate) {
      this.consumptionQuantity = this.aiItem.consumptionRate.quantity?.toString() || '';
      this.consumptionUnit = this.aiItem.consumptionRate.unit || '';
      this.consumptionPeriod = this.aiItem.consumptionRate.period || '';
    }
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

      // 如果有预选位置，加载子位置
      if (this.selectedLocation) {
        this.loadSubLocations(this.selectedLocation);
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
    if (this.formData?.location === locationName && this.formData.subLocation) {
      optionMap.set(this.formData.subLocation, {
        value: this.formData.subLocation,
        label: this.formData.subLocation
      });
    }
    if (optionMap.size > 0) {
      this.subLocationOptions = Array.from(optionMap.values());
      this.syncSubLocationSelection();
      if (this.currentPickerField === 'subLocation') {
        this.currentPickerOptions = this.cloneLocationOptions(this.subLocationOptions);
      }
      this.uiRefreshTrigger++;
      console.log('AIRecognitionConfirm: 加载子位置选项，共', this.subLocationOptions.length, '个');
    } else {
      this.subLocationOptions = [];
      this.syncSubLocationSelection();
      if (this.currentPickerField === 'subLocation') {
        this.currentPickerOptions = [];
      }
      this.uiRefreshTrigger++;
      console.log('AIRecognitionConfirm: 该位置无子位置');
    }
  }

  private syncSubLocationSelection() {
    if (!this.formData?.subLocation) {
      this.selectedSubLocation = '';
      return;
    }

    const matched = this.subLocationOptions.find((option: LocationOption) => option.value === this.formData.subLocation);
    if (!matched) {
      this.formData.subLocation = '';
      this.selectedSubLocation = '';
    } else {
      this.selectedSubLocation = this.formData.subLocation || '';
    }
  }

  private async saveItem() {
    // 验证表单
    if (!this.formData.name.trim()) {
      this.errors.name = '请输入物品名称';
      return;
    }

    if (!this.formData.location.trim()) {
      this.errors.location = '请选择存放位置';
      return;
    }

    try {
      this.saving = true;

      // 将独立状态变量同步回 formData 对象
      this.formData.category = this.selectedCategory;
      this.formData.unit = this.selectedUnit;
      this.formData.location = this.selectedLocation;
      this.formData.subLocation = this.selectedSubLocation;
      this.formData.shelfLifeUnit = this.selectedShelfLifeUnit;

      // 设置消耗速度
      if (this.consumptionQuantity && this.consumptionUnit && this.consumptionPeriod) {
        this.formData.consumptionRate = {
          quantity: parseFloat(this.consumptionQuantity),
          unit: this.consumptionUnit,
          period: this.consumptionPeriod === '天' ? 1 : this.consumptionPeriod === '周' ? 7 : 30
        };
      }

      // 设置自动消耗
      this.formData.autoConsumption = {
        enabled: this.autoConsumptionEnabled
      };

      // 设置AI识别信息
      const aiRecognitionData: AIRecognitionInfo = {
        confidence: this.confidence,
        originalData: this.aiItem!,
        recognizedAt: new Date().toISOString()
      };
      this.formData.aiRecognition = aiRecognitionData;

      // 设置图片
      if (this.imageUri) {
        this.formData.images = [this.imageUri];
      }

      // 保存物品
      await itemStore.addItem(this.formData);

      console.log('物品保存成功');
      router.back();
    } catch (error) {
      console.error('保存物品失败:', error);
    } finally {
      this.saving = false;
    }
  }
}
