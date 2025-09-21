import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { ITEM_CATEGORIES, ITEM_UNITS, COMMON_LOCATIONS } from '../utils/Constants';
import { Item } from '../models/ItemModel';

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
  purchaseDate: string;
  expiryDate?: string;
  notes?: string;
}

@Entry
@Component
struct EditItem {
  @State item: Item | null = null;
  @State loading: boolean = false;
  @State saving: boolean = false;
  @State errors: EditItemErrors = {};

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
                        if (this.item!.quantity > 1) {
                          this.item!.quantity--;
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
                        this.item!.quantity++;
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
            purchaseDate: item.purchaseDate,
            expiryDate: item.expiryDate,
            notes: item.notes,
            image: item.image,
            status: item.status,
            createdAt: item.createdAt,
            updatedAt: item.updatedAt,
            userId: item.userId
          };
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
              purchaseDate: storeItem.purchaseDate,
              expiryDate: storeItem.expiryDate,
              notes: storeItem.notes,
              image: storeItem.image,
              status: storeItem.status,
              createdAt: storeItem.createdAt,
              updatedAt: storeItem.updatedAt,
              userId: storeItem.userId
            };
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
      // 准备更新数据
      const updateData: UpdateItemData = {
        name: this.item!.name,
        category: this.item!.category,
        quantity: this.item!.quantity,
        unit: this.item!.unit,
        location: this.item!.location,
        brand: this.item!.brand,
        purchaseDate: this.item!.purchaseDate,
        expiryDate: this.item!.expiryDate,
        notes: this.item!.notes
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
}