import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { ITEM_CATEGORIES, ITEM_UNITS, COMMON_LOCATIONS, CategoryOption, UnitOption } from '../utils/Constants';
import { Item, ConsumptionRate, AutoConsumption } from '../models/ItemModel';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { ModernColors, ModernTypography, ModernSpacing, ModernRadius, ModernShadows } from '../common/ModernDesignSystem';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "../components/CompatibleIcon";
import { Icon } from '../components/IconComponents';

// 选择选项接口
interface RouterParams {
  itemId: string;
}

interface EditItemErrors {
  name?: string;
  location?: string;
}

interface SelectOption {
  value: string;
  selected: boolean;
}

interface LocationOption {
  value: string;
  label: string;
}

interface Option {
  label: string;
  value: string;
}

interface UpdateItemData {
  name: string;
  category: string;
  quantity: number;
  unit: string;
  location: string;
  brand?: string;
  price?: number | string;
  purchaseDate: string;
  expiryDate?: string;
  notes?: string;
  consumptionRate?: ConsumptionRate;
  autoConsumption?: AutoConsumption;
  barcode?: string;
  tags?: string[];
}

@Entry
@Component
struct EditItem {
  @State item: Item | null = null;
  @State loading: boolean = false;
  @State saving: boolean = false;
  @State errors: EditItemErrors = {};

  // 消耗速度相关状态
  @State consumptionQuantity: string = '';
  @State consumptionUnit: string = '';
  @State consumptionPeriod: string = '';

  // 自动消耗状态
  @State autoConsumptionEnabled: boolean = false;

  // 条码和标签
  @State barcode: string = '';
  @State tagsInput: string = '';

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
          // 现代化顶部导航栏 - 按Figma设计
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

  
  // ========== 现代化Builder方法 - 基于Figma设计 ==========

