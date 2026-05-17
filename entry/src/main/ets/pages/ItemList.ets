import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { AppIconConstants } from '../common/AppIconConstants';
import { AppColors, AppSpacing, AppRadius, AppFontSize, AppFontWeight, AppShadow } from '../common/AppDesignSystem';
import { TabBar } from '../components/TabBar';
import { Item, ItemStatus } from '../models/ItemModel';
import { ITEM_CATEGORIES } from '../utils/Constants';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { SystemUtils } from '../utils/SystemUtils';

const LOW_STOCK_THRESHOLD = 3;

@Entry
@Component
struct ItemList {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  @State selectedCategory: string = '';
  @State searchKeyword: string = '';
  @State filteredItems: Item[] = [];
  @State bottomSafeHeight: number = 80;
  @State filterType: string = 'all';
  @State pageTitle: string = '物品管理';

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.checkFilterType();
    this.checkAuthentication();
    this.loadItems();
    navigationManager.setCurrentPageContext('pages/ItemList');
    navigationManager.updateCurrentIndexFromRoute();
    this.initSystemUtils();
  }

  private checkFilterType() {
    try {
      const params = router.getParams() as Record<string, Object>;
      if (params?.['filterType'] === 'reminders') {
        this.filterType = 'reminders';
        this.pageTitle = '需要关注的物品';
      }
    } catch (error) {
      console.error('获取路由参数失败:', error);
    }
  }

  /**
   * 页面转场动效
   * Tab页面转场 - 轻微淡入淡出
   */
  pageTransition() {
    PageTransitionEnter({
      duration: 200,
      curve: Curve.EaseInOut
    });

    PageTransitionExit({
      duration: 200,
      curve: Curve.EaseInOut
    });
  }

  private async initSystemUtils() {
    await SystemUtils.init(getContext(this));
    this.bottomSafeHeight = SystemUtils.getBottomSafeArea();
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = createAuthStore(this.storageService);
  }

  private async checkAuthentication() {
    if (!this.authStore) {
      this.navigateToLogin();
      return;
    }

    try {
      await this.authStore.restoreSession();
      const isAuthenticated = this.authStore.isAuthenticated();
      if (!isAuthenticated) {
        this.navigateToLogin();
      } else {
        const token = this.authStore.getToken();
        if (token) {
          itemStore.setAuthToken(token);
        }
      }
    } catch (error) {
      console.error('认证检查失败:', error);
      this.navigateToLogin();
    }
  }

  private navigateToLogin() {
    router.replaceUrl({ url: 'pages/Login' }).catch((error: Error) => {
      console.error('导航到登录页面失败:', error);
    });
  }

  build() {
    Column() {
      // 页面头部
      this.PageHeader();

      // 分类标签栏
      this.CategoryBar();

      // 物品列表
      if (this.loading && this.filteredItems.length === 0) {
        this.LoadingView();
      } else if (this.filteredItems.length === 0) {
        this.EmptyView();
      } else {
        this.ItemsList();
      }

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
    Column() {
      // 第一行：标题和添加按钮
      Row() {
        Text(this.pageTitle)
          .fontSize(AppFontSize.XXL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(AppColors.TEXT_PRIMARY);

        Blank();

        // 添加按钮
        Button() {
          Image(AppIconConstants.ICON_ADD_NEW)
            .width(20)
            .height(20)
            .objectFit(ImageFit.Contain)
            .fillColor(AppColors.BG_PRIMARY);
        }
        .width(48)
        .height(48)
        .backgroundColor(Color.Transparent)
        .borderRadius(AppRadius.ROUND)
        .onClick(() => {
          navigationManager.navigateToTab(2);
        });
      }
      .width('100%')
      .margin({ bottom: AppSpacing.SM });

      // 第二行：搜索栏（独占一行，更宽敞）
      Row() {
        Image(AppIconConstants.QUICK_SEARCH)
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain)
          .fillColor(AppColors.TEXT_TERTIARY)
          .margin({ right: AppSpacing.SM });

        TextInput({ placeholder: '搜索物品名称、品牌或位置...', text: this.searchKeyword })
          .layoutWeight(1)
          .backgroundColor('transparent')
          .border({ width: 0 })
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .placeholderColor(AppColors.TEXT_TERTIARY)
          .placeholderFont({ size: AppFontSize.MD })
          .onChange((value: string) => {
            this.searchKeyword = value;
            this.filterItems();
          });

        if (this.searchKeyword) {
          Button() {
            Text('✕')
              .fontSize(14)
              .fontColor(AppColors.TEXT_TERTIARY);
          }
          .width(28)
          .height(28)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.ROUND)
          .margin({ left: AppSpacing.SM })
          .onClick(() => {
            this.searchKeyword = '';
            this.filterItems();
          });
        }
      }
      .width('100%')
      .height(44)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.LG);
    }
    .width('100%')
    .height(AppSpacing.HEADER_HEIGHT_EXPANDED)
    .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: AppSpacing.LG, bottom: AppSpacing.MD })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder CategoryBar() {
    Row() {
      Scroll() {
        Row() {
          this.CategoryTab('全部', '', this.selectedCategory === '');
          ForEach(this.getAvailableCategories(), (category: string) => {
            this.CategoryTab(
              this.getCategoryLabel(category),
              category,
              this.selectedCategory === category
            );
          }, (category: string) => category);
        }
        .padding({ right: AppSpacing.LG });
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%');
    }
    .width('100%')
    .padding({ left: AppSpacing.LG, top: AppSpacing.MD, bottom: AppSpacing.MD })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder CategoryTab(title: string, category: string, isSelected: boolean) {
    Text(title)
      .fontSize(AppFontSize.MD)
      .fontWeight(isSelected ? AppFontWeight.BOLD : AppFontWeight.MEDIUM)
      .fontColor(isSelected ? AppColors.BG_PRIMARY : AppColors.TEXT_SECONDARY)
      .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: 8, bottom: 8 })
      .backgroundColor(isSelected ? AppColors.PRIMARY : AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.XL)
      .margin({ right: AppSpacing.SM })
      .animation({ duration: 200, curve: Curve.EaseInOut })
      .onClick(() => {
        this.selectedCategory = category;
        this.filterItems();
      });
  }

  @Builder LoadingView() {
    Column() {
      LoadingProgress()
        .width(32)
        .height(32)
        .color(AppColors.PRIMARY);

      Text('加载中...')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: AppSpacing.MD });
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  @Builder EmptyView() {
    Column() {
      Image(AppIconConstants.TAB_ITEMS)
        .width(80)
        .height(80)
        .objectFit(ImageFit.Contain)
        .fillColor(AppColors.TEXT_TERTIARY)
        .opacity(0.5);

      Text(this.filterType === 'reminders' ? '无需关注' : '暂无物品')
        .fontSize(AppFontSize.LG)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: AppSpacing.LG });

      Text(this.filterType === 'reminders' ? '所有物品状态良好' : '点击右上角添加按钮开始添加物品')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: AppSpacing.SM });
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  @Builder ItemsList() {
    List() {
      ForEach(this.filteredItems, (item: Item) => {
        ListItem() {
          this.ItemCard(item);
        }
        .margin({ left: AppSpacing.LG, right: AppSpacing.LG, bottom: AppSpacing.MD });
      });
    }
    .width('100%')
    .layoutWeight(1)
    .backgroundColor(AppColors.BG_SECONDARY)
    .padding({ top: AppSpacing.SM, bottom: AppSpacing.LG })
    .onReachEnd(() => {
      // 可以在这里实现分页加载
    });
  }

  @Builder ItemCard(item: Item) {
    Row() {
      // 分类图标（带背景）
      Stack() {
        Image(AppIconConstants.getCategoryIcon(item.category))
          .width(22)
          .height(22)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getCategoryIconColor(item.category));
      }
      .width(38)
      .height(38)
      .backgroundColor(this.getCategoryIconBg(item.category))
      .borderRadius(AppRadius.MD)
      .margin({ right: AppSpacing.SM });

      // 物品信息
      Column() {
        Text(item.name)
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Row() {
          Text(item.location)
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY);

          Text(' · ')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY);

          Text(`${item.quantity}${item.unit}`)
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY);
        }
        .margin({ top: 2 });

        // 状态标签
        Text(this.getStatusText(item.status))
          .fontSize(10)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(this.getStatusTextColor(item.status))
          .padding({ left: 6, right: 6, top: 1, bottom: 1 })
          .backgroundColor(this.getStatusBackgroundColor(item.status))
          .borderRadius(AppRadius.XS)
          .margin({ top: 3 });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      // 右侧箭头
      Text('›')
        .fontSize(20)
        .fontColor(AppColors.TEXT_TERTIARY)
        .opacity(0.5);
    }
    .width('100%')
    .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: AppSpacing.SM, bottom: AppSpacing.SM })
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.LG)
    .shadow(AppShadow.SM)
    .onClick(() => {
      router.pushUrl({
        url: 'pages/ItemDetail',
        params: { itemId: item.id }
      });
    });
  }

  // 获取分类图标颜色
  private getCategoryIconColor(category: string): string {
    switch (category) {
      case 'food': return '#FF6B6B';
      case 'daily':
      case 'daily_use':
      case 'cleaning':
      case 'skincare':
      case 'cosmetics': return '#4ECDC4';
      case 'medicine': return '#45B7D1';
      default: return AppColors.PRIMARY;
    }
  }

  // 获取分类图标背景色
  private getCategoryIconBg(category: string): string {
    switch (category) {
      case 'food': return '#FFE5E5';
      case 'daily':
      case 'daily_use':
      case 'cleaning':
      case 'skincare':
      case 'cosmetics': return '#E5FAF8';
      case 'medicine': return '#E5F4FA';
      default: return AppColors.PRIMARY_BG;
    }
  }

  private filterItems() {
    let filtered = this.getBaseFilteredItems(true);

    if (this.selectedCategory && !this.getAvailableCategories().includes(this.selectedCategory)) {
      this.selectedCategory = '';
    }

    if (this.selectedCategory) {
      filtered = filtered.filter(item => item.category === this.selectedCategory);
    }

    if (this.searchKeyword) {
      const keyword = this.searchKeyword.toLowerCase();
      filtered = filtered.filter(item =>
        item.name.toLowerCase().includes(keyword) ||
        (item.brand && item.brand.toLowerCase().includes(keyword)) ||
        item.location.toLowerCase().includes(keyword)
      );
    }

    this.filteredItems = filtered;
  }

  private getBaseFilteredItems(enableLogs: boolean = false): Item[] {
    let filtered = [...this.items];

    if (this.filterType !== 'reminders') {
      return filtered;
    }

    if (enableLogs) {
      console.log('ItemList: 应用提醒过滤，物品总数:', filtered.length);
    }
    const today = new Date();
    filtered = filtered.filter(item => {
      if (item.isProcessed === true || item.isRestocked === true) {
        if (enableLogs) {
          console.log(`ItemList: 跳过已处理/补货物品: ${item.name}`);
        }
        return false;
      }

      const quantity = typeof item.quantity === 'string' ? parseInt(item.quantity) || 0 : item.quantity;

      if (item.expiryDate) {
        const expiryDate = new Date(item.expiryDate);
        const daysUntilExpiry = Math.ceil((expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));
        if (daysUntilExpiry < 0) {
          if (enableLogs) {
            console.log(`ItemList: 已过期物品: ${item.name}, 过期天数: ${Math.abs(daysUntilExpiry)}`);
          }
          return true;
        }
        if (daysUntilExpiry <= 7) {
          if (enableLogs) {
            console.log(`ItemList: 即将过期物品: ${item.name}, 剩余天数: ${daysUntilExpiry}`);
          }
          return true;
        }
      }

      if (quantity > 0 && quantity <= LOW_STOCK_THRESHOLD) {
        if (enableLogs) {
          console.log(`ItemList: 库存不足物品: ${item.name}, 数量: ${quantity}`);
        }
        return true;
      }

      if (enableLogs) {
        console.log(`ItemList: 正常物品被过滤: ${item.name}, 数量: ${quantity}`);
      }
      return false;
    });
    if (enableLogs) {
      console.log('ItemList: 过滤后物品数:', filtered.length);
    }
    return filtered;
  }

  private getAvailableCategories(): string[] {
    const uniqueCategories = new Set<string>();
    this.getBaseFilteredItems().forEach((item: Item) => {
      const category = (item.category || '').trim();
      if (category) {
        uniqueCategories.add(category);
      }
    });

    return Array.from(uniqueCategories).sort((a: string, b: string) => {
      return this.getCategoryLabel(a).localeCompare(this.getCategoryLabel(b), 'zh-CN');
    });
  }

  private getCategoryLabel(category: string): string {
    const option = ITEM_CATEGORIES.find(item => item.value === category);
    return option ? option.label : category;
  }

  private getStatusText(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal': return '正常';
      case ItemStatus.EXPIRING:
      case 'expiring':
      case 'expiring_soon': return '即将过期';
      case ItemStatus.EXPIRED:
      case 'expired': return '已过期';
      case ItemStatus.USED:
      case 'used':
      case 'used_up': return '库存不足';
      default: return '正常';
    }
  }

  private getStatusTextColor(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal': return AppColors.SUCCESS;
      case ItemStatus.EXPIRING:
      case 'expiring':
      case 'expiring_soon': return AppColors.WARNING;
      case ItemStatus.EXPIRED:
      case 'expired': return AppColors.ERROR;
      case ItemStatus.USED:
      case 'used':
      case 'used_up': return AppColors.ERROR;
      default: return AppColors.SUCCESS;
    }
  }

  private getStatusBackgroundColor(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal': return AppColors.SUCCESS_BG;
      case ItemStatus.EXPIRING:
      case 'expiring':
      case 'expiring_soon': return AppColors.WARNING_BG;
      case ItemStatus.EXPIRED:
      case 'expired': return AppColors.ERROR_BG;
      case ItemStatus.USED:
      case 'used':
      case 'used_up': return AppColors.ERROR_BG;
      default: return AppColors.SUCCESS_BG;
    }
  }

  private async loadItems() {
    this.loading = true;
    try {
      await itemStore.fetchItems();
      this.items = itemStore.getItems();
      this.filterItems();
    } catch (error) {
      console.error('加载物品失败:', error);
    } finally {
      this.loading = false;
    }
  }
}
