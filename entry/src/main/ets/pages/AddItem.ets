import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { ITEM_CATEGORIES, ITEM_UNITS, COMMON_LOCATIONS } from '../utils/Constants';
import { StyleConstants } from '../common/StyleConstants';
import { IconConstants } from '../common/IconConstants';
import { Icon, StatusIcon, CategoryIcon } from '../components/IconComponents';
import { TabBar } from '../components/TabBar';
import { navigationManager } from '../common/NavigationManager';
import { enhancedAIRecognitionService } from '../services/EnhancedAIRecognitionService';
import { AuthAPIService, createAuthAPIService } from '../services/AuthAPIService';
import { StorageService } from '../services/StorageService';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { AIItem, AIOrderItem } from '../models/ApiModels';
import { Context } from '@kit.AbilityKit';
import camera from '@ohos.multimedia.camera';
import image from '@ohos.multimedia.image';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';

// 本地接口定义
interface OrderData {
  orderNumber?: string;
  items?: OrderItem[];
  totalPrice?: number;
  orderDate?: string;
}

interface OrderItem {
  name: string;
  brand?: string;
  category?: string;
  quantity: number;
  unit: string;
  price?: number;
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
  
  // 是否已识别物品信息
  @State hasRecognizedItem: boolean = false;

  aboutToAppear() {
    // 初始化服务和认证检查
    this.initializeServices();
    this.checkAuthentication();

    // 初始化导航状态
    navigationManager.setCurrentPageContext('pages/AddItem');
    navigationManager.updateCurrentIndexFromRoute();

    // 检查是否有指定模式参数
    try {
      const params = router.getParams();
      if (params && (params as Record<string, Object>)['mode']) {
        const mode = (params as Record<string, Object>)['mode'] as string;
        if (mode === 'camera') {
          this.addMode = 'physical';
          this.physicalInputMode = 'camera';
          // 延迟打开相机，确保页面完全加载
          setTimeout(() => {
            this.openCamera();
          }, 500);
        } else if (mode === 'gallery') {
          this.addMode = 'physical';
          this.physicalInputMode = 'gallery';
          // 延迟打开相册，确保页面完全加载
          setTimeout(() => {
            this.openGallery();
          }, 500);
        }
      }
    } catch (error) {
      console.error('获取路由参数失败:', error);
    }
  }

  // 添加方式状态
  @State private addMode: string = 'physical'; // 'physical' | 'order'

  // 实物录入相关状态
  @State private physicalInputMode: string = 'camera'; // 'camera' | 'gallery'
  @State private capturedImage: string = '';
  @State private recognitionResult: RecognitionResult | null = null;
  @State private uploadedImage: string = '';
  @State private isRecognizing: boolean = false;
  @State private authError: boolean = false;

