import router from '@ohos.router';
import { statisticsService } from '../services/StatisticsService';
import { itemStore } from '../store/ItemStore';
import { StatsCard } from '../components/StatsCard';
import { Icon } from '../components/IconComponents';
import { ItemStatus, Item } from '../models/ItemModel';
import { TabBar } from '../components/TabBar';
import { StyleConstants } from '../common/StyleConstants';
import { IconConstants } from '../common/IconConstants';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { Log } from '../utils/Logger';
import { eventBus, AppEvents } from '../utils/EventBus';
import { StatisticsData } from '../services/StatisticsService';

interface StatItem {
  name: string;
  count: number;
  percentage: number;
  color: string;
}

@Entry
@Component
struct StatisticsOptimized {
  @State statisticsData: StatisticsData | null = null;
  @State loading: boolean = false;
  @State error: string | null = null;
  @State timeRange: string = 'month'; // week, month, year
  @State useOptimizedAPI: boolean = true; // 是否使用优化的统计API

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    Log.info('StatisticsOptimized页面', '页面开始初始化...');

    // 初始化服务和认证检查
    this.initializeServices();

    // 初始化导航状态
    navigationManager.setCurrentPageContext('pages/StatisticsOptimized');
    navigationManager.updateCurrentIndexFromRoute();

    // 订阅事件总线
    this.subscribeToEvents();

