import { AIOrderItem, AIItem } from '../models/ApiModels';
import { ProcessedItemData, SmartDataProcessor, ValidationResult } from '../services/SmartDataProcessor';

// Select选项类
export class SelectOption {
  public value: string = '';
  public label: string = '';

  constructor(value: string = '', label: string = '') {
    this.value = value;
    this.label = label;
  }
}

/**
 * 多商品选择器组件
 * 用于订单识别后的多商品管理和批量保存
 */

export interface MultiItemSelectorProps {
  items: (AIOrderItem | AIItem)[];
  onItemSelect: (index: number) => void;
  onSaveItem: (itemData: ProcessedItemData) => Promise<void>;
  onSaveAll: (itemsData: ProcessedItemData[]) => Promise<void>;
  onClose: () => void;
}

@Component
export struct MultiItemSelector {
  @Prop items: (AIOrderItem | AIItem)[] = [];
  onItemSelect: (index: number) => void = () => {};
  onSaveItem: (itemData: ProcessedItemData) => Promise<void> = async () => {};
  onSaveAll: (itemsData: ProcessedItemData[]) => Promise<void> = async () => {};
  onClose: () => void = () => {};
  @State selectedIndex: number = 0;
  @State processedItems: ProcessedItemData[] = [];
  @State loading: boolean = false;
  @State savingIndex: number = -1; // 正在保存的商品索引
  @State saveErrors: Map<number, string> = new Map<number, string>();

  aboutToAppear() {
    // 初始化处理所有商品数据
    this.processedItems = SmartDataProcessor.processMultiItemData(this.items);
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Button('取消')
          .fontSize(14)
          .fontColor('#666666')
          .backgroundColor('transparent')
          .onClick(() => this.onClose());

        Text(`识别到 ${this.items.length} 个商品`)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center);

