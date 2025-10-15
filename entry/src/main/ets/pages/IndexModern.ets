/**
 * 现代化主页面
 * 采用Material Design 3设计规范
 */

import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { TabBar } from '../components/TabBar';
import {
  DesignTokens,
  ModernButton,
  ModernCard,
  StatsCard,
  ButtonVariant,
  ButtonSize,
  CardVariant
} from '../design-system/index';
import { ModernItemCard } from '../components/ModernItemCard';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "../components/CompatibleIcon";
import { Icon, StatusIcon } from '../components/IconComponents';
import { Item, ItemStatus } from '../models/ItemModel';
import { eventBus } from '../common/EventBus';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import promptAction from '@ohos.prompt';
import { formatRelativeTime } from '../utils/DateUtils';

@Entry
@Component
struct IndexModern {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State todayReminders: Item[] = [];
  @State isAuthenticated: boolean = false;
  @State statsData: StatData[] = [];

  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;

  aboutToAppear() {
    // 初始化服务和状态检查
    this.initializeServices();

    // 检查登录状态
    this.checkAuthentication().then((isAuthenticated) => {
      if (isAuthenticated) {
        this.loadItems();
        this.loadTodayReminders();
        this.calculateStats();
      }
    });

    // 监听首页刷新事件
    eventBus.on('refreshHome', this.handleRefresh);

    // 初始化导航状态
    this.initializeNavigation();

    // 检查是否需要刷新数据
    try {
      const params = router.getParams();
      if (params && (params as Record<string, Object>)['refreshData']) {
        console.log('检测到刷新参数，重新加载数据');
        this.loadItems();
        this.loadTodayReminders();
        this.calculateStats();
      }
    } catch (error) {
      console.error('获取路由参数失败:', error);
    }
  }

  aboutToDisappear() {
    eventBus.off('refreshHome', this.handleRefresh);
  }

