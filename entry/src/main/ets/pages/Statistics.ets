/**
 * 统计分析页面
 * 使用统一的AppDesignSystem设计系统
 */

import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { TabBar } from '../components/TabBar';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants } from "../common/AppIconConstants";
import { ItemStatus, Item } from '../models/ItemModel';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { statisticsService, StatisticsData } from '../services/StatisticsService';
import { Context } from '@kit.AbilityKit';

interface StatCardData {
  title: string;
  value: string | number;
  subtitle: string;
  icon: Resource;
  color: string;
}

interface CategoryStatData {
  name: string;
  value: number;
  percentage: number;
  color: string;
  icon: Resource;
}

interface LocationStatData {
  name: string;
  value: number;
  percentage: number;
  color: string;
  icon: Resource;
}

@Entry
@Component
struct Statistics {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State error: string | null = null;
  @State statisticsData: StatisticsData | null = null;
  @State useBackendStats: boolean = false;

  // 统计数据
  @State totalStats: StatCardData[] = [];
  @State categoryStats: CategoryStatData[] = [];
  @State locationStats: LocationStatData[] = [];

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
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

      // 先加载物品数据，用于分类和位置统计
      await itemStore.fetchItems();
      this.items = itemStore.getItems();

      // 然后加载后端统计数据
      await this.loadBackendStatistics();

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

    const totalItems = data.overview.totalItems;
    const expiringItems = data.overview.expiringItems;
    const expiredItems = data.overview.expiredItems;
    const normalItems = data.overview.normalItems;

    this.totalStats = [
      { title: '总物品', value: totalItems, subtitle: '所有分类', icon: AppIconConstants.TAB_ITEMS, color: AppColors.PRIMARY },
      { title: '即将过期', value: expiringItems, subtitle: '需要关注', icon: AppIconConstants.ALERT_EXPIRING, color: AppColors.WARNING },
      { title: '已过期', value: expiredItems, subtitle: '需要处理', icon: AppIconConstants.REMINDER_EXPIRY, color: AppColors.ERROR },
      { title: '正常物品', value: normalItems, subtitle: '状态良好', icon: AppIconConstants.CATEGORY_FOOD, color: AppColors.SUCCESS }
    ];

    this.categoryStats = data.categories.map(category => {
      return {
        name: category.name,
        value: category.count,
        percentage: data.overview.totalItems > 0 ? Math.round((category.count / data.overview.totalItems) * 100) : 0,
        color: this.getCategoryColor(category.name),
        icon: this.getCategoryIcon(category.name)
      } as CategoryStatData;
    });

