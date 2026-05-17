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
import { statisticsService } from '../services/StatisticsService';
import { Context } from '@kit.AbilityKit';
import { SystemUtils } from '../utils/SystemUtils';

// 提醒接口
interface Reminder {
  id: string;
  title: string;
  subtitle: string;
  type: 'expiring' | 'low_stock' | 'expired';
  itemId: string;
}

// 物品更新接口
interface ItemUpdate {
  isRestocked?: boolean;
  isProcessed?: boolean;
}

// 库存阈值
const LOW_STOCK_THRESHOLD = 3;

@Entry
@Component
struct Index {
  @State items: Item[] = [];
  @State reminders: Reminder[] = [];
  // 使用单独的@State变量确保UI响应
  @State totalItems: number = 0;
  @State expiringItems: number = 0;
  @State lowStockItems: number = 0;
  @State expiredItems: number = 0;
  @State loading: boolean = false;
  @State isAuthenticated: boolean = false;
  @State bottomSafeHeight: number = 80; // 默认80vp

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
    this.initSystemUtils();
  }

  private async initSystemUtils() {
    await SystemUtils.init(getContext(this));
    this.bottomSafeHeight = SystemUtils.getBottomSafeArea();
    // 设置状态栏属性（浅色背景使用深色文字）
    await SystemUtils.setStatusBarProperties(AppColors.BG_PRIMARY, false);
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
      // 页面头部
      this.PageHeader();

      // 主要内容区域 - 使用Scroll
      Scroll() {
        Column() {
          this.StatsOverview();
          this.TodayReminders();
          this.QuickActions();
          // 底部留白，确保内容不被TabBar遮挡
          Blank().height(100)
        }
        .width('100%')
        .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .width('100%')
      .backgroundColor(AppColors.BG_SECONDARY);

      // TabBar固定在底部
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
      .width(48)
      .height(48)
      .backgroundColor('transparent')
      .borderRadius(AppRadius.ROUND)
      .onClick(() => {
        router.pushUrl({ url: 'pages/Profile' }).catch((error: Error) => {
          console.error('导航失败:', error);
        });
      });
    }
    .width('100%')
    .height(AppSpacing.HEADER_HEIGHT)
    .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder StatsOverview() {
    Row() {
      this.StatsCard(this.totalItems.toString(), '总物品', AppColors.PRIMARY, AppIconConstants.TAB_ITEMS);
      this.StatsCard(this.expiringItems.toString(), '即将过期', AppColors.WARNING, AppIconConstants.ALERT_EXPIRING);
      this.StatsCard(this.lowStockItems.toString(), '库存不足', AppColors.ERROR, AppIconConstants.ALERT_LOW_STOCK);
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

        Text(this.getStatsCardCount(color, count))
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

        if (this.reminders.length > 0) {
          Button('查看全部')
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.PRIMARY)
            .backgroundColor('transparent')
            .height(32)
            .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
            .onClick(() => {
              router.pushUrl({
                url: 'pages/ItemList',
                params: { filterType: 'reminders' }
              }).catch((error: Error) => {
                console.error('导航失败:', error);
              });
            });
        }
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      if (this.reminders.length === 0) {
        // 无提醒状态
        Column() {
          Text('✓')
            .fontSize(48)
            .fontColor(AppColors.SUCCESS)
            .margin({ bottom: AppSpacing.MD });

          Text('暂无提醒')
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ bottom: 4 });

          Text('所有物品状态良好')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY);
        }
        .width('100%')
        .padding({ top: AppSpacing.XL, bottom: AppSpacing.XL });
      } else {
        Column() {
          ForEach(this.reminders, (reminder: Reminder) => {
            this.ReminderCard(reminder);
          }, (reminder: Reminder) => reminder.id);
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.SM)
    .margin({ bottom: AppSpacing.LG });
  }

  @Builder ReminderCard(reminder: Reminder) {
    Row() {
      // 根据类型显示不同图标和颜色
      Image(reminder.type === 'low_stock' ? AppIconConstants.ALERT_LOW_STOCK : AppIconConstants.ALERT_EXPIRING)
        .width(40)
        .height(40)
        .objectFit(ImageFit.Contain)
        .fillColor(reminder.type === 'expired' ? AppColors.ERROR :
                   reminder.type === 'expiring' ? AppColors.WARNING : AppColors.ERROR)
        .margin({ right: AppSpacing.MD });

      Column() {
        Text(reminder.title)
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ bottom: 2 });

        Text(reminder.subtitle)
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY);
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 根据类型显示不同操作按钮
      if (reminder.type === 'low_stock') {
        Button('已补货')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.BG_PRIMARY)
          .backgroundColor(AppColors.SUCCESS)
          .borderRadius(AppRadius.SM)
          .height(32)
          .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
          .onClick(() => {
            this.handleRestocked(reminder);
          });
      } else {
        Button('已处理')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.BG_PRIMARY)
          .backgroundColor(AppColors.SUCCESS)
          .borderRadius(AppRadius.SM)
          .height(32)
          .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
          .onClick(() => {
            this.handledProcessed(reminder);
          });
      }
    }
    .width('100%')
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_SECONDARY)
    .borderRadius(AppRadius.LG)
    .margin({ bottom: AppSpacing.SM })
    .onClick(() => {
      // 点击卡片区域查看详情
      router.pushUrl({
        url: 'pages/ItemDetail',
        params: { itemId: reminder.itemId }
      }).catch((error: Error) => {
        console.error('导航失败:', error);
      });
    });
  }

  /**
   * 处理已补货操作 - 更新物品状态并移除库存不足提醒
   */
  private async handleRestocked(reminder: Reminder) {
    const token = this.authStore?.getToken();
    if (!token) return;

    try {
      // 调用API更新物品的 isRestocked 状态
      const updateData: ItemUpdate = { isRestocked: true };
      await itemStore.updateItem(reminder.itemId, updateData);
      // 从本地提醒列表中移除
      this.reminders = this.reminders.filter(r => r.id !== reminder.id);
    } catch (error) {
      console.error('更新补货状态失败:', error);
    }
  }

  /**
   * 处理已处理操作 - 更新物品状态并移除过期/即将过期提醒
   */
  private async handledProcessed(reminder: Reminder) {
    const token = this.authStore?.getToken();
    if (!token) return;

    try {
      // 调用API更新物品的 isProcessed 状态
      const updateData: ItemUpdate = { isProcessed: true };
      await itemStore.updateItem(reminder.itemId, updateData);
      // 从本地提醒列表中移除
      this.reminders = this.reminders.filter(r => r.id !== reminder.id);
    } catch (error) {
      console.error('更新处理状态失败:', error);
    }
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

  private getStatsCardCount(color: string, fallback: string): string {
    if (color === AppColors.PRIMARY) {
      return this.totalItems.toString();
    }
    if (color === AppColors.WARNING) {
      return this.expiringItems.toString();
    }
    if (color === AppColors.ERROR) {
      return this.lowStockItems.toString();
    }
    return fallback;
  }

  private async loadItems() {
    this.loading = true;
    try {
      const token = this.authStore?.getToken();
      console.log('========== Index: 开始加载数据 ==========');
      console.log('Index: token存在:', !!token);
      if (token) {
        itemStore.setAuthToken(token);
        console.log('Index: token已设置到itemStore');
      }

      // 先加载物品数据，再加载统计数据（避免竞态条件）
      console.log('Index: 开始加载物品数据');
      let fetchedItems: Item[] = [];
      await itemStore.fetchItems();
      fetchedItems = itemStore.getItems();
      this.items = fetchedItems.slice();
      this.applyStatsFromItems(this.items);
      console.log('Index: 物品数据加载完成');

      // 物品数据加载完成后再加载统计数据
      console.log('Index: 开始加载统计数据');
      await this.loadStats();
      console.log('Index: 统计数据加载完成');

      // 使用 getItems() 获取所有物品
      fetchedItems = itemStore.getItems();
      console.log('Index: 从itemStore获取到的物品数量:', fetchedItems.length);

      // 确保 items 被正确更新 - 使用新数组引用
      this.items = fetchedItems.slice();

      console.log('Index: this.items.length:', this.items.length);
      console.log('Index: 开始计算提醒数据');

      // 计算提醒数据（基于物品列表）
      this.calculateReminders();
      console.log('Index: 数据更新完成 ==========');
      console.log('Index: 总数:', this.totalItems, '即将过期:', this.expiringItems, '库存不足:', this.lowStockItems);
    } catch (error) {
      console.error('========== Index: 加载数据失败 ==========');
      console.error('Index: 错误信息:', error);
      this.items = [];
      this.reminders = [];
      this.applyStatsFromItems(this.items);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 加载统计数据
   */
  private async loadStats() {
    const token = this.authStore?.getToken();
    if (!token) {
      console.warn('Index: 无token，跳过统计加载');
      return;
    }

    try {
      console.log('Index: 开始加载统计数据');
      const statsData = await statisticsService.getOverviewStats(token);
      console.log('Index: 统计数据获取成功:', JSON.stringify(statsData));

      // 分别更新每个状态变量，确保UI响应
      this.totalItems = statsData.totalItems ?? 0;
      this.expiringItems = statsData.expiringItems ?? 0;
      this.lowStockItems = statsData.lowStockItems ?? 0;
      this.expiredItems = statsData.expiredItems ?? 0;

      console.log('Index: stats状态已更新, totalItems:', this.totalItems, 'expiringItems:', this.expiringItems, 'lowStockItems:', this.lowStockItems);
    } catch (error) {
      console.error('Index: 加载统计数据失败:', error);
      // 失败时保持默认值
      this.applyStatsFromItems(this.items);
    }
  }

  /**
   * 计算今日提醒（基于物品列表）
   */
  private applyStatsFromItems(items: Item[]) {
    let expiringItems = 0;
    let expiredItems = 0;
    let lowStockItems = 0;
    const today = new Date();

    items.forEach(item => {
      const quantity = typeof item.quantity === 'string' ? parseInt(item.quantity) || 0 : item.quantity;
      if (quantity > 0 && quantity <= LOW_STOCK_THRESHOLD) {
        lowStockItems++;
      }

      if (!item.expiryDate) {
        return;
      }

      const expiryDate = new Date(item.expiryDate);
      const expiryTime = expiryDate.getTime();
      if (isNaN(expiryTime)) {
        return;
      }

      const daysUntilExpiry = Math.ceil((expiryTime - today.getTime()) / (1000 * 60 * 60 * 24));
      if (daysUntilExpiry < 0) {
        expiredItems++;
      } else if (daysUntilExpiry <= 7) {
        expiringItems++;
      }
    });

    this.totalItems = items.length;
    this.expiringItems = expiringItems;
    this.lowStockItems = lowStockItems;
    this.expiredItems = expiredItems;
  }

  private calculateReminders() {
    console.log('Index: calculateReminders 开始，当前物品数量:', this.items.length);
    const today = new Date();
    let skippedCount = 0;
    let expiredCount = 0;
    let expiringCount = 0;
    let lowStockCount = 0;

    const newReminders: Reminder[] = [];

    this.items.forEach(item => {
      // 跳过已处理或已补货的物品
      if (item.isProcessed || item.isRestocked) {
        skippedCount++;
        return;
      }

      // 计算数量
      const quantity = typeof item.quantity === 'string' ? parseInt(item.quantity) || 0 : item.quantity;

      // 检查过期状态（优先检查过期，因为这是更重要的问题）
      if (item.expiryDate) {
        const expiryDate = new Date(item.expiryDate);
        const daysUntilExpiry = Math.ceil((expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));

        // 已过期
        if (daysUntilExpiry < 0) {
          expiredCount++;
          newReminders.push({
            id: `expired-${item.id}`,
            title: `${item.name}已过期`,
            subtitle: `过期${Math.abs(daysUntilExpiry)}天，建议处理`,
            type: 'expired',
            itemId: item.id
          });
        }
        // 即将过期（7天内）
        else if (daysUntilExpiry <= 7) {
          expiringCount++;
          const dayText = daysUntilExpiry === 0 ? '今天' : daysUntilExpiry === 1 ? '明天' : `${daysUntilExpiry}天后`;
          newReminders.push({
            id: `expiring-${item.id}`,
            title: `${item.name}即将过期`,
            subtitle: `${dayText}到期，请尽快使用`,
            type: 'expiring',
            itemId: item.id
          });
        }
      }

      // 检查库存不足（只针对未过期的物品）
      if (quantity <= LOW_STOCK_THRESHOLD && quantity > 0) {
        lowStockCount++;
        newReminders.push({
          id: `stock-${item.id}`,
          title: `${item.name}库存不足`,
          subtitle: `仅剩${quantity}${item.unit || '件'}，建议补货`,
          type: 'low_stock',
          itemId: item.id
        });
      }
    });

    console.log(`Index: 提醒统计 - 跳过: ${skippedCount}, 已过期: ${expiredCount}, 即将过期: ${expiringCount}, 库存不足: ${lowStockCount}`);

    // 按优先级排序：已过期 > 即将过期 > 库存不足
    newReminders.sort((a: Reminder, b: Reminder) => {
      return getPriority(a.type) - getPriority(b.type);
    });

    // 显示所有提醒
    this.reminders = newReminders;

    console.log('Index: calculateReminders 完成 - 提醒数:', this.reminders.length);
  }

  private handleRefresh() {
    this.loadItems();
  }
}

/**
 * 获取提醒类型的优先级值
 */
function getPriority(type: string): number {
  if (type === 'expired') return 0;
  if (type === 'expiring') return 1;
  return 2;
}
