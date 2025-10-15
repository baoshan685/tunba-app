import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { ITEM_CATEGORIES, ITEM_UNITS, COMMON_LOCATIONS } from '../utils/Constants';
import { StyleConstants } from '../common/StyleConstants';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "../components/CompatibleIcon";
import { Icon, StatusIcon, CategoryIcon } from '../components/IconComponents';
import { TabBar } from '../components/TabBar';
import { navigationManager } from '../common/NavigationManager';
import { FixedAIRecognitionService } from '../services/FixedAIRecognitionService';
import { AuthAPIService, createAuthAPIService } from '../services/AuthAPIService';
import { StorageService } from '../services/StorageService';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { AIItem, AIOrderItem } from '../models/ApiModels';
import { AIRecognitionResponse, AIOrderRecognitionResponse } from '../services/AIRecognitionConfig';
import { ProcessedItemData, SmartDataProcessor } from '../services/SmartDataProcessor';
import { MultiItemSelector } from '../components/MultiItemSelector';
import { aiRecognitionService } from '../services/AIRecognitionService';
import { Context } from '@kit.AbilityKit';
import camera from '@ohos.multimedia.camera';
import image from '@ohos.multimedia.image';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';

// 数据接口定义
interface SelectOption {
  value: string;
  label: string;
}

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
  quantity?: number;
  unit?: string;
}

interface Option {
  label: string;
  value: string;
}

// AI识别响应数据接口
interface AIRecognitionResultData {
  items?: (AIItem | AIOrderItem)[];
}

interface AIResponseData {
  success: boolean;
  data?: AIRecognitionResultData;
  error?: string;
}

@Entry
@Component
struct AddItem {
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
  @State showSaveError: boolean = false;

  // 添加模式
  @State addMode: string = 'manual'; // 'manual' | 'camera' | 'gallery' | 'order-single' | 'order-multi'
  @State showImagePreview: boolean = false;
  @State capturedImage: string = '';
  @State isRecognizing: boolean = false;
  @State recognitionResult: RecognitionResult | null = null;

  // 多商品识别相关状态
  @State showMultiItemSelector: boolean = false;
  @State recognizedItems: (AIOrderItem | AIItem)[] = [];
  @State processedItems: ProcessedItemData[] = [];
  @State currentProcessingIndex: number = 0;

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authService: AuthAPIService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    this.initializeServices();
      this.checkAuthentication();
    navigationManager.setCurrentPageContext('pages/AddItem');
    navigationManager.updateCurrentIndexFromRoute();

