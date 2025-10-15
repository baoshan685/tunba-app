/**
 * 精简版现代化主页
 * 减少复杂度，优化包大小
 */

import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { TabBar } from '../components/TabBar';
import { Item, ItemStatus } from '../models/ItemModel';
import { StyleConstants } from '../common/StyleConstants';
import { IconConstants } from '../common/IconConstants';
import { Icon } from '../components/IconComponents';
import { eventBus } from '../common/EventBus';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { formatRelativeTime } from '../utils/DateUtils';

@Entry
@Component
struct IndexLite {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State todayReminders: Item[] = [];
  @State isAuthenticated: boolean = false;

  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.checkAuthentication().then((isAuthenticated) => {
      if (isAuthenticated) {
        this.loadItems();
        this.loadTodayReminders();
      }
    });

    eventBus.on('refreshHome', this.handleRefresh);
    this.initializeNavigation();

    try {
      const params = router.getParams();
      if (params && (params as Record<string, Object>)['refreshData']) {
        this.loadItems();
        this.loadTodayReminders();
      }
    } catch (error) {
      console.error('获取路由参数失败:', error);
    }
  }

  aboutToDisappear() {
    eventBus.off('refreshHome', this.handleRefresh);
  }

  private initializeNavigation() {
    navigationManager.setCurrentPageContext('pages/IndexLite');
    navigationManager.updateCurrentIndexFromRoute();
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

  private async loadItems() {
    try {
      this.loading = true;
      await itemStore.loadItems();
      this.items = itemStore.items || [];
    } catch (error) {
      console.error('加载物品失败:', error);
    } finally {
      this.loading = false;
    }
  }

  private async loadTodayReminders() {
    try {
      const today = new Date();
      const tomorrow = new Date(today);
      tomorrow.setDate(tomorrow.getDate() + 7);

      this.todayReminders = this.items.filter(item => {
        if (item.expiryDate) {
          const expiryDate = new Date(item.expiryDate);
          if (expiryDate <= tomorrow && item.status !== 'expired') {
            return true;
          }
        }

        const quantity = typeof item.quantity === 'string' ? parseFloat(item.quantity) : item.quantity;
        if (quantity <= 10 && item.status !== 'used_up') {
          return true;
        }

        return false;
      }).slice(0, 3);
    } catch (error) {
      console.error('加载今日提醒失败:', error);
    }
  }

  private handleRefresh = (): void => {
    console.log('收到刷新事件，重新加载数据');
    this.loadItems();
    this.loadTodayReminders();
  };

  private navigateToAddItem() {
    router.pushUrl({
      url: 'pages/AddItem'
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  private navigateToItemList() {
    router.pushUrl({
      url: 'pages/ItemList'
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  build() {
    Column() {
      // 页面头部
      this.ModernHeader();

      // 主内容
      Scroll() {
        Column() {
          // 统计概览
          this.StatsOverview();

          // 今日提醒
          this.TodayRemindersSection();

          // 快速操作
          this.QuickActions();

          Blank()
            .height(80)
        }
        .width('100%')
        .padding({ horizontal: 24, vertical: 16 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off);

      // Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8fafc');
  }

  @Builder ModernHeader() {
    Row() {
      Column() {
        Text('家庭物品管家')
          .fontSize(24)
          .fontWeight(700)
          .fontColor('#0f172b')
          .margin({ bottom: 4 });

        Text('智能管理，轻松生活')
          .fontSize(14)
          .fontColor('#64748b');
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Button() {
        Text('👤')
          .fontSize(16);
      }
      .width(40)
      .height(40)
      .backgroundColor('#4f46e5')
      .borderRadius(20)
      .shadow({
        radius: 4,
        color: 'rgba(0, 0, 0, 0.1)',
        offsetX: 0,
        offsetY: 2
      })
      .onClick(() => {
        router.pushUrl({
          url: 'pages/Profile'
        }).catch((error: Error) => {
          console.error('导航失败:', error);
        });
      });
    }
    .width('100%')
    .padding({ horizontal: 24, vertical: 20 })
    .backgroundColor('#ffffff')
    .shadow({
      radius: 4,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetX: 0,
      offsetY: 1
    });
  }

  @Builder StatsOverview() {
    Column() {
      Text('数据概览')
        .fontSize(18)
        .fontWeight(600)
        .fontColor('#0f172b')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 16 });

      Row() {
        // 总物品数
        Column() {
          Text(this.items.length.toString())
            .fontSize(28)
            .fontWeight(700)
            .fontColor('#4f46e5')
            .margin({ bottom: 4 });

          Text('总物品')
            .fontSize(12)
            .fontColor('#64748b');
        }
        .layoutWeight(1)
        .height(60)
        .backgroundColor('#eef2ff')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .margin({ right: 8 });

        // 即将过期
        Column() {
          const expiringCount = this.items.filter(item => item.status === 'expiring_soon').length;
          Text(expiringCount.toString())
            .fontSize(28)
            .fontWeight(700)
            .fontColor('#f59e0b')
            .margin({ bottom: 4 });

          Text('即将过期')
            .fontSize(12)
            .fontColor('#64748b');
        }
        .layoutWeight(1)
        .height(60)
        .backgroundColor('#fffbeb')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .margin({ left: 8 });
      }
      .width('100%');
    }
    .width('100%')
    .margin({ bottom: 24 });
  }

  @Builder TodayRemindersSection() {
    if (this.todayReminders.length > 0) {
      Column() {
        Row() {
          Text('今日提醒')
            .fontSize(18)
            .fontWeight(600)
            .fontColor('#0f172b')
            .layoutWeight(1);

          Text('查看全部')
            .fontSize(12)
            .fontColor('#4f46e5')
            .onClick(() => this.navigateToItemList());
        }
        .width('100%')
        .margin({ bottom: 16 });

        Column() {
          ForEach(this.todayReminders, (item: Item) => {
            this.SimpleItemCard(item);
          });
        }
        .width('100%');
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 4,
        color: 'rgba(0, 0, 0, 0.05)',
        offsetX: 0,
        offsetY: 1
      })
      .margin({ bottom: 24 });
    }
  }

  @Builder SimpleItemCard(item: Item) {
    Row() {
      Text('📦')
        .fontSize(20)
        .margin({ right: 12 });

      Column() {
        Text(item.name)
          .fontSize(14)
          .fontWeight(600)
          .fontColor('#0f172b')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Text(`${item.location} · ${item.quantity}${item.unit}`)
          .fontSize(12)
          .fontColor('#64748b')
          .margin({ top: 2 });

        if (item.expiryDate) {
          Text(formatRelativeTime(new Date(item.expiryDate)))
            .fontSize(10)
            .fontColor(item.status === 'expiring_soon' ? '#f59e0b' : '#64748b')
            .margin({ top: 2 });
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Text(this.getStatusText(item.status))
        .fontSize(10)
        .fontWeight(500)
        .fontColor(this.getStatusColor(item.status))
        .padding({ horizontal: 8, vertical: 4 })
        .backgroundColor(this.getStatusColor(item.status) + '20')
        .borderRadius(12);
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#f8fafc')
    .borderRadius(8)
    .margin({ bottom: 8 })
    .onClick(() => {
      router.pushUrl({
        url: 'pages/ItemDetail',
        params: { itemId: item.id }
      }).catch((error: Error) => {
        console.error('导航失败:', error);
      });
    });
  }

  @Builder QuickActions() {
    Column() {
      Text('快速操作')
        .fontSize(18)
        .fontWeight(600)
        .fontColor('#0f172b')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 16 });

      Row() {
        Button() {
          Column() {
            Text('➕')
              .fontSize(24)
              .margin({ bottom: 4 });

            Text('添加物品')
              .fontSize(12)
              .fontColor('#ffffff');
          }
        }
        .width('100%')
        .height(80)
        .backgroundColor('#4f46e5')
        .borderRadius(12)
        .shadow({
          radius: 4,
          color: 'rgba(79, 70, 229, 0.3)',
          offsetX: 0,
          offsetY: 2
        })
        .onClick(() => this.navigateToAddItem());
      }
      .width('100%');
    }
    .width('100%');
  }

  private getStatusText(status: string): string {
    const statusMap = {
      'normal': '正常',
      'expiring_soon': '即将过期',
      'expired': '已过期',
      'low': '低库存',
      'used_up': '已用完'
    };
    return statusMap[status] || '未知';
  }

  private getStatusColor(status: string): string {
    const colorMap = {
      'normal': '#10b981',
      'expiring_soon': '#f59e0b',
      'expired': '#ef4444',
      'low': '#f59e0b',
      'used_up': '#6b7280'
    };
    return colorMap[status] || '#6b7280';
  }
}