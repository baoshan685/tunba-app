/**
 * 位置管理页面
 * 使用统一的AppDesignSystem设计系统
 */

import router from '@ohos.router';
import { TabBar } from '../components/TabBar';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants } from '../common/AppIconConstants';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore, getGlobalAuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { itemStore } from '../store/ItemStore';
import { locationStore, SubLocationWithItemStats } from '../store/LocationStore';
import { Item } from '../models/ItemModel';
import { Location, SubLocation } from '../services/ApiService';
import { Context } from '@kit.AbilityKit';
import promptAction from '@ohos.prompt';

interface LocationInfo {
  id?: string | number;
  name: string;
  description?: string;
  isDefault?: boolean;
  itemCount: number;
  expiringCount: number;
  usedUpCount: number;
  subLocations?: SubLocationInfo[];
}

interface SubLocationInfo {
  id: string | number;
  name: string;
  description?: string;
  itemCount: number;
  expiringCount: number;
  usedUpCount: number;
}

interface LocationStat {
  title: string;
  value: string | number;
  subtitle: string;
  icon: Resource;
  color: string;
}

@Entry
@Component
struct LocationManagement {
  @State private locations: LocationInfo[] = [];
  @State private loading: boolean = false;
  @State private refreshing: boolean = false;
  @State private locationStats: LocationStat[] = [];

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  private isExpiringStatus(status: string | undefined): boolean {
    return status === 'expiring' || status === 'expiring_soon';
  }

  private isUsedUpStatus(status: string | undefined): boolean {
    return status === 'used' || status === 'used_up';
  }

  aboutToAppear() {
    this.initializeServices();
    this.initializePageData();

    navigationManager.setCurrentPageContext('pages/LocationManagement');
    navigationManager.updateCurrentIndexFromRoute();
  }

  build() {
    Column() {
      // 顶部标题栏
      this.PageHeader();

      if (this.loading) {
        this.LoadingView();
      } else {
        this.ContentView();
      }

      // 底部Tab导航
      TabBar()
        .height(68)
        .width('100%');
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder PageHeader() {
    Row() {
      // 返回按钮
      Button() {
        Image(AppIconConstants.ICON_BACK)
          .width(AppIconConstants.ICON_SIZE_MD)
          .height(AppIconConstants.ICON_SIZE_MD)
          .fillColor(AppColors.TEXT_PRIMARY);
      }
      .width(44)
      .height(44)
      .backgroundColor('transparent')
      .borderRadius(AppRadius.ROUND)
      .onClick(() => {
        router.back();
      });

      Text('位置管理')
        .fontSize(AppFontSize.XXL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      // 添加位置按钮
      Button() {
        Image(AppIconConstants.ICON_ADD_CIRCLE)
          .width(AppIconConstants.ICON_SIZE_MD)
          .height(AppIconConstants.ICON_SIZE_MD)
          .fillColor(AppColors.PRIMARY);
      }
      .width(44)
      .height(44)
      .backgroundColor(Color.Transparent)
      .borderRadius(AppRadius.ROUND)
      .onClick(() => {
        this.showAddLocationDialog();
      });
    }
    .width('100%')
    .height(AppSpacing.HEADER_HEIGHT)
    .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder LoadingView() {
    Column() {
      LoadingProgress()
        .width(AppSpacing.XXL + AppSpacing.XL)
        .height(AppSpacing.XXL + AppSpacing.XL)
        .color(AppColors.PRIMARY);

      Text('加载位置数据中...')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.MD });
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  @Builder ContentView() {
    Scroll() {
      Column() {
        this.LocationStatsSection();
        this.LocationListSection();

        Blank()
          .height(AppSpacing.XXXL + AppSpacing.LG)
      }
      .width('100%')
      .padding({ left: AppSpacing.LG, right: AppSpacing.LG });
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off);
  }

  @Builder LocationStatsSection() {
    if (this.locationStats.length > 0) {
      Column() {
        Row() {
          Text('位置统计')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.SEMIBOLD)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1);

          // 刷新按钮
          Button() {
            Image(AppIconConstants.ICON_ARROW_RIGHT)
              .width(AppIconConstants.ICON_SIZE_SM)
              .height(AppIconConstants.ICON_SIZE_SM)
              .fillColor(this.refreshing ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
              .rotate({ angle: this.refreshing ? 360 : 0 })
              .animation({
                duration: 1000,
                curve: Curve.Linear,
                iterations: this.refreshing ? -1 : 1
              });
          }
          .width(32)
          .height(32)
          .backgroundColor(AppColors.BG_SECONDARY)
          .borderRadius(AppRadius.FULL)
          .onClick(() => {
            if (!this.refreshing) {
              this.refreshLocations();
            }
          });
        }
        .width('100%')
        .margin({ bottom: AppSpacing.MD });

        // 统计卡片网格 - 2列布局
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.locationStats, (stat: LocationStat) => {
            Column() {
              this.StatCard(stat);
            }
            .width('48.5%')
            .margin({ bottom: AppSpacing.SM });
          }, (stat: LocationStat) => stat.title);
        }
        .width('100%');
      }
      .width('100%')
      .padding(AppSpacing.LG)
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.XXL)
      .margin({ bottom: AppSpacing.LG });
    }
  }