    // 检查路由参数
    try {
      const params = router.getParams();
      if (params && (params as Record<string, Object>)['mode']) {
        const mode = (params as Record<string, Object>)['mode'] as string;
        if (mode === 'camera') {
          this.addMode = 'camera';
          setTimeout((): void => {
          this.openCamera();
        }, 500);
        } else if (mode === 'gallery') {
          this.addMode = 'gallery';
          setTimeout((): void => {
            this.openGallery();
          }, 500);
        }
      }
    } catch (error) {
      console.error('获取路由参数失败:', error);
    }
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authService = createAuthAPIService(this.storageService);
    this.authStore = createAuthStore(this.storageService);
  }

  // FixedAIRecognitionService是单例模式，不需要额外初始化

  private async checkAuthentication() {
    if (!this.authStore) {
      console.error('AuthStore未初始化');
      this.navigateToLogin();
      return;
    }

    try {
      console.log('开始恢复用户会话...');
      await this.authStore.restoreSession();

      const isAuthenticated = this.authStore.isAuthenticated();
      console.log('用户认证状态:', isAuthenticated);

      if (!isAuthenticated) {
        console.log('用户未认证，跳转到登录页面');
        this.navigateToLogin();
      } else {
        console.log('用户已认证，可以继续使用AI识别功能');
      }
    } catch (error) {
      console.error('认证检查失败:', error);
      console.log('认证失败，跳转到登录页面');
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

  build() {
    Column() {
      // 顶部导航栏
      this.TopNavigation();

      // 全局错误提示区域
      if (this.errorMessage && !this.showImagePreview) {
        this.GlobalErrorBanner();
      }

      // 主要内容区域
      Scroll() {
        Column() {
          // 实物识别卡片
          this.PhysicalRecognitionCard();

          // 订单识别卡片
          this.OrderRecognitionCard();

          // AI智能识别提示
          this.AIRecognitionHint();

          // 图片预览区域（仅在拍照或上传后显示）
          if (this.showImagePreview && this.capturedImage) {
            this.ImagePreviewCard();
          }

          // 表单区域（仅在识别结果存在或手动添加模式时显示）
          if (this.showFormSection()) {
            this.FormSection();
            this.SaveButton();
          }
        }
        .width('100%')
        .padding(16);
      }
      .layoutWeight(1);

      // 底部导航
      TabBar();

      // 多商品选择器弹窗
      if (this.showMultiItemSelector && this.recognizedItems.length > 0) {
        MultiItemSelector({
          items: this.recognizedItems,
          onItemSelect: (index: number) => {
            this.currentProcessingIndex = index;
          },
          onSaveItem: async (itemData: ProcessedItemData) => {
            await this.saveProcessedItem(itemData);
          },
          onSaveAll: async (itemsData: ProcessedItemData[]) => {
            await this.saveMultipleItems(itemsData);
          },
          onClose: () => {
            this.showMultiItemSelector = false;
            this.recognizedItems = [];
            this.processedItems = [];
          }
        });
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(StyleConstants.BACKGROUND_SECONDARY);
  }

  @Builder TopNavigation() {
    Row() {
      Button('←')
        .width(28)
        .height(28)
        .backgroundColor('#EFF6FF')
        .borderRadius(20)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(StyleConstants.PRIMARY_COLOR)
        .onClick(() => router.back());

      Text('添加物品')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#0F172B')
        .layoutWeight(1)
        .textAlign(TextAlign.Center);
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
    .backgroundColor(StyleConstants.BACKGROUND_CARD)
    .shadow({ radius: 2, color: StyleConstants.GRAY_200, offsetX: 0, offsetY: 2 });
  }

  @Builder GlobalErrorBanner() {
    Row() {
      Text('⚠️')
        .fontSize(16)
        .margin({ right: 8 });

      Text(this.errorMessage)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis });

      Button('×')
        .width(24)
        .height(24)
        .backgroundColor('rgba(255, 255, 255, 0.2)')
        .borderRadius(12)
        .fontSize(16)
        .fontColor('#FFFFFF')
        .onClick(() => {
          this.errorMessage = '';
        });
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor('#EF4444')
    .alignItems(VerticalAlign.Center);
  }

  @Builder PhysicalRecognitionCard() {
    Column() {
      Row() {
        // 实物识别图标
        Row() {
          Text('🔍')
            .fontSize(20)
            .fontWeight(FontWeight.Bold);
        }
        .width(32)
        .height(32)
        .backgroundColor('#DBEAFE')
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center);

        Text('实物识别')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#0F172B')
          .margin({ left: 12 });
      }
      .alignItems(VerticalAlign.Center)
      .width('100%')
      .margin({ bottom: 16 });

      Row() {
        // 拍照添加按钮
        Button() {
          Column() {
            Text('📷')
              .fontSize(20)
              .margin({ bottom: 8 });

            Text('拍照添加')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF');
          }
          .padding({ top: 20, bottom: 12 })
        }
        .width(147)
        .height(80)
        .backgroundColor('#155DFC')
        .borderRadius(28)
        .onClick(() => {
          this.addMode = 'camera';
          this.openCamera();
        });

        // 上传照片按钮
        Button() {
          Column() {
            Text('📁')
              .fontSize(20)
              .margin({ bottom: 8 });

            Text('上传照片')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#314158');
          }
          .padding({ top: 20, bottom: 12 })
        }
        .width(147)
        .height(80)
        .backgroundColor('#F8FAFC')
        .borderRadius(28)
        .border({ width: 1, color: '#E2E8F0' })
        .onClick(() => {
          this.addMode = 'gallery';
          this.openGallery();
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .padding({ top: 25, left: 25, right: 25, bottom: 16 })
    .backgroundColor(StyleConstants.BACKGROUND_CARD)
    .borderRadius(28)
    .margin({ bottom: 24 })
    .border({ width: 1, color: '#F1F5F9' })
    .shadow({ radius: 3, color: 'rgba(0, 0, 0, 0.05)', offsetX: 0, offsetY: 1 });
  }

  @Builder OrderRecognitionCard() {
    Column() {
      Row() {
        // 订单识别图标
        Row() {
          Text('📋')
            .fontSize(20)
            .fontWeight(FontWeight.Bold);
        }
        .width(32)
        .height(32)
        .backgroundColor('#D1FAE5')
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center);

        Column() {
          Text('订单识别')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#0F172B')
            .alignSelf(ItemAlign.Start);

          Text('智能识别订单中的商品信息')
            .fontSize(12)
            .fontColor('#64748B')
            .margin({ top: 2 });
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 });
      }
      .alignItems(VerticalAlign.Center)
      .width('100%')
      .margin({ bottom: 16 });

      Row() {
        // 单商品订单识别
        Button() {
          Column() {
            Text('📦')
              .fontSize(20)
              .margin({ bottom: 8 });

            Text('单商品订单')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF');
          }
          .padding({ top: 20, bottom: 12 })
        }
        .width(147)
        .height(80)
        .backgroundColor('#00A63E')
        .borderRadius(28)
        .onClick(() => {
          this.addMode = 'order-single';
          this.openGallery();
        });

        // 多商品订单识别
        Button() {
          Column() {
            Text('📋')
              .fontSize(20)
              .margin({ bottom: 8 });

            Text('多商品订单')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF');
          }
          .padding({ top: 20, bottom: 12 })
        }
        .width(147)
        .height(80)
        .backgroundColor('#155DFC')
        .borderRadius(28)
        .onClick(() => {
          this.addMode = 'order-multi';
          this.openGallery();
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 12 });

      Row() {
        // 手动输入按钮
        Button() {
          Column() {
            Text('✏️')
              .fontSize(18)
              .margin({ bottom: 6 });

            Text('手动输入')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor('#314158');
          }
          .padding({ top: 16, bottom: 10 })
        }
        .width(147)
        .height(70)
        .backgroundColor('#F8FAFC')
        .borderRadius(28)
        .border({ width: 1, color: '#E2E8F0' })
        .onClick(() => {
          this.addMode = 'manual';
          this.showImagePreview = false;
          this.capturedImage = '';
          this.recognitionResult = null;
        });

        // 使用说明
        Column() {
          Text('💡 支持购物小票、订单截图')
            .fontSize(11)
            .fontColor('#64748B')
            .margin({ bottom: 2 });

          Text('自动识别商品名称、价格、日期等')
            .fontSize(11)
            .fontColor('#64748B');
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 });
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .padding({ top: 25, left: 25, right: 25, bottom: 16 })
    .backgroundColor(StyleConstants.BACKGROUND_CARD)
    .borderRadius(28)
    .margin({ bottom: 24 })
    .border({ width: 1, color: '#F1F5F9' })
    .shadow({ radius: 3, color: 'rgba(0, 0, 0, 0.05)', offsetX: 0, offsetY: 1 });
  }

  @Builder AIRecognitionHint() {
    Column() {
      Row() {
        // AI智能识别图标
        Row() {
          if (this.isRecognizing) {
            LoadingProgress()
              .width(14)
              .height(14)
              .color('#155DFC');
          } else {
            Text('🤖')
              .fontSize(14)
              .fontWeight(FontWeight.Bold);
          }
        }
        .width(24)
        .height(24)
        .backgroundColor('#DBEAFE')
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center);

        Column() {
          Text('AI智能识别')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#0F172B');

          if (this.isRecognizing) {
            Text('正在识别中，请稍候...')
              .fontSize(12)
              .fontColor('#155DFC')
              .margin({ top: 2 });
          }
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 });
      }
      .alignItems(VerticalAlign.Center)
      .width('100%')
      .margin({ bottom: 8 });

      if (!this.isRecognizing) {
        Text('支持自动识别物品名称、分类、过期时间等信息，让添加更简单高效')
          .fontSize(14)
          .fontColor('#45556C')
          .lineHeight(20);
      }
    }
    .width('100%')
    .padding({ top: 17, left: 17, right: 17, bottom: this.isRecognizing ? 17 : 8 })
    .backgroundColor(this.isRecognizing ? '#F0F8FF' : '#EFF6FF')
    .borderRadius(28)
    .margin({ bottom: 24 })
    .border({ width: 1, color: this.isRecognizing ? '#155DFC' : '#DBEAFE' });
  }

  @Builder ImagePreviewCard() {
    Column() {
      Text('识别结果')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(StyleConstants.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 16 });

      Row() {
        Image(this.capturedImage)
          .width(80)
          .height(80)
          .borderRadius(12)
          .objectFit(ImageFit.Cover);

        Column() {
          if (this.isRecognizing) {
            Row() {
              LoadingProgress()
                .width(16)
                .height(16);
              Text('正在识别中...')
                .fontSize(14)
                .fontColor(StyleConstants.TEXT_SECONDARY)
                .margin({ left: 8 });
            }
          } else if (this.recognitionResult) {
            Text(`物品：${this.recognitionResult.name}`)
              .fontSize(14)
              .fontColor(StyleConstants.TEXT_PRIMARY)
              .margin({ bottom: 4 });

            if (this.recognitionResult.brand) {
              Text(`品牌：${this.recognitionResult.brand}`)
                .fontSize(12)
                .fontColor(StyleConstants.TEXT_SECONDARY)
                .margin({ bottom: 4 });
            }

            if (this.recognitionResult.category) {
              Text(`分类：${this.recognitionResult.category}`)
                .fontSize(12)
                .fontColor(StyleConstants.TEXT_SECONDARY);
            }
          } else if (this.errorMessage) {
            // 显示识别错误信息
            Column() {
              Row() {
                Text('⚠️')
                  .fontSize(14)
                  .margin({ right: 4 });
                Text('识别失败')
                  .fontSize(14)
                  .fontColor('#EF4444')
                  .fontWeight(FontWeight.Medium);
              }
              .margin({ bottom: 4 });

              Text(this.errorMessage)
                .fontSize(12)
                .fontColor('#EF4444')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis });

              // 重新识别按钮
              Button('重新识别')
                .fontSize(12)
                .backgroundColor('#EF4444')
                .fontColor('#FFFFFF')
                .borderRadius(6)
                .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                .margin({ top: 8 })
                .onClick(() => {
                  this.errorMessage = '';
                  this.recognizeImage();
                });
            }
            .alignItems(HorizontalAlign.Start);
          } else {
            Text('点击图片重新选择')
              .fontSize(14)
              .fontColor(StyleConstants.TEXT_SECONDARY);
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 });

        Button('重新选择')
          .fontSize(12)
          .backgroundColor(StyleConstants.BACKGROUND_INPUT)
          .fontColor(StyleConstants.GRAY_700)
          .onClick(() => {
            if (this.addMode === 'camera') {
              this.openCamera();
            } else {
              this.openGallery();
            }
          });
      }
      .width('100%')
      .padding(16)
      .backgroundColor(StyleConstants.BACKGROUND_HOVER)
      .borderRadius(12);
    }
    .width('100%')
    .margin({ bottom: 20 });
  }

  @Builder FormSection() {
    Column() {
      // 基本信息
      Text('基本信息')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#0F172B')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 16 });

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
            Button('−')
              .fontSize(18)
              .fontColor('#6B7280')
              .backgroundColor('#F3F4F6')
              .borderRadius(8)
              .width(36)
              .height(36)
              .onClick(() => {
                if (this.formData.quantity > 1) {
                  this.formData.quantity--;
                }
              });

            TextInput({ placeholder: '1', text: this.formData.quantity.toString() })
              .fontSize(14)
              .textAlign(TextAlign.Center)
              .backgroundColor('#F3F4F6')
              .borderRadius(8)
              .width(60)
              .height(36)
              .type(InputType.Number)
              .onChange((value: string) => {
                const num = parseInt(value) || 1;
                this.formData.quantity = Math.max(1, num);
              });

            Button('+')
              .fontSize(18)
              .fontColor('#6B7280')
              .backgroundColor('#F3F4F6')
              .borderRadius(8)
              .width(36)
              .height(36)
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
      Text('时间信息')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#0F172B')
        .alignSelf(ItemAlign.Start)
        .margin({ top: 20, bottom: 16 });

      // 购买日期
      this.FormDate('购买日期', this.formData.purchaseDate, (date: string) => {
        this.formData.purchaseDate = date;
      });

      // 到期日期
      this.FormDate('到期日期', this.formData.expiryDate, (date: string) => {
        this.formData.expiryDate = date;
      }, true);

      // 备注
      Text('备注')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#0F172B')
        .alignSelf(ItemAlign.Start)
        .margin({ top: 20, bottom: 16 });

      TextArea({ placeholder: '请输入备注信息（可选）', text: this.formData.notes || '' })
        .fontSize(14)
        .fontColor('#374151')
        .backgroundColor('#F3F4F6')
        .borderRadius(12)
        .padding(16)
        .height(100)
        .onChange((value: string) => {
          this.formData.notes = value;
        });
    }
    .width('100%')
    .padding(20)
    .backgroundColor(StyleConstants.BACKGROUND_CARD)
    .borderRadius(28)
    .margin({ bottom: 20 })
    .border({ width: 1, color: '#F1F5F9' })
    .shadow({ radius: 3, color: 'rgba(0, 0, 0, 0.05)', offsetX: 0, offsetY: 1 });
  }

  @Builder SaveButton() {
    Column() {
      // 错误提示
      if (this.showSaveError) {
        Row() {
          Text('⚠️')
            .fontSize(16)
            .margin({ right: 8 });

          Text(this.errorMessage)
            .fontSize(14)
            .fontColor('#EF4444')
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1);
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FEE2E2')
        .borderRadius(12)
        .margin({ bottom: 16 });
      }

      Button(this.loading ? '保存中...' : '保存物品')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .backgroundColor('#155DFC')
        .borderRadius(12)
        .padding({ top: 16, bottom: 16 })
        .width('100%')
        .enabled(!this.loading)
        .onClick(() => this.saveItem());
    }
    .margin({ bottom: 20 });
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
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 8 });

      TextInput({ placeholder: placeholder, text: value || '' })
        .fontSize(14)
        .fontColor('#374151')
        .backgroundColor('#F3F4F6')
        .borderRadius(8)
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .height(44)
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
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 8 });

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
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 8 });

      TextInput({ placeholder: optional ? '请选择日期（可选）' : '请选择日期', text: value || '' })
        .fontSize(14)
        .fontColor('#374151')
        .backgroundColor('#F3F4F6')
        .borderRadius(8)
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .height(44)
        .type(InputType.Normal)
        .onChange((value: string) => {
          onChange(value);
        });
    }
    .width('100%')
    .margin({ bottom: 16 });
  }

  private createUnitOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    options.push({ value: this.formData.unit, label: this.formData.unit });

    for (let i = 0; i < ITEM_UNITS.length; i++) {
      const unit = ITEM_UNITS[i];
      if (unit.value !== this.formData.unit) {
        options.push({ value: unit.value, label: unit.label });
      }
    }

    return options;
  }

  private createSelectOptions(options: Option[], currentValue: string): SelectOption[] {
    const selectOptions: SelectOption[] = [];
    const currentLabel = options.find(opt => opt.value === currentValue)?.label || currentValue;
    selectOptions.push({ value: currentValue, label: currentLabel });

    for (let i = 0; i < options.length; i++) {
      const option = options[i];
      if (option.value !== currentValue) {
        selectOptions.push({ value: option.value, label: option.label });
      }
    }

    return selectOptions;
  }

  private async openCamera() {
    try {
      console.log('启动相机拍照...');
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;

      photoPicker.select(photoSelectOptions).then((photoSelectResult) => {
        console.log('拍照结果:', photoSelectResult);
        if (photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
          console.log('拍照成功，图片URI:', photoSelectResult.photoUris[0]);
          this.capturedImage = photoSelectResult.photoUris[0];
          this.showImagePreview = true;
          console.log('开始自动识别图片...');
          this.recognizeImage();
        } else {
          console.log('拍照取消或失败');
          this.showRecognitionError('拍照取消或失败');
        }
      }).catch((error: BusinessError) => {
        console.error('拍照失败:', error);
        this.showRecognitionError('拍照失败，请重试');
      });

    } catch (error) {
      console.error('相机启动失败:', error);
      this.showRecognitionError('相机启动失败，尝试从相册选择');
      this.openGallery();
    }
  }

  private async openGallery() {
    try {
      console.log('打开图库选择图片...');
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;

      photoPicker.select(photoSelectOptions).then((photoSelectResult) => {
        console.log('图片选择结果:', photoSelectResult);
        if (photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
          console.log('图片选择成功，图片URI:', photoSelectResult.photoUris[0]);
          this.capturedImage = photoSelectResult.photoUris[0];
          this.showImagePreview = true;
          console.log('开始自动识别图片...');
          this.recognizeImage();
        } else {
          console.log('图片选择取消或失败');
          this.showRecognitionError('图片选择取消或失败');
        }
      }).catch((error: BusinessError) => {
        console.error('图库选择失败:', error);
        this.showRecognitionError('图片选择失败，请重试');
      });

    } catch (error) {
      console.error('图库启动失败:', error);
      this.showRecognitionError('无法访问图库，请检查权限设置');
    }
  }

  private async recognizeImage() {
    if (!this.capturedImage) {
      console.error('没有可识别的图片');
      this.showRecognitionError('没有可识别的图片，请重新选择');
      return;
    }

    console.log('=== 开始AI识别 ===');
    console.log('图片URI:', this.capturedImage);
    console.log('识别模式:', this.addMode);
    
    // 清除之前的错误信息和识别结果
    this.errorMessage = '';
    this.recognitionResult = null;
    this.isRecognizing = true;

    try {
      // 检查认证服务
      if (!this.authService) {
        throw new Error('认证服务未初始化，请重新打开页面');
      }

      console.log('检查认证状态...');

      // 首先检查AuthStore的状态
      if (this.authStore) {
        const isAuthStoreAuthenticated = this.authStore.isAuthenticated();
        console.log('AuthStore认证状态:', isAuthStoreAuthenticated);

        if (!isAuthStoreAuthenticated) {
          // 尝试恢复会话
          console.log('AuthStore未认证，尝试恢复会话...');
          try {
            await this.authStore.restoreSession();
            const restoredAuth = this.authStore.isAuthenticated();
            console.log('会话恢复后认证状态:', restoredAuth);
            if (!restoredAuth) {
              throw new Error('用户未登录，请先登录后再使用AI识别功能');
            }
          } catch (restoreError) {
            console.error('会话恢复失败:', restoreError);
            throw new Error('用户未登录，请先登录后再使用AI识别功能');
          }
        }
      }

      // 获取Token
      const token = await this.authService.getToken();
      if (!token) {
        console.error('Token为空');
        throw new Error('请先登录后再使用AI识别功能');
      }
      console.log('获取到token: 成功');
      console.log('Token前10位:', token.substring(0, 10) + '...');

      // 验证Token有效性
      console.log('验证Token有效性...');
      try {
        const isValid = await this.authService.isAuthenticated();
        if (!isValid) {
          console.log('Token已失效，需要重新登录');
          throw new Error('登录已过期，请重新登录后再试');
        }
        console.log('Token验证通过');
      } catch (authError) {
        console.error('Token验证失败:', authError);
        throw new Error('认证失败，请重新登录后再试');
      }

      // 使用修复后的AI识别服务
      const aiService = FixedAIRecognitionService.getInstance();
      const uiContext = getContext(this) as common.UIAbilityContext;

      // 根据模式选择识别类型
      let recognitionType: 'order' | 'multi-order' | 'item' | 'physical';
      if (this.addMode === 'order-single') {
        recognitionType = 'order';
      } else if (this.addMode === 'order-multi') {
        recognitionType = 'multi-order';
      } else {
        recognitionType = 'item';
      }

      console.log(`开始${recognitionType}识别...`);

      // 执行识别
      const result = await aiService.recognizeImage(
        this.capturedImage,
        recognitionType,
        uiContext,
        (progress) => {
          console.log(`识别进度: ${progress.percentage}%`);
        }
      );

      console.log('识别响应:', JSON.stringify(result).substring(0, 500));

      if (result.success && result.data) {
        const responseData = result.data as AIRecognitionResultData;

        if (recognitionType === 'order') {
          // 单商品订单识别
          if (responseData.items && responseData.items.length > 0) {
            const recognizedItem = responseData.items[0] as AIOrderItem;
            console.log('识别到的物品:', recognizedItem);

            // 使用智能数据处理
            const processedData = SmartDataProcessor.processItemData(recognizedItem);
            console.log('处理后的数据:', JSON.stringify(processedData));

            this.recognitionResult = {
              name: processedData.name,
              brand: processedData.brand,
              category: processedData.category,
              quantity: processedData.quantity,
              unit: processedData.unit
            };

            // 自动填充表单
            this.formData.name = processedData.name;
            this.formData.brand = processedData.brand || '';
            this.formData.category = processedData.category;
            this.formData.quantity = processedData.quantity;
            this.formData.unit = processedData.unit;
            this.formData.location = processedData.location;
            this.formData.purchaseDate = processedData.purchaseDate;
            this.formData.expiryDate = processedData.expiryDate || '';

            console.log(`单商品订单识别成功: ${processedData.name}`);
            console.log('表单已自动填充');
          } else {
            throw new Error('未能从订单中识别出物品信息');
          }
        } else if (recognitionType === 'multi-order') {
          // 多商品订单识别
          if (responseData.items && responseData.items.length > 0) {
            this.recognizedItems = responseData.items as (AIItem | AIOrderItem)[];
            console.log(`识别到 ${this.recognizedItems.length} 个商品`);

            // 处理所有商品数据
            this.processedItems = SmartDataProcessor.processMultiItemData(this.recognizedItems);
            console.log('处理后的商品数据:', JSON.stringify(this.processedItems));

            // 显示多商品选择器
            this.showMultiItemSelector = true;
            console.log('显示多商品选择器');
          } else {
            throw new Error('未能从订单中识别出商品信息');
          }
        } else {
          // 物品识别
          if (responseData.items && responseData.items.length > 0) {
            const recognizedItem = responseData.items[0] as AIItem;
            console.log('识别到的物品:', recognizedItem);

            this.recognitionResult = {
              name: recognizedItem.name,
              brand: recognizedItem.brand,
              category: recognizedItem.category,
              quantity: recognizedItem.quantity,
              unit: recognizedItem.unit
            };

            // 自动填充表单
            this.formData.name = recognizedItem.name;
            this.formData.brand = recognizedItem.brand || '';
            this.formData.category = recognizedItem.category || '';
            if (recognizedItem.quantity) {
              this.formData.quantity = recognizedItem.quantity;
            }
            if (recognizedItem.unit) {
              this.formData.unit = recognizedItem.unit;
            }

            console.log(`物品识别成功: ${recognizedItem.name}`);
            console.log('表单已自动填充');
          } else {
            throw new Error('未能识别出物品信息');
          }
        }
      } else {
        throw new Error(result.error || '识别失败');
      }
    } catch (error) {
      console.error('图片识别失败:', error);
      this.showRecognitionError(error.message);
    } finally {
      this.isRecognizing = false;
    }
  }

  private showRecognitionError(message: string) {
    console.error('识别错误:', message);
    this.errorMessage = message;
    this.isRecognizing = false;
    this.recognitionResult = null;
    
    // 显示错误提示3秒后自动清除
    setTimeout(() => {
      if (this.errorMessage === message) {
        this.errorMessage = '';
      }
    }, 5000);
  }

  private showFormSection(): boolean {
    // 只有在以下情况下显示表单区域：
    // 1. 有识别结果
    // 2. 用户选择了手动输入模式
    // 3. 有上传的图片（正在识别或识别完成）
    return !!this.recognitionResult ||
           this.addMode === 'manual' ||
           (this.showImagePreview && !!this.capturedImage);
  }

  private showOrderImportDialog() {
    // 这里可以添加订单导入的对话框逻辑
    console.log('订单导入功能待实现');
    this.errorMessage = '订单导入功能正在开发中';
    setTimeout(() => {
      this.errorMessage = '';
    }, 3000);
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
    this.showSaveError = false;
    this.errorMessage = '';

    try {
      await itemStore.addItem(this.formData);
      router.back();
    } catch (error) {
      console.error('保存物品失败:', error);
      this.errorMessage = error.message || '保存物品失败，请稍后重试';
      this.showSaveError = true;

      setTimeout((): void => {
        this.showSaveError = false;
      }, 3000);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 保存处理后的单个商品数据
   */
  private async saveProcessedItem(itemData: ProcessedItemData) {
    try {
      console.log('保存处理后的商品数据:', JSON.stringify(itemData));

      // 转换为表单数据格式
      const formData: AddItemFormData = {
        name: itemData.name,
        category: itemData.category,
        quantity: itemData.quantity,
        unit: itemData.unit,
        location: itemData.location,
        brand: itemData.brand || '',
        purchaseDate: itemData.purchaseDate,
        expiryDate: itemData.expiryDate || '',
        notes: itemData.notes || ''
      };

      await itemStore.addItem(formData);
      console.log('商品保存成功');
    } catch (error) {
      console.error('保存处理后商品失败:', error);
      throw new Error(error.message || '保存失败');
    }
  }

  /**
   * 批量保存多个商品
   */
  private async saveMultipleItems(itemsData: ProcessedItemData[]) {
    try {
      console.log(`开始批量保存 ${itemsData.length} 个商品`);

      for (let i = 0; i < itemsData.length; i++) {
        const itemData = itemsData[i];
        console.log(`保存第 ${i + 1} 个商品:`, itemData.name);

        await this.saveProcessedItem(itemData);
      }

      console.log('所有商品保存成功');
    } catch (error) {
      console.error('批量保存失败:', error);
      throw new Error(error.message || '批量保存失败');
    }
  }
}