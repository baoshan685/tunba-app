import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { ITEM_CATEGORIES, ITEM_UNITS, COMMON_LOCATIONS } from '../utils/Constants';
import { StyleConstants } from '../common/StyleConstants';

interface AddItemFormData {
  name: string;
  category: string;
  quantity: number;
  unit: string;
  location: string;
  brand: string;
  purchaseDate: string;
  expiryDate: string;
  notes: string;
}

interface AddItemErrors {
  name?: string;
  category?: string;
  quantity?: string;
  unit?: string;
  location?: string;
}

interface RecognitionResult {
  name: string;
  brand?: string;
  category?: string;
}

interface SelectOption {
  value: string;
  selected: boolean;
}

interface Option {
  label: string;
  value: string;
}

@Entry
@Component
struct AddItem {
  @State formData: AddItemFormData = {
    name: '',
    category: ITEM_CATEGORIES[0].value,
    quantity: 1,
    unit: ITEM_UNITS[0].value,
    location: '',
    brand: '',
    purchaseDate: new Date().toISOString().split('T')[0],
    expiryDate: '',
    notes: ''
  };
  @State loading: boolean = false;
  @State errors: AddItemErrors = {};

  aboutToAppear() {
    const params = router.getParams();
    if (params) {
      // 如果有预填数据，使用预填数据
      const paramsObj = params as AddItemFormData;
      const keys = Object.keys(paramsObj);
      for (let i = 0; i < keys.length; i++) {
        const key = keys[i];
        if (key === 'name') this.formData.name = paramsObj.name;
        else if (key === 'category') this.formData.category = paramsObj.category;
        else if (key === 'quantity') this.formData.quantity = paramsObj.quantity;
        else if (key === 'unit') this.formData.unit = paramsObj.unit;
        else if (key === 'location') this.formData.location = paramsObj.location;
        else if (key === 'brand') this.formData.brand = paramsObj.brand;
        else if (key === 'purchaseDate') this.formData.purchaseDate = paramsObj.purchaseDate;
        else if (key === 'expiryDate') this.formData.expiryDate = paramsObj.expiryDate;
        else if (key === 'notes') this.formData.notes = paramsObj.notes;
      }
    }
  }

  @State private inputMode: string = 'manual'; // 'camera' | 'manual'
  @State private capturedImage: string = '';
  @State private recognitionResult: RecognitionResult | null = null;

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Button('返回')
          .fontSize(14)
          .fontColor('#3B82F6')
          .backgroundColor('transparent')
          .onClick(() => {
            router.back();
          });

        Text('添加物品')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .layoutWeight(1)
          .textAlign(TextAlign.Center);

        Text('保存')
          .fontSize(14)
          .fontColor('#3B82F6')
          .opacity(this.loading ? 0.5 : 1)
          .onClick(() => {
            if (!this.loading) {
              this.saveItem();
            }
          });
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF');