  // 订单录入相关状态
  @State private orderInputMode: string = 'screenshot'; // 'screenshot' | 'import'
  @State private orderScreenshot: string = '';
  @State private orderData: OrderData | null = null;
  @State private parsedOrderItems: OrderItem[] = [];
  @State private isParsingOrder: boolean = false;
  @State private errorMessage: string = '';
  @State private showSaveError: boolean = false;

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authService: AuthAPIService | null = null;
  private authStore: AuthStore | null = null;

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authService = createAuthAPIService(this.storageService);
    this.authStore = createAuthStore(this.storageService);
  }

  private async checkAuthentication() {
    if (!this.authStore) {
      this.navigateToLogin();
      return;
    }

    try {
      // 尝试恢复会话
      await this.authStore.restoreSession();

      // 检查是否已认证
      const isAuthenticated = this.authStore.isAuthenticated();

      if (!isAuthenticated) {
        // 未登录，跳转到登录页面
        this.navigateToLogin();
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

  build() {
    Column() {
      // 主要内容区域
      Column() {
        // 顶部标题栏
        Row() {
          Button() {
            Icon({
              icon: IconConstants.ICON_BACK,
              iconSize: 'medium',
              color: StyleConstants.PRIMARY_COLOR
            });
          }
          .fontSize(14)
          .fontColor(StyleConstants.PRIMARY_COLOR)
          .backgroundColor('transparent')
          .onClick(() => {
            router.back();
          });

          Text('添加物品')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center);

          Text('保存')
            .fontSize(14)
            .fontColor(StyleConstants.PRIMARY_COLOR)
            .opacity(this.loading ? 0.5 : 1)
            .onClick(() => {
              if (!this.loading) {
                this.saveItem();
              }
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor(StyleConstants.BACKGROUND_CARD);

        // 录入方式选择
        Row() {
          Column() {
            Icon({
              icon: IconConstants.ICON_CAMERA,
              iconSize: 'large',
              color: this.addMode === 'physical' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY
            })
            .margin({ bottom: 8 });

            Text('实物录入')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.addMode === 'physical' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_PRIMARY);

            Text('拍照或上传照片')
              .fontSize(12)
              .fontColor(StyleConstants.TEXT_SECONDARY);
          }
          .width('48%')
          .padding(16)
          .backgroundColor(this.addMode === 'physical' ? StyleConstants.BACKGROUND_SELECTED : StyleConstants.BACKGROUND_HOVER)
          .borderRadius(12)
          .border({ width: this.addMode === 'physical' ? 2 : 1, color: this.addMode === 'physical' ? StyleConstants.PRIMARY_COLOR : StyleConstants.GRAY_200 })
          .onClick(() => {
            this.addMode = 'physical';
          });

          Blank();

          Column() {
            Icon({
              icon: IconConstants.ICON_GALLERY,
              iconSize: 'large',
              color: this.addMode === 'order' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY
            })
            .margin({ bottom: 8 });

            Text('订单录入')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.addMode === 'order' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_PRIMARY);

            Text('上传截图或导入订单')
              .fontSize(12)
              .fontColor(StyleConstants.TEXT_SECONDARY);
          }
          .width('48%')
          .padding(16)
          .backgroundColor(this.addMode === 'order' ? StyleConstants.BACKGROUND_SELECTED : StyleConstants.BACKGROUND_HOVER)
          .borderRadius(12)
          .border({ width: this.addMode === 'order' ? 2 : 1, color: this.addMode === 'order' ? StyleConstants.PRIMARY_COLOR : StyleConstants.GRAY_200 })
          .onClick(() => {
            this.addMode = 'order';
          });
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 16 })
        .backgroundColor(StyleConstants.BACKGROUND_CARD);

        // 表单内容
        Scroll() {
          Column() {
            // 实物录入模式
            if (this.addMode === 'physical') {
              this.PhysicalInputSection();
            }
            // 订单录入模式
            else if (this.addMode === 'order') {
              this.OrderInputSection();
            }

            // 只有在识别后才显示物品信息表单
            if (this.hasRecognizedItem) {
              // 基本信息（所有模式通用）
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
                    .fontColor(StyleConstants.GRAY_700)
                    .alignSelf(ItemAlign.Start);

                  Row() {
                    Button('-')
                      .fontSize(16)
                      .fontColor(StyleConstants.TEXT_SECONDARY)
                      .backgroundColor(StyleConstants.BACKGROUND_INPUT)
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
                      .backgroundColor(StyleConstants.BACKGROUND_INPUT)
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
                      .fontColor(StyleConstants.TEXT_SECONDARY)
                      .backgroundColor(StyleConstants.BACKGROUND_INPUT)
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
                    .fontColor(StyleConstants.GRAY_700)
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
                .fontColor(StyleConstants.GRAY_700)
                .backgroundColor(StyleConstants.BACKGROUND_INPUT)
                .borderRadius(8)
                .padding(12)
                .height(80)
                .onChange((value: string) => {
                  this.formData.notes = value;
                });
            } else {
              // 未识别时显示提示信息
              Column() {
                Text('请先选择识别方式并识别物品')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(StyleConstants.TEXT_SECONDARY)
                  .textAlign(TextAlign.Center)
                  .margin({ top: 40, bottom: 20 });
                
                Text('选择"实物录入"拍照或上传照片，或选择"订单录入"上传订单截图')
                  .fontSize(14)
                  .fontColor(StyleConstants.TEXT_SECONDARY)
                  .textAlign(TextAlign.Center)
                  .padding({ left: 32, right: 32 });
              }
              .width('100%')
              .height(200)
              .justifyContent(FlexAlign.Center);
            }
          }
          .width('100%')
          .padding(16);
        }
        .layoutWeight(1);

        // 底部保存按钮
        if (this.hasRecognizedItem) {
          Column() {
            // 错误提示
            if (this.showSaveError) {
              Row() {
                Icon({
                  icon: IconConstants.ICON_ERROR,
                  iconSize: 'small',
                  color: StyleConstants.DANGER_COLOR
                })
                .margin({ right: 8 });

                Text(this.errorMessage)
                  .fontSize(14)
                  .fontColor(StyleConstants.DANGER_COLOR)
                  .fontWeight(FontWeight.Medium)
                  .layoutWeight(1);
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#FEE2E2')
              .borderRadius(8)
              .margin({ bottom: 12 });
            }

            Button(this.loading ? '保存中...' : '保存物品')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(StyleConstants.TEXT_WHITE)
              .backgroundColor(StyleConstants.PRIMARY_COLOR)
              .borderRadius(StyleConstants.BORDER_RADIUS_MD)
              .padding({ left: 24, right: 24, top: StyleConstants.SPACING_MD, bottom: StyleConstants.SPACING_MD })
              .width('100%')
              .enabled(!this.loading)
              .onClick(() => {
                this.saveItem();
              });
          }
        }
      }
      .width('100%')
      .padding(16)
      .backgroundColor(StyleConstants.BACKGROUND_CARD)
      .layoutWeight(1)
      .backgroundColor(StyleConstants.BACKGROUND_SECONDARY);

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  @Builder FormSection(title: string) {
    Text(title)
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
      .fontColor(StyleConstants.TEXT_PRIMARY)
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
        .fontColor(StyleConstants.GRAY_700)
        .alignSelf(ItemAlign.Start);

      TextInput({ placeholder: placeholder, text: value || '' })
        .fontSize(14)
        .fontColor(StyleConstants.GRAY_700)
        .backgroundColor(StyleConstants.BACKGROUND_INPUT)
        .borderRadius(8)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .height(40)
        .onChange((value: string) => {
          onChange(value);
        });

      if (error) {
        Text(error)
          .fontSize(12)
          .fontColor(StyleConstants.DANGER_COLOR)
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
        .fontColor(StyleConstants.GRAY_700)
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
        .fontColor(StyleConstants.GRAY_700)
        .alignSelf(ItemAlign.Start);

      TextInput({ placeholder: optional ? '请选择日期（可选）' : '请选择日期', text: value || '' })
        .fontSize(14)
        .fontColor(StyleConstants.GRAY_700)
        .backgroundColor(StyleConstants.BACKGROUND_INPUT)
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

  @Builder PhysicalInputSection() {
    Column() {
      // 实物录入方式选择
      Text('实物录入方式')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(StyleConstants.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 12 });

      Row() {
        Column() {
          Icon({
            icon: IconConstants.ICON_CAMERA,
            iconSize: 'large',
            color: this.physicalInputMode === 'camera' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY
          })
          .margin({ bottom: 8 });

          Text('拍照添加')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.physicalInputMode === 'camera' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_PRIMARY);

          Text('自动识别物品')
            .fontSize(12)
            .fontColor(StyleConstants.TEXT_SECONDARY);
        }
        .width('48%')
        .padding(12)
        .backgroundColor(this.physicalInputMode === 'camera' ? StyleConstants.BACKGROUND_SELECTED : StyleConstants.BACKGROUND_HOVER)
        .borderRadius(8)
        .border({ width: this.physicalInputMode === 'camera' ? 2 : 1, color: this.physicalInputMode === 'camera' ? StyleConstants.PRIMARY_COLOR : StyleConstants.GRAY_200 })
        .onClick(() => {
          this.physicalInputMode = 'camera';
          this.openCamera();
        });

        Blank();

        Column() {
          Icon({
            icon: IconConstants.ICON_GALLERY,
            iconSize: 'large',
            color: this.physicalInputMode === 'gallery' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY
          })
          .margin({ bottom: 8 });

          Text('上传照片')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.physicalInputMode === 'gallery' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_PRIMARY);

          Text('选择已有图片')
            .fontSize(12)
            .fontColor(StyleConstants.TEXT_SECONDARY);
        }
        .width('48%')
        .padding(12)
        .backgroundColor(this.physicalInputMode === 'gallery' ? StyleConstants.BACKGROUND_SELECTED : StyleConstants.BACKGROUND_HOVER)
        .borderRadius(8)
        .border({ width: this.physicalInputMode === 'gallery' ? 2 : 1, color: this.physicalInputMode === 'gallery' ? StyleConstants.PRIMARY_COLOR : StyleConstants.GRAY_200 })
        .onClick(() => {
          this.physicalInputMode = 'gallery';
          this.openGallery();
        });

      }
      .width('100%')
      .margin({ bottom: 20 });

      // 图片预览和识别结果区域
      if ((this.physicalInputMode === 'camera' && this.capturedImage) ||
          (this.physicalInputMode === 'gallery' && this.uploadedImage)) {
        Column() {
          Text(this.physicalInputMode === 'camera' ? '拍照预览' : '上传预览')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .width('100%')
            .margin({ bottom: 12 });

          Row() {
            Image(this.physicalInputMode === 'camera' ? this.capturedImage : this.uploadedImage)
              .width(80)
              .height(80)
              .borderRadius(8)
              .objectFit(ImageFit.Cover);

            Column() {
              Text('识别结果')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(StyleConstants.TEXT_PRIMARY)
                .margin({ bottom: 8 });

              if (this.recognitionResult) {
                Text(`物品：${this.recognitionResult.name}`)
                  .fontSize(12)
                  .fontColor(StyleConstants.TEXT_SECONDARY)
                  .margin({ bottom: 4 });

                Text(`品牌：${this.recognitionResult.brand || '未识别'}`)
                  .fontSize(12)
                  .fontColor(StyleConstants.TEXT_SECONDARY)
                  .margin({ bottom: 4 });

                Text(`分类：${this.recognitionResult.category || '未识别'}`)
                  .fontSize(12)
                  .fontColor(StyleConstants.TEXT_SECONDARY);
              } else if (this.isRecognizing) {
                Row() {
                  LoadingProgress()
                    .width(16)
                    .height(16);

                  Text('正在识别中...')
                    .fontSize(12)
                    .fontColor(StyleConstants.TEXT_SECONDARY)
                    .margin({ left: 8 });
                }
              } else if (this.authError) {
                Text('请先登录后再使用AI识别')
                  .fontSize(12)
                  .fontColor(StyleConstants.DANGER_COLOR);
              } else {
                Text('等待识别...')
                  .fontSize(12)
                  .fontColor(StyleConstants.TEXT_SECONDARY);
              }
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 12 });

            Button(this.physicalInputMode === 'camera' ? '重拍' : '重选')
              .fontSize(12)
              .backgroundColor(StyleConstants.BACKGROUND_INPUT)
              .fontColor(StyleConstants.GRAY_700)
              .onClick(() => {
                if (this.physicalInputMode === 'camera') {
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
    }
    .width('100%')
    .margin({ bottom: 20 });
  }

  @Builder OrderInputSection() {
    Column() {
      // 订单录入方式选择
      Text('订单录入方式')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(StyleConstants.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 12 });

      Row() {
        Column() {
          Icon({
            icon: IconConstants.ICON_GALLERY,
            iconSize: 'large',
            color: this.orderInputMode === 'screenshot' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY
          })
          .margin({ bottom: 8 });

          Text('上传截图')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.orderInputMode === 'screenshot' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_PRIMARY);

          Text('自动识别订单')
            .fontSize(12)
            .fontColor(StyleConstants.TEXT_SECONDARY);
        }
        .width('48%')
        .padding(16)
        .backgroundColor(this.orderInputMode === 'screenshot' ? StyleConstants.BACKGROUND_SELECTED : StyleConstants.BACKGROUND_HOVER)
        .borderRadius(12)
        .border({ width: this.orderInputMode === 'screenshot' ? 2 : 1, color: this.orderInputMode === 'screenshot' ? StyleConstants.PRIMARY_COLOR : StyleConstants.GRAY_200 })
        .onClick(() => {
          this.orderInputMode = 'screenshot';
          this.uploadOrderScreenshot();
        });

        Blank();

        Column() {
          Icon({
            icon: IconConstants.IMPORT_ICON,
            iconSize: 'large',
            color: this.orderInputMode === 'import' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY
          })
          .margin({ bottom: 8 });

          Text('订单导入')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.orderInputMode === 'import' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_PRIMARY);

          Text('导入订单文件')
            .fontSize(12)
            .fontColor(StyleConstants.TEXT_SECONDARY);
        }
        .width('48%')
        .padding(16)
        .backgroundColor(this.orderInputMode === 'import' ? StyleConstants.BACKGROUND_SELECTED : StyleConstants.BACKGROUND_HOVER)
        .borderRadius(12)
        .border({ width: this.orderInputMode === 'import' ? 2 : 1, color: this.orderInputMode === 'import' ? StyleConstants.PRIMARY_COLOR : StyleConstants.GRAY_200 })
        .onClick(() => {
          this.orderInputMode = 'import';
          this.importOrderFile();
        });
      }
      .width('100%')
      .margin({ bottom: 20 });

      // 订单截图预览区域
      if (this.orderInputMode === 'screenshot' && this.orderScreenshot) {
        Column() {
          Text('订单截图预览')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .width('100%')
            .margin({ bottom: 12 });

          Row() {
            Image(this.orderScreenshot)
              .width(80)
              .height(80)
              .borderRadius(8)
              .objectFit(ImageFit.Cover);

            Column() {
              Text('订单解析结果')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(StyleConstants.TEXT_PRIMARY)
                .margin({ bottom: 8 });

              if (this.isParsingOrder) {
                Row() {
                  LoadingProgress()
                    .width(16)
                    .height(16);

                  Text('订单解析中...')
                    .fontSize(12)
                    .fontColor(StyleConstants.TEXT_SECONDARY)
                    .margin({ left: 8 });
                }
              } else if (this.authError) {
                Text('请先登录后再使用AI识别')
                  .fontSize(12)
                  .fontColor(StyleConstants.DANGER_COLOR);
              } else if (this.orderData) {
                Text(`订单号：${this.orderData.orderNumber || '未识别'}`)
                  .fontSize(12)
                  .fontColor(StyleConstants.TEXT_SECONDARY)
                  .margin({ bottom: 4 });

                Text(`商品数量：${this.orderData.items?.length || 0}`)
                  .fontSize(12)
                  .fontColor(StyleConstants.TEXT_SECONDARY)
                  .margin({ bottom: 4 });

                Text(`总金额：¥${this.orderData.totalPrice || '未识别'}`)
                  .fontSize(12)
                  .fontColor(StyleConstants.TEXT_SECONDARY);
              } else {
                Text('等待解析...')
                  .fontSize(12)
                  .fontColor(StyleConstants.TEXT_SECONDARY);
              }
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 12 });

            Button('重传')
              .fontSize(12)
              .backgroundColor(StyleConstants.BACKGROUND_INPUT)
              .fontColor(StyleConstants.GRAY_700)
              .onClick(() => {
                this.uploadOrderScreenshot();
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

      // 订单导入信息显示
      if (this.orderInputMode === 'import' && this.orderData) {
        Column() {
          Text('订单导入结果')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .width('100%')
            .margin({ bottom: 12 });

          Column() {
            Text(`订单号：${this.orderData.orderNumber || '未知'}`)
              .fontSize(14)
              .fontColor(StyleConstants.TEXT_PRIMARY)
              .margin({ bottom: 8 });

            Text(`商品数量：${this.orderData.items?.length || 0} 件`)
              .fontSize(14)
              .fontColor(StyleConstants.TEXT_PRIMARY)
              .margin({ bottom: 8 });

            Text(`总金额：¥${this.orderData.totalPrice || '0.00'}`)
              .fontSize(14)
              .fontColor(StyleConstants.TEXT_PRIMARY)
              .margin({ bottom: 8 });

            Text(`下单日期：${this.orderData.orderDate || '未知'}`)
              .fontSize(14)
              .fontColor(StyleConstants.TEXT_PRIMARY);

            Button('重新导入')
              .fontSize(12)
              .backgroundColor(StyleConstants.BACKGROUND_INPUT)
              .fontColor(StyleConstants.GRAY_700)
              .margin({ top: 12 })
              .onClick(() => {
                this.importOrderFile();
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

      // 解析的商品列表
      if (this.parsedOrderItems.length > 0) {
        Column() {
          Text('解析的商品列表')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .width('100%')
            .margin({ bottom: 12 });

          Column() {
            ForEach(this.parsedOrderItems, (item: OrderItem, index: number) => {
              Row() {
                Column() {
                  Text(`${index + 1}. ${item.name}`)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(StyleConstants.TEXT_PRIMARY)
                    .margin({ bottom: 4 });

                  if (item.brand) {
                    Text(`品牌：${item.brand}`)
                      .fontSize(12)
                      .fontColor(StyleConstants.TEXT_SECONDARY);
                  }
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start);

                Column() {
                  Text(`${item.quantity}${item.unit}`)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(StyleConstants.TEXT_PRIMARY)
                    .margin({ bottom: 4 });

                  if (item.price) {
                    Text(`¥${item.price}`)
                      .fontSize(12)
                      .fontColor(StyleConstants.TEXT_SECONDARY);
                  }
                }
                .alignItems(HorizontalAlign.End);
              }
              .width('100%')
              .padding(12)
              .backgroundColor(StyleConstants.BACKGROUND_HOVER)
              .borderRadius(8)
              .margin({ bottom: 8 })
              .onClick(() => {
                // 点击商品项，填充表单
                this.fillFormFromOrderItem(item);
              });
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
    }
    .width('100%')
    .margin({ bottom: 20 });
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

      // 3秒后自动隐藏错误提示
      setTimeout(() => {
        this.showSaveError = false;
      }, 3000);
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

  private async openCamera() {
    try {
      // 获取相机管理器
      const cameraManager = camera.getCameraManager(this.context);
      const cameras = cameraManager.getSupportedCameras();
      
      if (cameras.length === 0) {
        throw new Error('未找到可用的相机设备');
      }
      
      // 使用第一个相机
      const cameraDevice = cameras[0];
      
      // 创建拍照选项
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      
      // 启动相机拍照
      photoPicker.select(photoSelectOptions).then((photoSelectResult) => {
        if (photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
          this.capturedImage = photoSelectResult.photoUris[0];
          this.uploadedImage = this.capturedImage; // 同时设置上传图片
          this.recognizeImage();
        }
      }).catch((error: BusinessError) => {
        console.error('拍照失败:', error);
        this.showRecognitionError('拍照失败，请重试');
      });
      
    } catch (error) {
      console.error('相机启动失败:', error);
      // 如果相机启动失败，使用图库选择作为备选方案
      this.openGallery();
    }
  }

  private async recognizeImage() {
    const imageToRecognize = this.physicalInputMode === 'camera' ? this.capturedImage : this.uploadedImage;
    if (!imageToRecognize) {
      console.error('没有可识别的图片');
      return;
    }

    this.isRecognizing = true;
    this.authError = false;

    try {
      // 首先处理图片，确保图片可以读取
      const processedImage = await this.processImageForRecognition(imageToRecognize);
      if (!processedImage) {
        throw new Error('图片处理失败');
      }

      // 检查用户是否已登录
      const token = this.authService ? await this.authService.getToken() : null;
      if (!token) {
        this.authError = true;
        throw new Error('请先登录后再使用AI识别功能');
      }

      // 检查AI服务状态
      const status = await enhancedAIRecognitionService.checkAIStatus(token);
      if (!status.data.aiService.available) {
        throw new Error('AI服务暂时不可用，请稍后再试');
      }

      // 进行物品识别
      const response = await enhancedAIRecognitionService.recognizeItem(processedImage, token);

      if (response.data.items && response.data.items.length > 0) {
        const recognizedItem = response.data.items[0]; // 取置信度最高的结果

        this.recognitionResult = {
          name: recognizedItem.name,
          brand: recognizedItem.brand,
          category: recognizedItem.category
        };

        // 自动填充表单
        this.formData.name = this.recognitionResult.name;
        this.formData.brand = this.recognitionResult.brand || '';
        this.formData.category = this.recognitionResult.category || '';

        // 如果有数量信息，也自动填充
        if (recognizedItem.quantity) {
          this.formData.quantity = recognizedItem.quantity;
        }

        // 如果有单位信息，也自动填充
        if (recognizedItem.unit) {
          this.formData.unit = recognizedItem.unit;
        }

        // 标记为已识别，显示表单
        this.hasRecognizedItem = true;

        console.log(`识别成功: ${recognizedItem.name} (置信度: ${recognizedItem.confidence})`);
      } else {
        throw new Error('未能识别出物品信息');
      }
    } catch (error) {
      console.error('图片识别失败:', error);
      // 显示友好的错误提示
      this.showRecognitionError(error.message);
    } finally {
      this.isRecognizing = false;
    }
  }

  // 图片处理方法，为AI识别准备图片
  private async processImageForRecognition(imageUri: string): Promise<string> {
    try {
      // 如果是URI格式，直接返回
      if (imageUri.startsWith('http://') || imageUri.startsWith('https://')) {
        return imageUri;
      }

      // 如果是文件URI，暂时直接返回URI，避免文件系统API问题
      if (imageUri.startsWith('file://')) {
        return imageUri;
      }

      // 如果已经是Base64格式，直接返回
      if (imageUri.startsWith('data:image/')) {
        return imageUri;
      }

      // 默认返回原URI
      return imageUri;
    } catch (error) {
      console.error('图片处理失败:', error);
      return imageUri;
    }
  }

  // ArrayBuffer转Base64
  private async arrayBufferToBase64(buffer: ArrayBuffer): Promise<string> {
    return new Promise((resolve, reject) => {
      try {
        const bytes = new Uint8Array(buffer);
        let binary = '';
        for (let i = 0; i < bytes.length; i++) {
          binary += String.fromCharCode(bytes[i]);
        }
        // 使用OpenHarmony的Base64编码
        const base64 = this.base64Encode(binary);
        resolve(base64);
      } catch (error) {
        reject(error);
      }
    });
  }

  // Base64编码函数（替换缺失的btoa）
  private base64Encode(str: string): string {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    let result = '';
    let i = 0;

    while (i < str.length) {
      const a = str.charCodeAt(i++);
      const b = i < str.length ? str.charCodeAt(i++) : 0;
      const c = i < str.length ? str.charCodeAt(i++) : 0;

      const bitmap = (a << 16) | (b << 8) | c;

      result += chars.charAt((bitmap >> 18) & 63);
      result += chars.charAt((bitmap >> 12) & 63);
      result += i - 2 < str.length ? chars.charAt((bitmap >> 6) & 63) : '=';
      result += i - 1 < str.length ? chars.charAt(bitmap & 63) : '=';
    }

    return result;
  }

  // 新增的实物录入相关方法
  private async openGallery() {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      
      // 启动图库选择
      photoPicker.select(photoSelectOptions).then((photoSelectResult) => {
        if (photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
          this.uploadedImage = photoSelectResult.photoUris[0];
          this.recognizeImage();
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

  // 显示识别错误提示
  private showRecognitionError(message: string) {
    console.error('识别错误:', message);
    this.errorMessage = message;
  }

  // 新增的订单录入相关方法
  private async uploadOrderScreenshot() {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      
      // 启动图库选择订单截图
      photoPicker.select(photoSelectOptions).then((photoSelectResult) => {
        if (photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
          this.orderScreenshot = photoSelectResult.photoUris[0];
          this.parseOrderScreenshot();
        }
      }).catch((error: BusinessError) => {
        console.error('订单截图选择失败:', error);
        this.showRecognitionError('截图选择失败，请重试');
      });
      
    } catch (error) {
      console.error('订单截图上传失败:', error);
      this.showRecognitionError('无法访问图库，请检查权限设置');
    }
  }

  private async parseOrderScreenshot() {
    if (!this.orderScreenshot) {
      console.error('没有可解析的订单截图');
      return;
    }

    this.isParsingOrder = true;
    this.authError = false;

    try {
      // 首先处理图片，确保图片可以读取
      const processedImage = await this.processImageForRecognition(this.orderScreenshot);
      if (!processedImage) {
        throw new Error('订单截图处理失败');
      }

      // 检查用户是否已登录
      const token = this.authService ? await this.authService.getToken() : null;
      if (!token) {
        this.authError = true;
        throw new Error('请先登录后再使用AI识别功能');
      }

      // 检查AI服务状态
      const status = await enhancedAIRecognitionService.checkAIStatus(token);
      if (!status.data.aiService.available) {
        throw new Error('AI服务暂时不可用，请稍后再试');
      }

      // 进行订单识别
      const response = await enhancedAIRecognitionService.recognizeOrder(processedImage, token);

      if (response.data.items && response.data.items.length > 0) {
        const orderItems: OrderItem[] = response.data.items.map(item => {
          const orderItem: OrderItem = {
            name: item.name,
            brand: item.brand,
            category: item.category,
            quantity: item.quantity,
            unit: item.unit,
            price: item.price
          };
          return orderItem;
        });

        this.parsedOrderItems = orderItems;

        // 更新订单数据
        this.orderData = {
          orderNumber: this.orderData?.orderNumber,
          totalPrice: this.calculateTotalPrice(orderItems),
          orderDate: new Date().toISOString().split('T')[0],
          items: orderItems
        };

        // 标记为已识别，显示表单
        this.hasRecognizedItem = true;

        console.log(`订单解析成功，共识别出 ${orderItems.length} 个商品`);
      } else {
        throw new Error('未能识别出订单信息');
      }
    } catch (error) {
      console.error('订单解析失败:', error);
      this.showRecognitionError(error.message);
    } finally {
      this.isParsingOrder = false;
    }
  }

  // 计算订单总价
  private calculateTotalPrice(items: OrderItem[]): number {
    return items.reduce((total, item) => {
      const price = item.price || 0;
      const quantity = item.quantity || 0;
      return total + (price * quantity);
    }, 0);
  }

  private importOrderFile() {
    // 模拟导入订单文件
    setTimeout(() => {
      this.orderData = {
        orderNumber: 'TB2024010001',
        totalPrice: 299.00,
        orderDate: new Date().toISOString().split('T')[0],
        items: [
          {
            name: '有机蔬菜组合',
            brand: '农家乐',
            category: 'food',
            quantity: 5,
            unit: '斤',
            price: 45.00
          },
          {
            name: '新鲜水果',
            brand: '果园直供',
            category: 'food',
            quantity: 10,
            unit: '斤',
            price: 68.00
          },
          {
            name: '土鸡蛋',
            brand: '散养土鸡',
            category: 'food',
            quantity: 30,
            unit: '个',
            price: 39.00
          }
        ]
      };
      this.parsedOrderItems = this.orderData.items || [];
      
      // 标记为已识别，显示表单
      this.hasRecognizedItem = true;
    }, 1000);
  }

  private fillFormFromOrderItem(item: OrderItem) {
    // 从订单项填充表单
    this.formData.name = item.name;
    this.formData.brand = item.brand || '';
    this.formData.category = item.category || ITEM_CATEGORIES[0].value;
    this.formData.quantity = item.quantity;
    this.formData.unit = item.unit;

    // 标记为已识别，显示表单
    this.hasRecognizedItem = true;

    // 切换到实物录入模式，便于用户补充其他信息
    this.addMode = 'physical';
    this.physicalInputMode = 'camera';
  }
}