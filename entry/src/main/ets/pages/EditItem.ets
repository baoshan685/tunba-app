import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { locationStore, LocationOption } from '../store/LocationStore';
import { ITEM_CATEGORIES, ITEM_UNITS, CategoryOption, UnitOption } from '../utils/Constants';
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

  // 消耗速度相关状态
  @State consumptionQuantity: string = '';
  @State consumptionUnit: string = '';
  @State consumptionPeriod: string = '';

  // 自动消耗状态
  @State autoConsumptionEnabled: boolean = false;

  // 选择器状态
  @State selectPickerVisible: boolean = false;
  @State currentPickerOptions: CategoryOption[] | UnitOption[] | LocationOption[] = [];
  @State currentPickerValue: string = '';
  @State currentPickerField: string = ''; // 标识当前正在编辑的字段

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.checkAuthentication();
    this.loadLocations();
    this.loadItem();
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
        this.InputField('物品名称', this.item!.name, (value: string) => {
          this.item!.name = value;
          this.errors.name = value.trim() ? '' : '请输入物品名称';
        }, this.errors.name);

        // 类别和品牌（两列布局）
        Row() {
          Column() {
            this.SelectField('类别', this.item!.category, ITEM_CATEGORIES, (value: string) => {
              this.item!.category = value;
            }, 'category');
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.InputField('品牌', this.item!.brand || '', (value: string) => {
              this.item!.brand = value;
            });
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 数量和单位（两列布局）
        Row() {
          Column() {
            this.InputField('数量', this.item!.quantity.toString(), (value: string) => {
              const num = parseInt(value) || 1;
              this.item!.quantity = Math.max(1, num);
            });
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.SelectField('单位', this.item!.unit, ITEM_UNITS, (value: string) => {
              this.item!.unit = value;
            }, 'unit');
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
            this.DateField('购买日期', this.formatDate(this.item!.purchaseDate), (value: string) => {
              this.item!.purchaseDate = value;
            });
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.DateField('到期日期', this.formatDate(this.item!.expiryDate), (value: string) => {
              this.item!.expiryDate = value;
            });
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
            this.SelectField('存放位置', this.item!.location, this.locationOptions, (value: string) => {
              this.item!.location = value;
            }, 'location');
          }
        }
        .layoutWeight(1)
        .margin({ right: AppSpacing.SM });

        Column() {
          this.InputField('子位置', this.item!.subLocation || '', (value: string) => {
            this.item!.subLocation = value;
          });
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
      this.InputField('价格（元）', this.item!.price?.toString() || '', (value: string) => {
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
            this.InputField('消耗速度', this.consumptionQuantity, (value: string) => {
              this.consumptionQuantity = value;
            });
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.SelectField('消耗单位', this.consumptionUnit, ITEM_UNITS, (value: string) => {
              this.consumptionUnit = value;
            }, 'consumptionUnit');
          }
          .layoutWeight(1)
          .margin({ right: AppSpacing.SM });

          Column() {
            this.SelectField('消耗周期', this.consumptionPeriod,
              ['天', '周', '月'].map((period: string): LocationOption => ({ value: period, label: period })),
              (value: string) => {
                this.consumptionPeriod = value;
              }, 'consumptionPeriod');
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

  @Builder SelectField(label: string, value: string, options: CategoryOption[] | UnitOption[] | LocationOption[],
    onChange: (value: string) => void, fieldId: string) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      Row() {
        Text(this.getDisplayLabel(options, value) || '请选择')
          .fontSize(AppFontSize.MD)
          .fontColor(value ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        // 下拉箭头 - 更精致的样式
        Row() {
          Circle()
            .width(20)
            .height(20)
            .fill(value ? AppColors.PRIMARY + '15' : AppColors.BG_TERTIARY)
            .border({
              width: value ? 0 : 1,
              color: AppColors.BORDER_BASE
            });

          Text('▼')
            .fontSize(10)
            .fontColor(value ? AppColors.PRIMARY : AppColors.TEXT_TERTIARY)
            .position({ x: value ? 4 : 3, y: value ? 4 : 4 });
        }
        .width(24)
        .height(24)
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
        this.showPicker(fieldId, options, value);
      });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  @Builder DateField(label: string, value: string, onChange: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      TextInput({ placeholder: 'YYYY-MM-DD', text: value || '' })
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 8, bottom: 8 })
        .height(44)
        .type(InputType.Normal)
        .onChange((value: string) => {
          onChange(value);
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
          ForEach(this.currentPickerOptions, (option: CategoryOption | UnitOption | LocationOption, index: number) => {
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

  // ========== 辅助方法 ==========

  private getDisplayLabel(options: CategoryOption[] | UnitOption[] | LocationOption[], value: string): string {
    const option = options.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  private showPicker(fieldId: string, options: CategoryOption[] | UnitOption[] | LocationOption[], value: string) {
    this.currentPickerField = fieldId;
    this.currentPickerOptions = options;
    this.currentPickerValue = value;
    this.selectPickerVisible = true;
  }

  private applyPickerSelection() {
    if (!this.item) return;

    switch (this.currentPickerField) {
      case 'category':
        this.item.category = this.currentPickerValue;
        break;
      case 'unit':
        this.item.unit = this.currentPickerValue;
        break;
      case 'location':
        this.item.location = this.currentPickerValue;
        break;
      case 'consumptionUnit':
        this.consumptionUnit = this.currentPickerValue;
        break;
      case 'consumptionPeriod':
        this.consumptionPeriod = this.currentPickerValue;
        break;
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

  private initializeItemStates() {
    if (this.item) {
      this.consumptionQuantity = this.item.consumptionRate?.quantity?.toString() || '';
      this.consumptionUnit = this.item.consumptionRate?.unit || '';
      this.consumptionPeriod = this.item.consumptionRate?.period?.toString() || '';
      this.autoConsumptionEnabled = this.item.autoConsumption?.enabled || false;
    }
  }

  // ========== 业务逻辑方法 ==========

  private async loadLocations() {
    this.loadingLocations = true;
    try {
      const fetchSuccess = await locationStore.fetchLocations();
      this.locationOptions = locationStore.getLocationOptions();

      if (!fetchSuccess || this.locationOptions.length === 0) {
        // API失败时，从现有物品中提取位置
        const items = itemStore.getItems();
        locationStore.initializeLocationsFromItems(items);
        this.locationOptions = locationStore.getLocationOptions();
        console.log('EditItem: 从物品中提取位置，共', this.locationOptions.length, '个');
      } else {
        console.log('EditItem: 位置选项加载完成，共', this.locationOptions.length, '个');
      }
    } catch (error) {
      console.error('EditItem: 加载位置选项失败:', error);
      // 从现有物品中提取位置
      const items = itemStore.getItems();
      locationStore.initializeLocationsFromItems(items);
      this.locationOptions = locationStore.getLocationOptions();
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
        this.item = existingItem;
        this.initializeItemStates();
      } else {
        await itemStore.fetchItems();
        const storeItem = itemStore.getItem(params.itemId);
        if (storeItem) {
          this.item = storeItem;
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

  private checkAuthentication() {
    try {
      if (!this.authStore?.isAuthenticated()) {
        this.navigateToLogin();
        return;
      }

      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
        locationStore.setAuthToken(token);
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
}
