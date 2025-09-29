import router from '@ohos.router';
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
import { statisticsService, StatisticsData } from '../services/StatisticsService';

interface CategoryStat {
  name: string;
  value: string;
  color: string;
}

interface StatItem {
  name: string;
  count: number;
  percentage: number;
  color: string;
}

interface CategoryCount {
  location: string;
  count: number;
}

@Entry
@Component
struct Statistics {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State timeRange: string = 'month'; // week, month, year
  @State error: string | null = null;
  
  // 后端统计数据
  @State statisticsData: StatisticsData | null = null;
  @State useBackendStats: boolean = false; // 是否使用后端统计数据

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    Log.info('Statistics页面', '页面开始初始化...');

    // 初始化服务和认证检查
    this.initializeServices();

    // 初始化导航状态
    navigationManager.setCurrentPageContext('pages/Statistics');
    navigationManager.updateCurrentIndexFromRoute();

    // 订阅事件总线
    this.subscribeToEvents();

    // 异步初始化和加载数据
    this.initializeAndLoadData();
  }

  private async initializeAndLoadData() {
    console.log('Statistics页面: 开始初始化和数据加载...');

    try {
      // 首先检查认证状态
      const isAuthenticated = await this.checkAuthentication();
      console.log('Statistics页面: 认证检查结果:', isAuthenticated);

      if (isAuthenticated) {
        console.log('Statistics页面: 认证成功，开始加载物品数据...');
        // 等待一小段时间确保认证令牌已经设置到ItemStore
        await new Promise<void>(resolve => setTimeout(resolve, 100));
        await this.fetchStatisticsData(); // 改为调用fetchStatisticsData而不是loadItems
      } else {
        console.warn('Statistics页面: 认证失败，但仍尝试加载演示数据');
        this.error = '请先登录后查看统计数据';
        // 即使认证失败，也尝试加载模拟数据用于演示
        await this.loadDemoData();
      }
    } catch (error) {
      console.error('Statistics页面: 初始化和数据加载失败:', error);
      this.error = '初始化失败，请重新启动应用';
    }
  }

  build() {
    Column() {
      // 主要内容区域
      Column() {
        // 顶部标题栏
        Row() {
          Text('统计分析')
            .fontSize(StyleConstants.FONT_SIZE_TITLE)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center);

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
                this.fetchStatisticsData();
              });
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FEE2E2')
          .margin({ left: 16, right: 16, bottom: 12 })
          .borderRadius(6);
        }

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
            console.log('Statistics页面: 切换到本周视图');
            this.timeRange = 'week';
            // 统计页面不进行时间过滤，只更新UI状态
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
            console.log('Statistics页面: 切换到本月视图');
            this.timeRange = 'month';
            // 统计页面不进行时间过滤，只更新UI状态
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
            console.log('Statistics页面: 切换到本年视图');
            this.timeRange = 'year';
            // 统计页面不进行时间过滤，只更新UI状态
          });
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 16 })
        .backgroundColor('#FFFFFF');

        Scroll() {
          Column() {
            // 基础统计
            Column() {
              Row() {
                Text('基础统计')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2937')
                  .layoutWeight(1);
                
                Row() {
                  Text('查看详情')
                    .fontSize(12)
                    .fontColor('#3B82F6')
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .backgroundColor('#EFF6FF')
                    .borderRadius(4)
                    .border({ width: 1, color: '#3B82F6' });
                }
                .onClick(() => {
                  // 查看详细统计
                  this.navigateToDetailedStatistics();
                })
                .enabled(true)
              }
              .width('100%')
              .margin({ bottom: 12 });

              // 统计卡片网格
              Column() {
                Row() {
                  this.StatCard(IconConstants.TAB_LIST, '总物品', this.getTotalItemsCount().toString(), '当前总数', StyleConstants.PRIMARY_COLOR);
                  this.StatCard(IconConstants.ICON_SUCCESS, '正常物品', this.getNormalItemsCount().toString(), this.getPercentage(this.getNormalItemsCount()) + '%', StyleConstants.SUCCESS_COLOR);
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
                .margin({ bottom: 12 });

                Row() {
                  this.StatCard(IconConstants.ICON_WARNING, '即将到期', this.getExpiringItemsCount().toString(), this.getPercentage(this.getExpiringItemsCount()) + '%', StyleConstants.WARNING_COLOR);
                  this.StatCard(IconConstants.ICON_ERROR, '已过期', this.getExpiredItemsCount().toString(), this.getPercentage(this.getExpiredItemsCount()) + '%', StyleConstants.DANGER_COLOR);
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

            // 分类统计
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

              // 分类饼图区域
              this.CategoryChart();
              
              // 分类列表
              Column() {
                ForEach(this.getCategoryStats(), (categoryStat: StatItem) => {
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

          // 位置统计
          Column() {
            Text('位置统计')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
              .margin({ bottom: 12 });

            Column() {
              ForEach(this.getLocationStats(), (locationStat: StatItem) => {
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

          // 到期提醒
          Column() {
            Text('即将到期提醒')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
              .margin({ bottom: 12 });

            Column() {
              // 显示即将到期的物品
              ForEach(this.items.filter(item =>
                item.status === ItemStatus.EXPIRING_SOON ||
                item.status === 'expiring_soon' ||
                item.status === ItemStatus.EXPIRING ||
                item.status === 'expiring'
              ).slice(0, 5), (item: Item) => {
                Row() {
                  Column() {
                    Text(item.name)
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#374151');

                    Text(item.location)
                      .fontSize(12)
                      .fontColor('#6B7280');
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1);

                  Column() {
                    Text(this.getDaysRemaining(item.expiryDate) + '天后到期')
                      .fontSize(12)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#F59E0B');

                    Text(item.expiryDate)
                      .fontSize(10)
                      .fontColor('#9CA3AF');
                  }
                  .alignItems(HorizontalAlign.End);
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
                .alignItems(VerticalAlign.Center)
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(6)
                .border({ width: 1, color: '#FEE2E2' })
                .margin({ bottom: 8 });
              });

              // 如果没有即将到期的物品
              if (this.getExpiringItemsCount() === 0) {
                Text('暂无即将到期的物品')
                  .fontSize(14)
                  .fontColor('#6B7280')
                  .textAlign(TextAlign.Center)
                  .margin({ top: 16, bottom: 16 });
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .margin({ left: 16, right: 16, bottom: 32 });
          }
          .width('100%');
          }
          .width('100%');
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off);
      }
      .layoutWeight(1)
      .backgroundColor('#F3F4F6');
      
      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  private async fetchStatisticsData() {
    this.loading = true;
    this.error = null;
    console.log('Statistics页面: 开始加载数据...');

    try {
      // 检查认证令牌
      if (!this.authStore || !this.authStore.isAuthenticated()) {
        console.warn('Statistics页面: 用户未认证，无法加载数据');
        this.error = '请先登录后查看统计数据';
        this.loading = false;
        return;
      }

      // 获取认证令牌
      const token = this.authStore.getToken();
      if (!token) {
        console.warn('Statistics页面: 获取认证令牌失败');
        this.error = '认证令牌获取失败，请重新登录';
        this.loading = false;
        return;
      }

      console.log('Statistics页面: 开始获取统计数据...');

      // 并行尝试获取后端统计数据和前端物品数据
      const results = await Promise.allSettled([
        this.fetchBackendStatisticsData(token),
        this.fetchItemsData(token)
      ]);

      const statsResult = results[0];
      const itemsResult = results[1];

      // 处理后端统计数据
      if (statsResult.status === 'fulfilled') {
        console.log('Statistics页面: 后端统计数据获取成功');
        this.statisticsData = statsResult.value;
        this.useBackendStats = true;
      } else {
        console.warn('Statistics页面: 后端统计数据获取失败，使用前端计算:', statsResult.reason);
        this.statisticsData = null;
        this.useBackendStats = false;
      }

      // 处理前端物品数据
      if (itemsResult.status === 'fulfilled') {
        console.log('Statistics页面: 前端物品数据获取成功');
        // 注意：this.items 已经在 fetchItemsData 方法中设置了，这里不需要重复设置
        console.log('Statistics页面: this.items 当前数量:', this.items.length);
      } else {
        console.error('Statistics页面: 前端物品数据获取失败:', itemsResult.reason);
        this.items = [];
      }

      // 发布数据更新事件
      if (this.items.length > 0 || this.statisticsData) {
        console.log('Statistics页面: 发布数据更新事件');
        eventBus.emit(AppEvents.STATS_UPDATED, {
          count: this.useBackendStats ? this.statisticsData?.overview.totalItems || 0 : this.items.length,
          timestamp: new Date().toISOString()
        });
      }

    } catch (error) {
      console.error('Statistics页面: 加载数据失败:', error);
      console.error('Statistics页面: 错误详情:', error.message);

      // 根据错误类型设置用户友好的错误信息
      if (error.message.includes('认证失败') || error.message.includes('401') || error.message.includes('未授权')) {
        this.error = '认证失败，请重新登录';
      } else if (error.message.includes('网络连接失败') || error.message.includes('网络')) {
        this.error = '网络连接失败，请检查网络设置';
      } else if (error.message.includes('超时')) {
        this.error = '请求超时，请稍后重试';
      } else {
        this.error = `加载统计数据失败: ${error.message}`;
      }
    } finally {
      this.loading = false;
      console.log('Statistics页面: 数据加载完成，loading状态设为false');
    }
  }

  // 获取后端统计数据
  private async fetchBackendStatisticsData(token: string): Promise<StatisticsData> {
    try {
      console.log('Statistics页面: 尝试获取后端统计数据...');
      return await statisticsService.getStatistics(token);
    } catch (error) {
      console.warn('Statistics页面: 获取后端统计数据失败:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  // 获取前端物品数据
  private async fetchItemsData(token: string): Promise<void> {
    try {
      console.log('Statistics页面: 设置认证令牌到ItemStore');
      itemStore.setAuthToken(token);

      console.log('Statistics页面: 开始从ItemStore获取物品数据...');
      await itemStore.fetchItems();

      const allItems = itemStore.getItems();
      console.log('Statistics页面: 从ItemStore获取到', allItems.length, '个物品');

      // 直接将获取到的物品数据设置到this.items中
      this.items = allItems;
      console.log('Statistics页面: 已将', allItems.length, '个物品设置到this.items');

      // 输出前几个物品的详细信息用于调试
      if (allItems.length > 0) {
        console.log('Statistics页面: 前3个物品详情:');
        allItems.slice(0, 3).forEach((item, index) => {
          console.log(`物品${index + 1}:`, {
            id: item.id,
            name: item.name,
            category: item.category,
            status: item.status,
            createdAt: item.createdAt,
            expiryDate: item.expiryDate
          });
        });

        // 输出统计信息
        const normalItems = allItems.filter(item => 
          item.status === ItemStatus.NORMAL || item.status === 'normal'
        ).length;
        const expiringItems = allItems.filter(item => 
          item.status === ItemStatus.EXPIRING_SOON ||
          item.status === 'expiring_soon' ||
          item.status === ItemStatus.EXPIRING ||
          item.status === 'expiring'
        ).length;
        const expiredItems = allItems.filter(item => 
          item.status === ItemStatus.EXPIRED || item.status === 'expired'
        ).length;

        console.log('Statistics页面: 物品状态统计:', {
          total: allItems.length,
          normal: normalItems,
          expiring: expiringItems,
          expired: expiredItems
        });
      } else {
        console.warn('Statistics页面: 没有获取到任何物品数据');
        this.items = [];
      }
    } catch (error) {
      console.error('Statistics页面: 获取前端物品数据失败:', error);
      this.items = [];
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  private getPercentage(count: number): number {
    const total = this.useBackendStats && this.statisticsData ? 
      this.statisticsData.overview.totalItems : this.items.length;
    if (total === 0) return 0;
    return Math.round((count / total) * 100);
  }

  // 获取总物品数
  private getTotalItemsCount(): number {
    console.log('Statistics页面: 获取总物品数，useBackendStats:', this.useBackendStats, 'hasStatisticsData:', !!this.statisticsData);
    
    if (this.useBackendStats && this.statisticsData) {
      console.log('Statistics页面: 使用后端统计数据，总物品数:', this.statisticsData.overview.totalItems);
      return this.statisticsData.overview.totalItems;
    }
    
    console.log('Statistics页面: 使用前端计算，this.items长度:', this.items.length);
    return this.items.length;
  }

  // 获取正常物品数量
  private getNormalItemsCount(): number {
    if (this.useBackendStats && this.statisticsData) {
      console.log('Statistics页面: 使用后端统计数据，正常物品数:', this.statisticsData.overview.normalItems);
      return this.statisticsData.overview.normalItems;
    }
    
    const count = this.items.filter(item =>
      item.status === ItemStatus.NORMAL ||
      item.status === 'normal'
    ).length;
    console.log('Statistics页面: 使用前端计算，正常物品数:', count);
    return count;
  }

  // 获取即将到期物品数量
  private getExpiringItemsCount(): number {
    if (this.useBackendStats && this.statisticsData) {
      console.log('Statistics页面: 使用后端统计数据，即将到期物品数:', this.statisticsData.overview.expiringItems);
      return this.statisticsData.overview.expiringItems;
    }
    
    const count = this.items.filter(item =>
      item.status === ItemStatus.EXPIRING_SOON ||
      item.status === 'expiring_soon' ||
      item.status === ItemStatus.EXPIRING ||
      item.status === 'expiring'
    ).length;
    console.log('Statistics页面: 使用前端计算，即将到期物品数:', count);
    return count;
  }

  // 获取已过期物品数量
  private getExpiredItemsCount(): number {
    if (this.useBackendStats && this.statisticsData) {
      console.log('Statistics页面: 使用后端统计数据，已过期物品数:', this.statisticsData.overview.expiredItems);
      return this.statisticsData.overview.expiredItems;
    }
    
    const count = this.items.filter(item =>
      item.status === ItemStatus.EXPIRED ||
      item.status === 'expired'
    ).length;
    console.log('Statistics页面: 使用前端计算，已过期物品数:', count);
    return count;
  }

  // 获取已用完物品数量
  private getUsedUpItemsCount(): number {
    if (this.useBackendStats && this.statisticsData) {
      return this.statisticsData.overview.usedUpItems;
    }
    return this.items.filter(item =>
      item.status === ItemStatus.USED_UP ||
      item.status === 'used_up'
    ).length;
  }

  private getCategoryStats(): StatItem[] {
    // 优先使用后端分类统计数据
    if (this.useBackendStats && this.statisticsData && this.statisticsData.categories.length > 0) {
      const statItems: StatItem[] = [];
      for (const category of this.statisticsData.categories) {
        const item: StatItem = {
          name: category.name,
          count: category.count,
          percentage: category.percentage,
          color: this.getCategoryColor(category.name)
        };
        statItems.push(item);
      }
      return statItems;
    }

    // 回退到前端计算
    const categories: CategoryStat[] = [
      { name: '食品', value: 'food', color: '#3B82F6' },
      { name: '药品', value: 'medicine', color: '#10B981' },
      { name: '化妆品', value: 'cosmetics', color: '#F59E0B' },
      { name: '清洁用品', value: 'cleaning', color: '#EF4444' },
      { name: '其他', value: 'other', color: '#6B7280' }
    ];

    return categories.map(category => {
      const count = this.items.filter(item => item.category === category.value).length;
      const percentage = this.getPercentage(count);
      const stat: StatItem = {
        name: category.name,
        count,
        percentage,
        color: category.color
      };
      return stat;
    }).filter(stat => stat.count > 0);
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

  private getLocationStats(): StatItem[] {
    // 优先使用后端位置统计数据
    if (this.useBackendStats && this.statisticsData && this.statisticsData.locations.length > 0) {
      const colors = ['#3B82F6', '#10B981', '#F59E0B', '#EF4444', '#6B7280', '#8B5CF6', '#EC4899', '#14B8A6'];
      const locationStats: StatItem[] = [];
      for (let i = 0; i < this.statisticsData.locations.length; i++) {
        const location = this.statisticsData.locations[i];
        const item: StatItem = {
          name: location.name,
          count: location.count,
          percentage: location.percentage,
          color: colors[i % colors.length]
        };
        locationStats.push(item);
      }
      return locationStats;
    }

    // 回退到前端计算
    const locationCountMap = new Map<string, number>();

    this.items.forEach(item => {
      const location = item.location;
      const currentCount = locationCountMap.get(location) || 0;
      locationCountMap.set(location, currentCount + 1);
    });

    const colors = ['#3B82F6', '#10B981', '#F59E0B', '#EF4444', '#6B7280', '#8B5CF6', '#EC4899', '#14B8A6'];

    const locationStats: StatItem[] = [];
    let index = 0;

    locationCountMap.forEach((count, name) => {
      const stat: StatItem = {
        name,
        count,
        percentage: this.getPercentage(count),
        color: colors[index % colors.length]
      };
      locationStats.push(stat);
      index++;
    });

    return locationStats.sort((a, b) => b.count - a.count);
  }

  private getDaysRemaining(expiryDate: string): number {
    const today = new Date();
    const expiry = new Date(expiryDate);
    const diffTime = expiry.getTime() - today.getTime();
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    return diffDays;
  }

  @Builder StatCard(icon: Resource | string, title: string, value: string, subtitle: string, color: string) {
    Column() {
      Row() {
        // 图标容器（带浅色背景）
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

  @Builder CategoryChart() {
    Column() {
      // 简化的饼图展示
      Row() {
        ForEach(this.getCategoryStats().slice(0, 5), (categoryStat: StatItem, index: number) => {
          Column() {
            Circle({ width: 40, height: 40 })
              .fill(categoryStat.color)
              .margin({ bottom: 4 });

            Text(categoryStat.name)
              .fontSize(10)
              .fontColor('#6B7280')
              .textAlign(TextAlign.Center);

            Text(categoryStat.percentage + '%')
              .fontSize(10)
              .fontWeight(FontWeight.Medium)
              .fontColor('#374151')
              .textAlign(TextAlign.Center);
          }
          .width('18%')
          .alignItems(HorizontalAlign.Center);
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .margin({ bottom: 16 });
    }
    .width('100%');
  }

  
  // 基于时间范围过滤物品
  private getFilteredItems(): Item[] {
    const allItems = itemStore.getItems();
    console.log('Statistics页面: getFilteredItems - 所有物品数量:', allItems.length);

    // 如果没有物品数据，直接返回空数组
    if (allItems.length === 0) {
      console.log('Statistics页面: 没有物品数据，返回空数组');
      return [];
    }

    // 对于统计页面，我们不应该按时间过滤物品，而是显示所有物品
    // 因为统计需要展示所有的物品状态，而不是某个时间范围内创建的物品
    console.log('Statistics页面: 统计页面显示所有物品，不进行时间过滤');
    return allItems;
  }

  // 初始化服务
  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = createAuthStore(this.storageService);
  }

  // 检查认证状态
  private async checkAuthentication(): Promise<boolean> {
    console.log('Statistics页面: 开始检查认证状态...');

    if (!this.authStore) {
      console.warn('Statistics页面: authStore为空，跳转到登录页');
      this.navigateToLogin();
      return false;
    }

    try {
      console.log('Statistics页面: 尝试恢复会话...');
      await this.authStore.restoreSession();

      const isAuthenticated = this.authStore.isAuthenticated();
      console.log('Statistics页面: 认证状态检查结果:', isAuthenticated);

      if (!isAuthenticated) {
        console.warn('Statistics页面: 用户未认证，跳转到登录页');
        this.navigateToLogin();
        return false;
      }

      // 已认证，设置ItemStore的认证令牌
      const token = this.authStore.getToken();
      if (token) {
        console.log('Statistics页面: 认证成功，获取到令牌，长度:', token.length);
        itemStore.setAuthToken(token);
        return true;
      } else {
        console.warn('Statistics页面: 认证成功但获取令牌失败');
        this.navigateToLogin();
        return false;
      }
    } catch (error) {
      console.error('Statistics页面: 认证检查失败:', error);
      this.navigateToLogin();
      return false;
    }
  }

  // 更新过滤后的物品列表（用于时间范围切换）
  private updateFilteredItems() {
    console.log('Statistics页面: 更新过滤物品列表，时间范围:', this.timeRange);

    try {
      // 获取当前所有物品
      const allItems = itemStore.getItems();
      console.log('Statistics页面: 当前Store中的物品数量:', allItems.length);

      if (allItems.length === 0) {
        console.warn('Statistics页面: Store中没有物品数据，尝试重新加载');
        this.fetchStatisticsData();
        return;
      }

      // 统计页面不应该过滤物品，显示所有物品
      this.items = allItems;
      console.log('Statistics页面: 更新完成，显示所有物品数量:', this.items.length);

      // 输出当前统计信息
      const normalItems = this.items.filter(item => 
        item.status === ItemStatus.NORMAL || item.status === 'normal'
      ).length;
      const expiringItems = this.items.filter(item => 
        item.status === ItemStatus.EXPIRING_SOON ||
        item.status === 'expiring_soon' ||
        item.status === ItemStatus.EXPIRING ||
        item.status === 'expiring'
      ).length;
      const expiredItems = this.items.filter(item => 
        item.status === ItemStatus.EXPIRED || item.status === 'expired'
      ).length;

      console.log('Statistics页面: 当前物品状态统计:', {
        total: this.items.length,
        normal: normalItems,
        expiring: expiringItems,
        expired: expiredItems
      });

      // 发布统计更新事件
      eventBus.emit(AppEvents.STATS_UPDATED, {
        count: this.items.length,
        timestamp: new Date().toISOString()
      });
    } catch (error) {
      console.error('Statistics页面: 更新过滤物品列表失败:', error);
      this.error = '更新统计数据失败';
    }
  }

  // 订阅事件总线
  private subscribeToEvents() {
    Log.info('Statistics页面', '开始订阅事件总线...');

    // 监听物品数据更新
    eventBus.on(AppEvents.ITEMS_LOADED, (data) => {
      Log.info('Statistics页面', '接收到物品数据更新事件', data);
      this.updateFilteredItems();
    });

    // 监听物品创建事件
    eventBus.on(AppEvents.ITEM_CREATED, (data) => {
      Log.info('Statistics页面', '接收到物品创建事件', data);
      this.updateFilteredItems();
    });

    // 监听物品更新事件
    eventBus.on(AppEvents.ITEM_UPDATED, (data) => {
      Log.info('Statistics页面', '接收到物品更新事件', data);
      this.updateFilteredItems();
    });

    // 监听物品删除事件
    eventBus.on(AppEvents.ITEM_DELETED, (data) => {
      Log.info('Statistics页面', '接收到物品删除事件', data);
      this.updateFilteredItems();
    });

    // 监听数据刷新事件
    eventBus.on(AppEvents.DATA_REFRESHED, (data) => {
      Log.info('Statistics页面', '接收到数据刷新事件', data);
      this.updateFilteredItems();
    });

    Log.info('Statistics页面', '事件总线订阅完成');
  }

  // 加载演示数据（用于认证失败时的演示）
  private async loadDemoData(): Promise<void> {
    console.log('Statistics页面: 加载演示数据...');
    try {
      // 创建简单的演示数据
      this.items = [
        {
          id: '1',
          name: '演示物品1',
          category: '食品',
          quantity: 5,
          unit: '个',
          location: '厨房',
          purchaseDate: new Date().toISOString(),
          expiryDate: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(),
          status: ItemStatus.NORMAL,
          createdAt: new Date().toISOString(),
          updatedAt: new Date().toISOString(),
          userId: '1'
        },
        {
          id: '2',
          name: '演示物品2',
          category: '饮料',
          quantity: 2,
          unit: '瓶',
          location: '冰箱',
          purchaseDate: new Date().toISOString(),
          expiryDate: new Date(Date.now() + 3 * 24 * 60 * 60 * 1000).toISOString(),
          status: ItemStatus.EXPIRING_SOON,
          createdAt: new Date().toISOString(),
          updatedAt: new Date().toISOString(),
          userId: '1'
        },
        {
          id: '3',
          name: '演示物品3',
          category: '日用品',
          quantity: 1,
          unit: '盒',
          location: '浴室',
          purchaseDate: new Date().toISOString(),
          expiryDate: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString(),
          status: ItemStatus.EXPIRED,
          createdAt: new Date().toISOString(),
          updatedAt: new Date().toISOString(),
          userId: '1'
        }
      ];

      console.log('Statistics页面: 演示数据加载完成，物品数量:', this.items.length);
      
      if (this.items.length > 0) {
        const normalItems = this.items.filter(item => 
          item.status === ItemStatus.NORMAL || item.status === 'normal'
        ).length;
        const expiringItems = this.items.filter(item => 
          item.status === ItemStatus.EXPIRING_SOON ||
          item.status === 'expiring_soon' ||
          item.status === ItemStatus.EXPIRING ||
          item.status === 'expiring'
        ).length;
        const expiredItems = this.items.filter(item => 
          item.status === ItemStatus.EXPIRED || item.status === 'expired'
        ).length;

        console.log('Statistics页面: 演示数据统计:', {
          total: this.items.length,
          normal: normalItems,
          expiring: expiringItems,
          expired: expiredItems
        });
      }
    } catch (error) {
      console.error('Statistics页面: 加载演示数据失败:', error);
      this.items = [];
    }
  }

  // 取消订阅事件总线
  private unsubscribeFromEvents() {
    Log.info('Statistics页面', '取消订阅事件总线...');

    // 取消所有相关事件的订阅
    eventBus.removeAllListenersForEvent(AppEvents.ITEMS_LOADED);
    eventBus.removeAllListenersForEvent(AppEvents.ITEM_CREATED);
    eventBus.removeAllListenersForEvent(AppEvents.ITEM_UPDATED);
    eventBus.removeAllListenersForEvent(AppEvents.ITEM_DELETED);
    eventBus.removeAllListenersForEvent(AppEvents.DATA_REFRESHED);

    Log.info('Statistics页面', '事件总线取消订阅完成');
  }

  // 页面销毁时清理
  aboutToDisappear() {
    Log.info('Statistics页面', '页面销毁，开始清理资源...');
    this.unsubscribeFromEvents();
  }

  // 导航到登录页面
  private navigateToLogin() {
    router.replaceUrl({
      url: 'pages/Login'
    }).catch((error: Error) => {
      Log.error('Statistics页面', '导航到登录页面失败:', error);
    });
  }

  // 导航到详细统计页面
  private navigateToDetailedStatistics() {
    console.log('Statistics页面: 导航到详细统计页面');
    router.pushUrl({
      url: 'pages/StatisticsOptimized'
    }).catch((error: Error) => {
      Log.error('Statistics页面', '导航到详细统计页面失败:', error);
      // 如果详细统计页面不可用，显示提示信息
      this.error = '详细统计页面暂时不可用';
    });
  }
}