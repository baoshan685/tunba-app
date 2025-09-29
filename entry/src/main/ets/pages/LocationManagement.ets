import router from '@ohos.router';
import { TabBar } from '../components/TabBar';
import { StyleConstants } from '../common/StyleConstants';
import { StatusIcon, Icon } from '../components/IconComponents';
import { IconConstants } from '../common/IconConstants';
import { navigationManager } from '../common/NavigationManager';
import { COMMON_LOCATIONS } from '../utils/Constants';
import { createAuthStore, AuthStore, getGlobalAuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { itemStore } from '../store/ItemStore';
import { Item } from '../models/ItemModel';
import { Context } from '@kit.AbilityKit';
import promptAction from '@ohos.prompt';

interface LocationInfo {
  name: string;
  itemCount: number;
  expiringCount: number;
  usedUpCount: number;
}

@Entry
@Component
struct LocationManagement {
  @State private locations: LocationInfo[] = [];
  @State private loading: boolean = false;
  @State private refreshing: boolean = false;
  @State private showAddDialog: boolean = false;
  @State private newLocationName: string = '';
  @State private editingLocation: string | null = null;
  @State private editLocationName: string = '';
  @State private showEditDialog: boolean = false;

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.checkAuthentication();
    this.loadLocations();
    
    navigationManager.setCurrentPageContext('pages/LocationManagement');
    navigationManager.updateCurrentIndexFromRoute();
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Image(IconConstants.ICON_BACK)
          .width(24)
          .height(24)
          .onClick(() => {
            router.back();
          });

        Text('位置管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(StyleConstants.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center);

        Image(IconConstants.ICON_ADD)
          .width(24)
          .height(24)
          .onClick(() => {
            this.showAddLocationDialog();
          });
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF');

      // 主要内容区域
      if (this.loading) {
        Column() {
          Text('⏳')
            .fontSize(48)
            .fontColor(StyleConstants.PRIMARY_COLOR)
            .margin({ bottom: 16 });

          Text('加载中...')
            .fontSize(16)
            .fontColor(StyleConstants.TEXT_SECONDARY);
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(StyleConstants.BACKGROUND_SECONDARY);
      } else {
        Scroll() {
          Column() {
            // 位置统计卡片
            this.LocationStatsCard();

            // 位置列表
            this.LocationList();
          }
          .width('100%')
          .padding(16);
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .backgroundColor(StyleConstants.BACKGROUND_SECONDARY);
      }

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  @Builder LocationStatsCard() {
    Column() {
      Text('位置统计')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(StyleConstants.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 12 });

      Row() {
        this.StatItem('总位置', this.locations.length.toString(), '个');
        this.StatItem('总物品', this.getTotalItems().toString(), '个');
        this.StatItem('即将到期', this.getExpiringItems().toString(), '个');
        this.StatItem('已用完', this.getUsedUpItems().toString(), '个');
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 16 });
  }

  @Builder StatItem(title: string, value: string, unit: string) {
    Column() {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#3B82F6')
        .margin({ bottom: 4 });

      Text(title)
        .fontSize(12)
        .fontColor('#6B7280')
        .margin({ bottom: 2 });

      Text(unit)
        .fontSize(10)
        .fontColor('#9CA3AF');
    }
    .width('22%')
    .alignItems(HorizontalAlign.Center);
  }

  @Builder LocationList() {
    Column() {
      Row() {
        Text('存储位置')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(StyleConstants.TEXT_PRIMARY)
          .layoutWeight(1);

        Text('管理')
          .fontSize(12)
          .fontColor('#6B7280');
      }
      .width('100%')
      .margin({ bottom: 12 });

      if (this.locations.length === 0) {
        Column() {
          Icon({
            icon: IconConstants.ICON_SEARCH,
            iconSize: 'xlarge',
            color: StyleConstants.PRIMARY_COLOR
          })
            .margin({ bottom: 16 });

          Text('暂无位置信息')
            .fontSize(16)
            .fontColor(StyleConstants.TEXT_SECONDARY)
            .margin({ bottom: 8 });

          Text('点击右上角 + 添加位置')
            .fontSize(14)
            .fontColor('#9CA3AF');
        }
        .width('100%')
        .padding(40)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .alignItems(HorizontalAlign.Center);
      } else {
        Column() {
          ForEach(this.locations, (location: LocationInfo) => {
            this.LocationItem(location);
          });
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12);
  }

  @Builder LocationItem(location: LocationInfo) {
    Column() {
      Row() {
        Column() {
          Icon({
            icon: IconConstants.ICON_SEARCH,
            iconSize: 'large',
            color: StyleConstants.PRIMARY_COLOR
          })
            .margin({ bottom: 4 });

          Text(location.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(StyleConstants.TEXT_PRIMARY);
        }
        .width('60%')
        .alignItems(HorizontalAlign.Start);

        Column() {
          Row() {
            Column() {
              Text(location.itemCount.toString())
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#3B82F6');

              Text('总物品')
                .fontSize(10)
                .fontColor('#6B7280');
            }
            .alignItems(HorizontalAlign.Center)
            .margin({ right: 16 });

            Column() {
              Text(location.expiringCount.toString())
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#F59E0B');

              Text('即将到期')
                .fontSize(10)
                .fontColor('#6B7280');
            }
            .alignItems(HorizontalAlign.Center)
            .margin({ right: 16 });

            Column() {
              Text(location.usedUpCount.toString())
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#6B7280');

              Text('已用完')
                .fontSize(10)
                .fontColor('#9CA3AF');
            }
            .alignItems(HorizontalAlign.Center);
          }
          .width('40%')
          .justifyContent(FlexAlign.SpaceAround);
        }
        .width('40%')
        .alignItems(HorizontalAlign.End);
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 });

      // 分割线
      Divider()
        .color('#F3F4F6')
        .margin({ top: 8, bottom: 8 });

      // 操作按钮
      Row() {
        Text('查看物品')
          .fontSize(14)
          .fontColor('#3B82F6')
          .onClick(() => {
            this.viewLocationItems(location.name);
          });

        Blank();

        Text('编辑')
          .fontSize(14)
          .fontColor('#F59E0B')
          .onClick(() => {
            this.showEditLocationDialog(location);
          });

        Blank();

        Text('删除')
          .fontSize(14)
          .fontColor('#EF4444')
          .onClick(() => {
            this.deleteLocation(location);
          });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 });
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = getGlobalAuthStore();
    if (!this.authStore) {
      this.authStore = createAuthStore(this.storageService);
    }
  }

  private async checkAuthentication() {
    if (!this.authStore) {
      router.replaceUrl({ url: 'pages/Login' });
      return;
    }

    try {
      await this.authStore.restoreSession();
      if (!this.authStore.isAuthenticated()) {
        router.replaceUrl({ url: 'pages/Login' });
        return;
      }

      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
      }
    } catch (error) {
      console.error('认证检查失败:', error);
      router.replaceUrl({ url: 'pages/Login' });
    }
  }

  private async loadLocations() {
    console.log('LocationManagement: 开始加载位置数据...');
    this.loading = true;

    try {
      // 先加载物品数据
      await itemStore.fetchItems();
      const items = itemStore.getItems();
      
      // 统计位置信息
      this.calculateLocationStats(items);
      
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

  private calculateLocationStats(items: Item[]) {
    const locationMap = new Map<string, LocationInfo>();

    // 初始化常见位置
    COMMON_LOCATIONS.forEach(location => {
      locationMap.set(location, {
        name: location,
        itemCount: 0,
        expiringCount: 0,
        usedUpCount: 0
      });
    });

    // 统计物品数据
    items.forEach(item => {
      if (item.location) {
        if (!locationMap.has(item.location)) {
          locationMap.set(item.location, {
            name: item.location,
            itemCount: 0,
            expiringCount: 0,
            usedUpCount: 0
          });
        }

        const locationInfo = locationMap.get(item.location)!;
        locationInfo.itemCount++;

        if (item.status === 'expiring' || item.status === 'expiring_soon') {
          locationInfo.expiringCount++;
        } else if (item.status === 'used_up') {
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

  private getTotalItems(): number {
    return this.locations.reduce((total, location) => total + location.itemCount, 0);
  }

  private getExpiringItems(): number {
    return this.locations.reduce((total, location) => total + location.expiringCount, 0);
  }

  private getUsedUpItems(): number {
    return this.locations.reduce((total, location) => total + location.usedUpCount, 0);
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

  private addLocation() {
    if (!this.newLocationName.trim()) {
      promptAction.showToast({
        message: '请输入位置名称',
        duration: 2000
      });
      return;
    }

    // 检查位置是否已存在
    const existingLocation = this.locations.find(loc => loc.name === this.newLocationName.trim());
    if (existingLocation) {
      promptAction.showToast({
        message: '位置已存在',
        duration: 2000
      });
      return;
    }

    // 添加新位置
    this.locations.push({
      name: this.newLocationName.trim(),
      itemCount: 0,
      expiringCount: 0,
      usedUpCount: 0
    });

    // 重新排序
    this.locations.sort((a, b) => b.itemCount - a.itemCount);

    // 关闭对话框
    this.showAddDialog = false;
    this.newLocationName = '';

    promptAction.showToast({
      message: '位置添加成功',
      duration: 2000
    });
  }

  private editLocation(location: LocationInfo) {
    this.editingLocation = location.name;
    this.editLocationName = location.name;
    this.showEditDialog = true;
  }

  private updateLocation() {
    if (!this.editLocationName.trim()) {
      promptAction.showToast({
        message: '请输入位置名称',
        duration: 2000
      });
      return;
    }

    // 检查位置是否已存在（排除当前编辑的位置）
    const existingLocation = this.locations.find(loc => 
      loc.name === this.editLocationName.trim() && loc.name !== this.editingLocation
    );
    if (existingLocation) {
      promptAction.showToast({
        message: '位置名称已存在',
        duration: 2000
      });
      return;
    }

    // 更新位置信息
    const locationIndex = this.locations.findIndex(loc => loc.name === this.editingLocation);
    if (locationIndex !== -1) {
      this.locations[locationIndex].name = this.editLocationName.trim();
      
      // 重新排序
      this.locations.sort((a, b) => b.itemCount - a.itemCount);

      // 关闭对话框
      this.showEditDialog = false;
      this.editingLocation = null;
      this.editLocationName = '';

      promptAction.showToast({
        message: '位置更新成功',
        duration: 2000
      });
    }
  }

  private deleteLocation(location: LocationInfo) {
    // 如果位置中有物品，不允许删除
    if (location.itemCount > 0) {
      promptAction.showToast({
        message: `该位置有${location.itemCount}个物品，无法删除`,
        duration: 3000
      });
      return;
    }

    // 确认删除
    promptAction.showDialog({
      title: '确认删除',
      message: `确定要删除位置"${location.name}"吗？`,
      buttons: [
        { text: '取消', color: '#666666' },
        { text: '删除', color: '#FF4444' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        // 执行删除
        const locationIndex = this.locations.findIndex(loc => loc.name === location.name);
        if (locationIndex !== -1) {
          this.locations.splice(locationIndex, 1);

          promptAction.showToast({
            message: '位置删除成功',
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
      message: '确定要添加一个新位置吗？',
      buttons: [
        { text: '取消', color: '#666666' },
        { text: '确定', color: '#3B82F6' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        this.addLocationWithName('新位置_' + Date.now().toString().slice(-4));
      }
    });
  }

  // 显示编辑位置对话框
  private showEditLocationDialog(location: LocationInfo) {
    promptAction.showDialog({
      title: '编辑位置',
      message: `当前位置: ${location.name}`,
      buttons: [
        { text: '取消', color: '#666666' },
        { text: '重命名', color: '#F59E0B' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        this.updateLocationWithName(`${location.name}_修改`);
      }
    });
  }

  private addLocationWithName(name: string) {
    // 检查位置是否已存在
    const existingLocation = this.locations.find(loc => loc.name === name);
    if (existingLocation) {
      promptAction.showToast({
        message: '位置已存在',
        duration: 2000
      });
      return;
    }

    // 添加新位置
    this.locations.push({
      name: name,
      itemCount: 0,
      expiringCount: 0,
      usedUpCount: 0
    });

    // 重新排序
    this.locations.sort((a, b) => b.itemCount - a.itemCount);

    promptAction.showToast({
      message: '位置添加成功',
      duration: 2000
    });
  }

  private updateLocationWithName(name: string) {
    if (!this.editingLocation) return;
    
    // 检查位置是否已存在（排除当前编辑的位置）
    const existingLocation = this.locations.find(loc => 
      loc.name === name && loc.name !== this.editingLocation
    );
    if (existingLocation) {
      promptAction.showToast({
        message: '位置名称已存在',
        duration: 2000
      });
      return;
    }

    // 更新位置信息
    const locationIndex = this.locations.findIndex(loc => loc.name === this.editingLocation);
    if (locationIndex !== -1) {
      this.locations[locationIndex].name = name;
      
      // 重新排序
      this.locations.sort((a, b) => b.itemCount - a.itemCount);

      promptAction.showToast({
        message: '位置更新成功',
        duration: 2000
      });
    }
  }
}