  private initializeNavigation() {
    navigationManager.setCurrentPageContext('pages/IndexModern');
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
      this.calculateStats();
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

      // 筛选即将过期和低库存的物品
      this.todayReminders = this.items.filter(item => {
        // 即将过期（7天内）
        if (item.expiryDate) {
          const expiryDate = new Date(item.expiryDate);
          if (expiryDate <= tomorrow && item.status !== 'expired') {
            return true;
          }
        }

        // 低库存警告
        const quantity = typeof item.quantity === 'string' ? parseFloat(item.quantity) : item.quantity;
        if (quantity <= 10 && item.status !== 'used_up') {
          return true;
        }

        return false;
      }).slice(0, 3); // 只显示前3个提醒
    } catch (error) {
      console.error('加载今日提醒失败:', error);
    }
  }

  private calculateStats() {
    const totalItems = this.items.length;
    const expiringSoonItems = this.items.filter(item => item.status === 'expiring_soon').length;
    const expiredItems = this.items.filter(item => item.status === 'expired').length;
    const lowStockItems = this.items.filter(item => {
      const quantity = typeof item.quantity === 'string' ? parseFloat(item.quantity) : item.quantity;
      return quantity <= 10 && item.status !== 'used_up';
    }).length;

    // 计算最近一周的添加趋势
    const oneWeekAgo = new Date();
    oneWeekAgo.setDate(oneWeekAgo.getDate() - 7);
    const newItemsThisWeek = this.items.filter(item =>
      new Date(item.createdAt) >= oneWeekAgo
    ).length;

    this.statsData = [
      {
        title: '总物品',
        value: totalItems,
        subtitle: '所有分类',
        icon: ModernIconConstants.ICON_HOME,
        color: ModernColors.PRIMARY,
        trend: {
          value: 5,
          isPositive: true
        }
      },
      {
        title: '即将过期',
        value: expiringSoonItems,
        subtitle: '需要关注',
        icon: IconConstants.ICON_WARNING,
        color: ModernColors.WARNING,
        trend: {
          value: expiringSoonItems > 0 ? -expiringSoonItems : 0,
          isPositive: expiringSoonItems === 0
        }
      },
      {
        title: '低库存',
        value: lowStockItems,
        subtitle: '需要补充',
        icon: IconConstants.ICON_ARROW_DOWN,
        color: ModernColors.INFO,
        trend: {
          value: lowStockItems > 0 ? -lowStockItems : 0,
          isPositive: lowStockItems === 0
        }
      },
      {
        title: '本周新增',
        value: newItemsThisWeek,
        subtitle: '最近7天',
        icon: ModernIconConstants.ICON_ADD,
        color: ModernColors.SUCCESS,
        trend: {
          value: 12,
          isPositive: true
        }
      }
    ];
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
      // 主要内容区域
      Column() {
        // 现代化页面头部
        this.ModernPageHeader();

        // 滚动内容
        Scroll() {
          Column() {
            // 现代化统计概览
            this.ModernStatsOverview();

            // 今日提醒卡片
            this.ModernTodayReminders();

            // 快速操作区域
            this.ModernQuickActions();

            // 最近添加的物品
            this.RecentItems();

            // 底部间距
            Blank()
              .height(80)
          }
          .width('100%')
          .padding({ horizontal: ModernSpacing.MD })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off);
      }
      .layoutWeight(1)
      .backgroundColor(ModernColors.BACKGROUND_ALT);

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  @Builder ModernPageHeader() {
    ModernCard({
      variant: CardVariant.Filled,
      clickable: false,
      fullWidth: true
    }) {
      Row() {
        Column() {
          Text('家庭物品管家')
            .fontSize(DesignTokens.Typography.fontSize['4xl'])
            .fontWeight(DesignTokens.Typography.fontWeight.bold)
            .fontColor(DesignTokens.Colors.text.primary)
            .margin({ bottom: DesignTokens.Spacing.semantic.xs });

          Text('智能管理，轻松生活')
            .fontSize(DesignTokens.Typography.fontSize.base)
            .fontWeight(DesignTokens.Typography.fontWeight.medium)
            .fontColor(DesignTokens.Colors.text.secondary);
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 用户头像按钮
        this.buildUserAvatar()
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
    }
    .margin({
      left: DesignTokens.Spacing.semantic.md,
      right: DesignTokens.Spacing.semantic.md,
      top: DesignTokens.Spacing.semantic.md,
      bottom: DesignTokens.Spacing.semantic.lg
    })
  }

  @Builder
  private buildUserAvatar() {
    Column() {
      CompatibleIcon({ name: IconConstants.ICON_USER, size: 20,
        color: DesignTokens.Colors.text.onPrimary
      })
    }
    .width(44)
    .height(44)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor({
      colors: [
        { color: DesignTokens.Colors.brand.primary[400], offset: 0 },
        { color: DesignTokens.Colors.brand.secondary[500], offset: 1 }
      ]
    })
    .borderRadius(22)
    .shadow(DesignTokens.Common.shadow.md)
    .onClick(() => {
      router.pushUrl({
        url: 'pages/Profile'
      }).catch((error: Error) => {
        console.error('导航失败:', error);
      });
    })
  }

  @Builder ModernStatsOverview() {
    Column() {
      Text('数据概览')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      ModernStatsGrid({
        stats: this.statsData,
        columns: 2,
        compact: true
      });
    }
    .width('100%')
    .margin({ bottom: ModernSpacing.LG });
  }

  @Builder ModernTodayReminders() {
    if (this.todayReminders.length > 0) {
      Column() {
        Row() {
          Text('今日提醒')
            .fontSize(ModernTypography.TITLE_MEDIUM)
            .fontWeight(ModernTypography.WEIGHT_BOLD)
            .fontColor(ModernColors.ON_SURFACE)
            .layoutWeight(1);

          Text('查看全部')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.PRIMARY)
            .onClick(() => this.navigateToItemList());
        }
        .width('100%')
        .margin({ bottom: ModernSpacing.MD });

        Column() {
          ForEach(this.todayReminders, (item: Item) => {
            ModernItemCard({
              item: item,
              compact: true,
              onTap: () => {
                router.pushUrl({
                  url: 'pages/ItemDetail',
                  params: { itemId: item.id }
                }).catch((error: Error) => {
                  console.error('导航失败:', error);
                });
              }
            });
          });
        }
        .width('100%');
      }
      .width('100%')
      .padding(ModernSpacing.MD)
      .backgroundColor(ModernColors.SURFACE)
      .borderRadius(ModernRadius.MD)
      .shadow(ModernShadows.LIGHT)
      .margin({ bottom: ModernSpacing.LG });
    }
  }

  @Builder ModernQuickActions() {
    Column() {
      Text('快速操作')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      Row() {
        // 添加物品按钮
        Column() {
          Button() {
            Column() {
              CompatibleIcon({ name: ModernIconConstants.ICON_ADD, size: 24,
                color: ModernColors.ON_PRIMARY
              })
              .margin({ bottom: ModernSpacing.XS });

              Text('添加物品')
                .fontSize(ModernTypography.BODY_SMALL)
                .fontColor(ModernColors.ON_PRIMARY);
            }
          }
          .width('100%')
          .height(80)
          .backgroundColor(ModernColors.PRIMARY)
          .borderRadius(ModernRadius.MD)
          .shadow(ModernShadows.MEDIUM)
          .onClick(() => this.navigateToAddItem());
        }
        .layoutWeight(1)
        .margin({ right: ModernSpacing.SM });

        // 扫码按钮
        Column() {
          Button() {
            Column() {
              CompatibleIcon({ name: IconConstants.ICON_SCAN, size: 24,
                color: ModernColors.ON_PRIMARY
              })
              .margin({ bottom: ModernSpacing.XS });

              Text('扫码识别')
                .fontSize(ModernTypography.BODY_SMALL)
                .fontColor(ModernColors.ON_PRIMARY);
            }
          }
          .width('100%')
          .height(80)
          .backgroundColor(ModernColors.SECONDARY)
          .borderRadius(ModernRadius.MD)
          .shadow(ModernShadows.MEDIUM)
          .onClick(() => {
            console.log('扫码功能待实现');
          });
        }
        .layoutWeight(1)
        .margin({ left: ModernSpacing.SM });
      }
      .width('100%');
    }
    .width('100%')
    .margin({ bottom: ModernSpacing.LG });
  }

  @Builder RecentItems() {
    if (this.items.length > 0) {
      Column() {
        Row() {
          Text('最近添加')
            .fontSize(ModernTypography.TITLE_MEDIUM)
            .fontWeight(ModernTypography.WEIGHT_BOLD)
            .fontColor(ModernColors.ON_SURFACE)
            .layoutWeight(1);

          Text('查看全部')
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.PRIMARY)
            .onClick(() => this.navigateToItemList());
        }
        .width('100%')
        .margin({ bottom: ModernSpacing.MD });

        Column() {
          ForEach(this.items.slice(0, 3), (item: Item) => {
            ModernItemCard({
              item: item,
              compact: true,
              onTap: () => {
                router.pushUrl({
                  url: 'pages/ItemDetail',
                  params: { itemId: item.id }
                }).catch((error: Error) => {
                  console.error('导航失败:', error);
                });
              }
            });
          });
        }
        .width('100%');
      }
      .width('100%');
    }
  }
}