      // 录入方式选择
      Row() {
        Column() {
          Image($r('app.media.ic_camera'))
            .width(32)
            .height(32)
            .margin({ bottom: 8 });
          
          Text('拍照识别')
            .fontSize(14)
            .fontColor('#1F2937');
          
          Text('自动识别物品信息')
            .fontSize(12)
            .fontColor('#6B7280');
        }
        .width('48%')
        .padding(16)
        .backgroundColor('#F8FAFC')
        .borderRadius(12)
        .border({ width: this.inputMode === 'camera' ? 2 : 1, color: this.inputMode === 'camera' ? '#3B82F6' : '#E5E7EB' })
        .onClick(() => {
          this.inputMode = 'camera';
          this.openCamera();
        });
        
        Blank();
        
        Column() {
          Image($r('app.media.ic_edit'))
            .width(32)
            .height(32)
            .margin({ bottom: 8 });
          
          Text('手动录入')
            .fontSize(14)
            .fontColor('#1F2937');
          
          Text('手动填写物品信息')
            .fontSize(12)
            .fontColor('#6B7280');
        }
        .width('48%')
        .padding(16)
        .backgroundColor('#F8FAFC')
        .borderRadius(12)
        .border({ width: this.inputMode === 'manual' ? 2 : 1, color: this.inputMode === 'manual' ? '#3B82F6' : '#E5E7EB' })
        .onClick(() => {
          this.inputMode = 'manual';
        });
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 16 })
      .backgroundColor('#FFFFFF');

      // 表单内容
      Scroll() {
        Column() {
          // 拍照预览区域（仅在拍照模式下显示）
          if (this.inputMode === 'camera' && this.capturedImage) {
            Column() {
              Text('拍照预览')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1F2937')
                .width('100%')
                .margin({ bottom: 12 });
              
              Row() {
                Image(this.capturedImage)
                  .width(80)
                  .height(80)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover);
                
                Column() {
                  Text('识别结果')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#1F2937')
                    .margin({ bottom: 8 });
                  
                  if (this.recognitionResult) {
                    Text(`物品：${this.recognitionResult.name}`)
                      .fontSize(12)
                      .fontColor('#6B7280')
                      .margin({ bottom: 4 });
                    
                    Text(`品牌：${this.recognitionResult.brand || '未识别'}`)
                      .fontSize(12)
                      .fontColor('#6B7280')
                      .margin({ bottom: 4 });
                    
                    Text(`分类：${this.recognitionResult.category || '未识别'}`)
                      .fontSize(12)
                      .fontColor('#6B7280');
                  } else {
                    Text('正在识别中...')
                      .fontSize(12)
                      .fontColor('#6B7280');
                  }
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 12 });
                
                Button('重拍')
                  .fontSize(12)
                  .backgroundColor('#F3F4F6')
                  .fontColor('#374151')
                  .onClick(() => {
                    this.openCamera();
                  });
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#F8FAFC')
              .borderRadius(12);
            }
            .width('100%')
            .margin({ bottom: 20 });
          }
          
          // 基本信息
          this.FormSection('基本信息');

          // 物品名称
          this.FormField('物品名称 *', '请输入物品名称', this.formData.name, (value: string) => {
            this.formData.name = value;
            this.errors.name = value.trim() ? '' : '请输入物品名称';
          }, this.errors.name);

          // 品牌
          this.FormField('品牌', '请输入品牌（可选）', this.formData.brand, (value: string) => {
            this.formData.brand = value;
          });

          // 分类选择
          this.FormSelect('分类 *', this.formData.category, ITEM_CATEGORIES, (value: string) => {
            this.formData.category = value;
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
                    if (this.formData.quantity > 1) {
                      this.formData.quantity--;
                    }
                  });

                TextInput({ placeholder: '1', text: this.formData.quantity.toString() })
                  .fontSize(14)
                  .textAlign(TextAlign.Center)
                  .backgroundColor('#F3F4F6')
                  .borderRadius(4)
                  .width(60)
                  .height(32)
                  .type(InputType.Number)
                  .onChange((value: string) => {
                    const num = parseInt(value) || 1;
                    this.formData.quantity = Math.max(1, num);
                  });

                Button('+')
                  .fontSize(16)
                  .fontColor('#6B7280')
                  .backgroundColor('#F3F4F6')
                  .borderRadius(4)
                  .width(32)
                  .height(32)
                  .onClick(() => {
                    this.formData.quantity++;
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
                    this.formData.unit = this.formData.unit;
                  } else {
                    this.formData.unit = ITEM_UNITS[index - 1].value;
                  }
                });
            }
            .layoutWeight(1);
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ bottom: 16 });

          // 存储位置
          this.FormField('存储位置 *', '请输入存储位置', this.formData.location, (value: string) => {
            this.formData.location = value;
            this.errors.location = value.trim() ? '' : '请输入存储位置';
          }, this.errors.location);

          // 时间信息
          this.FormSection('时间信息');

          // 购买日期
          this.FormDate('购买日期', this.formData.purchaseDate, (date: string) => {
            this.formData.purchaseDate = date;
          });

          // 到期日期
          this.FormDate('到期日期', this.formData.expiryDate, (date: string) => {
            this.formData.expiryDate = date;
          }, true);

          // 备注
          this.FormSection('备注');

          TextArea({ placeholder: '请输入备注信息（可选）', text: this.formData.notes || '' })
            .fontSize(14)
            .fontColor('#374151')
            .backgroundColor('#F3F4F6')
            .borderRadius(8)
            .padding(12)
            .height(80)
            .onChange((value: string) => {
              this.formData.notes = value;
            });
        }
        .width('100%')
        .padding(16);
      }
      .layoutWeight(1);

      // 底部保存按钮
      Row() {
        Button(this.loading ? '保存中...' : '保存物品')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor(StyleConstants.PRIMARY_COLOR)
          .borderRadius(StyleConstants.BORDER_RADIUS_MD)
          .padding({ left: 24, right: 24, top: StyleConstants.SPACING_MD, bottom: StyleConstants.SPACING_MD })
          .width('100%')
          .enabled(!this.loading)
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

      Select(this.createSelectOptions(options, currentValue))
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

  private validateForm(): boolean {
    const errors: AddItemErrors = {};
    
    if (!this.formData.name.trim()) {
      errors.name = '请输入物品名称';
    }
    
    if (!this.formData.location.trim()) {
      errors.location = '请输入存储位置';
    }
    
    this.errors = errors;
    return Object.keys(errors).length === 0;
  }

  private async saveItem() {
    if (!this.validateForm()) {
      return;
    }

    this.loading = true;
    try {
      await itemStore.addItem(this.formData);
      router.back();
    } catch (error) {
      console.error('保存物品失败:', error);
    } finally {
      this.loading = false;
    }
  }

  private createUnitOptions(): SelectOption[] {
    const options: SelectOption[] = [];

    // 添加当前选项
    options.push({ value: this.formData.unit, selected: true });

    // 添加其他选项
    for (let i = 0; i < ITEM_UNITS.length; i++) {
      const unit = ITEM_UNITS[i];
      if (unit.value !== this.formData.unit) {
        options.push({ value: unit.label, selected: false });
      }
    }

    return options;
  }

  private createSelectOptions(options: Option[], currentValue: string): SelectOption[] {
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

  private openCamera() {
    // 模拟拍照功能
    // 在实际应用中，这里会调用相机API
    setTimeout(() => {
      this.capturedImage = 'mock_image_url'; // 模拟图片URL
      this.recognizeImage();
    }, 500);
  }

  private recognizeImage() {
    // 模拟图像识别
    setTimeout(() => {
      this.recognitionResult = {
        name: '蒙牛纯牛奶',
        brand: '蒙牛',
        category: 'food'
      };
      
      // 自动填充表单
      this.formData.name = this.recognitionResult.name;
      this.formData.brand = this.recognitionResult.brand || '';
      this.formData.category = this.recognitionResult.category || '';
    }, 2000);
  }
}