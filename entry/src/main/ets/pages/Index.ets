import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { AppIconConstants } from '../common/AppIconConstants';
import { AppColors, AppSpacing, AppRadius, AppFontSize, AppFontWeight, AppShadow, CardStyle } from '../common/AppDesignSystem';
import { TabBar } from '../components/TabBar';
import { Item, ItemStatus } from '../models/ItemModel';
import { eventBus } from '../common/EventBus';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';

@Entry
@Component
struct Index {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State isAuthenticated: boolean = false;

  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.checkAuthentication().then((isAuthenticated) => {
      if (isAuthenticated) {
        this.loadItems();
      }
    });
    eventBus.on('refreshHome', this.handleRefresh);
    navigationManager.setCurrentPageContext('pages/Index');
    navigationManager.updateCurrentIndexFromRoute();
  }

  aboutToDisappear() {
    eventBus.off('refreshHome', this.handleRefresh);
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = createAuthStore(this.storageService);
  }

  private async checkAuthentication() {
    if (!this.authStore) {
      this.navigateToLogin();
      return false;
    }

    try {
      await this.authStore.restoreSession();
      this.isAuthenticated = this.authStore.isAuthenticated();

      if (!this.isAuthenticated) {
        this.navigateToLogin();
        return false;
      }

      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
      }

      return true;
    } catch (error) {
      console.error('认证检查失败:', error);
      this.navigateToLogin();
      return false;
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
        this.PageHeader();

        Scroll() {
          Column() {
            this.StatsOverview();
            this.TodayReminders();
            this.QuickActions();
            Blank().height(80)
          }
          .width('100%')
          .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .layoutWeight(1)
      .backgroundColor(AppColors.BG_SECONDARY);

      TabBar();
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder PageHeader() {
    Row() {
      Column() {
        Text('我的家')
          .fontSize(AppFontSize.XXL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ bottom: 4 });

        Text('智能管理你的物品')
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_SECONDARY);
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 用户头像按钮
      Button() {
        Image(AppIconConstants.ICON_AVATAR)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
      }
      .width(44)
      .height(44)
      .backgroundColor(AppColors.PRIMARY)
      .borderRadius(AppRadius.ROUND)
      .shadow(AppShadow.MD)
      .onClick(() => {
        router.pushUrl({ url: 'pages/Profile' }).catch((error: Error) => {
          console.error('导航失败:', error);
        });
      });
    }
    .width('100%')
    .height(70)
    .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: AppSpacing.LG, bottom: AppSpacing.MD })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder StatsOverview() {
    Row() {
      this.StatsCard('157', '总物品', AppColors.PRIMARY, AppIconConstants.TAB_ITEMS);
      this.StatsCard('3', '即将过期', AppColors.WARNING, AppIconConstants.ALERT_EXPIRING);
      this.StatsCard('2', '库存不足', AppColors.ERROR, AppIconConstants.ALERT_LOW_STOCK);
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .margin({ bottom: AppSpacing.LG });
  }

  @Builder StatsCard(count: string, label: string, color: string, icon: Resource) {
    Column() {
      Row() {
        Image(icon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor(color)
          .margin({ right: 8 });

        Text(count)
          .fontSize(AppFontSize.XXXL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(color);
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 4 });

      Text(label)
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY);
    }
    .layoutWeight(1)
    .height(80)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XL)
    .justifyContent(FlexAlign.Center)
    .shadow(AppShadow.SM);
  }

  @Builder TodayReminders() {
    Column() {
      Row() {
        Text('今日提醒')
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.SEMIBOLD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1);

        Button('查看全部')
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.PRIMARY)
          .backgroundColor('transparent')
          .height(32)
          .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
          .onClick(() => {
            router.pushUrl({ url: 'pages/ItemList' }).catch((error: Error) => {
              console.error('导航失败:', error);
            });
          });
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      Column() {
        this.ReminderCard('牛奶即将过期', '明天到期，请尽快食用', AppColors.WARNING_BG, AppColors.WARNING);
        this.ReminderCard('洗发水库存不足', '仅剩1瓶，建议补货', AppColors.ERROR_BG, AppColors.ERROR);
      }
      .width('100%');
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.SM)
    .margin({ bottom: AppSpacing.LG });
  }

  @Builder ReminderCard(title: string, subtitle: string, bgColor: string, textColor: string) {
    Row() {
      Image(AppIconConstants.ALERT_EXPIRING)
        .width(40)
        .height(40)
        .objectFit(ImageFit.Contain)
        .margin({ right: AppSpacing.MD });

      Column() {
        Text(title)
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ bottom: 2 });

        Text(subtitle)
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY);
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Button('已处理')
        .fontSize(AppFontSize.SM)
        .fontColor(textColor)
        .backgroundColor(bgColor)
        .borderRadius(AppRadius.SM)
        .height(32)
        .padding({ left: AppSpacing.MD, right: AppSpacing.MD });
    }
    .width('100%')
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_SECONDARY)
    .borderRadius(AppRadius.LG)
    .margin({ bottom: AppSpacing.SM });
  }

  @Builder QuickActions() {
    Column() {
      Text('快速操作')
        .fontSize(AppFontSize.LG)
        .fontWeight(AppFontWeight.SEMIBOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: AppSpacing.MD });

      Row() {
        this.ActionCard('拍照添加', AppIconConstants.QUICK_CAMERA, () => {
          router.pushUrl({ url: 'pages/AddItem', params: { mode: 'camera' } });
        });
        this.ActionCard('订单录入', AppIconConstants.QUICK_ORDER, () => {
          router.pushUrl({ url: 'pages/AddItem', params: { mode: 'order' } });
        });
        this.ActionCard('搜索物品', AppIconConstants.QUICK_SEARCH, () => {
          router.pushUrl({ url: 'pages/ItemList' });
        });
        this.ActionCard('位置管理', AppIconConstants.QUICK_LOCATION, () => {
          router.pushUrl({ url: 'pages/LocationManagement' });
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.SM);
  }

  @Builder ActionCard(title: string, icon: Resource, onClick: () => void) {
    Column() {
      Image(icon)
        .width(32)
        .height(32)
        .objectFit(ImageFit.Contain)
        .margin({ bottom: 8 });

      Text(title)
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY);
    }
    .width(70)
    .height(80)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(AppColors.BG_SECONDARY)
    .borderRadius(AppRadius.LG)
    .onClick(onClick);
  }

  private async loadItems() {
    this.loading = true;
    try {
      const token = this.authStore?.getToken();
      if (token) {
        itemStore.setAuthToken(token);
      }
      await itemStore.fetchItems();
      this.items = itemStore.getFilteredItems();
    } catch (error) {
      console.error('加载物品失败:', error);
      this.items = [];
    } finally {
      this.loading = false;
    }
  }

  private handleRefresh() {
    this.loadItems();
  }
}
