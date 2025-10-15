/**
 * 现代化统计页面
 * 采用Material Design 3设计规范
 */

import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { TabBar } from '../components/TabBar';
import { ModernStatsCard, ModernStatsGrid, StatData, ModernChartCard, Trend } from '../components/ModernStatsCard';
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

class SimpleTrend {
  value: number;
  isPositive: boolean;

  constructor(value: number, isPositive: boolean) {
    this.value = value;
    this.isPositive = isPositive;
  }
}

class SimpleStatData {
  title: string;
  value: string | number;
  subtitle?: string;
  trend?: SimpleTrend;
  icon?: string;
  color?: string;

  constructor() {
    this.title = '';
    this.value = 0;
  }
}

class CategoryStat {
  name: string;
  value: number;
  percentage: number;
  color: string;

  constructor(name: string, value: number, percentage: number, color: string) {
    this.name = name;
    this.value = value;
    this.percentage = percentage;
    this.color = color;
  }
}

interface TimeRangeOption {
  label: string;
  value: string;
}

@Entry
@Component
struct Statistics {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State timeRange: string = 'month';
  @State error: string | null = null;
  @State statisticsData: StatisticsData | null = null;
  @State useBackendStats: boolean = false;

  // 统计数据
  @State totalStats: SimpleStatData[] = [];
  @State categoryStats: CategoryStat[] = [];
  @State trendData: SimpleTrend[] = [];

  // 转换函数：将SimpleStatData转换为StatData以兼容ModernStatsCard组件
  private convertToStatData(simpleData: SimpleStatData): StatData {
    const trend = simpleData.trend ? new Trend(simpleData.trend.value, simpleData.trend.isPositive) : undefined;
    return new StatData(
      simpleData.title,
      simpleData.value,
      simpleData.subtitle,
      trend,
      simpleData.icon,
      simpleData.color
    );
  }

  // 获取用于UI显示的StatData数组
  private getDisplayStats(): StatData[] {
    return this.totalStats.map(simpleData => this.convertToStatData(simpleData));
  }

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  private timeRangeOptions: TimeRangeOption[] = [
    { label: '本周', value: 'week' },
    { label: '本月', value: 'month' },
    { label: '本年', value: 'year' }
  ];