  @Builder
  StatCard(stat: LocationStat): void {
    Column() {
      Row() {
        // 图标容器
        Row() {
          Image(stat.icon)
            .width(AppIconConstants.ICON_SIZE_SM)
            .height(AppIconConstants.ICON_SIZE_SM)
            .fillColor(stat.color);
        }
        .width(36)
        .height(36)
        .backgroundColor(stat.color + '15')
        .borderRadius(AppRadius.MD)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center);

        Text(stat.value.toString())
          .fontSize(AppFontSize.XL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(stat.color)
          .margin({ left: AppSpacing.MD })
          .layoutWeight(1);
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);

      Column() {
        Text(stat.title)
          .fontSize(AppFontSize.SM)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Text(stat.subtitle)
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.TEXT_TERTIARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .lineHeight(16)
          .margin({ top: 2 });
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .margin({ top: AppSpacing.SM });
    }
    .width('100%')
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_SECONDARY)
    .borderRadius(AppRadius.LG)
    .alignItems(HorizontalAlign.Start);
  }

  @Builder LocationListSection() {
    Column() {
      // 标题栏
      Row() {
        Text('存储位置')
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.SEMIBOLD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1);

        if (this.locations.length > 0) {
          Text(`共 ${this.locations.length} 个`)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 4, bottom: 4 })
            .backgroundColor(AppColors.BG_SECONDARY)
            .borderRadius(AppRadius.FULL);
        }
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      if (this.locations.length === 0) {
        this.EmptyState();
      } else {
        Column() {
          ForEach(this.locations, (location: LocationInfo, index: number) => {
            this.LocationItemBuilder(location, index);
          }, (location: LocationInfo, index: number) => `location-${location.name}-${index}`);
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.SM);
  }

  @Builder EmptyState() {
    Column() {
      Row() {
        Image(AppIconConstants.PROFILE_LOCATION)
          .width(48)
          .height(48)
          .fillColor(AppColors.TEXT_TERTIARY);
      }
      .width(80)
      .height(80)
      .backgroundColor(AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.FULL)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .margin({ bottom: AppSpacing.LG });

      Text('还没有存储位置')
        .fontSize(AppFontSize.LG)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.XS });

