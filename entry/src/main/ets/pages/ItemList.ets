import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { AppIconConstants } from '../common/AppIconConstants';
import { AppColors, AppSpacing, AppRadius, AppFontSize, AppFontWeight, AppShadow } from '../common/AppDesignSystem';
import { TabBar } from '../components/TabBar';
import { Item, ItemStatus } from '../models/ItemModel';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { SystemUtils } from '../utils/SystemUtils';

@Entry
@Component
struct ItemList {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  @State selectedCategory: string = '';
  @State searchKeyword: string = '';
  @State filteredItems: Item[] = [];
  @State bottomSafeHeight: number = 80; // 默认80vp

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.checkAuthentication();
    this.loadItems();
    navigationManager.setCurrentPageContext('pages/ItemList');
    navigationManager.updateCurrentIndexFromRoute();
    this.initSystemUtils();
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
        Text('物品管理')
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
          this.CategoryTab('食品', 'food', this.selectedCategory === 'food');
          this.CategoryTab('日用品', 'cosmetics', this.selectedCategory === 'cosmetics');
          this.CategoryTab('药品', 'medicine', this.selectedCategory === 'medicine');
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

      Text('暂无物品')
        .fontSize(AppFontSize.LG)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: AppSpacing.LG });

      Text('点击右上角添加按钮开始添加物品')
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
          .width(28)
          .height(28)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getCategoryIconColor(item.category));
      }
      .width(48)
      .height(48)
      .backgroundColor(this.getCategoryIconBg(item.category))
      .borderRadius(AppRadius.LG)
      .margin({ right: AppSpacing.MD });

      // 物品信息
      Column() {
        Text(item.name)
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Row() {
          Text(item.location)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY);

          Text(' · ')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY);

          Text(`${item.quantity}${item.unit}`)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY);
        }
        .margin({ top: 4 });

        // 状态标签（放在信息下方，更显眼）
        Text(this.getStatusText(item.status))
          .fontSize(AppFontSize.XS)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(this.getStatusTextColor(item.status))
          .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 2, bottom: 2 })
          .backgroundColor(this.getStatusBackgroundColor(item.status))
          .borderRadius(AppRadius.SM)
          .margin({ top: 6 });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      // 右侧箭头
      Text('›')
        .fontSize(24)
        .fontColor(AppColors.TEXT_TERTIARY)
        .opacity(0.5)
        .lineHeight(20);
    }
    .width('100%')
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XL)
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
      case 'cosmetics': return '#4ECDC4';
      case 'medicine': return '#45B7D1';
      default: return AppColors.PRIMARY;
    }
  }

  // 获取分类图标背景色
  private getCategoryIconBg(category: string): string {
    switch (category) {
      case 'food': return '#FFE5E5';
      case 'cosmetics': return '#E5FAF8';
      case 'medicine': return '#E5F4FA';
      default: return AppColors.PRIMARY_BG;
    }
  }

  private filterItems() {
    let filtered = this.items;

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
      this.filteredItems = itemStore.getFilteredItems();
    } catch (error) {
      console.error('加载物品失败:', error);
    } finally {
      this.loading = false;
    }
  }
}
