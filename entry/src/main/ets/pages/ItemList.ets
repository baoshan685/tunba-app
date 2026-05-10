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

@Entry
@Component
struct ItemList {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  @State selectedCategory: string = '';
  @State searchKeyword: string = '';
  @State filteredItems: Item[] = [];

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.checkAuthentication();
    this.loadItems();
    navigationManager.setCurrentPageContext('pages/ItemList');
    navigationManager.updateCurrentIndexFromRoute();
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

      TabBar();
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder PageHeader() {
    Row() {
      Text('物品管理')
        .fontSize(AppFontSize.XXL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1);

      // 搜索栏
      Row() {
        Image(AppIconConstants.QUICK_SEARCH)
          .width(16)
          .height(16)
          .objectFit(ImageFit.Contain)
          .fillColor(AppColors.TEXT_TERTIARY)
          .margin({ right: 8 });

        TextInput({ placeholder: '搜索物品...', text: this.searchKeyword })
          .layoutWeight(1)
          .backgroundColor('transparent')
          .border({ width: 0 })
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .placeholderColor(AppColors.TEXT_TERTIARY)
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
          .width(24)
          .height(24)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.ROUND)
          .onClick(() => {
            this.searchKeyword = '';
            this.filterItems();
          });
        }
      }
      .width(180)
      .height(40)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.LG);

      // 添加按钮
      Button() {
        Text('+')
          .fontSize(20)
          .fontColor(AppColors.BG_PRIMARY);
      }
      .width(40)
      .height(40)
      .backgroundColor(AppColors.PRIMARY)
      .borderRadius(AppRadius.ROUND)
      .margin({ left: AppSpacing.MD })
      .onClick(() => {
        navigationManager.navigateToTab(2);
      });
    }
    .width('100%')
    .height(60)
    .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: AppSpacing.MD, bottom: AppSpacing.MD })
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
      .scrollBar(BarState.Off);
    }
    .width('100%')
    .padding({ left: AppSpacing.LG, top: AppSpacing.SM, bottom: AppSpacing.SM })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder CategoryTab(title: string, category: string, isSelected: boolean) {
    Text(title)
      .fontSize(AppFontSize.MD)
      .fontWeight(AppFontWeight.MEDIUM)
      .fontColor(isSelected ? AppColors.BG_PRIMARY : AppColors.TEXT_SECONDARY)
      .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: 6, bottom: 6 })
      .backgroundColor(isSelected ? AppColors.PRIMARY : AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.LG)
      .margin({ right: AppSpacing.SM })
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
    .padding({ top: AppSpacing.SM })
    .onReachEnd(() => {
      // 可以在这里实现分页加载
    });
  }

  @Builder ItemCard(item: Item) {
    Row() {
      // 分类图标
      Image(AppIconConstants.getCategoryIcon(item.category))
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain)
        .margin({ right: AppSpacing.MD });

      // 物品信息
      Column() {
        Text(item.name)
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Text(`${item.location} · ${item.quantity}${item.unit}`)
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ top: 2 });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      // 状态标签
      Text(this.getStatusText(item.status))
        .fontSize(AppFontSize.XS)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(this.getStatusTextColor(item.status))
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 4, bottom: 4 })
        .backgroundColor(this.getStatusBackgroundColor(item.status))
        .borderRadius(AppRadius.SM);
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
