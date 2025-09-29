import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { ITEM_CATEGORIES, ITEM_UNITS, COMMON_LOCATIONS } from '../utils/Constants';
import { Item, ConsumptionRate, AutoConsumption } from '../models/ItemModel';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';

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
            Button('取消')
              .fontSize(14)
              .fontColor('#6B7280')
              .backgroundColor('transparent')
              .onClick(() => {
                router.back();
              });

            Text('编辑物品')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
              .layoutWeight(1)
              .textAlign(TextAlign.Center);

            Text('保存')
              .fontSize(14)
              .fontColor('#3B82F6')
              .opacity(this.saving ? 0.5 : 1)
              .onClick(() => {
                if (!this.saving) {
                  this.saveItem();
                }
              });
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF');

          // 表单内容
          Scroll() {
            Column() {
              // 基本信息
              this.FormSection('基本信息');

              // 物品名称
              this.FormField('物品名称 *', '请输入物品名称', this.item!.name, (value: string) => {
                this.item!.name = value;
                this.errors.name = value.trim() ? '' : '请输入物品名称';
              }, this.errors.name);

              // 品牌
              this.FormField('品牌', '请输入品牌（可选）', this.item!.brand || '', (value: string) => {
                this.item!.brand = value;
              });

              // 价格
              this.FormField('价格', '请输入价格（可选）', this.item!.price?.toString() || '', (value: string) => {
                this.item!.price = value;
              });

              // 分类选择
              this.FormSelect('分类 *', this.item!.category, ITEM_CATEGORIES, (value: string) => {
                this.item!.category = value;
              });

              // 数量和单位
              Row() {
                Column() {
                  Text('数量 *')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#374151')
                    .alignSelf(ItemAlign.Start);

                  Row() {
                    Button('-')
                      .fontSize(16)
                      .fontColor('#6B7280')
                      .backgroundColor('#F3F4F6')
                      .borderRadius(4)
                      .width(32)
                      .height(32)
                      .onClick(() => {
                        const quantity = typeof this.item!.quantity === 'string' ? parseFloat(this.item!.quantity) : this.item!.quantity;
                        if (quantity > 1) {
                          this.item!.quantity = quantity - 1;
                        }
                      });

                    TextInput({ placeholder: '1', text: this.item!.quantity.toString() })
                      .fontSize(14)
                      .textAlign(TextAlign.Center)
                      .backgroundColor('#F3F4F6')
                      .borderRadius(4)
                      .width(60)
                      .height(32)
                      .type(InputType.Number)
                      .onChange((value: string) => {
                        const num = parseInt(value) || 1;
                        this.item!.quantity = Math.max(1, num);
                      });

                    Button('+')
                      .fontSize(16)
                      .fontColor('#6B7280')
                      .backgroundColor('#F3F4F6')
                      .borderRadius(4)
                      .width(32)
                      .height(32)
                      .onClick(() => {
                        const quantity = typeof this.item!.quantity === 'string' ? parseFloat(this.item!.quantity) : this.item!.quantity;
                        this.item!.quantity = quantity + 1;
                      });
                  }
                  .justifyContent(FlexAlign.Center);
                }
                .layoutWeight(1);

                // 单位选择
                Column() {
                  Text('单位 *')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#374151')
                    .alignSelf(ItemAlign.Start);

                  Select(this.createUnitOptions())
                    .selected(0)
                    .font({ size: 14 })
                    .onSelect((index: number, value: string) => {
                      if (index === 0) {
                        this.item!.unit = this.item!.unit;
                      } else {
                        this.item!.unit = ITEM_UNITS[index - 1].value;
                      }
                    });
                }
                .layoutWeight(1);
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              .margin({ bottom: 16 });

              // 存储位置
              this.FormField('存储位置 *', '请输入存储位置', this.item!.location, (value: string) => {
                this.item!.location = value;
                this.errors.location = value.trim() ? '' : '请输入存储位置';
              }, this.errors.location);

              // 时间信息
              this.FormSection('时间信息');

              // 购买日期
              this.FormDate('购买日期', this.item!.purchaseDate, (date: string) => {
                this.item!.purchaseDate = date;
              });

              // 到期日期
              this.FormDate('到期日期', this.item!.expiryDate || '', (date: string) => {
                this.item!.expiryDate = date;
              }, true);

              // 消耗速度设置
              this.FormSection('消耗速度设置');

              // 消耗速度
              Row() {
                Column() {
                  Text('消耗数量')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#374151')
                    .alignSelf(ItemAlign.Start);

                  TextInput({ placeholder: '1', text: this.consumptionQuantity })
                    .fontSize(14)
                    .textAlign(TextAlign.Center)
                    .backgroundColor('#F3F4F6')
                    .borderRadius(4)
                    .width(60)
                    .height(32)
                    .type(InputType.Number)
                    .onChange((value: string) => {
                      this.consumptionQuantity = value;
                    });
                }
                .layoutWeight(1);

                // 消耗单位
                Column() {
                  Text('消耗单位')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#374151')
                    .alignSelf(ItemAlign.Start);

                  Select(this.createConsumptionUnitOptions())
                    .selected(0)
                    .font({ size: 14 })
                    .onSelect((index: number, value: string) => {
                      if (index === 0) {
                        this.consumptionUnit = this.consumptionUnit;
                      } else {
                        this.consumptionUnit = ITEM_UNITS[index - 1].value;
                      }
                    });
                }
                .layoutWeight(1);

                // 消耗周期
                Column() {
                  Text('消耗周期(天)')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#374151')
                    .alignSelf(ItemAlign.Start);

                  TextInput({ placeholder: '1', text: this.consumptionPeriod })
                    .fontSize(14)
                    .textAlign(TextAlign.Center)
                    .backgroundColor('#F3F4F6')
                    .borderRadius(4)
                    .width(60)
                    .height(32)
                    .type(InputType.Number)
                    .onChange((value: string) => {
                      this.consumptionPeriod = value;
                    });
                }
                .layoutWeight(1);
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              .margin({ bottom: 16 });

              // 自动消耗设置
              Row() {
                Text('自动消耗')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#374151')
                  .layoutWeight(1);

                Toggle({ type: ToggleType.Switch, isOn: this.autoConsumptionEnabled })
                  .onChange((isOn: boolean) => {
                    this.autoConsumptionEnabled = isOn;
                  });
              }
              .width('100%')
              .margin({ bottom: 16 });

              // 条码和标签
              this.FormSection('其他信息');

              // 条码
              this.FormField('条码', '请输入条码（可选）', this.barcode, (value: string) => {
                this.barcode = value;
              });

              // 标签
              Column() {
                Text('标签')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#374151')
                  .alignSelf(ItemAlign.Start);

                TextInput({ placeholder: '请输入标签，用逗号分隔', text: this.tagsInput })
                  .fontSize(14)
                  .fontColor('#374151')
                  .backgroundColor('#F3F4F6')
                  .borderRadius(8)
                  .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                  .height(40)
                  .onChange((value: string) => {
                    this.tagsInput = value;
                  });
              }
              .width('100%')
              .margin({ bottom: 16 });

              // 备注
              this.FormSection('备注');

              TextArea({ placeholder: '请输入备注信息（可选）', text: this.item!.notes || '' })
                .fontSize(14)
                .fontColor('#374151')
                .backgroundColor('#F3F4F6')
                .borderRadius(8)
                .padding(12)
                .height(80)
                .onChange((value: string) => {
                  this.item!.notes = value;
                });
            }
            .width('100%')
            .padding(16);
          }
          .layoutWeight(1);

          // 底部保存按钮
          Row() {
            Button(this.saving ? '保存中...' : '保存修改')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .backgroundColor('#3B82F6')
              .borderRadius(8)
              .padding({ left: 24, right: 24, top: 12, bottom: 12 })
              .width('100%')
              .enabled(!this.saving)
              .onClick(() => {
                this.saveItem();
              });
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF');
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F9FAFB');
      }
    }
    .width('100%')
    .height('100%');
  }

  @Builder FormSection(title: string) {
    Text(title)
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
      .fontColor('#1F2937')
      .margin({ top: 16, bottom: 12 });
  }

  @Builder FormField(
    label: string,
    placeholder: string,
    value: string,
    onChange: (value: string) => void,
    error?: string
  ) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#374151')
        .alignSelf(ItemAlign.Start);

      TextInput({ placeholder: placeholder, text: value || '' })
        .fontSize(14)
        .fontColor('#374151')
        .backgroundColor('#F3F4F6')
        .borderRadius(8)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .height(40)
        .onChange((value: string) => {
          onChange(value);
        });

      if (error) {
        Text(error)
          .fontSize(12)
          .fontColor('#EF4444')
          .alignSelf(ItemAlign.Start)
          .margin({ top: 4 });
      }
    }
    .width('100%')
    .margin({ bottom: 16 });
  }

  @Builder FormSelect(
    label: string,
    currentValue: string,
    options: Option[],
    onValueChange: (value: string) => void
  ) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#374151')
        .alignSelf(ItemAlign.Start);

      Select(this.createFormSelectOptions(currentValue, options))
        .selected(0)
        .font({ size: 14 })
        .onSelect((index: number, value: string) => {
          onValueChange(options[index].value);
        });
    }
    .width('100%')
    .margin({ bottom: 16 });
  }

  @Builder FormDate(
    label: string,
    value: string,
    onChange: (date: string) => void,
    optional: boolean = false
  ) {
    Column() {
      Text(label + (optional ? '' : ' *'))
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#374151')
        .alignSelf(ItemAlign.Start);

      TextInput({ placeholder: optional ? '请选择日期（可选）' : '请选择日期', text: value || '' })
        .fontSize(14)
        .fontColor('#374151')
        .backgroundColor('#F3F4F6')
        .borderRadius(8)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .height(40)
        .type(InputType.Normal)
        .onChange((value: string) => {
          onChange(value);
        });
    }
    .width('100%')
    .margin({ bottom: 16 });
  }

  private async loadItem() {
    this.loading = true;
    try {
      // 获取路由参数中的物品ID
      const params = router.getParams();
      if (params && (params as RouterParams).itemId) {
        const paramsObj = params as RouterParams;
        const item = itemStore.getItem(paramsObj.itemId);
        if (item) {
          this.item = {
            id: item.id,
            name: item.name,
            category: item.category,
            quantity: item.quantity,
            unit: item.unit,
            location: item.location,
            brand: item.brand,
            price: item.price,
            purchaseDate: item.purchaseDate,
            expiryDate: item.expiryDate,
            notes: item.notes,
            image: item.image,
            images: item.images,
            status: item.status,
            createdAt: item.createdAt,
            updatedAt: item.updatedAt,
            userId: item.userId,
            barcode: item.barcode,
            tags: item.tags,
            consumptionRate: item.consumptionRate,
            autoConsumption: item.autoConsumption,
            usageHistory: item.usageHistory,
            aiRecognition: item.aiRecognition,
            isRestocked: item.isRestocked,
            isProcessed: item.isProcessed
          };

          // 初始化消耗速度状态
          this.consumptionQuantity = item.consumptionRate?.quantity?.toString() || '';
          this.consumptionUnit = item.consumptionRate?.unit || '';
          this.consumptionPeriod = item.consumptionRate?.period?.toString() || '';
          this.autoConsumptionEnabled = item.autoConsumption?.enabled || false;
          this.barcode = item.barcode || '';
          this.tagsInput = item.tags?.join(', ') || '';
        } else {
          // 如果本地没有，从服务器获取
          await itemStore.fetchItems();
          const storeItem = itemStore.getItem(paramsObj.itemId);
          if (storeItem) {
            this.item = {
              id: storeItem.id,
              name: storeItem.name,
              category: storeItem.category,
              quantity: storeItem.quantity,
              unit: storeItem.unit,
              location: storeItem.location,
              brand: storeItem.brand,
              price: storeItem.price,
              purchaseDate: storeItem.purchaseDate,
              expiryDate: storeItem.expiryDate,
              notes: storeItem.notes,
              image: storeItem.image,
              images: storeItem.images,
              status: storeItem.status,
              createdAt: storeItem.createdAt,
              updatedAt: storeItem.updatedAt,
              userId: storeItem.userId,
              barcode: storeItem.barcode,
              tags: storeItem.tags,
              consumptionRate: storeItem.consumptionRate,
              autoConsumption: storeItem.autoConsumption,
              usageHistory: storeItem.usageHistory,
              aiRecognition: storeItem.aiRecognition,
              isRestocked: storeItem.isRestocked,
              isProcessed: storeItem.isProcessed
            };

            // 初始化消耗速度状态
            this.consumptionQuantity = storeItem.consumptionRate?.quantity?.toString() || '';
            this.consumptionUnit = storeItem.consumptionRate?.unit || '';
            this.consumptionPeriod = storeItem.consumptionRate?.period?.toString() || '';
            this.autoConsumptionEnabled = storeItem.autoConsumption?.enabled || false;
            this.barcode = storeItem.barcode || '';
            this.tagsInput = storeItem.tags?.join(', ') || '';
          }
        }
      }
    } catch (error) {
      console.error('加载物品失败:', error);
    } finally {
      this.loading = false;
    }
  }

  private validateForm(): boolean {
    const errors: EditItemErrors = {};
    
    if (!this.item!.name.trim()) {
      errors.name = '请输入物品名称';
    }
    
    if (!this.item!.location.trim()) {
      errors.location = '请输入存储位置';
    }
    
    this.errors = errors;
    return Object.keys(errors).length === 0;
  }

  private async saveItem() {
    if (!this.validateForm()) {
      return;
    }

    this.saving = true;
    try {
      // 准备消耗速度数据
      let consumptionRate: ConsumptionRate | undefined = undefined;
      if (this.consumptionQuantity && this.consumptionUnit && this.consumptionPeriod) {
        consumptionRate = {
          quantity: parseInt(this.consumptionQuantity) || 1,
          unit: this.consumptionUnit,
          period: parseInt(this.consumptionPeriod) || 1
        };
      }

      // 准备自动消耗数据
      const autoConsumption: AutoConsumption = {
        enabled: this.autoConsumptionEnabled,
        lastProcessedAt: this.item!.autoConsumption?.lastProcessedAt
      };

      // 准备标签数据
      let tags: string[] | undefined = undefined;
      if (this.tagsInput.trim()) {
        tags = this.tagsInput.split(',').map(tag => tag.trim()).filter(tag => tag.length > 0);
      }

      // 准备更新数据
      const updateData: UpdateItemData = {
        name: this.item!.name,
        category: this.item!.category,
        quantity: typeof this.item!.quantity === 'string' ? parseFloat(this.item!.quantity) : this.item!.quantity,
        unit: this.item!.unit,
        location: this.item!.location,
        brand: this.item!.brand,
        price: this.item!.price ? parseFloat(this.item!.price.toString()) : undefined,
        purchaseDate: this.item!.purchaseDate,
        expiryDate: this.item!.expiryDate,
        notes: this.item!.notes,
        consumptionRate: consumptionRate,
        autoConsumption: autoConsumption,
        barcode: this.barcode.trim() || undefined,
        tags: tags
      };

      await itemStore.updateItem(this.item!.id, updateData);
      router.back();
    } catch (error) {
      console.error('保存物品失败:', error);
    } finally {
      this.saving = false;
    }
  }

  private createUnitOptions(): SelectOption[] {
    const options: SelectOption[] = [];

    // 添加当前选项
    options.push({ value: this.item!.unit, selected: true });

    // 添加其他选项
    for (let i = 0; i < ITEM_UNITS.length; i++) {
      const unit = ITEM_UNITS[i];
      if (unit.value !== this.item!.unit) {
        options.push({ value: unit.label, selected: false });
      }
    }

    return options;
  }

  private createConsumptionUnitOptions(): SelectOption[] {
    const options: SelectOption[] = [];

    // 添加当前选项
    options.push({ value: this.consumptionUnit, selected: true });

    // 添加其他选项
    for (let i = 0; i < ITEM_UNITS.length; i++) {
      const unit = ITEM_UNITS[i];
      if (unit.value !== this.consumptionUnit) {
        options.push({ value: unit.label, selected: false });
      }
    }

    return options;
  }

  private createFormSelectOptions(currentValue: string, options: Option[]): SelectOption[] {
    const selectOptions: SelectOption[] = [];

    // 添加当前选项
    const currentLabel = options.find(opt => opt.value === currentValue)?.label || currentValue;
    selectOptions.push({ value: currentLabel, selected: true });

    // 添加其他选项
    for (let i = 0; i < options.length; i++) {
      const option = options[i];
      if (option.value !== currentValue) {
        selectOptions.push({ value: option.label, selected: false });
      }
    }

    return selectOptions;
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
}