      Text('点击右上角 + 添加第一个位置')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ bottom: AppSpacing.LG });

      Button('添加位置')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.BG_PRIMARY)
        .backgroundColor(AppColors.PRIMARY)
        .borderRadius(AppRadius.MD)
        .height(40)
        .padding({ left: AppSpacing.XL, right: AppSpacing.XL })
        .onClick(() => {
          this.showAddLocationDialog();
        });
    }
    .width('100%')
    .padding({ top: AppSpacing.XXL, bottom: AppSpacing.XXL })
    .alignItems(HorizontalAlign.Center);
  }

  @Builder
  LocationItemBuilder(location: LocationInfo, index: number): void {
    LocationItem({
      location: location,
      isLast: index === this.locations.length - 1,
      onViewItems: (name: string): void => {
        this.viewLocationItems(name);
      },
      onEdit: (loc: LocationInfo): void => {
        this.showEditLocationDialog(loc);
      },
      onDelete: (loc: LocationInfo): void => {
        this.deleteLocation(loc);
      },
      onViewSubLocationItems: (locationName: string, subLocationName: string): void => {
        this.viewSubLocationItems(locationName, subLocationName);
      },
      onAddSubLocation: (loc: LocationInfo): void => {
        this.showAddSubLocationDialog(loc);
      },
      onEditSubLocation: (loc: LocationInfo, subLoc: SubLocationInfo): void => {
        this.showEditSubLocationDialog(loc, subLoc);
      },
      onDeleteSubLocation: (loc: LocationInfo, subLoc: SubLocationInfo): void => {
        this.deleteSubLocation(loc, subLoc);
      }
    });
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = getGlobalAuthStore();
    if (!this.authStore) {
      this.authStore = createAuthStore(this.storageService);
    }
  }

  private async initializePageData() {
    const authenticated = await this.checkAuthentication();
    if (!authenticated) {
      return;
    }
    await this.loadLocations();
  }

  private async checkAuthentication(): Promise<boolean> {
    if (!this.authStore) {
      router.replaceUrl({ url: 'pages/Login' });
      return false;
    }

    try {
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
    } catch (error) {
      console.error('认证检查失败:', error);
      router.replaceUrl({ url: 'pages/Login' });
      return false;
    }
  }

  private async loadLocations() {
    console.log('LocationManagement: 开始加载位置数据...');
    this.loading = true;

    try {
      // 先加载物品数据
      await itemStore.fetchItems();
      const items = itemStore.getItems();

      // 尝试从后端加载位置列表
      const fetchSuccess = await locationStore.fetchLocations();
      let backendLocations = locationStore.getLocations();

      // 如果API失败，从物品中提取位置
      if (!fetchSuccess || backendLocations.length === 0) {
        console.log('LocationManagement: 后端位置API失败，从物品中提取位置');
        locationStore.initializeLocationsFromItems(items);
        backendLocations = locationStore.getLocations();
      }

      // 统计位置信息
      this.calculateLocationStats(items, backendLocations);
      this.updateLocationStatsCards();

      console.log('LocationManagement: 位置数据加载完成，共', this.locations.length, '个位置');
    } catch (error) {
      console.error('LocationManagement: 加载位置数据失败:', error);
      promptAction.showToast({
        message: '加载位置数据失败',
        duration: 3000
      });
    } finally {
      this.loading = false;
    }
  }

  private calculateLocationStats(items: Item[], backendLocations?: Location[]) {
    const locationMap = new Map<string, LocationInfo>();

    // 初始化后端位置（包括子位置）
    if (backendLocations && backendLocations.length > 0) {
      backendLocations.forEach((location: Location) => {
        const subLocationInfos: SubLocationInfo[] = [];

        // 初始化子位置
        if (location.subLocations && location.subLocations.length > 0) {
          location.subLocations.forEach((sub: SubLocation) => {
            subLocationInfos.push({
              id: sub.id,
              name: sub.name,
              description: sub.description,
              itemCount: 0,
              expiringCount: 0,
              usedUpCount: 0
            });
          });
        }

        locationMap.set(location.name, {
          id: location.id,
          name: location.name,
          description: location.description,
          isDefault: location.isDefault,
          itemCount: 0,
          expiringCount: 0,
          usedUpCount: 0,
          subLocations: subLocationInfos
        });
      });
    }

    // 统计物品数据
    items.forEach(item => {
      if (item.location) {
        // 如果位置不在映射中，添加它
        if (!locationMap.has(item.location)) {
          locationMap.set(item.location, {
            name: item.location,
            itemCount: 0,
            expiringCount: 0,
            usedUpCount: 0,
            subLocations: []
          });
        }

        const locationInfo = locationMap.get(item.location)!;

        // 主位置始终统计总物品数（包括子位置中的物品）
        locationInfo.itemCount++;

        // 如果物品有子位置，统计到子位置
        if (item.subLocation && locationInfo.subLocations) {
          const subLoc = locationInfo.subLocations.find(sl => sl.name === item.subLocation);
          if (subLoc) {
            subLoc.itemCount++;
            if (this.isExpiringStatus(item.status)) {
              subLoc.expiringCount++;
            } else if (this.isUsedUpStatus(item.status)) {
              subLoc.usedUpCount++;
            }
          }
        }

        // 主位置始终统计总状态（包括子位置的物品）
        if (this.isExpiringStatus(item.status)) {
          locationInfo.expiringCount++;
        } else if (this.isUsedUpStatus(item.status)) {
          locationInfo.usedUpCount++;
        }
      }
    });

    // 转换为数组并排序
    this.locations = Array.from(locationMap.values()).sort((a, b) => {
      // 按物品数量降序排列
      return b.itemCount - a.itemCount;
    });
  }

  private updateLocationStatsCards() {
    const totalItems = this.locations.reduce((total, location) => total + location.itemCount, 0);
    const expiringItems = this.locations.reduce((total, location) => total + location.expiringCount, 0);
    const usedUpItems = this.locations.reduce((total, location) => total + location.usedUpCount, 0);

    this.locationStats = [
      {
        title: '总位置',
        value: this.locations.length,
        subtitle: '存储位置',
        icon: AppIconConstants.PROFILE_LOCATION,
        color: AppColors.PRIMARY
      },
      {
        title: '总物品',
        value: totalItems,
        subtitle: '全部物品',
        icon: AppIconConstants.TAB_ITEMS,
        color: AppColors.SUCCESS
      },
      {
        title: '即将到期',
        value: expiringItems,
        subtitle: '需要关注',
        icon: AppIconConstants.ALERT_EXPIRING,
        color: AppColors.WARNING
      },
      {
        title: '已用完',
        value: usedUpItems,
        subtitle: '需要补货',
        icon: AppIconConstants.REMINDER_RESTOCK,
        color: AppColors.TEXT_TERTIARY
      }
    ];
  }

  private async refreshLocations() {
    this.refreshing = true;
    await this.loadLocations();
    this.refreshing = false;

    promptAction.showToast({
      message: '位置数据已刷新',
      duration: 2000
    });
  }

  private async deleteLocation(location: LocationInfo) {
    // 如果位置中有物品，不允许删除
    if (location.itemCount > 0) {
      promptAction.showToast({
        message: `该位置有${location.itemCount}个物品，无法删除`,
        duration: 3000
      });
      return;
    }

    // 查找后端位置ID
    const backendLocations = locationStore.getLocations();
    const backendLocation = backendLocations.find(loc => loc.name === location.name);

    if (!backendLocation || !backendLocation.id) {
      promptAction.showToast({
        message: '无法删除此位置',
        duration: 2000
      });
      return;
    }

    // 确认删除
    promptAction.showDialog({
      title: '确认删除',
      message: `确定要删除位置"${location.name}"吗？`,
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '删除', color: AppColors.ERROR }
      ]
    }).then(async (result) => {
      if (result.index === 1) {
        try {
          // 调用后端API删除位置
          const success = await locationStore.deleteLocation(String(backendLocation.id!));
          if (success) {
            promptAction.showToast({
              message: '位置删除成功',
              duration: 2000
            });
            // 刷新位置列表
            await this.loadLocations();
          } else {
            promptAction.showToast({
              message: '位置删除失败',
              duration: 2000
            });
          }
        } catch (error) {
          console.error('删除位置失败:', error);
          promptAction.showToast({
            message: '位置删除失败',
            duration: 2000
          });
        }
      }
    });
  }

  private viewLocationItems(locationName: string) {
    // 导航到物品列表页面，并传递位置过滤参数
    router.pushUrl({
      url: 'pages/ItemList',
      params: {
        locationFilter: locationName
      }
    }).catch((error: Error) => {
      console.error('导航到物品列表失败:', error);
      promptAction.showToast({
        message: '页面跳转失败',
        duration: 2000
      });
    });
  }

  // 显示添加位置对话框
  private showAddLocationDialog() {
    promptAction.showDialog({
      title: '添加位置',
      message: '请输入新位置名称',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '添加', color: AppColors.PRIMARY }
      ]
    }).then((result) => {
      if (result.index === 1) {
        // 使用提示框获取输入
        promptAction.showToast({
          message: '请在控制台或日志中查看，此功能需要输入框组件',
          duration: 3000
        });
      }
    });
  }

  // 添加新位置（通过后端API）
  private async addLocationWithName(name: string) {
    // 检查位置是否已存在
    const existingLocation = this.locations.find(loc => loc.name === name);
    if (existingLocation) {
      promptAction.showToast({
        message: '位置已存在',
        duration: 2000
      });
      return;
    }

    try {
      // 调用后端API创建位置
      const newLocation = await locationStore.createLocation(name);
      if (newLocation) {
        promptAction.showToast({
          message: '位置添加成功',
          duration: 2000
        });
        // 刷新位置列表
        await this.loadLocations();
      } else {
        promptAction.showToast({
          message: '位置添加失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('添加位置失败:', error);
      promptAction.showToast({
        message: '位置添加失败',
        duration: 2000
      });
    }
  }

  // 显示编辑位置对话框
  private async showEditLocationDialog(location: LocationInfo) {
    let editableLocationId: string = location.id ? String(location.id) : '';
    if (!editableLocationId || editableLocationId.startsWith('extracted_')) {
      const backendLocation = locationStore.findLocationByName(location.name);
      if (backendLocation && backendLocation.id) {
        editableLocationId = String(backendLocation.id);
      }
    }

    if (!editableLocationId || editableLocationId.startsWith('extracted_')) {
      promptAction.showToast({
        message: '无法编辑此位置',
        duration: 2000
      });
      return;
    }

    router.pushUrl({
      url: 'pages/EditLocation',
      params: {
        locationId: editableLocationId,
        locationName: location.name
      }
    }).catch((error: Error) => {
      console.error('跳转位置编辑页失败:', error);
      promptAction.showToast({
        message: '页面跳转失败',
        duration: 2000
      });
    });
  }

  // 更新位置名称（通过后端API）
  private async updateLocationWithName(locationId: string, newName: string) {
    if (!locationId) return;

    try {
      // 调用后端API更新位置
      const success = await locationStore.updateLocation(locationId, { name: newName });
      if (success) {
        promptAction.showToast({
          message: '位置更新成功',
          duration: 2000
        });
        // 刷新位置列表
        await this.loadLocations();
      } else {
        promptAction.showToast({
          message: '位置更新失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('更新位置失败:', error);
      promptAction.showToast({
        message: '位置更新失败',
        duration: 2000
      });
    }
  }

  // 查看子位置的物品
  private viewSubLocationItems(locationName: string, subLocationName: string) {
    router.pushUrl({
      url: 'pages/ItemList',
      params: {
        locationFilter: locationName,
        subLocationFilter: subLocationName
      }
    }).catch((error: Error) => {
      console.error('导航到物品列表失败:', error);
      promptAction.showToast({
        message: '页面跳转失败',
        duration: 2000
      });
    });
  }

  // 显示添加子位置对话框
  private showAddSubLocationDialog(location: LocationInfo) {
    let editableLocationId: string = location.id ? String(location.id) : '';
    if (!editableLocationId || editableLocationId.startsWith('extracted_')) {
      const backendLocation = locationStore.findLocationByName(location.name);
      if (backendLocation && backendLocation.id) {
        editableLocationId = String(backendLocation.id);
      }
    }

    if (!editableLocationId || editableLocationId.startsWith('extracted_')) {
      promptAction.showToast({
        message: '无法编辑此位置',
        duration: 2000
      });
      return;
    }

    router.pushUrl({
      url: 'pages/EditLocation',
      params: {
        locationId: editableLocationId,
        locationName: location.name,
        mode: 'add-sub-location'
      }
    }).catch((error: Error) => {
      console.error('跳转位置编辑页失败:', error);
      promptAction.showToast({
        message: '页面跳转失败',
        duration: 2000
      });
    });
  }

  // 添加子位置
  private async addSubLocationWithName(location: LocationInfo, name: string) {
    if (!location.id) {
      promptAction.showToast({
        message: '无法添加子位置',
        duration: 2000
      });
      return;
    }

    // 检查子位置是否已存在
    if (location.subLocations) {
      const existing = location.subLocations.find(sl => sl.name === name);
      if (existing) {
        promptAction.showToast({
          message: '子位置已存在',
          duration: 2000
        });
        return;
      }
    }

    try {
      const newSubLocation = await locationStore.createSubLocation(location.id, name);
      if (newSubLocation) {
        promptAction.showToast({
          message: '子位置添加成功',
          duration: 2000
        });
        await this.loadLocations();
      } else {
        promptAction.showToast({
          message: '子位置添加失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('添加子位置失败:', error);
      promptAction.showToast({
        message: '子位置添加失败',
        duration: 2000
      });
    }
  }

  // 显示编辑子位置对话框
  private showEditSubLocationDialog(location: LocationInfo, subLocation: SubLocationInfo) {
    let editableLocationId: string = location.id ? String(location.id) : '';
    if (!editableLocationId || editableLocationId.startsWith('extracted_')) {
      const backendLocation = locationStore.findLocationByName(location.name);
      if (backendLocation && backendLocation.id) {
        editableLocationId = String(backendLocation.id);
      }
    }

    if (!editableLocationId || editableLocationId.startsWith('extracted_')) {
      promptAction.showToast({
        message: '无法编辑此子位置',
        duration: 2000
      });
      return;
    }

    router.pushUrl({
      url: 'pages/EditLocation',
      params: {
        locationId: editableLocationId,
        locationName: location.name,
        mode: 'edit-sub-location',
        subLocationId: String(subLocation.id)
      }
    }).catch((error: Error) => {
      console.error('跳转位置编辑页失败:', error);
      promptAction.showToast({
        message: '页面跳转失败',
        duration: 2000
      });
    });
  }

  // 更新子位置名称
  private async updateSubLocationWithName(location: LocationInfo, subLocation: SubLocationInfo, newName: string) {
    if (!location.id || !subLocation.id) {
      promptAction.showToast({
        message: '无法编辑此子位置',
        duration: 2000
      });
      return;
    }

    try {
      const success = await locationStore.updateSubLocation(subLocation.id, location.id, { name: newName });
      if (success) {
        promptAction.showToast({
          message: '子位置更新成功',
          duration: 2000
        });
        await this.loadLocations();
      } else {
        promptAction.showToast({
          message: '子位置更新失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('更新子位置失败:', error);
      promptAction.showToast({
        message: '子位置更新失败',
        duration: 2000
      });
    }
  }

  // 删除子位置
  private async deleteSubLocation(location: LocationInfo, subLocation: SubLocationInfo) {
    // 如果子位置中有物品，不允许删除
    if (subLocation.itemCount > 0) {
      promptAction.showToast({
        message: `该子位置有${subLocation.itemCount}个物品，无法删除`,
        duration: 3000
      });
      return;
    }

    promptAction.showDialog({
      title: '确认删除',
      message: `确定要删除子位置"${subLocation.name}"吗？`,
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '删除', color: AppColors.ERROR }
      ]
    }).then(async (result) => {
      if (result.index === 1) {
        if (!location.id || !subLocation.id) {
          promptAction.showToast({
            message: '无法删除此子位置',
            duration: 2000
          });
          return;
        }

        try {
          const success = await locationStore.deleteSubLocation(subLocation.id, location.id);
          if (success) {
            promptAction.showToast({
              message: '子位置删除成功',
              duration: 2000
            });
            await this.loadLocations();
          } else {
            promptAction.showToast({
              message: '子位置删除失败',
              duration: 2000
            });
          }
        } catch (error) {
          console.error('删除子位置失败:', error);
          promptAction.showToast({
            message: '子位置删除失败',
            duration: 2000
          });
        }
      }
    });
  }
}

/**
 * 位置项组件
 */
@Component
struct LocationItem {
  @Prop location: LocationInfo;
  @Prop isLast: boolean = false;
  onViewItems: (name: string) => void = () => {};
  onEdit: (location: LocationInfo) => void = () => {};
  onDelete: (location: LocationInfo) => void = () => {};
  onViewSubLocationItems: (locationName: string, subLocationName: string) => void = () => {};
  onAddSubLocation: (location: LocationInfo) => void = () => {};
  onEditSubLocation: (location: LocationInfo, subLocation: SubLocationInfo) => void = () => {};
  onDeleteSubLocation: (location: LocationInfo, subLocation: SubLocationInfo) => void = () => {};
  @State expanded: boolean = false;

  private getLocationSummary(): string {
    const summaryParts: string[] = [`${this.location.itemCount} 个物品`];

    if (this.location.expiringCount > 0) {
      summaryParts.push(`${this.location.expiringCount} 即将过期`);
    }

    if (this.location.usedUpCount > 0) {
      summaryParts.push(`${this.location.usedUpCount} 已用完`);
    }

    return summaryParts.join(' · ');
  }

  private getSubLocationSummary(subLocation: SubLocationInfo): string {
    if (subLocation.itemCount === 0) {
      return '暂无物品';
    }

    const summaryParts: string[] = [`${subLocation.itemCount} 个物品`];

    if (subLocation.expiringCount > 0) {
      summaryParts.push(`${subLocation.expiringCount} 即将过期`);
    }

    if (subLocation.usedUpCount > 0) {
      summaryParts.push(`${subLocation.usedUpCount} 已用完`);
    }

    return summaryParts.join(' · ');
  }

  @Builder
  private StatusTag(label: string, color: string, backgroundColor: string): void {
    Text(label)
      .fontSize(AppFontSize.XS)
      .fontColor(color)
      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
      .backgroundColor(backgroundColor)
      .borderRadius(AppRadius.FULL)
      .margin({ right: AppSpacing.XS, bottom: AppSpacing.XS });
  }

  build() {
    Column() {
      // 主内容区域 - 可点击
      Row() {
        // 左侧图标
        Row() {
          Image(AppIconConstants.getLocationIcon(this.location.name))
            .width(AppIconConstants.ICON_SIZE_SM)
            .height(AppIconConstants.ICON_SIZE_SM)
            .fillColor(AppColors.PRIMARY);
        }
        .width(40)
        .height(40)
        .backgroundColor(AppColors.PRIMARY_BG)
        .borderRadius(AppRadius.MD)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .margin({ right: AppSpacing.MD });

        // 中间内容
        Column() {
          Row() {
            Text(this.location.name)
              .fontSize(AppFontSize.MD)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.TEXT_PRIMARY)
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis });

            // 子位置数量标签
            if (this.location.subLocations && this.location.subLocations.length > 0) {
              Text(` ${this.location.subLocations.length}`)
                .fontSize(AppFontSize.XS)
                .fontColor(AppColors.TEXT_TERTIARY)
                .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                .backgroundColor(AppColors.BG_SECONDARY)
                .borderRadius(AppRadius.FULL)
                .margin({ left: 4 });
            }
          }
          .width('100%');

          Text(this.getLocationSummary())
            .width('100%')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .lineHeight(18)
          .margin({ top: 2 });
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 右侧展开指示器
        Image(AppIconConstants.ICON_ARROW_RIGHT)
          .width(AppIconConstants.ICON_SIZE_XS)
          .height(AppIconConstants.ICON_SIZE_XS)
          .fillColor(AppColors.TEXT_TERTIARY)
          .rotate({ angle: this.expanded ? 90 : 0 })
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          });
      }
      .width('100%')
      .padding({ top: AppSpacing.SM, bottom: AppSpacing.SM })
      .onClick(() => {
        this.expanded = !this.expanded;
      });

      // 展开后的内容区域
      if (this.expanded) {
        Column() {
          Flex({ wrap: FlexWrap.Wrap }) {
            this.StatusTag(`${this.location.itemCount} 个物品`, AppColors.PRIMARY, AppColors.PRIMARY_BG);

            if (this.location.subLocations && this.location.subLocations.length > 0) {
              this.StatusTag(`${this.location.subLocations.length} 个子位置`, AppColors.SUCCESS, AppColors.SUCCESS_BG);
            }

            if (this.location.expiringCount > 0) {
              this.StatusTag(`${this.location.expiringCount} 即将过期`, AppColors.WARNING, AppColors.WARNING_BG);
            }

            if (this.location.usedUpCount > 0) {
              this.StatusTag(`${this.location.usedUpCount} 已用完`, AppColors.ERROR, AppColors.ERROR_BG);
            }

            if (this.location.isDefault) {
              this.StatusTag('默认位置', AppColors.TEXT_SECONDARY, AppColors.BG_PRIMARY);
            }
          }
          .width('100%')
          .margin({ bottom: AppSpacing.SM });

          Column() {
            Text('子位置信息已集中到编辑位置页中，便于统一查看和维护。')
              .width('100%')
              .fontSize(AppFontSize.XS)
              .fontColor(AppColors.TEXT_SECONDARY)
              .lineHeight(18);
          }
          .width('100%')
          .margin({ bottom: AppSpacing.SM });

          Row() {
            Button('查看物品')
              .layoutWeight(1)
              .height(34)
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.BG_PRIMARY)
              .backgroundColor(AppColors.PRIMARY)
              .borderRadius(AppRadius.MD)
              .onClick(() => {
                this.onViewItems(this.location.name);
              });

            Blank()
              .width(AppSpacing.SM);

            Button('编辑位置')
              .layoutWeight(1)
              .height(34)
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_SECONDARY)
              .backgroundColor(AppColors.BG_PRIMARY)
              .borderRadius(AppRadius.MD)
              .border({ width: 1, color: AppColors.BORDER_BASE })
              .onClick(() => {
                this.onEdit(this.location);
              });
          }
          .width('100%')
          .margin({ bottom: AppSpacing.SM });

          Row() {
            Button('管理子位置')
              .layoutWeight(1)
              .height(32)
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.SUCCESS)
              .backgroundColor(AppColors.SUCCESS_BG)
              .borderRadius(AppRadius.MD)
              .onClick(() => {
                this.onEdit(this.location);
              });

            Blank()
              .width(AppSpacing.SM);

            Button(this.location.itemCount > 0 ? '删除' : '删除')
              .layoutWeight(1)
              .height(32)
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.ERROR)
              .backgroundColor(AppColors.BG_PRIMARY)
              .borderRadius(AppRadius.MD)
              .border({ width: 1, color: AppColors.ERROR_BORDER })
              .opacity(this.location.itemCount > 0 ? 0.5 : 1)
              .onClick(() => {
                this.onDelete(this.location);
              });
          }
          .width('100%');
        }
        .width('100%')
        .padding({ top: AppSpacing.SM, bottom: AppSpacing.SM })
        .margin({ top: AppSpacing.SM })
        .border({ width: 1, color: AppColors.BORDER_LIGHT });
      }

      // 分割线
      if (!this.isLast) {
        Divider()
          .color(AppColors.BORDER_LIGHT)
          .margin({ top: AppSpacing.SM, bottom: AppSpacing.SM });
      }
    }
    .width('100%')
    .padding(AppSpacing.SM);
  }

  @Builder
  SubLocationItemBuilder(subLocation: SubLocationInfo, isLast: boolean): void {
    Column() {
      Row() {
        Row() {
          Text(subLocation.name.charAt(0))
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.PRIMARY)
            .fontWeight(AppFontWeight.MEDIUM);
        }
        .width(32)
        .height(32)
        .backgroundColor(AppColors.PRIMARY_BG)
        .borderRadius(AppRadius.MD)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .margin({ right: AppSpacing.SM });

        Column() {
          Row() {
            Text(subLocation.name)
              .fontSize(AppFontSize.SM)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.TEXT_PRIMARY)
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis });

            if (subLocation.itemCount === 0) {
              this.StatusTag('空置', AppColors.TEXT_TERTIARY, AppColors.BG_PRIMARY);
            } else {
              this.StatusTag(`${subLocation.itemCount} 件`, AppColors.PRIMARY, AppColors.PRIMARY_BG);
            }
          }
          .width('100%');

          Text(this.getSubLocationSummary(subLocation))
            .width('100%')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .lineHeight(18)
            .margin({ top: 2 });

          if (subLocation.description) {
            Text(subLocation.description)
              .width('100%')
              .fontSize(AppFontSize.XS)
              .fontColor(AppColors.TEXT_SECONDARY)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .lineHeight(18)
              .margin({ top: AppSpacing.XS });
          }

          if (subLocation.expiringCount > 0 || subLocation.usedUpCount > 0) {
            Flex({ wrap: FlexWrap.Wrap }) {
              if (subLocation.expiringCount > 0) {
                this.StatusTag(`${subLocation.expiringCount} 即将过期`, AppColors.WARNING, AppColors.WARNING + '15');
              }

              if (subLocation.usedUpCount > 0) {
                this.StatusTag(`${subLocation.usedUpCount} 已用完`, AppColors.TEXT_TERTIARY,
                  AppColors.BG_PRIMARY);
              }
            }
            .width('100%')
            .margin({ top: AppSpacing.XS });
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);
      }
      .width('100%')
      .alignItems(VerticalAlign.Top);

      Row() {
        if (subLocation.itemCount > 0) {
          Button('查看')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.PRIMARY)
            .backgroundColor(AppColors.PRIMARY_BG)
            .borderRadius(AppRadius.SM)
            .height(28)
            .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
            .margin({ top: AppSpacing.SM, right: AppSpacing.SM })
            .onClick(() => {
              this.onViewSubLocationItems(this.location.name, subLocation.name);
            });
        }

        Button('编辑')
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.TEXT_SECONDARY)
          .backgroundColor(AppColors.BG_SECONDARY)
          .borderRadius(AppRadius.SM)
          .height(28)
          .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
          .margin({ top: AppSpacing.SM, right: AppSpacing.SM })
          .onClick(() => {
            this.onEditSubLocation(this.location, subLocation);
          });

        if (subLocation.itemCount === 0) {
          Button('删除')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.ERROR)
            .backgroundColor(AppColors.ERROR_BG)
            .borderRadius(AppRadius.SM)
            .height(28)
            .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
            .margin({ top: AppSpacing.SM })
            .onClick(() => {
              this.onDeleteSubLocation(this.location, subLocation);
            });
        }
      }
      .width('100%');
    }
    .width('100%')
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.LG)
    .border({ width: 1, color: AppColors.BORDER_LIGHT });

    if (!isLast) {
      Blank()
        .height(AppSpacing.SM);
    }
  }
}
