import router from '@ohos.router';
import { ItemCard } from '../components/ItemCard';
import { TabBar } from '../components/TabBar';
import { StyleConstants } from '../common/StyleConstants';
import { IconConstants } from '../common/IconConstants';
import { CategoryIcon, StatusIcon, Icon } from '../components/IconComponents';
import { ItemStatus, Item } from '../models/ItemModel';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore, getGlobalAuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { itemStore } from '../store/ItemStore';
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

  aboutToAppear() {
    // 初始化服务和认证检查
    this.initializeServices();
    this.checkAuthentication();

    this.loadItems();

    // 初始化导航状态
    navigationManager.setCurrentPageContext('pages/ItemList');
    navigationManager.updateCurrentIndexFromRoute();
  }

  // 服务实例
  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    // 尝试获取全局AuthStore实例
    this.authStore = getGlobalAuthStore();
    if (!this.authStore) {
      this.authStore = createAuthStore(this.storageService);
    }
  }

  private async checkAuthentication() {
    if (!this.authStore) {
      this.navigateToLogin();
      return;
    }

    try {
      // 尝试恢复会话
      await this.authStore.restoreSession();

      // 检查是否已认证
      const isAuthenticated = this.authStore.isAuthenticated();

      if (!isAuthenticated) {
        // 未登录，跳转到登录页面
        this.navigateToLogin();
        return;
      }

      // 已认证，设置ItemStore的认证令牌
      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
      }
    } catch (error) {
      console.error('认证检查失败:', error);
      this.navigateToLogin();
    }
  }

  private navigateToLogin() {
    router.replaceUrl({
      url: 'pages/Login'
    }).catch((error: Error) => {
      console.error('导航到登录页面失败:', error);
    });
  }

  @Builder EmptyMessage() {
    Column() {
      Text('暂无物品')
        .fontSize(StyleConstants.FONT_SIZE_BODY)
        .fontColor(StyleConstants.TEXT_PLACEHOLDER)
        .margin({ bottom: 8 });
      
      Text('点击右上角添加按钮开始添加物品')
        .fontSize(StyleConstants.FONT_SIZE_BODY)
        .fontColor(StyleConstants.TEXT_PLACEHOLDER)
        .textAlign(TextAlign.Center);
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  build() {
    Column() {
      // 状态栏
      Row() {
        Text('9:41')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#0f172b');

        Blank();

        // 信号和电池图标区域
        Row() {
          // 信号强度指示器
          Row() {
            Column().width(4).height(8).backgroundColor('#0f172b').borderRadius(2);
            Column().width(4).height(12).backgroundColor('#0f172b').borderRadius(2).margin({ left: 2 });
            Column().width(4).height(16).backgroundColor('#0f172b').borderRadius(2).margin({ left: 2 });
            Column().width(4).height(20).backgroundColor('#0f172b').borderRadius(2).margin({ left: 2 });
          }
          .margin({ right: 8 });

  
          // 电池图标
          Row() {
            Column()
              .width(16)
              .height(6)
              .backgroundColor('#0f172b')
              .borderRadius(2);
            Column()
              .width(2)
              .height(4)
              .backgroundColor('#0f172b')
              .borderRadius(1)
              .margin({ left: 1 });
          }
          .padding(2)
          .border({ width: 1, color: '#0f172b' })
          .borderRadius(4);
        };

        // 动态岛
        Column()
          .width(128)
          .height(32)
          .backgroundColor('#0f172b')
          .borderRadius(16)
          .position({ x: '50%', y: 8 })
          .translate({ x: '-50%' });
      }
      .width('100%')
      .height(49)
      .padding({ left: 24, right: 24 })
      .backgroundColor('#ffffff')
      .border({ width: { bottom: 1 }, color: '#f1f5f9' });

      // 主要内容区域
      Column() {
        // 页面头部 - 根据Figma设计优化
        Row() {
          Text('物品管理')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor('#0f172b')
            .layoutWeight(1);

          // 圆形蓝色添加按钮
          Column() {
            Image(IconConstants.ICON_ADD)
              .width(20)
              .height(20)
              .fillColor('#ffffff');
          }
          .width(32)
          .height(32)
          .backgroundColor('#eff6ff')
          .borderRadius(16)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            navigationManager.navigateToTab(2); // 导航到添加物品页面
          });
        }
        .width('100%')
        .height(65)
        .padding({ left: 16, right: 16 })
        .backgroundColor('#ffffff')
        .border({ width: { bottom: 1 }, color: '#e2e8f0' });

        // 搜索栏 - 根据Figma设计优化
        Row() {
          Row() {
            Image(IconConstants.ICON_SEARCH)
              .width(16)
              .height(16)
              .margin({ left: 12, right: 8 });

            TextInput({ placeholder: '搜索物品...' })
              .layoutWeight(1)
              .backgroundColor('transparent')
              .border({ width: 0 })
              .fontSize(14)
              .fontColor('#62748e')
              .placeholderColor('#62748e')
              .onChange((value: string) => {
                this.searchKeyword = value;
                this.filterItems();
              });

            if (this.searchKeyword) {
              Column() {
                Image(IconConstants.ICON_CLEAR)
                  .width(16)
                  .height(16);
              }
              .width(24)
              .height(24)
              .justifyContent(FlexAlign.Center)
              .margin({ right: 8 })
              .onClick(() => {
                this.searchKeyword = '';
                this.filterItems();
              });
            }
          }
          .width('100%')
          .height(44)
          .backgroundColor('#f1f5f9')
          .borderRadius(20);
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
        .backgroundColor('#f8fafc');

        // 分类标签栏 - 根据Figma设计优化
        Row() {
          Scroll() {
            Row() {
              this.CategoryTab('全部', '', this.selectedCategory === '');
              this.CategoryTab('食品', 'food', this.selectedCategory === 'food');
              this.CategoryTab('日用品', 'cosmetics', this.selectedCategory === 'cosmetics');
              this.CategoryTab('药品', 'medicine', this.selectedCategory === 'medicine');
            }
            .padding({ right: 93 });
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off);
        }
        .width('100%')
        .padding({ left: 16, bottom: 16 })
        .backgroundColor('#f8fafc');

        // 物品列表区域
        if (this.loading && this.filteredItems.length === 0) {
          Column() {
            LoadingProgress()
              .width(32)
              .height(32);

            Text('加载中...')
              .fontSize(14)
              .fontColor('#6B7280')
              .margin({ top: 8 });
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#f8fafc');
        } else if (this.filteredItems.length === 0) {
          this.EmptyMessage();
        } else {
          Column() {
            // 物品列表
            List() {
              ForEach(this.filteredItems, (item: Item) => {
                ListItem() {
                  this.FigmaItemCard(item);
                }
                .margin({ left: 16, right: 16, bottom: 12 });
              });
            }
            .width('100%')
            .layoutWeight(1)
            .backgroundColor('#f8fafc')
            .onReachEnd(() => {
              // 可以在这里实现分页加载
            });
          }
          .layoutWeight(1)
          .backgroundColor('#f8fafc');
        }
      }
      .layoutWeight(1)
      .backgroundImage('linear-gradient(157.17deg, #f8fafc 0%, #eff6ff4d 100%)', ImageRepeat.NoRepeat)
      .backgroundImageSize(ImageSize.Cover);

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  @Builder CategoryTab(title: string, category: string, isSelected: boolean) {
    Text(title)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor(isSelected ? '#ffffff' : '#45556c')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .backgroundColor(isSelected ? '#155dfc' : '#ffffff')
      .borderRadius(20)
      .border(isSelected ? { width: 0 } : { width: 1, color: '#e2e8f0' })
      .shadow(isSelected ? { 
        radius: 3, 
        color: '#0000001a', 
        offsetX: 0, 
        offsetY: 1 
      } : { 
        radius: 2, 
        color: '#0000001a', 
        offsetX: 0, 
        offsetY: 1 
      })
      .margin({ right: 8 })
      .onClick(() => {
        this.selectedCategory = category;
        this.filterItems();
      });
  }

  @Builder FigmaItemCard(item: Item) {
    Row() {
      // 圆形图标背景 - 48px
      Column() {
        CategoryIcon({
          category: item.category,
          iconSize: 'medium',
          showLabel: false,
          withBackground: false
        });
      }
      .width(48)
      .height(48)
      .backgroundColor('#f8fafc')
      .borderRadius(24)
      .justifyContent(FlexAlign.Center)
      .margin({ right: 12 });
      
      // 物品信息
      Column() {
        // 物品名称
        Text(item.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#0f172b')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ bottom: 4 });
        
        // 详细信息
        Text(`${item.location} · ${item.quantity}${item.unit} · ${this.getItemStatusDescription(item)}`)
          .fontSize(14)
          .fontColor('#62748e')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
      
      // 状态标签
      Text(this.getStatusText(item.status))
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getStatusTextColor(item.status))
        .padding({ left: 12, right: 12, top: 5, bottom: 7 })
        .backgroundColor(this.getStatusBackgroundColor(item.status))
        .border({ width: 1, color: this.getStatusBorderColor(item.status) })
        .borderRadius(20);
    }
    .width('100%')
    .height(81)
    .padding({ left: 15, right: 15 })
    .backgroundColor('#ffffff')
    .borderRadius(28)
    .border({ width: 1, color: '#f1f5f9' })
    .shadow({ 
      radius: 3, 
      color: '#0000001a', 
      offsetX: 0, 
      offsetY: 1 
    })
    .onClick(() => {
      router.pushUrl({
        url: 'pages/ItemDetail',
        params: { itemId: item.id }
      });
    });
  }

  private filterItems() {
    let filtered = this.items;

    // 按分类筛选
    if (this.selectedCategory) {
      filtered = filtered.filter(item => item.category === this.selectedCategory);
    }

    // 按搜索关键词筛选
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

  private getItemStatusDescription(item: Item): string {
    if (item.expiryDate) {
      const date = new Date(item.expiryDate);
      const now = new Date();
      const diffTime = date.getTime() - now.getTime();
      const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
      
      if (diffDays < 0) {
        return `已过期${Math.abs(diffDays)}天`;
      } else if (diffDays === 0) {
        return '今天过期';
      } else if (diffDays === 1) {
        return '明天过期';
      } else if (diffDays <= 7) {
        return `${diffDays}天后过期`;
      } else {
        return '正常';
      }
    }
    return this.getStatusText(item.status);
  }

  private getStatusText(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal': return '正常';
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon': 
      case 'expiring': return '即将过期';
      case ItemStatus.EXPIRED:
      case 'expired': return '已过期';
      case ItemStatus.USED_UP:
      case 'used_up': return '库存不足';
      default: return '正常';
    }
  }

  private getStatusTextColor(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal': return '#008236';
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon':
      case 'expiring': return '#bb4d00';
      case ItemStatus.EXPIRED:
      case 'expired': return '#c10007';
      case ItemStatus.USED_UP:
      case 'used_up': return '#c10007';
      default: return '#008236';
    }
  }

  private getStatusBackgroundColor(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal': return '#f0fdf4';
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon':
      case 'expiring': return '#fffbeb';
      case ItemStatus.EXPIRED:
      case 'expired': return '#fef2f2';
      case ItemStatus.USED_UP:
      case 'used_up': return '#fef2f2';
      default: return '#f0fdf4';
    }
  }

  private getStatusBorderColor(status: ItemStatus | string): string {
    const statusStr = typeof status === 'string' ? status : String(status);
    switch (statusStr) {
      case ItemStatus.NORMAL:
      case 'normal': return '#b9f8cf';
      case ItemStatus.EXPIRING_SOON:
      case 'expiring_soon':
      case 'expiring': return '#fee685';
      case ItemStatus.EXPIRED:
      case 'expired': return '#ffc9c9';
      case ItemStatus.USED_UP:
      case 'used_up': return '#ffc9c9';
      default: return '#b9f8cf';
    }
  }

  private async loadItems() {
    this.loading = true;
    try {
      // 从itemStore获取真实的后端数据
      await itemStore.fetchItems();
      this.items = itemStore.getItems();
      this.filteredItems = itemStore.getFilteredItems();

      console.log(`成功加载 ${this.items.length} 个物品`);
    } catch (error) {
      console.error('加载物品失败:', error);

      // 显示友好的错误提示
      if (error.message.includes('认证失败') || error.message.includes('未授权')) {
        // 认证失败，跳转到登录页面
        this.navigateToLogin();
      }
    } finally {
      this.loading = false;
    }
  }

  private async onRefresh() {
    this.refreshing = true;
    try {
      // 重新加载数据
      await itemStore.fetchItems();
      this.items = itemStore.getItems();
      this.filteredItems = itemStore.getFilteredItems();

      // 重新应用当前筛选条件
      this.filterItems();
    } catch (error) {
      console.error('刷新物品失败:', error);
    } finally {
      this.refreshing = false;
    }
  }
}