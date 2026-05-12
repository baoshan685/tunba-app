import router from '@ohos.router';
import { Context } from '@kit.AbilityKit';
import promptAction from '@ohos.prompt';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants, IconSize } from '../common/AppIconConstants';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore, getGlobalAuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { itemStore } from '../store/ItemStore';
import { locationStore } from '../store/LocationStore';
import { Item } from '../models/ItemModel';
import { Location, LocationUpdateRequest, SubLocation } from '../services/ApiService';

interface EditLocationFormData {
  id: string;
  name: string;
  description: string;
  isDefault: boolean;
}

interface EditLocationErrors {
  name?: string;
  subLocationName?: string;
}

interface EditLocationRouterParams {
  locationId?: string;
  locationName?: string;
  mode?: string;
  subLocationId?: string;
}

interface EditableSubLocation {
  id?: string;
  locationId?: string;
  name: string;
  description: string;
  itemCount: number;
  expiringCount: number;
  usedUpCount: number;
}

interface ToastOptions {
  message: string;
  duration: number;
}

interface DialogResult {
  index: number;
}

@Entry
@Component
struct EditLocation {
  @State private loading: boolean = true;
  @State private saving: boolean = false;
  @State private subLocationSaving: boolean = false;
  @State private formData: EditLocationFormData = {
    id: '',
    name: '',
    description: '',
    isDefault: false
  };
  @State private errors: EditLocationErrors = {};
  @State private subLocations: EditableSubLocation[] = [];
  @State private subLocationEditorVisible: boolean = false;
  @State private editingSubLocationId: string = '';
  @State private subLocationDraft: EditableSubLocation = this.createEmptySubLocation();

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    this.initializeServices();
    navigationManager.setCurrentPageContext('pages/EditLocation');
    this.loadPageData();
  }

  build() {
    Column() {
      this.Header();

      if (this.loading) {
        this.LoadingView();
      } else {
        Scroll() {
          Column() {
            this.LocationInfoCard();
            this.SubLocationManagementCard();

            Blank()
              .height(AppSpacing.XXL);
          }
          .width('100%')
          .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: AppSpacing.MD, bottom: AppSpacing.MD });
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder
  private Header(): void {
    Row() {
      // 返回按钮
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
      Column() {
        Text('编辑位置')
          .fontSize(AppFontSize.XL)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY);

        if (this.formData.name) {
          Text(this.formData.name)
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 2 });
        }
      }
      .layoutWeight(1)
      .margin({ left: AppSpacing.MD })
      .alignItems(HorizontalAlign.Start);

      // 操作按钮
      Row() {
        // 取消按钮
        Button('取消')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.FULL)
          .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM })
          .onClick(() => {
            router.back();
          });

        // 保存按钮
        Button(this.saving ? '保存中' : '保存')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.BG_CARD)
          .backgroundColor(AppColors.PRIMARY)
          .borderRadius(AppRadius.FULL)
          .shadow(AppShadow.SM)
          .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM })
          .margin({ left: AppSpacing.SM })
          .opacity(this.saving ? 0.6 : 1)
          .enabled(!this.saving)
          .onClick(() => {
            if (!this.saving) {
              this.saveLocation();
            }
          });
      }
    }
    .width('100%')
    .height(AppSpacing.HEADER_HEIGHT)
    .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
    .backgroundColor(AppColors.BG_CARD);
  }

  @Builder
  private LoadingView(): void {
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
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder
  private LocationInfoCard(): void {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.DETAIL_LOCATION)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.PRIMARY)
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

      // 位置名称输入
      this.InputField('位置名称 *', this.formData.name, (value: string) => {
        this.formData.name = value;
        this.errors.name = value.trim().length > 0 ? '' : '请输入位置名称';
      }, this.errors.name, '请输入位置名称，如：厨房、卧室等');

      // 描述输入
      this.TextAreaField('描述', this.formData.description, (value: string) => {
        this.formData.description = value;
      }, '请输入位置描述（可选）');

      // 默认位置开关
      Row() {
        Column() {
          Text('设为默认位置')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);

          Text('添加物品时将默认选择此位置')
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
              .fill(this.formData.isDefault ? AppColors.BG_CARD : AppColors.TEXT_TERTIARY)
              .offset({ x: this.formData.isDefault ? 14 : 0 })
              .animation({
                duration: 200,
                curve: Curve.EaseInOut
              });
          }
          .width(48)
          .height(28)
          .backgroundColor(this.formData.isDefault ? AppColors.PRIMARY : AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.FULL)
          .padding({ left: 2, right: 2 })
          .onClick(() => {
            this.formData.isDefault = !this.formData.isDefault;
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
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.LG })
    .shadow(AppShadow.SM);
  }

  @Builder
  private SubLocationManagementCard(): void {
    Column() {
      // 标题栏
      Row() {
        Row() {
          Image(AppIconConstants.CATEGORY_OTHER)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.PRIMARY)
            .margin({ right: AppSpacing.SM });

          Text('子位置管理')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);

        Button() {
          Row() {
            Image(AppIconConstants.ICON_ADD_CIRCLE)
              .width(IconSize.SM)
              .height(IconSize.SM)
              .fillColor(AppColors.BG_CARD)
              .margin({ right: 4 });
            Text('添加')
              .fontSize(AppFontSize.XS)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.BG_CARD);
          }
        }
        .height(32)
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
        .backgroundColor(AppColors.PRIMARY)
        .borderRadius(AppRadius.FULL)
        .onClick(() => {
          this.openAddSubLocationEditor();
        });
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .margin({ bottom: AppSpacing.MD });

      // 统计摘要
      this.SubLocationSummary();

      if (this.subLocationEditorVisible) {
        this.SubLocationEditorCard();
      }

      if (this.subLocations.length === 0) {
        Column() {
          Image(AppIconConstants.CATEGORY_OTHER)
            .width(64)
            .height(64)
            .fillColor(AppColors.TEXT_TERTIARY)
            .opacity(0.5)
            .margin({ bottom: AppSpacing.MD });

          Text('还没有子位置')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY)
            .margin({ bottom: AppSpacing.XS });

          Text('添加子位置可以更精细地管理物品存放区域')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .textAlign(TextAlign.Center)
            .margin({ bottom: AppSpacing.MD });

          Button('添加第一个子位置')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.BG_CARD)
            .backgroundColor(AppColors.PRIMARY)
            .borderRadius(AppRadius.FULL)
            .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: 10, bottom: 10 })
            .onClick(() => {
              this.openAddSubLocationEditor();
            });
        }
        .width('100%')
        .padding({ top: AppSpacing.XXL, bottom: AppSpacing.XXL, left: AppSpacing.MD, right: AppSpacing.MD })
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.LG)
        .alignItems(HorizontalAlign.Center);
      } else {
        Column() {
          ForEach(this.subLocations, (subLocation: EditableSubLocation, index: number) => {
            this.SubLocationItem(subLocation, index === this.subLocations.length - 1);
          }, (subLocation: EditableSubLocation) => `editable-sub-location-${subLocation.id || subLocation.name}`);
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.SM);
  }

  @Builder
  private SubLocationSummary(): void {
    Flex({ wrap: FlexWrap.Wrap }) {
      this.SummaryTag(`${this.subLocations.length} 个子位置`, AppColors.PRIMARY, AppColors.PRIMARY_BG);
      this.SummaryTag(`${this.getSubLocationItemCount()} 个物品`, AppColors.SUCCESS, AppColors.SUCCESS_BG);

      if (this.getExpiringSubLocationItemCount() > 0) {
        this.SummaryTag(`${this.getExpiringSubLocationItemCount()} 即将过期`, AppColors.WARNING, AppColors.WARNING_BG);
      }

      if (this.getUsedUpSubLocationItemCount() > 0) {
        this.SummaryTag(`${this.getUsedUpSubLocationItemCount()} 已用完`, AppColors.ERROR, AppColors.ERROR_BG);
      }
    }
    .width('100%')
    .margin({ bottom: AppSpacing.MD });
  }

  @Builder
  private SummaryTag(label: string, color: string, backgroundColor: string): void {
    Text(label)
      .fontSize(AppFontSize.XS)
      .fontColor(color)
      .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 4, bottom: 4 })
      .backgroundColor(backgroundColor)
      .borderRadius(AppRadius.FULL)
      .margin({ right: AppSpacing.XS, bottom: AppSpacing.XS });
  }

  @Builder
  private SectionTitle(title: string): void {
    Text(title)
      .fontSize(AppFontSize.LG)
      .fontWeight(AppFontWeight.MEDIUM)
      .fontColor(AppColors.TEXT_PRIMARY);
  }

  @Builder
  private InputField(label: string, value: string, onChange: (value: string) => void,
    error?: string, placeholder?: string): void {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      TextInput({
        placeholder: placeholder || `请输入${label}`,
        text: value
      })
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.LG)
        .border({ width: error ? 1 : 0, color: AppColors.ERROR })
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 8, bottom: 8 })
        .height(44)
        .onChange((changedValue: string) => {
          onChange(changedValue);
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
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: AppSpacing.MD });
  }

  @Builder
  private TextAreaField(label: string, value: string, onChange: (value: string) => void,
    placeholder?: string): void {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      TextArea({
        placeholder: placeholder || `请输入${label}`,
        text: value
      })
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .padding(AppSpacing.MD)
        .height(96)
        .onChange((changedValue: string) => {
          onChange(changedValue);
        });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: AppSpacing.MD });
  }

  @Builder
  private SubLocationEditorCard(): void {
    Column() {
      // 标题栏
      Row() {
        Row() {
          Image(this.editingSubLocationId ? AppIconConstants.PROFILE_EDIT : AppIconConstants.ICON_ADD_CIRCLE)
            .width(IconSize.SM)
            .height(IconSize.SM)
            .fillColor(AppColors.PRIMARY)
            .margin({ right: AppSpacing.XS });

          Text(this.editingSubLocationId ? '编辑子位置' : '添加子位置')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);

        Button() {
          Image(AppIconConstants.REMINDER_DELETE)
            .width(IconSize.XS)
            .height(IconSize.XS)
            .fillColor(AppColors.TEXT_SECONDARY);
        }
        .width(28)
        .height(28)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.cancelSubLocationEditor();
        });
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 输入区域
      Column() {
        this.InputField('子位置名称 *', this.subLocationDraft.name, (value: string) => {
          this.subLocationDraft.name = value;
          this.errors.subLocationName = value.trim().length > 0 ? '' : '请输入子位置名称';
        }, this.errors.subLocationName, '例如：冰箱、橱柜等');

        this.TextAreaField('描述', this.subLocationDraft.description, (value: string) => {
          this.subLocationDraft.description = value;
        }, '描述该子位置的具体用途（可选）');

        // 提示信息
        Row() {
          Image(AppIconConstants.DETAIL_INFO)
            .width(IconSize.XS)
            .height(IconSize.XS)
            .fillColor(AppColors.TEXT_TERTIARY)
            .margin({ right: AppSpacing.XS });

          Text('建议使用具体的存放区域名称，方便后续查找物品')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY);
        }
        .width('100%')
        .padding(AppSpacing.SM)
        .backgroundColor(AppColors.BG_CARD)
        .borderRadius(AppRadius.MD)
        .margin({ bottom: AppSpacing.MD });
      }
      .margin({ bottom: AppSpacing.MD });

      // 操作按钮
      Row() {
        Button('取消')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.FULL)
          .layoutWeight(1)
          .height(40)
          .onClick(() => {
            this.cancelSubLocationEditor();
          });

        Button(this.subLocationSaving ? '保存中...' : (this.editingSubLocationId ? '保存修改' : '确认添加'))
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.BG_CARD)
          .backgroundColor(AppColors.PRIMARY)
          .borderRadius(AppRadius.FULL)
          .layoutWeight(1)
          .height(40)
          .margin({ left: AppSpacing.MD })
          .opacity(this.subLocationSaving ? 0.6 : 1)
          .enabled(!this.subLocationSaving)
          .onClick(() => {
            if (!this.subLocationSaving) {
              this.saveSubLocation();
            }
          });
      }
      .width('100%');
    }
    .width('100%')
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_TERTIARY)
    .borderRadius(AppRadius.LG)
    .margin({ bottom: AppSpacing.MD });
  }

  @Builder
  private SubLocationItem(subLocation: EditableSubLocation, isLast: boolean): void {
    Row() {
      // 头像
      Row() {
        Text(this.getSubLocationAvatarText(subLocation.name))
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.PRIMARY)
          .fontWeight(AppFontWeight.MEDIUM);
      }
      .width(44)
      .height(44)
      .backgroundColor(AppColors.PRIMARY_BG)
      .borderRadius(AppRadius.LG)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .margin({ right: AppSpacing.MD });

      // 信息
      Column() {
        Row() {
          Text(subLocation.name)
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });

          if (subLocation.itemCount > 0) {
            Text(`${subLocation.itemCount}`)
              .fontSize(AppFontSize.XS)
              .fontColor(AppColors.PRIMARY)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .backgroundColor(AppColors.PRIMARY_BG)
              .borderRadius(AppRadius.FULL);
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);

        if (subLocation.description) {
          Text(subLocation.description)
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_SECONDARY)
            .width('100%')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 3 });
        }

        // 状态标签
        if (subLocation.itemCount > 0) {
          Row() {
            if (subLocation.expiringCount > 0) {
              Row() {
                Image(AppIconConstants.ALERT_EXPIRING)
                  .width(IconSize.XS)
                  .height(IconSize.XS)
                  .fillColor(AppColors.WARNING)
                  .margin({ right: 2 });

                Text(`${subLocation.expiringCount} 即将过期`)
                  .fontSize(AppFontSize.XS)
                  .fontColor(AppColors.WARNING);
              }
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor(AppColors.WARNING_BG)
              .borderRadius(AppRadius.SM);
            }
            if (subLocation.usedUpCount > 0) {
              Row() {
                Text('✓')
                  .fontSize(10)
                  .fontColor(AppColors.SUCCESS)
                  .margin({ right: 2 });

                Text(`${subLocation.usedUpCount} 已用完`)
                  .fontSize(AppFontSize.XS)
                  .fontColor(AppColors.SUCCESS);
              }
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor(AppColors.SUCCESS_BG)
              .borderRadius(AppRadius.SM)
              .margin({ left: subLocation.expiringCount > 0 ? AppSpacing.XS : 0 });
            }
          }
          .margin({ top: AppSpacing.XS });
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      // 操作按钮
      Row() {
        Button() {
          Image(AppIconConstants.PROFILE_EDIT)
            .width(IconSize.XS)
            .height(IconSize.XS)
            .fillColor(AppColors.TEXT_SECONDARY);
        }
        .width(36)
        .height(36)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.FULL)
        .onClick(() => {
          this.openEditSubLocationEditor(subLocation);
        });

        Button() {
          Image(AppIconConstants.REMINDER_DELETE)
            .width(IconSize.XS)
            .height(IconSize.XS)
            .fillColor(subLocation.itemCount > 0 ? AppColors.TEXT_DISABLED : AppColors.ERROR);
        }
        .width(36)
        .height(36)
        .backgroundColor(subLocation.itemCount > 0 ? AppColors.BG_TERTIARY : AppColors.ERROR_BG)
        .borderRadius(AppRadius.FULL)
        .margin({ left: AppSpacing.XS })
        .enabled(subLocation.itemCount === 0)
        .onClick(() => {
          if (subLocation.itemCount > 0) {
this.showToast(`该子位置有${subLocation.itemCount}个物品，无法删除`);
            return;
          }
          this.deleteSubLocation(subLocation);
        });
      }
    }
    .width('100%')
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.LG)
    .border({ width: 1, color: AppColors.BORDER_BASE })
    .margin({ bottom: isLast ? 0 : AppSpacing.SM });
  }

  private showToast(message: string): void {
    const options: ToastOptions = { message, duration: 2000 };
    promptAction.showToast(options);
  }

  private initializeServices(): void {
    this.storageService = new StorageService(this.context);
    this.authStore = getGlobalAuthStore();
    if (!this.authStore) {
      this.authStore = createAuthStore(this.storageService);
    }
  }

  private async loadPageData(): Promise<void> {
    this.loading = true;
    try {
      const authenticated = await this.prepareAuth();
      if (!authenticated) {
        return;
      }

      await locationStore.fetchLocations();
      await itemStore.fetchItems();

      const params = this.getRouterParams();
      const location = this.findCurrentLocation(params);
      if (!location || !location.id) {
        this.showToast('未找到位置信息');
        router.back();
        return;
      }

      this.populateLocationData(location, itemStore.getItems());
      this.applyInitialEditorMode(params);
    } catch (error) {
      console.error('加载位置编辑数据失败:', error);
      this.showToast('加载位置数据失败');
    } finally {
      this.loading = false;
    }
  }

  private async prepareAuth(): Promise<boolean> {
    if (!this.authStore) {
      router.replaceUrl({ url: 'pages/Login' });
      return false;
    }

    await this.authStore.restoreSession();
    if (!this.authStore.isAuthenticated()) {
      router.replaceUrl({ url: 'pages/Login' });
      return false;
    }

    const token = this.authStore.getToken();
    if (token) {
      itemStore.setAuthToken(token);
      locationStore.setAuthToken(token);
    }
    return true;
  }

  private getRouterParams(): EditLocationRouterParams {
    try {
      return router.getParams() as EditLocationRouterParams;
    } catch (error) {
      console.error('获取位置编辑参数失败:', error);
      return {};
    }
  }

  private findCurrentLocation(params: EditLocationRouterParams): Location | undefined {
    const allLocations = locationStore.getLocations();
    const locationId = params.locationId ? String(params.locationId) : '';
    const locationName = params.locationName ? String(params.locationName) : '';

    if (locationId) {
      const matchedById = allLocations.find((location: Location) => String(location.id || '') === locationId);
      if (matchedById) {
        return matchedById;
      }
    }

    if (locationName) {
      return allLocations.find((location: Location) => location.name === locationName);
    }

    return undefined;
  }

  private populateLocationData(location: Location, items: Item[]): void {
    this.formData = {
      id: String(location.id || ''),
      name: location.name || '',
      description: location.description || '',
      isDefault: !!location.isDefault
    };
    this.errors = {};
    this.subLocationEditorVisible = false;
    this.editingSubLocationId = '';
    this.subLocationDraft = this.createEmptySubLocation();
    this.subLocations = this.buildSubLocationList(location, items);
  }

  private buildSubLocationList(location: Location, items: Item[]): EditableSubLocation[] {
    const subLocations = location.subLocations || [];

    return subLocations.map((subLocation: SubLocation): EditableSubLocation => {
      let itemCount: number = 0;
      let expiringCount: number = 0;
      let usedUpCount: number = 0;

      items.forEach((item: Item) => {
        if (item.location === location.name && item.subLocation === subLocation.name) {
          itemCount++;
          if (item.status === 'expiring' || item.status === 'expiring_soon') {
            expiringCount++;
          }
          if (item.status === 'used' || item.status === 'used_up') {
            usedUpCount++;
          }
        }
      });

      return {
        id: String(subLocation.id),
        locationId: String(subLocation.locationId),
        name: subLocation.name,
        description: subLocation.description || '',
        itemCount,
        expiringCount,
        usedUpCount
      };
    }).sort((first: EditableSubLocation, second: EditableSubLocation) => second.itemCount - first.itemCount);
  }

  private applyInitialEditorMode(params: EditLocationRouterParams): void {
    const mode = params.mode ? String(params.mode) : '';
    if (mode === 'add-sub-location') {
      this.openAddSubLocationEditor();
      return;
    }

    if (mode === 'edit-sub-location' && params.subLocationId) {
      const targetId = String(params.subLocationId);
      const matched = this.subLocations.find((subLocation: EditableSubLocation) => (subLocation.id || '') === targetId);
      if (matched) {
        this.openEditSubLocationEditor(matched);
      }
    }
  }

  private createEmptySubLocation(): EditableSubLocation {
    return {
      name: '',
      description: '',
      itemCount: 0,
      expiringCount: 0,
      usedUpCount: 0
    };
  }

  private openAddSubLocationEditor(): void {
    this.editingSubLocationId = '';
    this.subLocationDraft = this.createEmptySubLocation();
    this.errors.subLocationName = '';
    this.subLocationEditorVisible = true;
  }

  private openEditSubLocationEditor(subLocation: EditableSubLocation): void {
    this.editingSubLocationId = subLocation.id || '';
    this.subLocationDraft = {
      id: subLocation.id,
      locationId: subLocation.locationId,
      name: subLocation.name,
      description: subLocation.description,
      itemCount: subLocation.itemCount,
      expiringCount: subLocation.expiringCount,
      usedUpCount: subLocation.usedUpCount
    };
    this.errors.subLocationName = '';
    this.subLocationEditorVisible = true;
  }

  private cancelSubLocationEditor(): void {
    this.subLocationEditorVisible = false;
    this.editingSubLocationId = '';
    this.subLocationDraft = this.createEmptySubLocation();
    this.errors.subLocationName = '';
  }

  private validateLocationForm(): boolean {
    const errors: EditLocationErrors = {};
    const name = this.formData.name.trim();

    if (!name) {
      errors.name = '请输入位置名称';
    }

    const duplicatedLocation = locationStore.getLocations().find((location: Location) => {
      return location.name === name && String(location.id || '') !== this.formData.id;
    });
    if (duplicatedLocation) {
      errors.name = '位置名称已存在';
    }

    this.errors.name = errors.name;
    return !errors.name;
  }

  private validateSubLocationForm(): boolean {
    const subLocationName = this.subLocationDraft.name.trim();
    let errorMessage = '';

    if (!subLocationName) {
      errorMessage = '请输入子位置名称';
    } else {
      const duplicated = this.subLocations.find((subLocation: EditableSubLocation) => {
        return subLocation.name === subLocationName && (subLocation.id || '') !== this.editingSubLocationId;
      });
      if (duplicated) {
        errorMessage = '子位置名称已存在';
      }
    }

    this.errors.subLocationName = errorMessage;
    return errorMessage.length === 0;
  }

  private async saveLocation(): Promise<void> {
    if (!this.validateLocationForm() || !this.formData.id) {
      return;
    }

    const request: LocationUpdateRequest = {
      name: this.formData.name.trim(),
      description: this.formData.description.trim(),
      isDefault: this.formData.isDefault
    };

    this.saving = true;
    try {
      const success = await locationStore.updateLocation(this.formData.id, request);
      if (!success) {
        this.showToast('位置更新失败');
        return;
      }

      this.showToast('位置更新成功');

      setTimeout(() => {
        router.back();
      }, 300);
    } catch (error) {
      console.error('保存位置失败:', error);
      this.showToast('位置更新失败');
    } finally {
      this.saving = false;
    }
  }

  private async saveSubLocation(): Promise<void> {
    if (!this.formData.id || !this.validateSubLocationForm()) {
      return;
    }

    const name = this.subLocationDraft.name.trim();
    const description = this.subLocationDraft.description.trim();

    this.subLocationSaving = true;
    try {
      let success = false;
      if (this.editingSubLocationId) {
        success = await locationStore.updateSubLocation(this.editingSubLocationId, this.formData.id, {
          name,
          description
        });
      } else {
        success = !!(await locationStore.createSubLocation(this.formData.id, name, description));
      }

      if (!success) {
        this.showToast(this.editingSubLocationId ? '子位置更新失败' : '子位置添加失败');
        return;
      }

      this.showToast(this.editingSubLocationId ? '子位置更新成功' : '子位置添加成功');

      this.cancelSubLocationEditor();
      await this.loadPageData();
    } catch (error) {
      console.error('保存子位置失败:', error);
      this.showToast(this.editingSubLocationId ? '子位置更新失败' : '子位置添加失败');
    } finally {
      this.subLocationSaving = false;
    }
  }

  private async deleteSubLocation(subLocation: EditableSubLocation): Promise<void> {
    promptAction.showDialog({
      title: '确认删除',
      message: `确定要删除子位置"${subLocation.name}"吗？`,
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '删除', color: AppColors.ERROR }
      ]
    }).then(async (result: DialogResult) => {
      if (result.index !== 1 || !subLocation.id || !this.formData.id) {
        return;
      }

      try {
        const success = await locationStore.deleteSubLocation(subLocation.id, this.formData.id);
        if (!success) {
          this.showToast('子位置删除失败');
          return;
        }

        if (this.editingSubLocationId === subLocation.id) {
          this.cancelSubLocationEditor();
        }

        this.showToast('子位置删除成功');
        await this.loadPageData();
      } catch (error) {
        console.error('删除子位置失败:', error);
        this.showToast('子位置删除失败');
      }
    });
  }

  private getSubLocationAvatarText(name: string): string {
    return name.length > 0 ? name.charAt(0) : '子';
  }

  private getSubLocationDetail(subLocation: EditableSubLocation): string {
    if (subLocation.itemCount === 0) {
      return '暂无物品';
    }

    const parts: string[] = [`${subLocation.itemCount} 个物品`];
    if (subLocation.expiringCount > 0) {
      parts.push(`${subLocation.expiringCount} 即将过期`);
    }
    if (subLocation.usedUpCount > 0) {
      parts.push(`${subLocation.usedUpCount} 已用完`);
    }
    return parts.join(' · ');
  }

  private getSubLocationItemCount(): number {
    return this.subLocations.reduce((total: number, subLocation: EditableSubLocation) => total + subLocation.itemCount, 0);
  }

  private getExpiringSubLocationItemCount(): number {
    return this.subLocations.reduce((total: number, subLocation: EditableSubLocation) => {
      return total + subLocation.expiringCount;
    }, 0);
  }

  private getUsedUpSubLocationItemCount(): number {
    return this.subLocations.reduce((total: number, subLocation: EditableSubLocation) => {
      return total + subLocation.usedUpCount;
    }, 0);
  }
}