  @Builder LoadingView() {
    Column() {
      LoadingProgress()
        .width(32)
        .height(32);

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
        .fontSize(ModernTypography.TITLE_SMALL)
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

        Text('编辑物品信息')
          .fontSize(ModernTypography.TITLE_MEDIUM)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .layoutWeight(1);

      // 右侧：操作按钮
      Row() {
        // 取消按钮
        Button('取消')
          .fontSize(ModernTypography.BODY_SMALL)
          .fontColor(ModernColors.ON_SURFACE_VARIANT)
          .backgroundColor(ModernColors.SURFACE_CONTAINER)
          .borderRadius(ModernRadius.LG)
          .padding({
            left: ModernSpacing.MD,
            right: ModernSpacing.MD,
            top: ModernSpacing.SM,
            bottom: ModernSpacing.SM
          })
          .onClick(() => {
            router.back();
          });

        // 保存按钮
        Button('保存')
          .fontSize(ModernTypography.BODY_SMALL)
          .fontColor(ModernColors.ON_PRIMARY)
          .backgroundColor(ModernColors.PRIMARY)
          .borderRadius(ModernRadius.LG)
          .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.1)', offsetX: 0, offsetY: 2 })
          .padding({
            left: ModernSpacing.MD,
            right: ModernSpacing.MD,
            top: ModernSpacing.SM,
            bottom: ModernSpacing.SM
          })
          .margin({ left: ModernSpacing.SM })
          .opacity(this.saving ? 0.7 : 1)
          .onClick(() => {
            if (!this.saving) {
              this.saveItem();
            }
          });
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: ModernSpacing.MD, right: ModernSpacing.MD })
    .backgroundColor(ModernColors.SURFACE)
    .border({ width: { bottom: 0.5 }, color: ModernColors.OUTLINE });
  }

  @Builder BasicInfoCard() {
    Column() {
      // 卡片标题
      Row() {
        Column() {
          Text('🍎')
            .fontSize(20)
            .fontColor(ModernColors.PRIMARY)
        }
        .width(32)
        .height(32)
        .backgroundColor(ModernColors.PRIMARY_CONTAINER)
        .borderRadius(ModernRadius.LG)
        .justifyContent(FlexAlign.Center);

        Text('基本信息')
          .fontSize(ModernTypography.TITLE_SMALL)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 表单字段
      Column() {
        // 物品名称
        this.ModernInputField('物品名称', this.item!.name, (value: string) => {
          this.item!.name = value;
          this.errors.name = value.trim() ? '' : '请输入物品名称';
        }, this.errors.name);

        // 类别和品牌（两列布局）
        Row() {
          Column() {
            this.ModernSelectField('类别', this.item!.category, ITEM_CATEGORIES, (value: string) => {
              this.item!.category = value;
            });
          }
          .layoutWeight(1)
          .margin({ right: ModernSpacing.SM });

          Column() {
            this.ModernInputField('品牌', this.item!.brand || '', (value: string) => {
              this.item!.brand = value;
            });
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 数量和单位（两列布局）
        Row() {
          Column() {
            this.ModernInputField('数量', this.item!.quantity.toString(), (value: string) => {
              const num = parseInt(value) || 1;
              this.item!.quantity = Math.max(1, num);
            });
          }
          .layoutWeight(1)
          .margin({ right: ModernSpacing.SM });

          Column() {
            this.ModernSelectField('单位', this.item!.unit, ITEM_UNITS, (value: string) => {
              this.item!.unit = value;
            });
          }
          .layoutWeight(1);
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.05)', offsetX: 0, offsetY: 1 })
    .border({ width: 0.5, color: ModernColors.OUTLINE })
    .margin({ top: ModernSpacing.MD });
  }

  @Builder DateInfoCard() {
    Column() {
      // 卡片标题
      Row() {
        Column() {
          Text('📅')
            .fontSize(20)
            .fontColor(ModernColors.SUCCESS)
        }
        .width(32)
        .height(32)
        .backgroundColor(ModernColors.SUCCESS_CONTAINER)
        .borderRadius(ModernRadius.LG)
        .justifyContent(FlexAlign.Center);

        Text('日期信息')
          .fontSize(ModernTypography.TITLE_SMALL)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 日期字段
      Column() {
        // 购买日期和生产日期（两列布局）
        Row() {
          Column() {
            this.ModernDateField('购买日期', this.item!.purchaseDate || '', (value: string) => {
              this.item!.purchaseDate = value;
            });
          }
          .layoutWeight(1)
          .margin({ right: ModernSpacing.SM });

          Column() {
            this.ModernDateField('生产日期', this.item!.purchaseDate || '', (value: string) => {
              // Item模型中没有productionDate，暂时注释掉
              // this.item!.productionDate = value;
            });
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 保质期和到期时间（两列布局）
        Row() {
          Column() {
            this.ModernInputField('保质期（天）', '30', (value: string) => {
              const days = parseInt(value) || 0;
              // 自动计算到期时间
              if (this.item!.purchaseDate && days > 0) {
                const purchaseDate = new Date(this.item!.purchaseDate);
                const expiryDate = new Date(purchaseDate.getTime() + days * 24 * 60 * 60 * 1000);
                this.item!.expiryDate = expiryDate.toISOString().split('T')[0];
              }
            });
          }
          .layoutWeight(1)
          .margin({ right: ModernSpacing.SM });

          Column() {
            this.ModernReadOnlyField('到期时间', this.item!.expiryDate || '');
          }
          .layoutWeight(1);
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.05)', offsetX: 0, offsetY: 1 })
    .border({ width: 0.5, color: ModernColors.OUTLINE })
    .margin({ top: ModernSpacing.MD });
  }

  @Builder LocationInfoCard() {
    Column() {
      // 卡片标题
      Row() {
        Column() {
          Text('📍')
            .fontSize(20)
            .fontColor(ModernColors.WARNING)
        }
        .width(32)
        .height(32)
        .backgroundColor(ModernColors.WARNING_CONTAINER)
        .borderRadius(ModernRadius.LG)
        .justifyContent(FlexAlign.Center);

        Text('位置信息')
          .fontSize(ModernTypography.TITLE_SMALL)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 位置字段
      Row() {
        Column() {
          this.ModernSelectField('存放位置', this.item!.location, COMMON_LOCATIONS.map((loc: string): LocationOption => ({ value: loc, label: loc })), (value: string) => {
            this.item!.location = value;
          });
        }
        .layoutWeight(1)
        .margin({ right: ModernSpacing.SM });

        Column() {
          this.ModernInputField('子位置', this.item!.subLocation || '', (value: string) => {
            this.item!.subLocation = value;
          });
        }
        .layoutWeight(1);
      }
      .width('100%');
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.05)', offsetX: 0, offsetY: 1 })
    .border({ width: 0.5, color: ModernColors.OUTLINE })
    .margin({ top: ModernSpacing.MD });
  }

  @Builder PriceInfoCard() {
    Column() {
      // 卡片标题
      Row() {
        Column() {
          Text('💰')
            .fontSize(20)
            .fontColor(ModernColors.BRAND_ACCENT)
        }
        .width(32)
        .height(32)
        .backgroundColor(ModernColors.SECONDARY_CONTAINER)
        .borderRadius(ModernRadius.LG)
        .justifyContent(FlexAlign.Center);

        Text('价格信息')
          .fontSize(ModernTypography.TITLE_SMALL)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 价格字段
      this.ModernInputField('价格（元）', this.item!.price?.toString() || '', (value: string) => {
        this.item!.price = value;
      });
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.05)', offsetX: 0, offsetY: 1 })
    .border({ width: 0.5, color: ModernColors.OUTLINE })
    .margin({ top: ModernSpacing.MD });
  }

  @Builder ConsumptionSpeedCard() {
    Column() {
      // 卡片标题
      Row() {
        Column() {
          Text('⚠️')
            .fontSize(20)
            .fontColor(ModernColors.DANGER)
        }
        .width(32)
        .height(32)
        .backgroundColor(ModernColors.DANGER_CONTAINER)
        .borderRadius(ModernRadius.LG)
        .justifyContent(FlexAlign.Center);

        Text('消耗速度')
          .fontSize(ModernTypography.TITLE_SMALL)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ left: ModernSpacing.SM });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 消耗速度设置
      Column() {
        Row() {
          Column() {
            this.ModernInputField('消耗速度', this.consumptionQuantity, (value: string) => {
              this.consumptionQuantity = value;
            });
          }
          .layoutWeight(1)
          .margin({ right: ModernSpacing.SM });

          Column() {
            this.ModernSelectField('消耗单位', this.consumptionUnit, ITEM_UNITS, (value: string) => {
              this.consumptionUnit = value;
            });
          }
          .layoutWeight(1)
          .margin({ right: ModernSpacing.SM });

          Column() {
            this.ModernSelectField('消耗周期', this.consumptionPeriod,
              ['天', '周', '月'].map((period: string): LocationOption => ({ value: period, label: period })), (value: string) => {
              this.consumptionPeriod = value;
            });
          }
          .layoutWeight(1);
        }
        .width('100%');

        // 自动消耗开关
        Row() {
          Column() {
            Text('自动消耗')
              .fontSize(ModernTypography.TITLE_SMALL)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.ON_SURFACE);

            Text('根据设置的消耗速度自动减少库存')
              .fontSize(ModernTypography.BODY_SMALL)
              .fontColor(ModernColors.ON_SURFACE_VARIANT)
              .margin({ top: ModernSpacing.XS });
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);

          // 现代化开关
          Row() {
            Row() {
              Circle()
                .width(16)
                .height(16)
                .fill(this.autoConsumptionEnabled ? ModernColors.ON_PRIMARY : ModernColors.OUTLINE)
                .offset({ x: this.autoConsumptionEnabled ? 14 : 0 })
                .animation({
                  duration: 200,
                  curve: Curve.EaseInOut
                });
            }
            .width(30)
            .height(18)
            .backgroundColor(this.autoConsumptionEnabled ? ModernColors.PRIMARY : ModernColors.OUTLINE)
            .borderRadius(ModernRadius.FULL)
            .padding({ left: 2, right: 2 })
            .onClick(() => {
              this.autoConsumptionEnabled = !this.autoConsumptionEnabled;
            })
            .animation({
              duration: 200,
              curve: Curve.EaseInOut
            });
          }
          .width(32)
          .height(20)
          .justifyContent(FlexAlign.End);
        }
        .width('100%')
        .height(80)
        .padding({ left: ModernSpacing.MD, right: ModernSpacing.MD })
        .backgroundColor(ModernColors.SURFACE_CONTAINER)
        .borderRadius(ModernRadius.LG)
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .margin({ top: ModernSpacing.MD });
      }
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.XXL)
    .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.05)', offsetX: 0, offsetY: 1 })
    .border({ width: 0.5, color: ModernColors.OUTLINE })
    .margin({ top: ModernSpacing.MD });
  }

  // ========== 现代化表单组件 ==========

  @Builder ModernInputField(label: string, value: string, onChange: (value: string) => void, error?: string) {
    Column() {
      Text(label)
        .fontSize(ModernTypography.BODY_SMALL)
        .fontWeight(ModernTypography.WEIGHT_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.XS });

      TextInput({ placeholder: '', text: value || '' })
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE)
        .backgroundColor(ModernColors.SURFACE_CONTAINER)
        .borderRadius(ModernRadius.MD)
        .border({ width: 0.5, color: error ? ModernColors.DANGER : ModernColors.SURFACE })
        .padding({ left: ModernSpacing.SM, right: ModernSpacing.SM, top: 8, bottom: 8 })
        .height(36)
        .onChange((value: string) => {
          onChange(value);
        });

      if (error) {
        Text(error)
          .fontSize(ModernTypography.LABEL_SMALL)
          .fontColor(ModernColors.DANGER)
          .alignSelf(ItemAlign.Start)
          .margin({ top: ModernSpacing.XS });
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  @Builder ModernSelectField(label: string, value: string, options: CategoryOption[] | UnitOption[] | LocationOption[], onChange: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(ModernTypography.BODY_SMALL)
        .fontWeight(ModernTypography.WEIGHT_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.XS });

      Row() {
        Text(this.getDisplayLabel(options, value) || '请选择')
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .layoutWeight(1);

        Text('↓')
          .fontSize(16)
          .fontColor(ModernColors.ON_SURFACE_VARIANT)
      }
      .width('100%')
      .height(41)
      .padding({ left: ModernSpacing.SM, right: ModernSpacing.SM })
      .backgroundColor(ModernColors.SURFACE)
      .borderRadius(ModernRadius.LG)
      .border({ width: 0.5, color: ModernColors.OUTLINE })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        // TODO: 实现选择器
      });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  @Builder ModernDateField(label: string, value: string, onChange: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(ModernTypography.BODY_SMALL)
        .fontWeight(ModernTypography.WEIGHT_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.XS });

      TextInput({ placeholder: '', text: value || '' })
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE)
        .backgroundColor(ModernColors.SURFACE_CONTAINER)
        .borderRadius(ModernRadius.MD)
        .padding({ left: ModernSpacing.SM, right: ModernSpacing.SM, top: 8, bottom: 8 })
        .height(36)
        .type(InputType.Normal)
        .onChange((value: string) => {
          onChange(value);
        });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  @Builder ModernReadOnlyField(label: string, value: string) {
    Column() {
      Text(label)
        .fontSize(ModernTypography.BODY_SMALL)
        .fontWeight(ModernTypography.WEIGHT_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.XS });

      Row() {
        Text(value || '自动计算')
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE_VARIANT)
          .textAlign(TextAlign.Start)
          .layoutWeight(1);
      }
      .width('100%')
      .height(36)
      .padding({ left: ModernSpacing.SM, right: ModernSpacing.SM })
      .backgroundColor(ModernColors.SURFACE_CONTAINER)
      .borderRadius(ModernRadius.MD)
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  // ========== 辅助方法 ==========

  // 获取显示标签
  private getDisplayLabel(options: CategoryOption[] | UnitOption[] | LocationOption[], value: string): string {
    const option = options.find(opt => opt.value === value);
    return option ? option.label : value;
  }

  // ========== 业务逻辑方法 ==========

  // 初始化状态
  private initializeItemStates() {
    if (this.item) {
      this.consumptionQuantity = this.item.consumptionRate?.quantity?.toString() || '';
      this.consumptionUnit = this.item.consumptionRate?.unit || '';
      this.consumptionPeriod = this.item.consumptionRate?.period?.toString() || '';
      this.autoConsumptionEnabled = this.item.autoConsumption?.enabled || false;
    }
  }

  // 加载物品数据
  private async loadItem() {
    try {
      this.loading = true;

      const params = router.getParams() as RouterParams;
      if (!params?.itemId) {
        console.error('缺少物品ID参数');
        return;
      }

      // 从store或API获取物品数据
      const existingItem = itemStore.getItem(params.itemId);
      if (existingItem) {
        this.item = existingItem;
        this.initializeItemStates();
      } else {
        // 如果store中没有，从API获取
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

  // 保存物品
  private async saveItem() {
    if (!this.item || this.saving) return;

    // 验证必填字段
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

      // 更新消耗速度数据
      if (this.consumptionQuantity && this.consumptionUnit && this.consumptionPeriod) {
        this.item.consumptionRate = {
          quantity: parseFloat(this.consumptionQuantity),
          unit: this.consumptionUnit,
          period: parseInt(this.consumptionPeriod)
        };
      }

      // 更新自动消耗设置
      if (this.autoConsumptionEnabled) {
        this.item.autoConsumption = {
          enabled: true
        };
      } else {
        this.item.autoConsumption = {
          enabled: false
        };
      }

      // 调用API保存物品
      await itemStore.updateItem(this.item.id || '', this.item);

      console.log('物品保存成功');
      router.back();
    } catch (error) {
      console.error('保存物品失败:', error);
    } finally {
      this.saving = false;
    }
  }

  // 创建单位选项
  private createUnitOptions(): SelectOption[] {
    const options: SelectOption[] = [
      { value: this.item!.unit || '', selected: true },
      ...ITEM_UNITS.map((unit: UnitOption): SelectOption => ({ value: unit.value, selected: false }))
    ];
    return options;
  }

  // 初始化服务
  private initializeServices() {
    try {
      this.storageService = new StorageService(this.context);
      this.authStore = createAuthStore(this.storageService);
    } catch (error) {
      console.error('初始化服务失败:', error);
    }
  }

  // 检查认证状态
  private checkAuthentication() {
    try {
      if (!this.authStore?.isAuthenticated()) {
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

  // 导航到登录页面
  private navigateToLogin() {
    router.replaceUrl({
      url: 'pages/Login'
    }).catch((error: Error) => {
      console.error('导航到登录页面失败:', error);
    });
  }
}