    this.locationStats = data.locations.map(location => {
      return {
        name: location.name,
        value: location.count,
        percentage: data.overview.totalItems > 0 ? Math.round((location.count / data.overview.totalItems) * 100) : 0,
        color: this.getLocationColor(location.name),
        icon: this.getLocationIcon(location.name)
      } as LocationStatData;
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

    this.totalStats = [
      { title: '总物品', value: total, subtitle: '所有分类', icon: AppIconConstants.TAB_ITEMS, color: AppColors.PRIMARY },
      { title: '即将过期', value: expiringSoon, subtitle: '需要关注', icon: AppIconConstants.ALERT_EXPIRING, color: AppColors.WARNING },
      { title: '已过期', value: expired, subtitle: '需要处理', icon: AppIconConstants.REMINDER_EXPIRY, color: AppColors.ERROR },
      { title: '正常物品', value: normal, subtitle: '状态良好', icon: AppIconConstants.CATEGORY_FOOD, color: AppColors.SUCCESS }
    ];

    const categoryCount: Record<string, number> = {};
    this.items.forEach(item => {
      categoryCount[item.category] = (categoryCount[item.category] || 0) + 1;
    });

    this.categoryStats = Object.entries(categoryCount).map((entry: [string, number]) => {
      const category = entry[0];
      const count = entry[1];
      return {
        name: category,
        value: count,
        percentage: total > 0 ? Math.round((count / total) * 100) : 0,
        color: this.getCategoryColor(category),
        icon: this.getCategoryIcon(category)
      } as CategoryStatData;
    });

    const locationCount: Record<string, number> = {};
    this.items.forEach(item => {
      locationCount[item.location] = (locationCount[item.location] || 0) + 1;
    });

    this.locationStats = Object.entries(locationCount).map((entry: [string, number]) => {
      const location = entry[0];
      const count = entry[1];
      return {
        name: location,
        value: count,
        percentage: total > 0 ? Math.round((count / total) * 100) : 0,
        color: this.getLocationColor(location),
        icon: this.getLocationIcon(location)
      } as LocationStatData;
    });
  }

  private getCategoryColor(categoryName: string): string {
    const colors: Record<string, string> = {
      '食品': AppColors.PRIMARY,
      '药品': AppColors.SUCCESS,
      '化妆品': AppColors.WARNING,
      '清洁用品': AppColors.ERROR,
      '日用品': AppColors.ACCENT,
      '其他': AppColors.TEXT_TERTIARY
    };
    return colors[categoryName] || AppColors.TEXT_TERTIARY;
  }

  private getCategoryIcon(categoryName: string): Resource {
    return AppIconConstants.getCategoryIcon(categoryName);
  }

  private getLocationColor(locationName: string): string {
    const colors: Record<string, string> = {
      '厨房': AppColors.PRIMARY,
      '客厅': AppColors.SUCCESS,
      '主卧': AppColors.WARNING,
      '次卧': AppColors.ACCENT,
      '卫生间': AppColors.ERROR,
      '浴室': AppColors.ERROR,
      '储物室': AppColors.TEXT_TERTIARY
    };
    return colors[locationName] || AppColors.TEXT_TERTIARY;
  }

  private getLocationIcon(locationName: string): Resource {
    return AppIconConstants.getLocationIcon(locationName);
  }

  build() {
    Column() {
      this.PageHeader();

      if (this.loading) {
        this.LoadingView();
      } else if (this.error) {
        this.ErrorView();
      } else {
        this.ContentView();
      }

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
      Text('数据统计')
        .fontSize(AppFontSize.XXL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY);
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

      Text('加载统计数据中...')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.MD });
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  @Builder ErrorView() {
    Column() {
      Text('⚠️')
        .fontSize(AppSpacing.XXL + AppSpacing.XL)
        .margin({ bottom: AppSpacing.MD });

      Text(this.error || '加载失败')
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.SM });

      Button('重新加载')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.BG_PRIMARY)
        .backgroundColor(AppColors.PRIMARY)
        .borderRadius(AppRadius.MD)
        .padding({
          left: AppSpacing.LG,
          right: AppSpacing.LG,
          top: AppSpacing.SM,
          bottom: AppSpacing.SM
        })
        .onClick(() => this.loadItems());
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .padding(AppSpacing.MD);
  }

  @Builder ContentView() {
    Scroll() {
      Column() {
        this.OverviewSection();
        this.CategorySection();
        this.LocationSection();

        Blank()
          .height(100)  // 底部留白，确保内容不被TabBar遮挡
      }
      .width('100%')
      .padding({ left: AppSpacing.LG, right: AppSpacing.LG });
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    .width('100%');
  }

  @Builder OverviewSection() {
    Column() {
      Text('数据概览')
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.MD });

      // 统计卡片网格 - 2列布局
      Row() {
        ForEach(this.totalStats.slice(0, 2), (stat: StatCardData) => {
          this.StatCard(stat);
        }, (stat: StatCardData) => stat.title);
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: AppSpacing.MD });

      Row() {
        ForEach(this.totalStats.slice(2), (stat: StatCardData) => {
          this.StatCard(stat);
        }, (stat: StatCardData) => stat.title);
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .margin({ top: AppSpacing.SM, bottom: AppSpacing.LG });
  }

  @Builder StatCard(stat: StatCardData) {
    Column() {
      Row() {
        Column() {
          Text(stat.title)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ bottom: AppSpacing.XS });

          Text(stat.value.toString())
            .fontSize(AppFontSize.XXL)
            .fontWeight(AppFontWeight.BOLD)
            .fontColor(AppColors.TEXT_PRIMARY);

          Text(stat.subtitle)
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ top: AppSpacing.XS });
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 图标 - 统一背景色
        Row() {
          Image(stat.icon)
            .width(AppIconConstants.ICON_SIZE_MD)
            .height(AppIconConstants.ICON_SIZE_MD)
            .fillColor(AppColors.TEXT_SECONDARY);
        }
        .width(AppSpacing.XL + AppSpacing.MD)
        .height(AppSpacing.XL + AppSpacing.MD)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.LG)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center);
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center);
    }
    .layoutWeight(1)
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XL)
    .border({ width: 1, color: AppColors.BORDER_LIGHT })
    .margin({ right: AppSpacing.SM });
  }

  @Builder CategorySection() {
    if (this.categoryStats.length > 0) {
      Column() {
        Text('分类分布')
          .fontSize(AppFontSize.XL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: AppSpacing.MD });

        Column() {
          ForEach(this.categoryStats, (stat: CategoryStatData, index: number) => {
            Row() {
              Image(stat.icon)
                .width(AppIconConstants.ICON_SIZE_MD)
                .height(AppIconConstants.ICON_SIZE_MD)
                .fillColor(stat.color)
                .margin({ right: AppSpacing.SM });

              Column() {
                Row() {
                  Text(stat.name)
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .layoutWeight(1);

                  Text(`${stat.value} 件`)
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.BOLD)
                    .fontColor(AppColors.TEXT_PRIMARY);
                }
                .width('100%')
                .margin({ bottom: AppSpacing.XS });

                Row() {
                  Row()
                    .width(`${stat.percentage}%`)
                    .height(AppSpacing.XS)
                    .backgroundColor(stat.color)
                    .borderRadius(AppRadius.ROUND);

                  Row()
                    .width(`${100 - stat.percentage}%`)
                    .height(AppSpacing.XS)
                    .backgroundColor(AppColors.BG_TERTIARY)
                    .borderRadius(AppRadius.ROUND);
                }
                .width('100%');
              }
              .layoutWeight(1);

              Text(`${stat.percentage}%`)
                .fontSize(AppFontSize.SM)
                .fontWeight(AppFontWeight.MEDIUM)
                .fontColor(stat.color)
                .margin({ left: AppSpacing.SM });
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .padding(AppSpacing.SM)
            .backgroundColor(AppColors.BG_PRIMARY)
            .borderRadius(AppRadius.MD)
            .margin({ bottom: AppSpacing.SM });
          }, (stat: CategoryStatData, index: number) => `category-${stat.name}-${index}`);
        }
        .width('100%');
      }
      .width('100%')
      .margin({ bottom: AppSpacing.LG });
    }
  }

  @Builder LocationSection() {
    if (this.locationStats.length > 0) {
      Column() {
        Text('位置分布')
          .fontSize(AppFontSize.XL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: AppSpacing.MD });

        Column() {
          ForEach(this.locationStats, (stat: LocationStatData, index: number) => {
            Row() {
              Image(stat.icon)
                .width(AppIconConstants.ICON_SIZE_MD)
                .height(AppIconConstants.ICON_SIZE_MD)
                .fillColor(stat.color)
                .margin({ right: AppSpacing.SM });

              Column() {
                Row() {
                  Text(stat.name)
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.MEDIUM)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .layoutWeight(1);

                  Text(`${stat.value} 件`)
                    .fontSize(AppFontSize.MD)
                    .fontWeight(AppFontWeight.BOLD)
                    .fontColor(AppColors.TEXT_PRIMARY);
                }
                .width('100%')
                .margin({ bottom: AppSpacing.XS });

                Row() {
                  Row()
                    .width(`${stat.percentage}%`)
                    .height(AppSpacing.XS)
                    .backgroundColor(stat.color)
                    .borderRadius(AppRadius.ROUND);

                  Row()
                    .width(`${100 - stat.percentage}%`)
                    .height(AppSpacing.XS)
                    .backgroundColor(AppColors.BG_TERTIARY)
                    .borderRadius(AppRadius.ROUND);
                }
                .width('100%');
              }
              .layoutWeight(1);

              Text(`${stat.percentage}%`)
                .fontSize(AppFontSize.SM)
                .fontWeight(AppFontWeight.MEDIUM)
                .fontColor(stat.color)
                .margin({ left: AppSpacing.SM });
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .padding(AppSpacing.SM)
            .backgroundColor(AppColors.BG_PRIMARY)
            .borderRadius(AppRadius.MD)
            .margin({ bottom: AppSpacing.SM });
          }, (stat: LocationStatData, index: number) => `location-${stat.name}-${index}`);
        }
        .width('100%');
      }
      .width('100%')
      .margin({ bottom: AppSpacing.LG });
    }
  }
}