    // 异步初始化和加载数据
    this.initializeAndLoadData();
  }

  private async initializeAndLoadData() {
    console.log('StatisticsOptimized页面: 开始初始化和数据加载...');

    try {
      // 首先检查认证状态
      const isAuthenticated = await this.checkAuthentication();
      console.log('StatisticsOptimized页面: 认证检查结果:', isAuthenticated);

      if (isAuthenticated) {
        console.log('StatisticsOptimized页面: 认证成功，开始加载数据...');
        await this.loadStatisticsData();
      } else {
        console.warn('StatisticsOptimized页面: 认证失败，无法加载数据');
      }
    } catch (error) {
      console.error('StatisticsOptimized页面: 初始化和数据加载失败:', error);
      this.error = '初始化失败，请重新启动应用';
    }
  }

  build() {
    Column() {
      // 主要内容区域
      Column() {
        // 顶部标题栏
        Row() {
          Row() {
            Image(IconConstants.ICON_BACK)
              .width(24)
              .height(24)
              .onClick(() => {
                router.back();
              });
            
            Text('详细统计')
              .fontSize(StyleConstants.FONT_SIZE_TITLE)
              .fontWeight(FontWeight.Bold)
              .fontColor(StyleConstants.TEXT_PRIMARY)
              .layoutWeight(1)
              .textAlign(TextAlign.Center);
          }
          .width('100%');

          Image(IconConstants.ICON_EXPORT_DATA)
            .width(24)
            .height(24)
            .onClick(() => {
              // 导出统计报告
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor(StyleConstants.BACKGROUND_CARD);

        // 错误提示
        if (this.error) {
          Row() {
            Text(this.error)
              .fontSize(14)
              .fontColor('#EF4444')
              .layoutWeight(1);

            Button('重试')
              .fontSize(12)
              .fontColor('#FFFFFF')
              .backgroundColor('#EF4444')
              .borderRadius(4)
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .onClick(() => {
                this.loadStatisticsData();
              });
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FEE2E2')
          .margin({ left: 16, right: 16, bottom: 12 })
          .borderRadius(6);
        }

        // 加载状态
        if (this.loading) {
          Row() {
            LoadingProgress()
              .width(24)
              .height(24)
              .margin({ right: 8 });
            
            Text('加载详细统计数据中...')
              .fontSize(14)
              .fontColor('#6B7280');
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#FFFFFF')
          .margin({ left: 16, right: 16, bottom: 12 })
          .borderRadius(6)
          .justifyContent(FlexAlign.Center);
        }

        // 数据展示区域
        if (!this.loading && this.statisticsData) {
          Scroll() {
            Column() {
              // 基础统计
              this.buildOverviewSection();

              // 分类统计
              this.buildCategorySection();

              // 位置统计
              this.buildLocationSection();

              // 时间范围统计
              this.buildTimeRangeSection();

              // 到期提醒
              this.buildExpirySection();
            }
            .width('100%');
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off);
        }

        // 空状态
        if (!this.loading && !this.statisticsData && !this.error) {
          Row() {
            Column() {
              Text('暂无统计数据')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#6B7280')
                .margin({ bottom: 8 });

              Text('请添加物品后查看统计信息')
                .fontSize(14)
                .fontColor('#9CA3AF');
            }
            .alignItems(HorizontalAlign.Center);
          }
          .width('100%')
          .padding(40)
          .backgroundColor('#FFFFFF')
          .margin({ left: 16, right: 16, bottom: 12 })
          .borderRadius(6)
          .justifyContent(FlexAlign.Center);
        }
      }
      .layoutWeight(1)
      .backgroundColor('#F3F4F6');

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  @Builder buildOverviewSection() {
    Column() {
      Row() {
        Text('基础统计')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .layoutWeight(1);

        Text('API模式: ' + (this.useOptimizedAPI ? '优化' : '兼容'))
          .fontSize(12)
          .fontColor('#6B7280');
      }
      .width('100%')
      .margin({ bottom: 12 });

      // 统计卡片网格
      Column() {
        Row() {
          this.StatCard(IconConstants.TAB_LIST, '总物品', this.statisticsData!.overview.totalItems.toString(), '当前总数', StyleConstants.PRIMARY_COLOR);
          this.StatCard(IconConstants.ICON_SUCCESS, '正常物品', this.statisticsData!.overview.normalItems.toString(), this.getPercentage(this.statisticsData!.overview.normalItems) + '%', StyleConstants.SUCCESS_COLOR);
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: 12 });

        Row() {
          this.StatCard(IconConstants.ICON_WARNING, '即将到期', this.statisticsData!.overview.expiringItems.toString(), this.getPercentage(this.statisticsData!.overview.expiringItems) + '%', StyleConstants.WARNING_COLOR);
          this.StatCard(IconConstants.ICON_ERROR, '已过期', this.statisticsData!.overview.expiredItems.toString(), this.getPercentage(this.statisticsData!.overview.expiredItems) + '%', StyleConstants.DANGER_COLOR);
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween);
      }
      .width('100%');
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ left: 16, right: 16, bottom: 16 });
  }

  @Builder buildCategorySection() {
    if (this.statisticsData!.categories.length > 0) {
      Column() {
        Row() {
          Text('分类统计')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .layoutWeight(1);

          Text('管理分类')
            .fontSize(12)
            .fontColor('#3B82F6')
            .onClick(() => {
              // 管理分类
            });
        }
        .width('100%')
        .margin({ bottom: 16 });

        // 分类列表
        Column() {
          ForEach(this.statisticsData!.categories, (categoryStat: StatItem) => {
            Row() {
              Row() {
                Circle({ width: 12, height: 12 })
                  .fill(categoryStat.color)
                  .margin({ right: 8 });

                Text(categoryStat.name)
                  .fontSize(14)
                  .fontColor('#374151')
                  .width('80px');
              }
              .alignItems(VerticalAlign.Center);

              Stack() {
                // 背景条
                Row()
                  .width('100%')
                  .height(6)
                  .backgroundColor('#F3F4F6')
                  .borderRadius(3);

                // 进度条
                Row()
                  .width(categoryStat.percentage + '%')
                  .height(6)
                  .backgroundColor(categoryStat.color)
                  .borderRadius(3);
              }
              .layoutWeight(1)
              .margin({ left: 12, right: 12 });

              Column() {
                Text(categoryStat.count + '个')
                  .fontSize(12)
                  .fontColor('#6B7280');

                Text(categoryStat.percentage + '%')
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#374151');
              }
              .alignItems(HorizontalAlign.End);
            }
            .width('100%')
            .justifyContent(FlexAlign.Start)
            .alignItems(VerticalAlign.Center)
            .padding({ top: 8, bottom: 8 });
          });
        }
        .width('100%');
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ left: 16, right: 16, bottom: 16 });
    }
  }

  @Builder buildLocationSection() {
    if (this.statisticsData!.locations.length > 0) {
      Column() {
        Text('位置统计')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .margin({ bottom: 12 });

        Column() {
          ForEach(this.statisticsData!.locations, (locationStat: StatItem) => {
            Row() {
              Text(locationStat.name)
                .fontSize(14)
                .fontColor('#374151')
                .width('80px');

              Stack() {
                // 背景条
                Row()
                  .width('100%')
                  .height(8)
                  .backgroundColor('#F3F4F6')
                  .borderRadius(4);

                // 进度条
                Row()
                  .width(locationStat.percentage + '%')
                  .height(8)
                  .backgroundColor(locationStat.color)
                  .borderRadius(4);
              }
              .layoutWeight(1);

              Text(locationStat.count + '个')
                .fontSize(12)
                .fontColor('#6B7280')
                .margin({ left: 8 });

              Text(locationStat.percentage + '%')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor('#374151')
                .margin({ left: 4 });
            }
            .width('100%')
            .justifyContent(FlexAlign.Start)
            .alignItems(VerticalAlign.Center)
            .margin({ bottom: 8 });
          });
        }
        .width('100%');
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)
      .margin({ left: 16, right: 16, bottom: 16 });
    }
  }

  @Builder buildTimeRangeSection() {
    Column() {
      Text('时间范围统计')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .margin({ bottom: 12 });

      // 时间范围选择
      Row() {
        Column() {
          Text('本周')
            .fontSize(14)
            .fontWeight(this.timeRange === 'week' ? FontWeight.Medium : FontWeight.Normal)
            .fontColor(this.timeRange === 'week' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY)
            .padding({ left: 16, right: 16, top: 8, bottom: 8 });
        }
        .backgroundColor(this.timeRange === 'week' ? StyleConstants.GRAY_50 : 'transparent')
        .borderRadius(16)
        .onClick(() => {
          this.timeRange = 'week';
        });

        Column() {
          Text('本月')
            .fontSize(14)
            .fontWeight(this.timeRange === 'month' ? FontWeight.Medium : FontWeight.Normal)
            .fontColor(this.timeRange === 'month' ? '#3B82F6' : '#6B7280')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 });
        }
        .backgroundColor(this.timeRange === 'month' ? '#EFF6FF' : 'transparent')
        .borderRadius(16)
        .onClick(() => {
          this.timeRange = 'month';
        });

        Column() {
          Text('本年')
            .fontSize(14)
            .fontWeight(this.timeRange === 'year' ? FontWeight.Medium : FontWeight.Normal)
            .fontColor(this.timeRange === 'year' ? '#3B82F6' : '#6B7280')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 });
        }
        .backgroundColor(this.timeRange === 'year' ? '#EFF6FF' : 'transparent')
        .borderRadius(16)
        .onClick(() => {
          this.timeRange = 'year';
        });
      }
      .width('100%')
      .margin({ bottom: 16 });

      // 时间统计信息
      Row() {
        Column() {
          Text('新增物品')
            .fontSize(12)
            .fontColor('#6B7280')
            .margin({ bottom: 4 });

          Text(this.getTimeRangeAdded().toString())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#10B981');
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center);

        Column() {
          Text('过期物品')
            .fontSize(12)
            .fontColor('#6B7280')
            .margin({ bottom: 4 });

          Text(this.getTimeRangeExpired().toString())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#EF4444');
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center);
      }
      .width('100%');
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .margin({ left: 16, right: 16, bottom: 16 });
  }

  @Builder buildExpirySection() {
    Column() {
      Text('即将到期提醒')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .margin({ bottom: 12 });

      // 如果有即将到期的物品，显示提示
      if (this.statisticsData!.overview.expiringItems > 0) {
        Row() {
          Text(`您有 ${this.statisticsData!.overview.expiringItems} 个物品即将到期`)
            .fontSize(14)
            .fontColor('#F59E0B')
            .layoutWeight(1);

          Button('查看详情')
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('#F59E0B')
            .borderRadius(4)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .onClick(() => {
              // 查看即将到期的物品
            });
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#FFFBEB')
        .borderRadius(6)
        .border({ width: 1, color: '#FED7AA' });
      } else {
        Text('暂无即将到期的物品')
          .fontSize(14)
          .fontColor('#6B7280')
          .textAlign(TextAlign.Center)
          .padding(20);
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .margin({ left: 16, right: 16, bottom: 32 });
  }

  private async loadStatisticsData() {
    this.loading = true;
    this.error = null;

    try {
      console.log('StatisticsOptimized页面: 开始加载统计数据...');

      if (this.useOptimizedAPI && this.authStore) {
        // 使用优化的统计API
        const token = this.authStore.getToken();
        if (token) {
          try {
            console.log('StatisticsOptimized页面: 使用优化API获取统计数据...');
            this.statisticsData = await statisticsService.getStatistics(token);
            console.log('StatisticsOptimized页面: 优化API数据获取成功');
          } catch (error) {
            console.warn('StatisticsOptimized页面: 优化API失败，回退到兼容模式:', error);
            this.useOptimizedAPI = false;
            await this.loadFallbackStatistics();
          }
        } else {
          throw new Error('认证令牌获取失败');
        }
      } else {
        // 使用兼容模式
        await this.loadFallbackStatistics();
      }

    } catch (error) {
      console.error('StatisticsOptimized页面: 加载统计数据失败:', error);
      this.error = `加载统计数据失败: ${error.message}`;
    } finally {
      this.loading = false;
    }
  }

  private async loadFallbackStatistics() {
    console.log('StatisticsOptimized页面: 使用兼容模式加载统计数据...');

    try {
      // 从ItemStore获取物品数据并计算统计
      await itemStore.fetchItems();
      const items = itemStore.getItems();

      // 计算统计数据
      const statisticsData: StatisticsData = {
        overview: {
          totalItems: items.length,
          normalItems: items.filter(item => item.status === ItemStatus.NORMAL).length,
          expiringItems: items.filter(item =>
            item.status === ItemStatus.EXPIRING_SOON || item.status === ItemStatus.EXPIRING
          ).length,
          expiredItems: items.filter(item => item.status === ItemStatus.EXPIRED).length,
          usedUpItems: items.filter(item => item.status === ItemStatus.USED_UP).length
        },
        categories: this.calculateCategoryStats(items),
        locations: this.calculateLocationStats(items),
        timeStats: {
          week: { added: 0, expired: 0 },
          month: { added: 0, expired: 0 },
          year: { added: 0, expired: 0 }
        },
        updatedAt: new Date().toISOString()
      };

      this.statisticsData = statisticsData;
      console.log('StatisticsOptimized页面: 兼容模式数据加载完成');
    } catch (error) {
      console.error('StatisticsOptimized页面: 兼容模式加载失败:', error);
      throw new Error(error instanceof Error ? error.message : String(error));
    }
  }

  private calculateCategoryStats(items: Item[]): StatItem[] {
    const categoryMap = new Map<string, number>();

    items.forEach(item => {
      const count = categoryMap.get(item.category) || 0;
      categoryMap.set(item.category, count + 1);
    });

    const colors = ['#3B82F6', '#10B981', '#F59E0B', '#EF4444', '#6B7280'];
    let colorIndex = 0;

    const result: StatItem[] = [];
    categoryMap.forEach((count, name) => {
      result.push({
        name,
        count,
        percentage: items.length > 0 ? Math.round((count / items.length) * 100) : 0,
        color: colors[colorIndex % colors.length]
      });
      colorIndex++;
    });

    return result.sort((a, b) => b.count - a.count);
  }

  private calculateLocationStats(items: Item[]): StatItem[] {
    const locationMap = new Map<string, number>();

    items.forEach(item => {
      const count = locationMap.get(item.location) || 0;
      locationMap.set(item.location, count + 1);
    });

    const colors = ['#3B82F6', '#10B981', '#F59E0B', '#EF4444', '#6B7280', '#8B5CF6'];
    let colorIndex = 0;

    const result: StatItem[] = [];
    locationMap.forEach((count, name) => {
      result.push({
        name,
        count,
        percentage: items.length > 0 ? Math.round((count / items.length) * 100) : 0,
        color: colors[colorIndex % colors.length]
      });
      colorIndex++;
    });

    return result.sort((a, b) => b.count - a.count);
  }

  private getPercentage(count: number): number {
    if (!this.statisticsData || this.statisticsData.overview.totalItems === 0) return 0;
    return Math.round((count / this.statisticsData.overview.totalItems) * 100);
  }

  @Builder StatCard(icon: Resource | string, title: string, value: string, subtitle: string, color: string) {
    Column() {
      Row() {
        Row() {
          Icon({
            icon: icon,
            iconSize: 'large',
            color: color
          });
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .backgroundColor(color + '20')
        .borderRadius(20)
        .margin({ right: 8 });
        
        Column() {
          Text(title)
            .fontSize(12)
            .fontColor('#6B7280')
            .width('100%')
            .margin({ bottom: 2 });

          Text(value)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 2 });

          Text(subtitle)
            .fontSize(10)
            .fontColor('#9CA3AF')
            .width('100%');
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('48%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .border({ width: 1, color: '#F3F4F6' })
    .shadow({ radius: 2, color: '#00000010', offsetX: 0, offsetY: 1 });
  }

  // 初始化服务
  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = createAuthStore(this.storageService);
  }

  // 检查认证状态
  private async checkAuthentication(): Promise<boolean> {
    console.log('StatisticsOptimized页面: 开始检查认证状态...');

    if (!this.authStore) {
      console.warn('StatisticsOptimized页面: authStore为空，跳转到登录页');
      this.navigateToLogin();
      return false;
    }

    try {
      console.log('StatisticsOptimized页面: 尝试恢复会话...');
      await this.authStore.restoreSession();

      const isAuthenticated = this.authStore.isAuthenticated();
      console.log('StatisticsOptimized页面: 认证状态检查结果:', isAuthenticated);

      if (!isAuthenticated) {
        console.warn('StatisticsOptimized页面: 用户未认证，跳转到登录页');
        this.navigateToLogin();
        return false;
      }

      // 已认证，设置ItemStore的认证令牌
      const token = this.authStore.getToken();
      if (token) {
        console.log('StatisticsOptimized页面: 认证成功，获取到令牌，长度:', token.length);
        itemStore.setAuthToken(token);
        return true;
      } else {
        console.warn('StatisticsOptimized页面: 认证成功但获取令牌失败');
        this.navigateToLogin();
        return false;
      }
    } catch (error) {
      console.error('StatisticsOptimized页面: 认证检查失败:', error);
      this.navigateToLogin();
      return false;
    }
  }

  // 订阅事件总线
  private subscribeToEvents() {
    Log.info('StatisticsOptimized页面', '开始订阅事件总线...');

    // 监听物品数据更新
    eventBus.on(AppEvents.ITEMS_LOADED, (data) => {
      Log.info('StatisticsOptimized页面', '接收到物品数据更新事件', data);
      this.loadStatisticsData();
    });

    // 监听物品创建事件
    eventBus.on(AppEvents.ITEM_CREATED, (data) => {
      Log.info('StatisticsOptimized页面', '接收到物品创建事件', data);
      this.loadStatisticsData();
    });

    // 监听物品更新事件
    eventBus.on(AppEvents.ITEM_UPDATED, (data) => {
      Log.info('StatisticsOptimized页面', '接收到物品更新事件', data);
      this.loadStatisticsData();
    });

    // 监听物品删除事件
    eventBus.on(AppEvents.ITEM_DELETED, (data) => {
      Log.info('StatisticsOptimized页面', '接收到物品删除事件', data);
      this.loadStatisticsData();
    });

    // 监听数据刷新事件
    eventBus.on(AppEvents.DATA_REFRESHED, (data) => {
      Log.info('StatisticsOptimized页面', '接收到数据刷新事件', data);
      this.loadStatisticsData();
    });

    Log.info('StatisticsOptimized页面', '事件总线订阅完成');
  }

  // 取消订阅事件总线
  private unsubscribeFromEvents() {
    Log.info('StatisticsOptimized页面', '取消订阅事件总线...');

    // 取消所有相关事件的订阅
    eventBus.removeAllListenersForEvent(AppEvents.ITEMS_LOADED);
    eventBus.removeAllListenersForEvent(AppEvents.ITEM_CREATED);
    eventBus.removeAllListenersForEvent(AppEvents.ITEM_UPDATED);
    eventBus.removeAllListenersForEvent(AppEvents.ITEM_DELETED);
    eventBus.removeAllListenersForEvent(AppEvents.DATA_REFRESHED);

    Log.info('StatisticsOptimized页面', '事件总线取消订阅完成');
  }

  // 页面销毁时清理
  aboutToDisappear() {
    Log.info('StatisticsOptimized页面', '页面销毁，开始清理资源...');
    this.unsubscribeFromEvents();
  }

  // 获取当前时间范围的过期数量
  private getTimeRangeExpired(): number {
    if (!this.statisticsData) return 0;

    switch (this.timeRange) {
      case 'week':
        return this.statisticsData.timeStats.week.expired;
      case 'month':
        return this.statisticsData.timeStats.month.expired;
      case 'year':
        return this.statisticsData.timeStats.year.expired;
      default:
        return this.statisticsData.timeStats.month.expired;
    }
  }

  // 获取当前时间范围的添加数量
  private getTimeRangeAdded(): number {
    if (!this.statisticsData) return 0;

    switch (this.timeRange) {
      case 'week':
        return this.statisticsData.timeStats.week.added;
      case 'month':
        return this.statisticsData.timeStats.month.added;
      case 'year':
        return this.statisticsData.timeStats.year.added;
      default:
        return this.statisticsData.timeStats.month.added;
    }
  }

  // 导航到登录页面
  private navigateToLogin() {
    router.replaceUrl({
      url: 'pages/Login'
    }).catch((error: Error) => {
      Log.error('StatisticsOptimized页面', '导航到登录页面失败:', error);
    });
  }
}