  aboutToAppear() {
    Log.info('Statistics页面', '页面开始初始化...');

    this.initializeServices();
    navigationManager.setCurrentPageContext('pages/Statistics');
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
      console.error('Statistics页面初始化失败:', error);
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
        await itemStore.fetchItems();
        this.items = itemStore.getItems();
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
      if (statisticsService && this.authStore) {
        const token = this.authStore.getToken();
        if (token) {
          this.statisticsData = await statisticsService.getStatistics(token);
          if (this.statisticsData) {
            this.useBackendStats = true;
            console.log('使用后端统计数据');
          }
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

    // 基础统计 - 预先计算所有参数
    const totalItems = data.overview.totalItems;
    const expiringItems = data.overview.expiringItems;
    const expiredItems = data.overview.expiredItems;
    const normalItems = data.overview.normalItems;

    // 统计数据1
    const stat1Title = '总物品';
    const stat1Value = totalItems;
    const stat1Subtitle = '所有分类';
    const stat1Icon: string = '📋';    // 总物品使用列表图标
    const stat1Color = ModernColors.PRIMARY;
    const stat1TrendValue = 5;
    const stat1TrendPositive = true;

    const backendStat1 = this.createStatData(
      stat1Title,
      stat1Value,
      stat1Subtitle,
      stat1Icon,
      stat1Color,
      stat1TrendValue,
      stat1TrendPositive
    );

    // 统计数据2
    const stat2Title = '即将过期';
    const stat2Value = expiringItems;
    const stat2Subtitle = '需要关注';
    const stat2Icon: string = '⚠️';  // 即将过期使用通知图标
    const stat2Color = ModernColors.WARNING;
    let stat2TrendValue = 0;
    let stat2TrendPositive = false;
    if (expiringItems > 0) {
      stat2TrendValue = -expiringItems;
    }
    if (expiringItems === 0) {
      stat2TrendPositive = true;
    }

    const backendStat2 = this.createStatData(
      stat2Title,
      stat2Value,
      stat2Subtitle,
      stat2Icon,
      stat2Color,
      stat2TrendValue,
      stat2TrendPositive
    );

    // 统计数据3
    const stat3Title = '已过期';
    const stat3Value = expiredItems;
    const stat3Subtitle = '需要处理';
    const stat3Icon: string = '❌';  // 已过期使用清除图标
    const stat3Color = ModernColors.DANGER;
    let stat3TrendValue = 0;
    let stat3TrendPositive = false;
    if (expiredItems > 0) {
      stat3TrendValue = -expiredItems;
    }
    if (expiredItems === 0) {
      stat3TrendPositive = true;
    }

    const backendStat3 = this.createStatData(
      stat3Title,
      stat3Value,
      stat3Subtitle,
      stat3Icon,
      stat3Color,
      stat3TrendValue,
      stat3TrendPositive
    );

    // 统计数据4
    const stat4Title = '正常物品';
    const stat4Value = normalItems;
    const stat4Subtitle = '状态良好';
    const stat4Icon: string = '✅';
    const stat4Color = ModernColors.SUCCESS;
    let stat4TrendValue = 0;
    if (normalItems > 0) {
      stat4TrendValue = normalItems;
    }

    const backendStat4 = this.createStatData(
      stat4Title,
      stat4Value,
      stat4Subtitle,
      stat4Icon,
      stat4Color,
      stat4TrendValue,
      true
    );

    this.totalStats = [backendStat1, backendStat2, backendStat3, backendStat4];

    // 分类统计
    this.categoryStats = data.categories.map(category => {
      return new CategoryStat(
        category.name,
        category.count,
        data.overview.totalItems > 0 ? Math.round((category.count / data.overview.totalItems) * 100) : 0,
        this.getCategoryColor(category.name)
      );
    });
  }

  private calculateFromLocalData() {
    const total = this.items.length;
    const normal = this.items.filter(item =>
      item.status === ItemStatus.NORMAL || item.status === 'normal'
    ).length;
    const expiringSoon = this.items.filter(item =>
      item.status === ItemStatus.EXPIRING_SOON ||
      item.status === 'expiring_soon' ||
      item.status === ItemStatus.EXPIRING ||
      item.status === 'expiring'
    ).length;
    const expired = this.items.filter(item =>
      item.status === ItemStatus.EXPIRED || item.status === 'expired'
    ).length;

    // 预先计算所有参数以避免结构化类型错误
    const stat1Title = '总物品';
    const stat1Value = total;
    const stat1Subtitle = '所有分类';
    const stat1Icon: string = '📋';    // 总物品使用列表图标
    const stat1Color = ModernColors.PRIMARY;
    const stat1TrendValue = 5;
    const stat1TrendPositive = true;

    const stat1 = this.createStatData(
      stat1Title,
      stat1Value,
      stat1Subtitle,
      stat1Icon,
      stat1Color,
      stat1TrendValue,
      stat1TrendPositive
    );

    const stat2Title = '即将过期';
    const stat2Value = expiringSoon;
    const stat2Subtitle = '需要关注';
    const stat2Icon: string = '⚠️';  // 即将过期使用通知图标
    const stat2Color = ModernColors.WARNING;
    let stat2TrendValue = 0;
    let stat2TrendPositive = false;
    if (expiringSoon > 0) {
      stat2TrendValue = -expiringSoon;
    }
    if (expiringSoon === 0) {
      stat2TrendPositive = true;
    }

    const stat2 = this.createStatData(
      stat2Title,
      stat2Value,
      stat2Subtitle,
      stat2Icon,
      stat2Color,
      stat2TrendValue,
      stat2TrendPositive
    );

    const stat3Title = '已过期';
    const stat3Value = expired;
    const stat3Subtitle = '需要处理';
    const stat3Icon: string = '❌';  // 已过期使用清除图标
    const stat3Color = ModernColors.DANGER;
    let stat3TrendValue = 0;
    let stat3TrendPositive = false;
    if (expired > 0) {
      stat3TrendValue = -expired;
    }
    if (expired === 0) {
      stat3TrendPositive = true;
    }

    const stat3 = this.createStatData(
      stat3Title,
      stat3Value,
      stat3Subtitle,
      stat3Icon,
      stat3Color,
      stat3TrendValue,
      stat3TrendPositive
    );

    const stat4Title = '正常物品';
    const stat4Value = normal;
    const stat4Subtitle = '状态良好';
    const stat4Icon: string = '✅';
    const stat4Color = ModernColors.SUCCESS;
    let stat4TrendValue = 0;
    if (normal > 0) {
      stat4TrendValue = normal;
    }

    const stat4 = this.createStatData(
      stat4Title,
      stat4Value,
      stat4Subtitle,
      stat4Icon,
      stat4Color,
      stat4TrendValue,
      true
    );

    this.totalStats = [stat1, stat2, stat3, stat4];

    // 分类统计
    const categoryCount: Record<string, number> = {};
    this.items.forEach(item => {
      categoryCount[item.category] = (categoryCount[item.category] || 0) + 1;
    });

    this.categoryStats = Object.entries(categoryCount).map((entry: [string, number]) => {
      const category = entry[0];
      const count = entry[1];
      return new CategoryStat(
        category,
        count,
        total > 0 ? Math.round((count / total) * 100) : 0,
        this.getCategoryColor(category)
      );
    });
  }

  // 创建Trend对象的辅助函数
  private createTrend(value: number, isPositive: boolean): SimpleTrend {
    return new SimpleTrend(value, isPositive);
  }

  // 创建StatData对象的辅助函数
  private createStatData(
    title: string,
    value: number | string,
    subtitle: string,
    icon: string,
    color: string,
    trendValue: number,
    trendIsPositive: boolean
  ): SimpleStatData {
    // 创建一个新的SimpleStatData实例并逐个赋值
    const result = new SimpleStatData();
    result.title = title;
    result.value = value;
    result.subtitle = subtitle;
    result.icon = icon;
    result.color = color;
    result.trend = this.createTrend(trendValue, trendIsPositive);
    return result;
  }

  private getCategoryColor(categoryName: string): string {
    const colors: Record<string, string> = {
      '食品': '#3B82F6',
      '药品': '#10B981',
      '化妆品': '#F59E0B',
      '清洁用品': '#EF4444',
      '其他': '#6B7280'
    };
    return colors[categoryName] || '#6B7280';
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
              left: ModernSpacing.MD,
              right: ModernSpacing.MD,
              top: ModernSpacing.SM,
              bottom: ModernSpacing.SM
            })
            .margin({ right: ModernSpacing.XS })
            .onClick(() => this.changeTimeRange(option.value));
        });
      }
      .width('100%');
    }
    .width('100%')
    .padding({
      left: ModernSpacing.MD,
      right: ModernSpacing.MD,
      top: ModernSpacing.LG,
      bottom: ModernSpacing.LG
    })
    .backgroundColor(ModernColors.SURFACE)
    .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.1)', offsetX: 0, offsetY: 2 });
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
      Text('❌')
        .fontSize(48)
        .fontColor(ModernColors.DANGER)
        .margin({ bottom: ModernSpacing.MD });

      Text(this.error || '加载失败')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .margin({ bottom: ModernSpacing.SM });

      Button('重新加载')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_PRIMARY)
        .backgroundColor(ModernColors.PRIMARY)
        .borderRadius(ModernRadius.MD)
        .padding({
          left: ModernSpacing.LG,
          right: ModernSpacing.LG,
          top: ModernSpacing.SM,
          bottom: ModernSpacing.SM
        })
        .onClick(() => this.loadItems());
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
      .padding({ left: ModernSpacing.MD, right: ModernSpacing.MD });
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
        stats: this.getDisplayStats(),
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
                    .backgroundColor(ModernColors.SURFACE_CONTAINER)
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
    Column() {
      Text('月度趋势')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      // 简化的趋势图表
      Column() {
        Row() {
          ForEach(['1月', '2月', '3月', '4月'], (month: string) => {
            Column() {
              Text('45')
                .fontSize(ModernTypography.BODY_SMALL)
                .fontColor(ModernColors.ON_SURFACE_VARIANT)
                .margin({ bottom: ModernSpacing.XS });

              Row()
                .width(20)
                .height(80)
                .backgroundColor(ModernColors.PRIMARY)
                .borderRadius(ModernRadius.SM);
            }
            .layoutWeight(1);
          });
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround);

        Text('月度物品添加趋势')
          .fontSize(ModernTypography.BODY_SMALL)
          .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
          .margin({ top: ModernSpacing.SM });
      }
      .width('100%')
      .padding(ModernSpacing.MD)
      .backgroundColor(ModernColors.SURFACE)
      .borderRadius(ModernRadius.MD);
    }
    .width('100%')
    .margin({ bottom: ModernSpacing.LG });
  }

  @Builder DetailsSection() {
    Column() {
      Text('使用洞察')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      Column() {
        // 洞察卡片1
        Column() {
          Row() {
            Text('📈')
              .fontSize(20)
              .fontColor(ModernColors.SUCCESS);

            Column() {
              Text('最快消耗')
                .fontSize(ModernTypography.BODY_MEDIUM)
                .fontWeight(ModernTypography.WEIGHT_BOLD)
                .fontColor(ModernColors.ON_SURFACE);

              Text('食品类物品消耗速度最快')
                .fontSize(ModernTypography.BODY_SMALL)
                .fontColor(ModernColors.ON_SURFACE_VARIANT)
                .margin({ top: 2 });
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: ModernSpacing.SM });
          }
          .width('100%')
          .padding(ModernSpacing.MD)
          .backgroundColor(ModernColors.SUCCESS_BG)
          .borderRadius(ModernRadius.MD)
          .margin({ bottom: ModernSpacing.SM });
        }

        // 洞察卡片2
        Column() {
          Row() {
            Text('📉')
              .fontSize(20)
              .fontColor(ModernColors.WARNING);

            Column() {
              Text('即将过期')
                .fontSize(ModernTypography.BODY_MEDIUM)
                .fontWeight(ModernTypography.WEIGHT_BOLD)
                .fontColor(ModernColors.ON_SURFACE);

              Text('5件物品将在7天内过期')
                .fontSize(ModernTypography.BODY_SMALL)
                .fontColor(ModernColors.ON_SURFACE_VARIANT)
                .margin({ top: 2 });
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: ModernSpacing.SM });
          }
          .width('100%')
          .padding(ModernSpacing.MD)
          .backgroundColor(ModernColors.WARNING_BG)
          .borderRadius(ModernRadius.MD)
          .margin({ bottom: ModernSpacing.SM });
        }

        // 洞察卡片3
        Column() {
          Row() {
            Text('📊')
              .fontSize(20)
              .fontColor(ModernColors.INFO);

            Column() {
              Text('库存建议')
                .fontSize(ModernTypography.BODY_MEDIUM)
                .fontWeight(ModernTypography.WEIGHT_BOLD)
                .fontColor(ModernColors.ON_SURFACE);

              Text('3类物品需要补充库存')
                .fontSize(ModernTypography.BODY_SMALL)
                .fontColor(ModernColors.ON_SURFACE_VARIANT)
                .margin({ top: 2 });
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: ModernSpacing.SM });
          }
          .width('100%')
          .padding(ModernSpacing.MD)
          .backgroundColor(ModernColors.INFO_BG)
          .borderRadius(ModernRadius.MD);
        }
      }
      .width('100%');
    }
    .width('100%');
  }
}