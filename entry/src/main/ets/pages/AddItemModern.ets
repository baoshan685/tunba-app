/**
 * 现代化添加物品页面
 * 采用Material Design 3设计规范
 */

import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { TabBar } from '../components/TabBar';
import { ModernTextInput, ModernSelect, ModernButton } from '../components/ModernFormComponents';
import { ModernColors, ModernTypography, ModernSpacing, ModernRadius, ModernShadows } from '../common/ModernDesignSystem';
import { StyleConstants } from '../common/StyleConstants';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "../components/CompatibleIcon";
import { Icon, CategoryIcon } from '../components/IconComponents';
import { ITEM_CATEGORIES, ITEM_UNITS, COMMON_LOCATIONS } from '../utils/Constants';
import { navigationManager } from '../common/NavigationManager';
import { enhancedAIRecognitionService } from '../services/EnhancedAIRecognitionService';
import { AuthAPIService, createAuthAPIService } from '../services/AuthAPIService';
import { StorageService } from '../services/StorageService';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { Context } from '@kit.AbilityKit';
import { picker } from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import promptAction from '@ohos.prompt';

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

@Entry
@Component
struct AddItemModern {
  // 表单数据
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

  // UI状态
  @State loading: boolean = false;
  @State errors: AddItemErrors = {};
  @State errorMessage: string = '';
  @State showAdvancedOptions: boolean = false;
  @State uploadedImages: string[] = [];

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;
  private authAPIService: AuthAPIService | null = null;

  aboutToAppear() {
    navigationManager.setCurrentPageContext('pages/AddItemModern');
    navigationManager.updateCurrentIndexFromRoute();
    this.initializeServices();
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authAPIService = createAuthAPIService(this.storageService);
    this.authStore = createAuthStore(this.storageService);
  }

  private validateForm(): boolean {
    const errors: AddItemErrors = {};

    // 验证必填字段
    if (!this.formData.name.trim()) {
      errors.name = '请输入物品名称';
    }

    if (!this.formData.category) {
      errors.category = '请选择物品分类';
    }

    if (this.formData.quantity <= 0) {
      errors.quantity = '数量必须大于0';
    }

    if (!this.formData.unit) {
      errors.unit = '请选择单位';
    }

    if (!this.formData.location.trim()) {
      errors.location = '请输入存放位置';
    }

    this.errors = errors;
    return Object.keys(errors).length === 0;
  }

  private async handleSubmit() {
    if (!this.validateForm()) {
      return;
    }

    try {
      this.loading = true;
      this.errorMessage = '';

      const newItem = {
        name: this.formData.name.trim(),
        category: this.formData.category,
        quantity: this.formData.quantity.toString(),
        unit: this.formData.unit,
        location: this.formData.location.trim(),
        brand: this.formData.brand.trim() || undefined,
        purchaseDate: this.formData.purchaseDate,
        expiryDate: this.formData.expiryDate || undefined,
        notes: this.formData.notes.trim() || undefined,
        images: this.uploadedImages.length > 0 ? this.uploadedImages : undefined
      };

      await itemStore.addItem(newItem);

      promptAction.showToast({
        message: '物品添加成功',
        duration: 2000
      });

      // 返回上一页或物品列表
      router.back();
    } catch (error) {
      console.error('添加物品失败:', error);
      this.errorMessage = '添加物品失败，请重试';
    } finally {
      this.loading = false;
    }
  }

  private async handleImageUpload() {
    try {
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 9 - this.uploadedImages.length;

      const photoViewPicker = new picker.PhotoViewPicker();
      const photoSelectResult = await photoViewPicker.select(photoSelectOptions);

      if (photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        // 这里应该上传图片到服务器并获取URL
        // 暂时使用本地路径作为演示
        this.uploadedImages = [...this.uploadedImages, ...photoSelectResult.photoUris];
      }
    } catch (error) {
      console.error('图片选择失败:', error);
      promptAction.showToast({
        message: '图片选择失败',
        duration: 2000
      });
    }
  }

  private removeImage(index: number) {
    this.uploadedImages = this.uploadedImages.filter((_, i) => i !== index);
  }

  private handleAICameraRecognition() {
    console.log('AI拍照识别功能待实现');
    promptAction.showToast({
      message: 'AI拍照识别功能开发中',
      duration: 2000
    });
  }

  build() {
    Column() {
      // 页面头部
      this.ModernPageHeader();

      // 表单内容
      Scroll() {
        Column() {
          // 图片上传区域
          this.ImageUploadSection();

          // 基本信息
          this.BasicInfoSection();

          // 高级选项
          this.AdvancedOptionsSection();

          // 操作按钮
          this.ActionButtons();
        }
        .width('100%')
        .padding({ horizontal: ModernSpacing.MD, vertical: ModernSpacing.MD });
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off);

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ModernColors.BACKGROUND_ALT);
  }

