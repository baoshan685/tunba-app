import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { locationStore, LocationOption } from '../store/LocationStore';
import { ITEM_CATEGORIES, ITEM_UNITS, SHELF_LIFE_UNITS } from '../utils/Constants';
import { AppIconConstants } from '../common/AppIconConstants';
import { Icon, StatusIcon, CategoryIcon } from '../components/IconComponents';
import { TabBar } from '../components/TabBar';
import { navigationManager } from '../common/NavigationManager';
import { enhancedAIRecognitionService } from '../services/EnhancedAIRecognitionService';
import { AuthAPIService, createAuthAPIService } from '../services/AuthAPIService';
import { StorageService } from '../services/StorageService';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { AIItem, AIOrderItem, OrderRecognitionData } from '../models/ApiModels';
import { Context } from '@kit.AbilityKit';
import camera from '@ohos.multimedia.camera';
import image from '@ohos.multimedia.image';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';
import { AppColors, AppSpacing, AppRadius, AppFontSize, AppFontWeight, AppShadow } from '../common/AppDesignSystem';
import { SystemUtils } from '../utils/SystemUtils';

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
  productionDate: string;
  shelfLife: number;
  shelfLifeUnit?: string;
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
    productionDate: '',
    shelfLife: 0,
    shelfLifeUnit: '',
    notes: ''
  };
  @State loading: boolean = false;
  @State errors: AddItemErrors = {};
  @State locationOptions: LocationOption[] = [];
  @State loadingLocations: boolean = false;

  // 是否已识别物品信息
  @State hasRecognizedItem: boolean = false;

  aboutToAppear() {
    // 初始化服务和认证检查
    this.initializeServices();
    this.checkAuthentication();
    this.loadLocations();

    // 初始化导航状态
    navigationManager.setCurrentPageContext('pages/AddItem');
    navigationManager.updateCurrentIndexFromRoute();

    // 初始化系统工具
    this.initSystemUtils();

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

  /**
   * 页面转场动效
   * 编辑转场 - 淡入淡出（符合HarmonyOS UX规范）
   */
  pageTransition() {
    PageTransitionEnter({
      duration: 250,
      curve: Curve.EaseInOut
    });

    PageTransitionExit({
      duration: 250,
      curve: Curve.EaseInOut
    });
  }

  private async initSystemUtils() {
    await SystemUtils.init(getContext(this));
    this.bottomSafeHeight = SystemUtils.getBottomSafeArea() + 20; // 额外20vp间距
  }

  // 添加方式状态
  @State private addMode: string = 'physical'; // 'physical' | 'order'

  // 实物识别相关状态
  @State private physicalInputMode: string = 'camera'; // 'camera' | 'gallery'
  @State private capturedImage: string = '';
  @State private recognitionResult: RecognitionResult | null = null;
  @State private uploadedImage: string = '';
  @State private isRecognizing: boolean = false;
  @State private authError: boolean = false;

  // 订单识别相关状态
  @State private orderInputMode: string = 'screenshot'; // 'screenshot' | 'receipt'
  @State private orderScreenshot: string = '';
  @State private orderData: OrderData | null = null;
  @State private parsedOrderItems: OrderItem[] = [];
  @State private isParsingOrder: boolean = false;
  @State private errorMessage: string = '';
  @State private showSaveError: boolean = false;
  @State bottomSafeHeight: number = 100; // 默认100vp

  // 服务实例
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  private storageService: StorageService | null = null;
  private authService: AuthAPIService | null = null;
  private authStore: AuthStore | null = null;

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authService = createAuthAPIService(this.storageService);
    this.authStore = createAuthStore(this.storageService);
    // 设置AI识别服务的上下文，用于读取媒体文件
    enhancedAIRecognitionService.setContext(this.context);
  }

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
        console.log('AddItem: 从物品中提取位置，共', this.locationOptions.length, '个');
      } else {
        console.log('AddItem: 位置选项加载完成，共', this.locationOptions.length, '个');
      }
    } catch (error) {
      console.error('AddItem: 加载位置选项失败:', error);
      // 从现有物品中提取位置
      const items = itemStore.getItems();
      locationStore.initializeLocationsFromItems(items);
      this.locationOptions = locationStore.getLocationOptions();
    } finally {
      this.loadingLocations = false;
    }
  }

  private createLocationOptions(): SelectOption[] {
    const options: SelectOption[] = [];

    // 如果有选中的位置，先添加当前选项
    if (this.formData.location) {
      const currentLabel = this.locationOptions.find(opt => opt.value === this.formData.location)?.label || this.formData.location;
      options.push({ value: currentLabel, selected: true });
    }

    // 添加其他选项
    for (let i = 0; i < this.locationOptions.length; i++) {
      const option = this.locationOptions[i];
      if (option.value !== this.formData.location) {
        options.push({ value: option.label, selected: false });
      }
    }

    // 如果没有选项，添加一个默认提示
    if (options.length === 0) {
      options.push({ value: '请选择位置', selected: true });
    }

    return options;
  }

  private getSelectionCardBackground(isSelected: boolean): string {
    return isSelected ? AppColors.PRIMARY_BG : AppColors.BG_SECONDARY;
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

      // 设置位置存储的认证令牌
      const token = this.authService ? await this.authService.getToken() : null;
      if (token) {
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

  build() {
    Column() {
      // 主要内容区域
      Column() {
        // 顶部标题栏 - 统一设计风格
        Row() {
          Button() {
            Image(AppIconConstants.ICON_BACK)
              .width(20)
              .height(20)
              .objectFit(ImageFit.Contain)
              .fillColor(AppColors.TEXT_PRIMARY);
          }
          .width(40)
          .height(40)
          .backgroundColor('transparent')
          .onClick(() => {
            router.back();
          });

          Text('添加物品')
            .fontSize(AppFontSize.XL)
            .fontWeight(AppFontWeight.BOLD)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center);

          Button('保存')
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.PRIMARY)
            .backgroundColor('transparent')
            .enabled(!this.loading)
            .opacity(this.loading ? 0.5 : 1)
            .onClick(() => {
              if (!this.loading) {
                this.saveItem();
              }
            });
        }
        .width('100%')
        .height(AppSpacing.HEADER_HEIGHT)
        .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
        .backgroundColor(AppColors.BG_PRIMARY);

        // 录入方式选择
        Row() {
          Column() {
            Image(AppIconConstants.ICON_CAMERA)
              .width(28)
              .height(28)
              .objectFit(ImageFit.Contain)
              .fillColor(this.addMode === 'physical' ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
              .margin({ bottom: AppSpacing.SM });

            Text('实物识别')
              .fontSize(AppFontSize.MD)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(this.addMode === 'physical' ? AppColors.PRIMARY : AppColors.TEXT_PRIMARY);
          }
          .width('48%')
          .padding(AppSpacing.MD)
          .backgroundColor(this.getSelectionCardBackground(this.addMode === 'physical'))
          .borderRadius(AppRadius.LG)
          .border({ width: this.addMode === 'physical' ? 2 : 1, color: this.addMode === 'physical' ? AppColors.PRIMARY : AppColors.BORDER_BASE })
          .onClick(() => {
            this.addMode = 'physical';
          });

          Blank();

          Column() {
            Image(AppIconConstants.ICON_GALLERY)
              .width(28)
              .height(28)
              .objectFit(ImageFit.Contain)
              .fillColor(this.addMode === 'order' ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
              .margin({ bottom: AppSpacing.SM });

            Text('订单识别')
              .fontSize(AppFontSize.MD)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(this.addMode === 'order' ? AppColors.PRIMARY : AppColors.TEXT_PRIMARY);
          }
          .width('48%')
          .padding(AppSpacing.MD)
          .backgroundColor(this.getSelectionCardBackground(this.addMode === 'order'))
          .borderRadius(AppRadius.LG)
          .border({ width: this.addMode === 'order' ? 2 : 1, color: this.addMode === 'order' ? AppColors.PRIMARY : AppColors.BORDER_BASE })
          .onClick(() => {
            this.addMode = 'order';
          });
        }
        .width('100%')
        .padding({ left: AppSpacing.LG, right: AppSpacing.LG, bottom: AppSpacing.LG })
        .backgroundColor(AppColors.BG_PRIMARY);

        // 表单内容
        Scroll() {
          Column() {
            // 实物识别模式
            if (this.addMode === 'physical') {
              this.PhysicalInputSection();
            }
            // 订单识别模式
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
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: AppSpacing.SM });

                  Row() {
                    Button('-')
                      .fontSize(AppFontSize.LG)
                      .fontColor(AppColors.TEXT_PRIMARY)
                      .backgroundColor(AppColors.BG_TERTIARY)
                      .borderRadius(AppRadius.SM)
                      .width(32)
                      .height(32)
                      .onClick(() => {
                        if (this.formData.quantity > 1) {
                          this.formData.quantity--;
                        }
                      });

                    TextInput({ placeholder: '1', text: this.formData.quantity.toString() })
                      .fontSize(AppFontSize.MD)
                      .textAlign(TextAlign.Center)
                      .backgroundColor(AppColors.BG_TERTIARY)
                      .borderRadius(AppRadius.SM)
                      .width(60)
                      .height(32)
                      .type(InputType.Number)
                      .onChange((value: string) => {
                        const num = parseInt(value) || 1;
                        this.formData.quantity = Math.max(1, num);
                      });

                    Button('+')
                      .fontSize(AppFontSize.LG)
                      .fontColor(AppColors.TEXT_PRIMARY)
                      .backgroundColor(AppColors.BG_TERTIARY)
                      .borderRadius(AppRadius.SM)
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
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: AppSpacing.SM });

                  Select(this.createUnitOptions())
                    .selected(0)
                    .font({ size: AppFontSize.MD })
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
              .margin({ bottom: AppSpacing.MD });

              // 存储位置
              if (this.loadingLocations) {
                Column() {
                  Text('存储位置 *')
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: AppSpacing.SM });

                  Row() {
                    LoadingProgress()
                      .width(16)
                      .height(16)
                      .color(AppColors.PRIMARY);

                    Text('加载位置中...')
                      .fontSize(AppFontSize.MD)
                      .fontColor(AppColors.TEXT_SECONDARY)
                      .margin({ left: AppSpacing.SM });
                  }
                  .width('100%')
                  .height(40)
                  .justifyContent(FlexAlign.Center)
                  .backgroundColor(AppColors.BG_TERTIARY)
                  .borderRadius(AppRadius.MD);
                }
                .width('100%')
                .margin({ bottom: AppSpacing.MD });
              } else {
                Column() {
                  Text('存储位置 *')
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: AppSpacing.SM });

                  Select(this.createLocationOptions())
                    .selected(0)
                    .font({ size: AppFontSize.MD })
                    .width('100%')
                    .onSelect((index: number, value: string) => {
                      if (index < this.locationOptions.length) {
                        this.formData.location = this.locationOptions[index].value;
                        this.errors.location = this.formData.location.trim() ? '' : '请选择存储位置';
                      }
                    });

                  if (this.errors.location) {
                    Text(this.errors.location)
                      .fontSize(AppFontSize.SM)
                      .fontColor(AppColors.ERROR)
                      .alignSelf(ItemAlign.Start)
                      .margin({ top: 4 });
                  }
                }
                .width('100%')
                .margin({ bottom: AppSpacing.MD });
              }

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

              // 生产日期
              this.FormDate('生产日期', this.formData.productionDate, (date: string) => {
                this.formData.productionDate = date;
              }, true);

              // 保质期和保质期单位（两列布局）
              Row() {
                Column() {
                  Text('保质期')
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: AppSpacing.SM });

                  TextInput({ placeholder: '请输入保质期（可选）', text: this.formData.shelfLife?.toString() || '' })
                    .fontSize(AppFontSize.MD)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .backgroundColor(AppColors.BG_TERTIARY)
                    .borderRadius(AppRadius.MD)
                    .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM })
                    .height(40)
                    .type(InputType.Number)
                    .onChange((value: string) => {
                      const num = parseFloat(value);
                      this.formData.shelfLife = isNaN(num) ? 0 : num;
                    });
                }
                .layoutWeight(1)
                .margin({ right: AppSpacing.SM });

                // 保质期单位选择
                Column() {
                  Text('保质期单位')
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: AppSpacing.SM });

                  Select(this.createShelfLifeUnitOptions())
                    .selected(0)
                    .font({ size: AppFontSize.MD })
                    .onSelect((index: number, value: string) => {
                      if (index === 0) {
                        // 保持当前值
                      } else {
                        this.formData.shelfLifeUnit = SHELF_LIFE_UNITS[index - 1].value;
                      }
                    });
                }
                .layoutWeight(1);
              }
              .width('100%')
              .margin({ bottom: AppSpacing.MD });

              // 备注
              this.FormSection('备注');

              TextArea({ placeholder: '请输入备注信息（可选）', text: this.formData.notes || '' })
                .fontSize(AppFontSize.MD)
                .fontColor(AppColors.TEXT_PRIMARY)
                .backgroundColor(AppColors.BG_TERTIARY)
                .borderRadius(AppRadius.MD)
                .padding(AppSpacing.MD)
                .height(80)
                .onChange((value: string) => {
                  this.formData.notes = value;
                });
            } else {
              // 未识别时显示提示信息
              Column() {
                Image(AppIconConstants.TAB_ITEMS)
                  .width(60)
                  .height(60)
                  .objectFit(ImageFit.Contain)
                  .fillColor(AppColors.TEXT_TERTIARY)
                  .opacity(0.5)
                  .margin({ bottom: AppSpacing.LG });

                Text('请先选择识别方式并识别物品')
                  .fontSize(AppFontSize.LG)
                  .fontWeight(AppFontWeight.MEDIUM)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .textAlign(TextAlign.Center)
                  .margin({ bottom: AppSpacing.SM });
              }
              .width('100%')
              .height(200)
              .justifyContent(FlexAlign.Center);
            }
          }
          .width('100%')
          .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: AppSpacing.LG, bottom: this.bottomSafeHeight });
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off);

        // 底部保存按钮
        if (this.hasRecognizedItem) {
          Column() {
            // 错误提示
            if (this.showSaveError) {
              Row() {
                Image(AppIconConstants.ALERT_EXPIRING)
                  .width(16)
                  .height(16)
                  .objectFit(ImageFit.Contain)
                  .fillColor(AppColors.ERROR)
                  .margin({ right: AppSpacing.SM });

                Text(this.errorMessage)
                  .fontSize(AppFontSize.MD)
                  .fontColor(AppColors.ERROR)
                  .fontWeight(AppFontWeight.MEDIUM)
                  .layoutWeight(1);
              }
              .width('100%')
              .padding(AppSpacing.MD)
              .backgroundColor(AppColors.ERROR_BG)
              .borderRadius(AppRadius.MD)
              .margin({ bottom: AppSpacing.MD });
            }

            Button(this.loading ? '保存中...' : '保存物品')
              .fontSize(AppFontSize.LG)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.BG_PRIMARY)
              .backgroundColor(AppColors.PRIMARY)
              .borderRadius(AppRadius.MD)
              .width('100%')
              .height(48)
              .enabled(!this.loading)
              .onClick(() => {
                this.saveItem();
              });
          }
          .width('100%')
          .padding({ left: AppSpacing.LG, right: AppSpacing.LG, bottom: this.bottomSafeHeight - 80 + AppSpacing.LG })
          .backgroundColor(AppColors.BG_PRIMARY);
        }
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor(AppColors.BG_SECONDARY);

      // 底部Tab导航
      TabBar()
        .height(68)
        .width('100%');
    }
    .width('100%')
    .height('100%');
  }

  @Builder FormSection(title: string) {
    Text(title)
      .fontSize(AppFontSize.LG)
      .fontWeight(AppFontWeight.SEMIBOLD)
      .fontColor(AppColors.TEXT_PRIMARY)
      .margin({ top: AppSpacing.MD, bottom: AppSpacing.MD });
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
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.SM });

      TextInput({ placeholder: placeholder, text: value || '' })
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM })
        .height(40)
        .onChange((value: string) => {
          onChange(value);
        });

      if (error) {
        Text(error)
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.ERROR)
          .alignSelf(ItemAlign.Start)
          .margin({ top: 4 });
      }
    }
    .width('100%')
    .margin({ bottom: AppSpacing.MD });
  }

  @Builder FormSelect(
    label: string,
    currentValue: string,
    options: Option[],
    onValueChange: (value: string) => void
  ) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.SM });

      Select(this.createSelectOptions(options, currentValue))
        .selected(0)
        .font({ size: AppFontSize.MD })
        .onSelect((index: number, value: string) => {
          onValueChange(options[index].value);
        });
    }
    .width('100%')
    .margin({ bottom: AppSpacing.MD });
  }

  @Builder FormDate(
    label: string,
    value: string,
    onChange: (date: string) => void,
    optional: boolean = false
  ) {
    Column() {
      Text(label + (optional ? '' : ' *'))
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.SM });

      TextInput({ placeholder: optional ? '请选择日期（可选）' : '请选择日期', text: value || '' })
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM })
        .height(40)
        .type(InputType.Normal)
        .onChange((value: string) => {
          onChange(value);
        });
    }
    .width('100%')
    .margin({ bottom: AppSpacing.MD });
  }

  @Builder PhysicalInputSection() {
    Column() {
      // 实物识别方式选择
      Text('实物识别方式')
        .fontSize(AppFontSize.LG)
        .fontWeight(AppFontWeight.SEMIBOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: AppSpacing.MD });

      Row() {
        Column() {
          Image(AppIconConstants.ICON_CAMERA)
            .width(28)
            .height(28)
            .objectFit(ImageFit.Contain)
            .fillColor(this.physicalInputMode === 'camera' ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
            .margin({ bottom: AppSpacing.SM });

          Text('拍照添加')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(this.physicalInputMode === 'camera' ? AppColors.PRIMARY : AppColors.TEXT_PRIMARY);
        }
        .width('48%')
        .padding(AppSpacing.MD)
        .backgroundColor(this.getSelectionCardBackground(this.physicalInputMode === 'camera'))
        .borderRadius(AppRadius.LG)
        .border({ width: this.physicalInputMode === 'camera' ? 2 : 1, color: this.physicalInputMode === 'camera' ? AppColors.PRIMARY : AppColors.BORDER_BASE })
        .onClick(() => {
          this.physicalInputMode = 'camera';
          this.openCamera();
        });

        Blank();

        Column() {
          Image(AppIconConstants.ICON_GALLERY)
            .width(28)
            .height(28)
            .objectFit(ImageFit.Contain)
            .fillColor(this.physicalInputMode === 'gallery' ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
            .margin({ bottom: AppSpacing.SM });

          Text('上传照片')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(this.physicalInputMode === 'gallery' ? AppColors.PRIMARY : AppColors.TEXT_PRIMARY);
        }
        .width('48%')
        .padding(AppSpacing.MD)
        .backgroundColor(this.getSelectionCardBackground(this.physicalInputMode === 'gallery'))
        .borderRadius(AppRadius.LG)
        .border({ width: this.physicalInputMode === 'gallery' ? 2 : 1, color: this.physicalInputMode === 'gallery' ? AppColors.PRIMARY : AppColors.BORDER_BASE })
        .onClick(() => {
          this.physicalInputMode = 'gallery';
          this.openGallery();
        });

      }
      .width('100%')
      .margin({ bottom: AppSpacing.LG });

      // 图片预览和识别结果区域
      if ((this.physicalInputMode === 'camera' && this.capturedImage) ||
          (this.physicalInputMode === 'gallery' && this.uploadedImage)) {
        Column() {
          Text(this.physicalInputMode === 'camera' ? '拍照预览' : '上传预览')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.SEMIBOLD)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
            .margin({ bottom: AppSpacing.MD });

          Row() {
            Image(this.physicalInputMode === 'camera' ? this.capturedImage : this.uploadedImage)
              .width(80)
              .height(80)
              .borderRadius(AppRadius.LG)
              .objectFit(ImageFit.Cover);

            Column() {
              Text('识别结果')
                .fontSize(AppFontSize.MD)
                .fontWeight(AppFontWeight.MEDIUM)
                .fontColor(AppColors.TEXT_PRIMARY)
                .margin({ bottom: AppSpacing.SM });

              if (this.recognitionResult) {
                Text(`物品：${this.recognitionResult.name}`)
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .margin({ bottom: 2 });

                Text(`品牌：${this.recognitionResult.brand || '未识别'}`)
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .margin({ bottom: 2 });

                Text(`分类：${this.recognitionResult.category || '未识别'}`)
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.TEXT_SECONDARY);
              } else if (this.isRecognizing) {
                Row() {
                  LoadingProgress()
                    .width(16)
                    .height(16)
                    .color(AppColors.PRIMARY);

                  Text('正在识别中...')
                    .fontSize(AppFontSize.SM)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .margin({ left: AppSpacing.SM });
                }
              } else if (this.authError) {
                Text('请先登录后再使用AI识别')
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.ERROR);
              } else {
                Text('等待识别...')
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.TEXT_SECONDARY);
              }
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .margin({ left: AppSpacing.MD });

            Button(this.physicalInputMode === 'camera' ? '重拍' : '重选')
              .fontSize(AppFontSize.SM)
              .backgroundColor(AppColors.BG_TERTIARY)
              .fontColor(AppColors.TEXT_PRIMARY)
              .borderRadius(AppRadius.SM)
              .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM })
              .onClick(() => {
                if (this.physicalInputMode === 'camera') {
                  this.openCamera();
                } else {
                  this.openGallery();
                }
              });
          }
          .width('100%')
          .padding(AppSpacing.LG)
          .backgroundColor(AppColors.BG_SECONDARY)
          .borderRadius(AppRadius.LG);
        }
        .width('100%')
        .margin({ bottom: AppSpacing.LG });
      }
    }
    .width('100%')
    .margin({ bottom: AppSpacing.LG });
  }

  @Builder OrderInputSection() {
    Column() {
      // 订单识别方式选择
      Text('订单识别方式')
        .fontSize(AppFontSize.LG)
        .fontWeight(AppFontWeight.SEMIBOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: AppSpacing.MD });

      Row() {
        Column() {
          Image(AppIconConstants.ICON_GALLERY)
            .width(28)
            .height(28)
            .objectFit(ImageFit.Contain)
            .fillColor(this.orderInputMode === 'screenshot' ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
            .margin({ bottom: AppSpacing.SM });

          Text('上传截图')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(this.orderInputMode === 'screenshot' ? AppColors.PRIMARY : AppColors.TEXT_PRIMARY);

          Text('自动识别订单')
            .fontSize(AppFontSize.SM)
            .fontColor(this.orderInputMode === 'screenshot' ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
            .margin({ top: 2 });
        }
        .width('48%')
        .padding(AppSpacing.MD)
        .backgroundColor(this.getSelectionCardBackground(this.orderInputMode === 'screenshot'))
        .borderRadius(AppRadius.LG)
        .border({ width: this.orderInputMode === 'screenshot' ? 2 : 1, color: this.orderInputMode === 'screenshot' ? AppColors.PRIMARY : AppColors.BORDER_BASE })
        .onClick(() => {
          this.orderInputMode = 'screenshot';
          this.uploadOrderScreenshot();
        });

        Blank();

        Column() {
          Image(AppIconConstants.ICON_CAMERA)
            .width(28)
            .height(28)
            .objectFit(ImageFit.Contain)
            .fillColor(this.orderInputMode === 'receipt' ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
            .margin({ bottom: AppSpacing.SM });

          Text('拍摄小票')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(this.orderInputMode === 'receipt' ? AppColors.PRIMARY : AppColors.TEXT_PRIMARY);

          Text('拍照识别订单')
            .fontSize(AppFontSize.SM)
            .fontColor(this.orderInputMode === 'receipt' ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
            .margin({ top: 2 });
        }
        .width('48%')
        .padding(AppSpacing.MD)
        .backgroundColor(this.getSelectionCardBackground(this.orderInputMode === 'receipt'))
        .borderRadius(AppRadius.LG)
        .border({ width: this.orderInputMode === 'receipt' ? 2 : 1, color: this.orderInputMode === 'receipt' ? AppColors.PRIMARY : AppColors.BORDER_BASE })
        .onClick(() => {
          this.orderInputMode = 'receipt';
          this.captureReceipt();
        });
      }
      .width('100%')
      .margin({ bottom: AppSpacing.LG });

      // 订单图片预览区域
      if ((this.orderInputMode === 'screenshot' || this.orderInputMode === 'receipt') && this.orderScreenshot) {
        Column() {
          Text(this.orderInputMode === 'receipt' ? '小票预览' : '截图预览')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.SEMIBOLD)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
            .margin({ bottom: AppSpacing.MD });

          Row() {
            Image(this.orderScreenshot)
              .width(80)
              .height(80)
              .borderRadius(AppRadius.LG)
              .objectFit(ImageFit.Cover);

            Column() {
              Text('识别结果')
                .fontSize(AppFontSize.MD)
                .fontWeight(AppFontWeight.MEDIUM)
                .fontColor(AppColors.TEXT_PRIMARY)
                .margin({ bottom: AppSpacing.SM });

              if (this.isParsingOrder) {
                Row() {
                  LoadingProgress()
                    .width(16)
                    .height(16)
                    .color(AppColors.PRIMARY);

                  Text('识别中...')
                    .fontSize(AppFontSize.SM)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .margin({ left: AppSpacing.SM });
                }
              } else if (this.authError) {
                Text('请先登录后再使用AI识别')
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.ERROR);
              } else if (this.orderData) {
                Text(`识别出 ${this.orderData.items?.length || 0} 个商品`)
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .margin({ bottom: 2 });

                Text(`商品数量：${this.orderData.items?.length || 0}`)
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .margin({ bottom: 2 });

                Text(`总金额：¥${this.orderData.totalPrice || '未识别'}`)
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.TEXT_SECONDARY);
              } else {
                Text('等待识别...')
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.TEXT_SECONDARY);
              }
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .margin({ left: AppSpacing.MD });

            Button(this.orderInputMode === 'receipt' ? '重拍' : '重传')
              .fontSize(AppFontSize.SM)
              .backgroundColor(AppColors.BG_TERTIARY)
              .fontColor(AppColors.TEXT_PRIMARY)
              .borderRadius(AppRadius.SM)
              .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM })
              .onClick(() => {
                if (this.orderInputMode === 'receipt') {
                  this.captureReceipt();
                } else {
                  this.uploadOrderScreenshot();
                }
              });
          }
          .width('100%')
          .padding(AppSpacing.LG)
          .backgroundColor(AppColors.BG_SECONDARY)
          .borderRadius(AppRadius.LG);
        }
        .width('100%')
        .margin({ bottom: AppSpacing.LG });
      }

      // 识别的商品列表
      if (this.parsedOrderItems.length > 0) {
        Column() {
          Text('识别的商品列表')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.SEMIBOLD)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
            .margin({ bottom: AppSpacing.MD });

          Column() {
            ForEach(this.parsedOrderItems, (item: OrderItem, index: number) => {
              Row() {
                Column() {
                  Text(`${index + 1}. ${item.name}`)
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .margin({ bottom: 4 });

                  if (item.brand) {
                    Text(`品牌：${item.brand}`)
                      .fontSize(AppFontSize.SM)
                      .fontColor(AppColors.TEXT_SECONDARY);
                  }
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start);

                Column() {
                  Text(`${item.quantity}${item.unit}`)
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .margin({ bottom: 4 });

                  if (item.price) {
                    Text(`¥${item.price}`)
                      .fontSize(AppFontSize.SM)
                      .fontColor(AppColors.TEXT_SECONDARY);
                  }
                }
                .alignItems(HorizontalAlign.End);
              }
              .width('100%')
              .padding(AppSpacing.MD)
              .backgroundColor(AppColors.BG_PRIMARY)
              .borderRadius(AppRadius.MD)
              .margin({ bottom: AppSpacing.SM })
              .onClick(() => {
                // 点击商品项，填充表单
                this.fillFormFromOrderItem(item);
              });
            });
          }
          .width('100%')
          .padding(AppSpacing.LG)
          .backgroundColor(AppColors.BG_SECONDARY)
          .borderRadius(AppRadius.LG);
        }
        .width('100%')
        .margin({ bottom: AppSpacing.LG });
      }
    }
    .width('100%')
    .margin({ bottom: AppSpacing.LG });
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
      // 清理空字符串字段，将空字符串转换为 undefined，符合后端 API 要求
      const cleanedShelfLifeUnit: string | undefined = this.formData.shelfLifeUnit?.trim() !== ''
        ? this.formData.shelfLifeUnit
        : undefined;

      const cleanedData: AddItemFormData = {
        name: this.formData.name,
        category: this.formData.category,
        quantity: this.formData.quantity,
        unit: this.formData.unit,
        location: this.formData.location,
        brand: this.formData.brand,
        purchaseDate: this.formData.purchaseDate,
        expiryDate: this.formData.expiryDate,
        productionDate: this.formData.productionDate,
        shelfLife: this.formData.shelfLife,
        shelfLifeUnit: cleanedShelfLifeUnit,
        notes: this.formData.notes
      };
      await itemStore.addItem(cleanedData);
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

  private createShelfLifeUnitOptions(): SelectOption[] {
    const options: SelectOption[] = [];

    // 添加当前选项
    const currentLabel = SHELF_LIFE_UNITS.find(u => u.value === this.formData.shelfLifeUnit)?.label || '请选择';
    options.push({ value: currentLabel, selected: true });

    // 添加其他选项
    for (let i = 0; i < SHELF_LIFE_UNITS.length; i++) {
      const unit = SHELF_LIFE_UNITS[i];
      if (unit.value !== this.formData.shelfLifeUnit) {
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
    this.errorMessage = '';
    let statusWarning: string | null = null;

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

      try {
        const status = await enhancedAIRecognitionService.checkAIStatus(token);
        if (status?.data?.aiService?.available === false) {
          statusWarning = status.data.aiService.error || 'AI服务状态检查提示不可用';
          console.warn('AI服务状态检查提示不可用，将尝试直接识别:', statusWarning);
        }
      } catch (error) {
        const err = error as Error;
        statusWarning = err?.message || 'AI服务状态检查失败';
        console.warn('AI服务状态检查失败，将尝试直接识别:', statusWarning);
      }

      // 进行实物识别（使用 /api/v1/ai/physical-recognize 端点）
      const response = await enhancedAIRecognitionService.recognizePhysical(processedImage, token);

      if (response.data.items && response.data.items.length > 0) {
        const recognizedItem = response.data.items[0]; // 取置信度最高的结果

        console.log(`识别成功: ${recognizedItem.name} (置信度: ${recognizedItem.confidence})`);

        // 跳转到识别结果确认页面
        router.pushUrl({
          url: 'pages/AIRecognitionConfirm',
          params: {
            aiItem: recognizedItem,
            imageUri: imageToRecognize
          }
        }).catch((error: Error) => {
          console.error('跳转到确认页面失败:', error);
          // 如果跳转失败，回退到原来的表单填充方式
          this.fillFormFromRecognition(recognizedItem);
        });
      } else {
        throw new Error('未能识别出物品信息');
      }
    } catch (error) {
      console.error('图片识别失败:', error);
      const err = error as Error;
      const message = err?.message || String(err);
      // 显示友好的错误提示
      this.showRecognitionError(statusWarning ? `${statusWarning}；${message}` : message);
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

  // 新增的实物识别相关方法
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

  // 新增的订单识别相关方法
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
        console.error('照片选择失败:', error);
        this.showRecognitionError('照片选择失败，请重试');
      });

    } catch (error) {
      console.error('照片上传失败:', error);
      this.showRecognitionError('无法访问图库，请检查权限设置');
    }
  }

  private async captureReceipt() {
    try {
      const cameraManager = camera.getCameraManager(this.context);
      const cameras = cameraManager.getSupportedCameras();

      if (cameras.length === 0) {
        throw new Error('未找到可用的相机设备');
      }

      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;

      // 启动系统拍照入口采集小票
      photoPicker.select(photoSelectOptions).then((photoSelectResult) => {
        if (photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
          this.orderScreenshot = photoSelectResult.photoUris[0];
          this.parseOrderScreenshot();
        }
      }).catch((error: BusinessError) => {
        console.error('小票拍摄失败:', error);
        this.showRecognitionError('小票拍摄失败，请重试');
      });
    } catch (error) {
      console.error('小票拍摄启动失败:', error);
      this.showRecognitionError('无法启动拍摄，请检查相机权限');
    }
  }

  private async parseOrderScreenshot() {
    if (!this.orderScreenshot) {
      console.error('没有可识别的商品照片');
      return;
    }

    this.isParsingOrder = true;
    this.authError = false;
    this.errorMessage = '';
    let statusWarning: string | null = null;

    try {
      // 首先处理图片，确保图片可以读取
      const processedImage = await this.processImageForRecognition(this.orderScreenshot);
      if (!processedImage) {
        throw new Error('照片处理失败');
      }

      // 检查用户是否已登录
      const token = this.authService ? await this.authService.getToken() : null;
      if (!token) {
        this.authError = true;
        throw new Error('请先登录后再使用AI识别功能');
      }

      try {
        const status = await enhancedAIRecognitionService.checkAIStatus(token);
        if (status?.data?.aiService?.available === false) {
          statusWarning = status.data.aiService.error || 'AI服务状态检查提示不可用';
          console.warn('AI服务状态检查提示不可用，将尝试直接识别:', statusWarning);
        }
      } catch (error) {
        const err = error as Error;
        statusWarning = err?.message || 'AI服务状态检查失败';
        console.warn('AI服务状态检查失败，将尝试直接识别:', statusWarning);
      }

      // 进行照片识别
      // 注意：photo-recognize接口返回的是单个商品，不是订单
      const response = await enhancedAIRecognitionService.recognizePhoto(processedImage, token);

      if (response.data && response.data.name) {
        const recognizedItem = response.data;
        console.log(`照片识别成功: ${recognizedItem.name} (置信度: ${recognizedItem.confidence})`);

        // 将SingleItemRecognitionResponse转换为AIItem格式
        const aiItem: AIItem = {
          name: recognizedItem.name,
          category: recognizedItem.category,
          subCategory: recognizedItem.subCategory,
          brand: recognizedItem.brand,
          suggestedPrice: recognizedItem.suggestedPrice ?? undefined,
          quantity: recognizedItem.quantity,
          unit: recognizedItem.unit,
          purchaseDate: recognizedItem.purchaseDate ?? undefined,
          shelfLife: recognizedItem.shelfLife,
          shelfLifeUnit: recognizedItem.shelfLifeUnit,
          expiryDate: recognizedItem.expiryDate ?? undefined,
          location: recognizedItem.location,
          consumptionRate: recognizedItem.consumptionRate,
          confidence: recognizedItem.confidence,
          price: recognizedItem.suggestedPrice ?? undefined
        };

        // 跳转到识别结果确认页面
        router.pushUrl({
          url: 'pages/AIRecognitionConfirm',
          params: {
            aiItem: aiItem,
            imageUri: this.orderScreenshot
          }
        }).catch((error: Error) => {
          console.error('跳转到确认页面失败:', error);
          // 如果跳转失败，回退到原来的表单填充方式
          this.fillFormFromRecognition(aiItem);
        });
      } else {
        throw new Error('未能识别出商品信息');
      }
    } catch (error) {
      console.error('照片识别失败:', error);
      const err = error as Error;
      const message = err?.message || String(err);
      this.showRecognitionError(statusWarning ? `${statusWarning}；${message}` : message);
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

  private fillFormFromOrderItem(item: OrderItem) {
    // 从订单项填充表单
    this.formData.name = item.name;
    this.formData.brand = item.brand || '';
    this.formData.category = item.category || ITEM_CATEGORIES[0].value;
    this.formData.quantity = item.quantity;
    this.formData.unit = item.unit;

    // 标记为已识别，显示表单
    this.hasRecognizedItem = true;

    // 切换到实物识别模式，便于用户补充其他信息
    this.addMode = 'physical';
    this.physicalInputMode = 'camera';
  }

  /**
   * 从AI识别结果填充表单（回退方法）
   * 当跳转到确认页面失败时使用
   */
  private fillFormFromRecognition(recognizedItem: AIItem) {
    this.recognitionResult = {
      name: recognizedItem.name,
      brand: recognizedItem.brand,
      category: recognizedItem.category
    };

    // 自动填充表单 - 基本信息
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

    // 填充到期日期
    if (recognizedItem.expiryDate) {
      this.formData.expiryDate = recognizedItem.expiryDate;
    }

    // 填充生产日期/购买日期
    if (recognizedItem.productionDate) {
      this.formData.purchaseDate = recognizedItem.productionDate;
    }

    // 填充保质期信息
    if (recognizedItem.shelfLife) {
      this.formData.shelfLife = recognizedItem.shelfLife;
    }
    if (recognizedItem.shelfLifeUnit) {
      this.formData.shelfLifeUnit = recognizedItem.shelfLifeUnit;
    }

    // 填充存放位置
    if (recognizedItem.location) {
      // 尝试匹配已有的位置选项
      const matchedLocation = this.locationOptions.find(opt =>
        opt.label === recognizedItem.location || opt.value === recognizedItem.location
      );
      if (matchedLocation) {
        this.formData.location = matchedLocation.value;
      }
    }

    // 标记为已识别，显示表单
    this.hasRecognizedItem = true;
  }

  /**
   * 从订单识别结果填充表单（回退方法，已弃用）
   * 当跳转到确认页面失败时使用
   * @deprecated 当前photo-recognize接口返回单个商品，不再使用此方法
   */
  private fillFormFromOrderRecognition(orderData: OrderRecognitionData) {
    if (!orderData.items || orderData.items.length === 0) {
      return;
    }

    const orderItems: OrderItem[] = orderData.items.map(item => {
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

    console.log(`识别成功，共 ${orderItems.length} 个商品`);
  }
}