        if (this.processedItems.length > 0) {
          Button('保存全部')
            .fontSize(14)
            .fontColor('#155DFC')
            .backgroundColor('transparent')
            .enabled(!this.loading)
            .onClick(() => this.handleSaveAll());
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor('#FFFFFF')
      .borderRadius({ topLeft: 12, topRight: 12 });

      // 商品选择标签
      if (this.processedItems.length > 1) {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.processedItems, (item: ProcessedItemData, index: number) => {
              Button(this.generateTabText(item, index))
                .fontSize(12)
                .fontColor(this.selectedIndex === index ? '#FFFFFF' : '#666666')
                .backgroundColor(this.selectedIndex === index ? '#155DFC' : '#F5F5F5')
                .borderRadius(16)
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .height(32)
                .onClick(() => {
                  this.selectedIndex = index;
                });
            });
          }
          .padding({ left: 16, right: 16, top: 12 });
        }
        .scrollable(ScrollDirection.Horizontal)
        .width('100%')
        .backgroundColor('#FFFFFF');
      }

      // 当前选中的商品详情
      if (this.processedItems.length > 0) {
        Column() {
          this.buildItemDetail(this.processedItems[this.selectedIndex], this.selectedIndex);
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor('#F8F9FA');
      }
    }
    .width('100%')
    .height('80%')
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({ radius: 8, color: 'rgba(0, 0, 0, 0.1)', offsetX: 0, offsetY: -2 });
  }

  @Builder
  buildItemDetail(item: ProcessedItemData, index: number) {
    Scroll() {
      Column() {
        // 商品基本信息卡片
        Column() {
          Text('商品信息')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 16 });

          // 商品名称和品牌
          Column() {
            Text('名称')
              .fontSize(12)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 4 });

            TextInput({ text: item.name })
              .fontSize(14)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .padding(12)
              .width('100%')
              .onChange((value: string) => {
                this.processedItems[index].name = value;
              });
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .margin({ bottom: 12 });

          // 品牌
          Column() {
            Text('品牌')
              .fontSize(12)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 4 });

            TextInput({ text: item.brand || '' })
              .fontSize(14)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .padding(12)
              .width('100%')
              .onChange((value: string) => {
                this.processedItems[index].brand = value;
              });
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .margin({ bottom: 12 });

          // 分类和数量
          Row() {
            Column() {
              Text('分类')
                .fontSize(12)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 4 });

              Select(this.createCategorySelectOptions(item.category))
                .selected(0)
                .font({ size: 14 })
                .backgroundColor('#FFFFFF')
                .borderRadius(8)
                .width('100%')
                .onSelect((selectIndex: number, value: string) => {
                  if (selectIndex === 0) {
                    this.processedItems[index].category = item.category;
                  } else {
                    const categories = ['FOOD', 'DAILY_SUPPLIES', 'SKINCARE', 'MEDICINE', 'ELECTRONICS', 'CLOTHING', 'BOOKS', 'OTHER'];
                    this.processedItems[index].category = categories[selectIndex - 1];
                  }
                });
            }
            .layoutWeight(1)
            .margin({ right: 8 });

            Column() {
              Text('数量')
                .fontSize(12)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 4 });

              Row() {
                Button('−')
                  .fontSize(16)
                  .fontColor('#666666')
                  .backgroundColor('#F5F5F5')
                  .borderRadius(6)
                  .width(32)
                  .height(32)
                  .onClick(() => {
                    if (this.processedItems[index].quantity > 1) {
                      this.processedItems[index].quantity--;
                    }
                  });

                TextInput({ text: this.processedItems[index].quantity.toString() })
                  .fontSize(14)
                  .textAlign(TextAlign.Center)
                  .backgroundColor('#FFFFFF')
                  .borderRadius(6)
                  .width(50)
                  .height(32)
                  .type(InputType.Number)
                  .onChange((value: string) => {
                    const num = parseInt(value) || 1;
                    this.processedItems[index].quantity = Math.max(1, num);
                  });

                Button('+')
                  .fontSize(16)
                  .fontColor('#666666')
                  .backgroundColor('#F5F5F5')
                  .borderRadius(6)
                  .width(32)
                  .height(32)
                  .onClick(() => {
                    this.processedItems[index].quantity++;
                  });
              }
            }
            .layoutWeight(1)
            .margin({ left: 8 });
          }
          .width('100%')
          .margin({ bottom: 12 });

          // 单位和价格
          Row() {
            Column() {
              Text('单位')
                .fontSize(12)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 4 });

              TextInput({ text: item.unit })
                .fontSize(14)
                .fontColor('#333333')
                .backgroundColor('#FFFFFF')
                .borderRadius(8)
                .padding(12)
                .width('100%')
                .onChange((value: string) => {
                  this.processedItems[index].unit = value;
                });
            }
            .layoutWeight(1)
            .margin({ right: 8 });

            Column() {
              Text('价格（元）')
                .fontSize(12)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 4 });

              TextInput({ text: item.price?.toString() || '' })
                .fontSize(14)
                .fontColor('#333333')
                .backgroundColor('#FFFFFF')
                .borderRadius(8)
                .padding(12)
                .width('100%')
                .type(InputType.Number)
                .onChange((value: string) => {
                  const price = parseFloat(value) || undefined;
                  this.processedItems[index].price = price;
                });
            }
            .layoutWeight(1)
            .margin({ left: 8 });
          }
          .width('100%')
          .margin({ bottom: 12 });
        }
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .width('100%')
        .margin({ bottom: 12 });

        // 日期信息卡片
        Column() {
          Text('日期信息')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 16 });

          // 生产日期
          Column() {
            Text('生产日期')
              .fontSize(12)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 4 });

            TextInput({ text: item.productionDate || '' })
              .fontSize(14)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .padding(12)
              .width('100%')
              .onChange((value: string) => {
                this.processedItems[index].productionDate = value;
              });
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .margin({ bottom: 12 });

          // 过期日期
          Column() {
            Text('过期日期')
              .fontSize(12)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 4 });

            TextInput({ text: item.expiryDate || '' })
              .fontSize(14)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .padding(12)
              .width('100%')
              .onChange((value: string) => {
                this.processedItems[index].expiryDate = value;
              });
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .margin({ bottom: 12 });

          // 保质期
          Row() {
            Column() {
              Text('保质期')
                .fontSize(12)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 4 });

              TextInput({ text: item.shelfLife?.toString() || '' })
                .fontSize(14)
                .fontColor('#333333')
                .backgroundColor('#FFFFFF')
                .borderRadius(8)
                .padding(12)
                .width('100%')
                .type(InputType.Number)
                .onChange((value: string) => {
                  const shelfLife = parseInt(value) || undefined;
                  this.processedItems[index].shelfLife = shelfLife;
                });
            }
            .layoutWeight(1)
            .margin({ right: 8 });

            Column() {
              Text('保质期单位')
                .fontSize(12)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 4 });

              Select(this.createShelfLifeUnitSelectOptions(item.shelfLifeUnit || '天'))
                .selected(0)
                .font({ size: 14 })
                .backgroundColor('#FFFFFF')
                .borderRadius(8)
                .width('100%')
                .onSelect((selectIndex: number, value: string) => {
                  if (selectIndex === 0) {
                    this.processedItems[index].shelfLifeUnit = item.shelfLifeUnit || '天';
                  } else {
                    const units = ['天', '月', '年'];
                    this.processedItems[index].shelfLifeUnit = units[selectIndex - 1];
                  }
                });
            }
            .layoutWeight(1)
            .margin({ left: 8 });
          }
          .width('100%');
        }
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .width('100%')
        .margin({ bottom: 12 });

        // 位置和备注
        Column() {
          Text('其他信息')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 16 });

          // 存放位置
          Column() {
            Text('存放位置')
              .fontSize(12)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 4 });

            TextInput({ text: item.location })
              .fontSize(14)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .padding(12)
              .width('100%')
              .onChange((value: string) => {
                this.processedItems[index].location = value;
              });
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .margin({ bottom: 12 });

          // 备注
          Column() {
            Text('备注')
              .fontSize(12)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 4 });

            TextArea({ text: item.notes || '' })
              .fontSize(14)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .padding(12)
              .width('100%')
              .height(80)
              .onChange((value: string) => {
                this.processedItems[index].notes = value;
              });
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%');
        }
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .width('100%')
        .margin({ bottom: 20 });

        // 错误提示
        if (this.saveErrors.has(index)) {
          Row() {
            Text('⚠️')
              .fontSize(14)
              .margin({ right: 8 });

            Text(this.saveErrors.get(index) || '')
              .fontSize(12)
              .fontColor('#EF4444')
              .layoutWeight(1);
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FEF2F2')
          .borderRadius(8)
          .margin({ bottom: 12 });
        }

        // 保存按钮
        Button(this.savingIndex === index ? '保存中...' : '保存此商品')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor('#155DFC')
          .borderRadius(8)
          .padding({ top: 12, bottom: 12 })
          .width('100%')
          .enabled(this.savingIndex !== index)
          .onClick(() => this.handleSaveItem(index));

      }
      .padding(16);
    }
  }

  // 生成标签文本
  private generateTabText(item: ProcessedItemData, index: number): string {
    const maxLength = 8;
    let text = item.name.length > maxLength ? item.name.substring(0, maxLength) + '...' : item.name;

    if (this.savingIndex === index) {
      text = '保存中...';
    } else if (this.saveErrors[index]) {
      text = '❌ ' + text;
    }

    return text;
  }

  // 获取分类字符串选项
  private getCategoryStrings(currentCategory: string): string[] {
    const currentLabel = this.getCategoryLabel(currentCategory);
    const categoryLabels = [
      currentLabel,
      '食品',
      '日用品',
      '护肤品',
      '药品',
      '电子产品',
      '服装',
      '书籍',
      '其他'
    ];
    return categoryLabels;
  }

  private getCategoryLabel(category: string): string {
    switch (category) {
      case 'FOOD': return '食品';
      case 'DAILY_SUPPLIES': return '日用品';
      case 'SKINCARE': return '护肤品';
      case 'MEDICINE': return '药品';
      case 'ELECTRONICS': return '电子产品';
      case 'CLOTHING': return '服装';
      case 'BOOKS': return '书籍';
      case 'OTHER': return '其他';
      default: return category;
    }
  }

  private createCategorySelectOptions(currentCategory: string): SelectOption[] {
    const currentLabel = this.getCategoryLabel(currentCategory);
    const options: SelectOption[] = [];

    const currentOption = new SelectOption();
    currentOption.value = currentCategory;
    currentOption.label = currentLabel;
    options.push(currentOption);

    // 食品
    if (currentCategory !== 'FOOD') {
      const foodOption = new SelectOption();
      foodOption.value = 'FOOD';
      foodOption.label = '食品';
      options.push(foodOption);
    }

    // 日用品
    if (currentCategory !== 'DAILY_SUPPLIES') {
      const dailyOption = new SelectOption();
      dailyOption.value = 'DAILY_SUPPLIES';
      dailyOption.label = '日用品';
      options.push(dailyOption);
    }

    // 护肤品
    if (currentCategory !== 'SKINCARE') {
      const skincareOption = new SelectOption();
      skincareOption.value = 'SKINCARE';
      skincareOption.label = '护肤品';
      options.push(skincareOption);
    }

    // 药品
    if (currentCategory !== 'MEDICINE') {
      const medicineOption = new SelectOption();
      medicineOption.value = 'MEDICINE';
      medicineOption.label = '药品';
      options.push(medicineOption);
    }

    // 电子产品
    if (currentCategory !== 'ELECTRONICS') {
      const electronicsOption = new SelectOption();
      electronicsOption.value = 'ELECTRONICS';
      electronicsOption.label = '电子产品';
      options.push(electronicsOption);
    }

    // 服装
    if (currentCategory !== 'CLOTHING') {
      const clothingOption = new SelectOption();
      clothingOption.value = 'CLOTHING';
      clothingOption.label = '服装';
      options.push(clothingOption);
    }

    // 书籍
    if (currentCategory !== 'BOOKS') {
      const booksOption = new SelectOption();
      booksOption.value = 'BOOKS';
      booksOption.label = '书籍';
      options.push(booksOption);
    }

    // 其他
    if (currentCategory !== 'OTHER') {
      const otherOption = new SelectOption();
      otherOption.value = 'OTHER';
      otherOption.label = '其他';
      options.push(otherOption);
    }

    return options;
  }

  private createShelfLifeUnitSelectOptions(currentUnit: string): SelectOption[] {
    const options: SelectOption[] = [];

    const currentOption = new SelectOption();
    currentOption.value = currentUnit;
    currentOption.label = currentUnit;
    options.push(currentOption);

    // 天
    if (currentUnit !== '天') {
      const dayOption = new SelectOption();
      dayOption.value = '天';
      dayOption.label = '天';
      options.push(dayOption);
    }

    // 月
    if (currentUnit !== '月') {
      const monthOption = new SelectOption();
      monthOption.value = '月';
      monthOption.label = '月';
      options.push(monthOption);
    }

    // 年
    if (currentUnit !== '年') {
      const yearOption = new SelectOption();
      yearOption.value = '年';
      yearOption.label = '年';
      options.push(yearOption);
    }

    return options;
  }

  // 保存单个商品
  private async handleSaveItem(index: number) {
    try {
      this.savingIndex = index;
      this.saveErrors.delete(index);

      const itemData = this.processedItems[index];

      // 验证数据
      const validation = SmartDataProcessor.validateProcessedData(itemData);
      if (!validation.isValid) {
        this.saveErrors.set(index, validation.errors.join(', '));
        return;
      }

      await this.onSaveItem(itemData);

      // 保存成功，切换到下一个商品
      if (index < this.processedItems.length - 1) {
        this.selectedIndex = index + 1;
      } else {
        // 所有商品都保存完成
        setTimeout(() => {
          this.onClose();
        }, 1000);
      }

    } catch (error) {
      console.error('保存商品失败:', error);
      this.saveErrors.set(index, error.message || '保存失败，请重试');
    } finally {
      this.savingIndex = -1;
    }
  }

  // 保存全部商品
  private async handleSaveAll() {
    try {
      this.loading = true;
      this.saveErrors.clear();

      // 验证所有商品
      for (let i = 0; i < this.processedItems.length; i++) {
        const validation = SmartDataProcessor.validateProcessedData(this.processedItems[i]);
        if (!validation.isValid) {
          this.saveErrors.set(i, validation.errors.join(', '));
          this.loading = false;
          return;
        }
      }

      await this.onSaveAll(this.processedItems);

      // 保存成功
      setTimeout(() => {
        this.onClose();
      }, 1000);

    } catch (error) {
      console.error('批量保存失败:', error);
      // 这里可以显示全局错误提示
    } finally {
      this.loading = false;
    }
  }
}