  @Builder ModernPageHeader() {
    Row() {
      // 返回按钮
      Button() {
        CompatibleIcon({ name: IconConstants.ICON_ARROW_LEFT, size: 20,
          color: ModernColors.ON_SURFACE
        });
      }
      .width(44)
      .height(44)
      .backgroundColor('transparent')
      .onClick(() => {
        router.back();
      });

      Column() {
        Text('添加物品')
          .fontSize(ModernTypography.HEADLINE_LARGE)
          .fontWeight(ModernTypography.WEIGHT_BOLD)
          .fontColor(ModernColors.ON_SURFACE);

        Text('记录你的物品信息')
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE_VARIANT);
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ horizontal: ModernSpacing.MD });

      // AI识别按钮
      Button() {
        Column() {
          Text('🤖')
            .fontSize(ModernTypography.BODY_MEDIUM);
          Text('AI识别')
            .fontSize(ModernTypography.LABEL_SMALL)
            .fontColor(ModernColors.ON_PRIMARY);
        }
      }
      .width(60)
      .height(44)
      .backgroundColor(ModernColors.SECONDARY)
      .borderRadius(ModernRadius.MD)
      .onClick(() => this.handleAICameraRecognition());
    }
    .width('100%')
    .padding({
      horizontal: ModernSpacing.MD,
      vertical: ModernSpacing.LG
    })
    .backgroundColor(ModernColors.SURFACE)
    .shadow(ModernShadows.LIGHT);
  }

  @Builder ImageUploadSection() {
    Column() {
      Text('物品图片')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      if (this.uploadedImages.length > 0) {
        // 已上传的图片网格
        Grid() {
          ForEach(this.uploadedImages, (image: string, index: number) => {
            GridItem() {
              Stack() {
                Text("📋")
                  .borderRadius(ModernRadius.MD)
                  .objectFit(ImageFit.Cover);

                // 删除按钮
                Button() {
                  Text('✕')
                    .fontSize(ModernTypography.LABEL_SMALL)
                    .fontColor(ModernColors.ON_ERROR);
                }
                .width(24)
                .height(24)
                .backgroundColor(ModernColors.ERROR)
                .borderRadius(ModernRadius.FULL)
                .position({ x: -8, y: -8 })
                .onClick(() => this.removeImage(index));
              }
              .width('100%')
              .height(100);
            }
          });

          // 上传更多图片按钮
          GridItem() {
            Button() {
              Column() {
                Text('📷')
                  .fontSize(ModernTypography.TITLE_LARGE)
                  .margin({ bottom: ModernSpacing.XS });
                Text('添加图片')
                  .fontSize(ModernTypography.LABEL_SMALL)
                  .fontColor(ModernColors.ON_SURFACE_VARIANT);
              }
            }
            .width('100%')
            .height(100)
            .backgroundColor(ModernColors.SURFACE_CONTAINER)
            .borderRadius(ModernRadius.MD)
            .border({
              width: 2,
              color: ModernColors.OUTLINE,
              style: BorderStyle.Dashed
            })
            .onClick(() => this.handleImageUpload());
          }
        }
        .columnsTemplate('1fr 1fr 1fr')
        .rowsGap(ModernSpacing.SM)
        .columnsGap(ModernSpacing.SM);
      } else {
        // 上传图片按钮
        Button() {
          Column() {
            Text('📷')
              .fontSize(ModernTypography.HEADLINE_MEDIUM)
              .margin({ bottom: ModernSpacing.SM });

            Text('点击添加图片')
              .fontSize(ModernTypography.BODY_MEDIUM)
              .fontColor(ModernColors.ON_SURFACE_VARIANT);

            Text('最多上传9张图片')
              .fontSize(ModernTypography.LABEL_SMALL)
              .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM);
          }
        }
        .width('100%')
        .height(150)
        .backgroundColor(ModernColors.SURFACE_CONTAINER)
        .borderRadius(ModernRadius.MD)
        .border({
          width: 2,
          color: ModernColors.OUTLINE,
          style: BorderStyle.Dashed
        })
        .onClick(() => this.handleImageUpload());
      }
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.MD)
    .shadow(ModernShadows.LIGHT)
    .margin({ bottom: ModernSpacing.MD });
  }

  @Builder BasicInfoSection() {
    Column() {
      Text('基本信息')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      // 物品名称
      ModernTextInput({
        label: '物品名称',
        placeholder: '请输入物品名称',
        text: this.formData.name,
        required: true,
        error: this.errors.name,
        maxLength: 50,
        icon: '📦',
        onChange: (value: string) => {
          this.formData.name = value;
          if (this.errors.name) {
            this.errors.name = undefined;
          }
        }
      });

      // 分类和单位
      Row() {
        ModernSelect({
          label: '分类',
          placeholder: '选择分类',
          value: this.formData.category,
          required: true,
          error: this.errors.category,
          options: ITEM_CATEGORIES,
          onChange: (value: string) => {
            this.formData.category = value;
            if (this.errors.category) {
              this.errors.category = undefined;
            }
          }
        });

        ModernSelect({
          label: '单位',
          placeholder: '选择单位',
          value: this.formData.unit,
          required: true,
          error: this.errors.unit,
          options: ITEM_UNITS,
          onChange: (value: string) => {
            this.formData.unit = value;
            if (this.errors.unit) {
              this.errors.unit = undefined;
            }
          }
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: ModernSpacing.MD });

      // 数量和位置
      Row() {
        ModernTextInput({
          label: '数量',
          placeholder: '请输入数量',
          text: this.formData.quantity.toString(),
          type: 'number',
          required: true,
          error: this.errors.quantity,
          icon: '🔢',
          onChange: (value: string) => {
            const num = parseFloat(value) || 0;
            this.formData.quantity = num;
            if (this.errors.quantity) {
              this.errors.quantity = undefined;
            }
          }
        });

        ModernTextInput({
          label: '存放位置',
          placeholder: '请输入存放位置',
          text: this.formData.location,
          required: true,
          error: this.errors.location,
          maxLength: 30,
          icon: '📍',
          onChange: (value: string) => {
            this.formData.location = value;
            if (this.errors.location) {
              this.errors.location = undefined;
            }
          }
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween');
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.MD)
    .shadow(ModernShadows.LIGHT)
    .margin({ bottom: ModernSpacing.MD });
  }

  @Builder AdvancedOptionsSection() {
    Column() {
      // 切换按钮
      Row() {
        Text('高级选项')
          .fontSize(ModernTypography.TITLE_MEDIUM)
          .fontWeight(ModernTypography.WEIGHT_BOLD)
          .fontColor(ModernColors.ON_SURFACE)
          .layoutWeight(1);

        Button() {
          Text(this.showAdvancedOptions ? '收起 ▲' : '展开 ▼')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.PRIMARY);
        }
        .backgroundColor('transparent')
        .onClick(() => {
          this.showAdvancedOptions = !this.showAdvancedOptions;
        });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 高级选项内容
      if (this.showAdvancedOptions) {
        Column() {
          // 品牌
          ModernTextInput({
            label: '品牌',
            placeholder: '请输入品牌（可选）',
            text: this.formData.brand,
            maxLength: 30,
            icon: '🏷️',
            onChange: (value: string) => {
              this.formData.brand = value;
            }
          });

          // 购买日期和有效期
          Row() {
            ModernTextInput({
              label: '购买日期',
              placeholder: '选择购买日期',
              text: this.formData.purchaseDate,
              type: 'date',
              icon: '📅',
              onChange: (value: string) => {
                this.formData.purchaseDate = value;
              }
            });

            ModernTextInput({
              label: '有效期',
              placeholder: '选择有效期（可选）',
              text: this.formData.expiryDate,
              type: 'date',
              icon: '⏰',
              onChange: (value: string) => {
                this.formData.expiryDate = value;
              }
            });
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ bottom: ModernSpacing.MD });

          // 备注
          ModernTextInput({
            label: '备注',
            placeholder: '请输入备注信息（可选）',
            text: this.formData.notes,
            maxLength: 200,
            multiline: true,
            maxLines: 3,
            icon: '📝',
            onChange: (value: string) => {
              this.formData.notes = value;
            }
          });
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.MD)
    .shadow(ModernShadows.LIGHT)
    .margin({ bottom: ModernSpacing.MD });
  }

  @Builder ActionButtons() {
    Column() {
      // 错误信息
      if (this.errorMessage) {
        Text(this.errorMessage)
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ERROR)
          .textAlign(TextAlign.Center)
          .margin({ bottom: ModernSpacing.MD });
      }

      // 按钮组
      Row() {
        // 取消按钮
        ModernButton({
          label: '取消',
          type: 'outline',
          size: 24,
          fullWidth: true,
          onClick: () => {
            router.back();
          }
        });

        ModernButton({
          label: '保存物品',
          type: 'primary',
          size: 24,
          fullWidth: true,
          loading: this.loading,
          onClick: () => {
            this.handleSubmit();
          }
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween');
    }
    .width('100%');
  }
}