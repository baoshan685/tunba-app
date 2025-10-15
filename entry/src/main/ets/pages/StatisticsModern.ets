/**
 * 现代化统计页面
 * 采用Material Design 3设计规范
 */

import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { TabBar } from '../components/TabBar';
import { ModernStatsCard, ModernStatsGrid, StatData, ModernChartCard } from '../components/ModernStatsCard';
import { ModernColors, ModernTypography, ModernSpacing, ModernRadius, ModernShadows } from '../common/ModernDesignSystem';
import { StyleConstants } from '../common/StyleConstants';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "../components/CompatibleIcon";
import { Icon } from '../components/IconComponents';
import { ItemStatus, Item } from '../models/ItemModel';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { statisticsService, StatisticsData } from '../services/StatisticsService';
import { Context } from '@kit.AbilityKit';
import { Log } from '../utils/Logger';

interface CategoryStat {
  name: string;
  value: number;
  percentage: number;
  color: string;
}

interface TimeRangeOption {
  label: string;
  value: string;
}

@Entry
@Component
struct StatisticsModern {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State timeRange: string = 'month';
  @State error: string | null = null;
  @State statisticsData: StatisticsData | null = null;
  @State useBackendStats: boolean = false;

  // 统计数据
  @State totalStats: StatData[] = [];
  @State categoryStats: CategoryStat[] = [];
  @State trendData: any[] = [];

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  private timeRangeOptions: TimeRangeOption[] = [
    { label: '本周', value: 'week' },
    { label: '本月', value: 'month' },
    { label: '本年', value: 'year' }
  ];

  aboutToAppear() {
    Log.info('StatisticsModern页面', '页面开始初始化...');

    this.initializeServices();
    navigationManager.setCurrentPageContext('pages/StatisticsModern');
    navigationManager.updateCurrentIndexFromRoute();

    this.initializeAndLoadData();
  }

  private async initializeAndLoadData() {
    try {
      const isAuthenticated = await this.checkAuthentication();
      if (isAuthenticated) {
        await new Promise<void>(resolve => setTimeout(resolve, 100));
        this.loadItems();
      }
    } catch (error) {
      console.error('StatisticsModern页面初始化失败:', error);
      this.error = '页面初始化失败，请重试';
    }
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = createAuthStore(this.storageService);
  }

  private async checkAuthentication() {
    if (!this.authStore) {
      router.replaceUrl({ url: 'pages/Login' });
      return false;
    }

    try {
      await this.authStore.restoreSession();
      const isAuthenticated = this.authStore.isAuthenticated();
      if (!isAuthenticated) {
        router.replaceUrl({ url: 'pages/Login' });
        return false;
      }

      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
      }

      return true;
    } catch (error) {
      console.error('认证检查失败:', error);
      router.replaceUrl({ url: 'pages/Login' });
      return false;
    }
  }

  private async loadItems() {
    try {
      this.loading = true;
      this.error = null;

      // 尝试加载后端统计数据
      await this.loadBackendStatistics();

      // 如果后端数据加载失败，使用本地数据
      if (!this.useBackendStats) {
        await itemStore.loadItems();
        this.items = itemStore.items || [];
      }

      this.calculateStatistics();
    } catch (error) {
      console.error('加载统计数据失败:', error);
      this.error = '加载统计数据失败，请重试';
    } finally {
      this.loading = false;
    }
  }

  private async loadBackendStatistics() {
    try {
      if (statisticsService) {
        this.statisticsData = await statisticsService.getStatistics(this.timeRange);
        if (this.statisticsData) {
          this.useBackendStats = true;
          console.log('使用后端统计数据');
        }
      }
    } catch (error) {
      console.error('加载后端统计数据失败:', error);
      this.useBackendStats = false;
    }
  }

  private calculateStatistics() {
    if (this.useBackendStats && this.statisticsData) {
      this.calculateFromBackendData();
    } else {
      this.calculateFromLocalData();
    }
  }

  private calculateFromBackendData() {
    const data = this.statisticsData!;

    // 基础统计
    this.totalStats = [
      {
        title: '总物品',
        value: data.totalItems,
        subtitle: '所有分类',
        icon: ModernIconConstants.ICON_HOME,
        color: ModernColors.PRIMARY,
        trend: {
          value: data.trends?.itemsGrowth || 0,
          isPositive: (data.trends?.itemsGrowth || 0) >= 0
        }
      },
      {
        title: '即将过期',
        value: data.expiringSoon,
        subtitle: '需要关注',
        icon: IconConstants.ICON_WARNING,
        color: ModernColors.WARNING,
        trend: {
          value: data.trends?.expiringTrend || 0,
          isPositive: (data.trends?.expiringTrend || 0) <= 0
        }
      },
      {
        title: '已过期',
        value: data.expired,
        subtitle: '需要处理',
        icon: IconConstants.ICON_WARNING,
        color: ModernColors.ERROR,
        trend: {
          value: data.trends?.expiredTrend || 0,
          isPositive: (data.trends?.expiredTrend || 0) <= 0
        }
      },
      {
        title: '低库存',
        value: data.lowStock,
        subtitle: '需要补充',
        icon: IconConstants.ICON_ARROW_DOWN,
        color: ModernColors.INFO,
        trend: {
          value: data.trends?.lowStockTrend || 0,
          isPositive: (data.trends?.lowStockTrend || 0) <= 0
        }
      }
    ];

    // 分类统计
    this.categoryStats = Object.entries(data.categories).map(([category, count]) => ({
      name: category,
      value: count,
      percentage: data.totalItems > 0 ? Math.round((count / data.totalItems) * 100) : 0,
      color: ModernComponentStyles.getCategoryColor(category)
    }));
  }

  private calculateFromLocalData() {
    const total = this.items.length;
    const expiringSoon = this.items.filter(item => item.status === 'expiring_soon').length;
    const expired = this.items.filter(item => item.status === 'expired').length;
    const lowStock = this.items.filter(item => {
      const qty = typeof item.quantity === 'string' ? parseFloat(item.quantity) : item.quantity;
      return qty <= 10 && item.status !== 'used_up';
    }).length;

    // 基础统计
    this.totalStats = [
      {
        title: '总物品',
        value: total,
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
        value: expiringSoon,
        subtitle: '需要关注',
        icon: IconConstants.ICON_WARNING,
        color: ModernColors.WARNING,
        trend: {
          value: expiringSoon > 0 ? -expiringSoon : 0,
          isPositive: expiringSoon === 0
        }
      },
      {
        title: '已过期',
        value: expired,
        subtitle: '需要处理',
        icon: IconConstants.ICON_WARNING,
        color: ModernColors.ERROR,
        trend: {
          value: expired > 0 ? -expired : 0,
          isPositive: expired === 0
        }
      },
      {
        title: '低库存',
        value: lowStock,
        subtitle: '需要补充',
        icon: IconConstants.ICON_ARROW_DOWN,
        color: ModernColors.INFO,
        trend: {
          value: lowStock > 0 ? -lowStock : 0,
          isPositive: lowStock === 0
        }
      }
    ];

    // 分类统计
    const categoryCount: Record<string, number> = {};
    this.items.forEach(item => {
      categoryCount[item.category] = (categoryCount[item.category] || 0) + 1;
    });

    this.categoryStats = Object.entries(categoryCount).map(([category, count]) => ({
      name: category,
      value: count,
      percentage: total > 0 ? Math.round((count / total) * 100) : 0,
      color: ModernComponentStyles.getCategoryColor(category)
    }));
  }

  private changeTimeRange(range: string) {
    this.timeRange = range;
    this.loadItems();
  }

  build() {
    Column() {
      // 页面头部
      this.ModernPageHeader();

      // 内容区域
      if (this.loading) {
        this.LoadingView();
      } else if (this.error) {
        this.ErrorView();
      } else {
        this.ContentView();
      }

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ModernColors.BACKGROUND_ALT);
  }

  @Builder ModernPageHeader() {
    Column() {
      Text('数据统计')
        .fontSize(ModernTypography.HEADLINE_LARGE)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .margin({ bottom: ModernSpacing.SM });

      Text('了解你的物品使用情况')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT)
        .margin({ bottom: ModernSpacing.MD });

      // 时间范围选择器
      Row() {
        ForEach(this.timeRangeOptions, (option: TimeRangeOption) => {
          Button(option.label)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(this.timeRange === option.value ? ModernColors.ON_PRIMARY : ModernColors.ON_SURFACE_VARIANT)
            .backgroundColor(this.timeRange === option.value ? ModernColors.PRIMARY : ModernColors.SURFACE_CONTAINER)
            .borderRadius(ModernRadius.FULL)
            .padding({
              horizontal: ModernSpacing.MD,
              vertical: ModernSpacing.SM
            })
            .margin({ right: ModernSpacing.XS })
            .onClick(() => this.changeTimeRange(option.value));
        });
      }
      .width('100%');
    }
    .width('100%')
    .padding({
      horizontal: ModernSpacing.MD,
      vertical: ModernSpacing.LG
    })
    .backgroundColor(ModernColors.SURFACE)
    .shadow(ModernShadows.LIGHT);
  }

  @Builder LoadingView() {
    Column() {
      Text('加载统计数据中...')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT);
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  @Builder ErrorView() {
    Column() {
      CompatibleIcon({ name: IconConstants.ICON_WARNING, size: 'extra-large',
        color: ModernColors.ERROR
      })
      .margin({ bottom: ModernSpacing.MD });

      Text(this.error || '加载失败')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .margin({ bottom: ModernSpacing.SM });

      ModernButton({
        label: '重新加载',
        type: 'primary',
        onClick: () => this.loadItems()
      });
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .padding(ModernSpacing.MD);
  }

  @Builder ContentView() {
    Scroll() {
      Column() {
        // 总览统计
        this.OverviewSection();

        // 分类统计
        this.CategorySection();

        // 趋势图表
        this.TrendSection();

        // 详细列表
        this.DetailsSection();

        // 底部间距
        Blank()
          .height(80)
      }
      .width('100%')
      .padding({ horizontal: ModernSpacing.MD });
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off);
  }

  @Builder OverviewSection() {
    Column() {
      Text('数据概览')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      ModernStatsGrid({
        stats: this.totalStats,
        columns: 2,
        compact: false
      });
    }
    .width('100%')
    .margin({ bottom: ModernSpacing.LG });
  }

  @Builder CategorySection() {
    if (this.categoryStats.length > 0) {
      Column() {
        Text('分类分布')
          .fontSize(ModernTypography.TITLE_MEDIUM)
          .fontWeight(ModernTypography.WEIGHT_BOLD)
          .fontColor(ModernColors.ON_SURFACE)
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: ModernSpacing.MD });

        Column() {
          ForEach(this.categoryStats, (stat: CategoryStat) => {
            Row() {
              Column() {
                Row() {
                  Text(stat.name)
                    .fontSize(ModernTypography.BODY_MEDIUM)
                    .fontWeight(ModernTypography.WEIGHT_MEDIUM)
                    .fontColor(ModernColors.ON_SURFACE)
                    .layoutWeight(1);

                  Text(`${stat.value} 件`)
                    .fontSize(ModernTypography.BODY_MEDIUM)
                    .fontWeight(ModernTypography.WEIGHT_BOLD)
                    .fontColor(ModernColors.ON_SURFACE);
                }
                .width('100%')
                .margin({ bottom: ModernSpacing.XS });

                // 进度条
                Row() {
                  Row()
                    .width(`${stat.percentage}%`)
                    .height(6)
                    .backgroundColor(stat.color)
                    .borderRadius(ModernRadius.FULL);

                  Row()
                    .width(`${100 - stat.percentage}%`)
                    .height(6)
                    .backgroundColor(ModColors.SURFACE_CONTAINER)
                    .borderRadius(ModernRadius.FULL);
                }
                .width('100%');
              }
              .layoutWeight(1);

              Text(`${stat.percentage}%`)
                .fontSize(ModernTypography.LABEL_MEDIUM)
                .fontWeight(ModernTypography.WEIGHT_MEDIUM)
                .fontColor(stat.color)
                .margin({ left: ModernSpacing.SM });
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .padding(ModernSpacing.SM)
            .backgroundColor(ModernColors.SURFACE)
            .borderRadius(ModernRadius.MD)
            .margin({ bottom: ModernSpacing.SM });
          });
        }
        .width('100%');
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.LG });
    }
  }

  @Builder TrendSection() {
    ModernChartCard({
      title: '使用趋势',
      subtitle: '最近30天的物品使用情况',
      height: 200
    });
  }

  @Builder DetailsSection() {
    Column() {
      Text('详细信息')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      Column() {
        Text('更多详细信息功能正在开发中...')
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE_VARIANT)
          .textAlign(TextAlign.Center);
      }
      .width('100%')
      .padding(ModernSpacing.LG)
      .backgroundColor(ModernColors.SURFACE)
      .borderRadius(ModernRadius.MD);
    }
    .width('100%');
  }
}