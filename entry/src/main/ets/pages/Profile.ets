import router from '@ohos.router';
import { TabBar } from '../components/TabBar';
import { AppIconConstants } from "../common/AppIconConstants";
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore, getGlobalAuthStore } from '../store/AuthStore';
import { itemStore } from '../store/ItemStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { ItemStatus, Item, User } from '../models/ItemModel';
import promptAction from '@ohos.prompt';
import { statisticsService } from '../services/StatisticsService';
import { AppColors, AppSpacing, AppRadius, AppFontSize, AppFontWeight, AppShadow } from '../common/AppDesignSystem';

interface UserInfo {
  avatar: string;
  nickname: string;
  phone: string;
  email: string;
}

interface UserStats {
  totalItems: number;
  categories: number;
  expiringSoon: number;
  daysUsed: number;
}

@Entry
@Component
struct Profile {
  @State private userInfo: UserInfo = {
    avatar: '',
    nickname: '用户昵称',
    phone: '138****8888',
    email: 'user@example.com'
  };

  @State private stats: UserStats = {
    totalItems: 0,
    categories: 0,
    expiringSoon: 0,
    daysUsed: 0
  };

  @State private debugInfo: string = '等待加载数据...';
  @State private isLoading: boolean = false;

  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;

  aboutToAppear() {
    this.initializeServices();
    navigationManager.setCurrentPageContext('pages/Profile');
    navigationManager.updateCurrentIndexFromRoute();
    this.initializeAndLoadData();
  }

  build() {
    Column() {
      // 顶部标题栏
      this.PageHeader();

      // 主要内容区域
      Scroll() {
        Column() {
          // 用户信息卡片
          this.UserCard();

          // 统计卡片
          this.StatsCard();

          // 功能菜单
          this.MenuSection();

          // 底部信息卡片
          this.AppInfoSection();
        }
        .width('100%')
        .padding({ bottom: 100 })
      }
      .layoutWeight(1)
      .backgroundColor(AppColors.BG_SECONDARY)
      .scrollBar(BarState.Off)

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
      Text('我的')
        .fontSize(AppFontSize.XXL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1);

      Button() {
        Image(AppIconConstants.PROFILE_SETTINGS)
          .width(AppIconConstants.ICON_SIZE_MD)
          .height(AppIconConstants.ICON_SIZE_MD)
          .fillColor(AppColors.TEXT_SECONDARY);
      }
      .width(AppSpacing.XL + AppSpacing.SM)
      .height(AppSpacing.XL + AppSpacing.SM)
      .backgroundColor(Color.Transparent)
      .borderRadius(AppRadius.MD)
      .padding(AppSpacing.XS)
      .onClick(() => {
        console.log('设置按钮被点击');
      })
    }
    .width('100%')
    .height(AppSpacing.HEADER_HEIGHT)
    .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
    .backgroundColor(AppColors.BG_PRIMARY)
    .border({ width: { bottom: 1 }, color: AppColors.BORDER_LIGHT });
  }

  @Builder UserCard() {
    Column() {
      // 用户基本信息
      Row() {
        // 头像
        Image(AppIconConstants.ICON_AVATAR)
          .width(AppSpacing.XXL + AppSpacing.XL)
          .height(AppSpacing.XXL + AppSpacing.XL)
          .border({
            width: 1,
            color: AppColors.PRIMARY_LIGHT
          })
          .borderRadius(AppRadius.ROUND)
          .backgroundColor(AppColors.PRIMARY_LIGHT)
          .padding(AppSpacing.SM);

        // 用户信息
        Column() {
          Row() {
            Text(this.userInfo.nickname)
              .fontSize(AppFontSize.XL)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.TEXT_PRIMARY);

            Blank();

            Image(AppIconConstants.ICON_ARROW_RIGHT)
              .width(AppIconConstants.ICON_SIZE_SM)
              .height(AppIconConstants.ICON_SIZE_SM)
              .fillColor(AppColors.TEXT_TERTIARY)
              .rotate({ angle: 180 });
          }
          .width('100%');

          Text(this.userInfo.email)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: AppSpacing.XS });

          // 在线状态
          Row() {
            Circle({ width: AppSpacing.SM, height: AppSpacing.SM })
              .fill(AppColors.SUCCESS);

            Text('在线')
              .fontSize(AppFontSize.XS)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(AppColors.SUCCESS)
              .margin({ left: AppSpacing.XS });
          }
          .margin({ top: AppSpacing.SM })
          .alignItems(VerticalAlign.Center);
        }
        .layoutWeight(1)
        .margin({ left: AppSpacing.MD })
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%')
      .padding(AppSpacing.XL)
      .alignItems(VerticalAlign.Center);

      Divider()
        .color(AppColors.BORDER_LIGHT)
        .strokeWidth(1)
        .margin({ left: 0, right: AppSpacing.XL });

      // 统计数据
      Row() {
        this.StatItem(this.stats.totalItems.toString(), '总物品', AppColors.PRIMARY);
        this.StatItem('85%', '利用率', AppColors.SUCCESS);
        this.StatItem(this.stats.expiringSoon.toString(), '提醒', AppColors.WARNING);
      }
      .width('100%')
      .padding({
        top: AppSpacing.MD,
        bottom: AppSpacing.XL,
        left: AppSpacing.XL,
        right: AppSpacing.XL
      })
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .border({ width: 1, color: AppColors.BORDER_LIGHT })
    .shadow(AppShadow.SM)
    .margin({
      top: AppSpacing.MD,
      left: AppSpacing.MD,
      right: AppSpacing.MD
    });
  }

  @Builder StatItem(value: string, label: string, color: string) {
    Column() {
      Text(this.getUserCardStatValue(color, value))
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(color);

      Text(label)
        .fontSize(AppFontSize.XS)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.XS });
    }
    .alignItems(HorizontalAlign.Center);
  }

  @Builder StatsCard() {
    Row() {
      this.StatCardItem(this.stats.totalItems.toString(), '总物品', AppColors.PRIMARY, AppIconConstants.TAB_ITEMS);
      this.StatCardItem(this.stats.categories.toString(), '分类', AppColors.SUCCESS, AppIconConstants.CATEGORY_FOOD);
      this.StatCardItem(this.stats.expiringSoon.toString(), '即将过期', AppColors.WARNING, AppIconConstants.ALERT_EXPIRING);
      this.StatCardItem(`${this.stats.daysUsed}`, '使用天数', AppColors.INFO, AppIconConstants.TAB_STATS);
    }
    .width('100%')
    .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
    .margin({ top: AppSpacing.MD })
    .justifyContent(FlexAlign.SpaceBetween);
  }

  @Builder StatCardItem(value: string, label: string, color: string, icon: Resource) {
    Column() {
      Image(icon)
        .width(AppIconConstants.ICON_SIZE_LG)
        .height(AppIconConstants.ICON_SIZE_LG)
        .fillColor(color)
        .margin({ bottom: AppSpacing.XS });

      Text(this.getProfileStatCardValue(color, value))
        .fontSize(AppFontSize.LG)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(color);

      Text(label)
        .fontSize(AppFontSize.XS)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.XS });
    }
    .layoutWeight(1)
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.LG)
    .margin({ right: AppSpacing.SM })
    .alignItems(HorizontalAlign.Center);
  }

  @Builder MenuSection() {
    Column() {
      this.MenuItem('编辑资料', '修改个人信息', AppIconConstants.PROFILE_EDIT, () => {
        router.pushUrl({ url: 'pages/EditProfile' });
      });

      this.MenuItem('位置管理', '管理存放位置', AppIconConstants.PROFILE_LOCATION, () => {
        router.pushUrl({ url: 'pages/LocationManagement' });
      });

      this.MenuItem('提醒管理', '管理提醒规则设置', AppIconConstants.PROFILE_REMINDER, () => {
        router.pushUrl({ url: 'pages/ReminderManagement' });
      });

      // this.MenuItem('应用设置', '偏好和配置', AppIconConstants.PROFILE_SETTINGS, () => {
      //   console.log('应用设置');
      // });

      this.MenuItem('帮助中心', '常见问题和支持', AppIconConstants.PROFILE_HELP, () => {
        router.pushUrl({ url: 'pages/HelpCenter' });
      });

      // this.MenuItem('隐私设置', '数据和隐私管理', AppIconConstants.PROFILE_SETTINGS, () => {
      //   console.log('隐私设置');
      // });

      this.MenuItemLogout('退出登录', AppIconConstants.PROFILE_LOGOUT, () => {
        this.handleLogout();
      });
    }
    .width('100%')
    .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
    .margin({ top: AppSpacing.MD });
  }

  private getUserCardStatValue(color: string, fallback: string): string {
    if (color === AppColors.PRIMARY) {
      return this.stats.totalItems.toString();
    }
    if (color === AppColors.WARNING) {
      return this.stats.expiringSoon.toString();
    }
    return fallback;
  }

  private getProfileStatCardValue(color: string, fallback: string): string {
    if (color === AppColors.PRIMARY) {
      return this.stats.totalItems.toString();
    }
    if (color === AppColors.SUCCESS) {
      return this.stats.categories.toString();
    }
    if (color === AppColors.WARNING) {
      return this.stats.expiringSoon.toString();
    }
    if (color === AppColors.INFO) {
      return this.stats.daysUsed.toString();
    }
    return fallback;
  }

  @Builder MenuItem(title: string, subtitle: string, icon: Resource, onClick: () => void) {
    Row() {
      // 图标背景
      Column() {
        Image(icon)
          .width(AppIconConstants.ICON_SIZE_MD)
          .height(AppIconConstants.ICON_SIZE_MD)
          .fillColor(AppColors.TEXT_SECONDARY);
      }
      .width(AppSpacing.XL + AppSpacing.MD)
      .height(AppSpacing.XL + AppSpacing.MD)
      .backgroundColor(AppColors.BG_TERTIARY)
      .border({ width: 1, color: AppColors.BORDER_LIGHT })
      .borderRadius(AppRadius.LG)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center);

      // 文字信息
      Column() {
        Text(title)
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .textAlign(TextAlign.Start)
          .width('100%');

        Text(subtitle)
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ top: AppSpacing.XS })
          .textAlign(TextAlign.Start)
          .width('100%');
      }
      .layoutWeight(1)
      .margin({ left: AppSpacing.MD })
      .alignItems(HorizontalAlign.Start);

      // 右侧箭头
      Image(AppIconConstants.ICON_ARROW_RIGHT)
        .width(AppIconConstants.ICON_SIZE_SM)
        .height(AppIconConstants.ICON_SIZE_SM)
        .fillColor(AppColors.TEXT_TERTIARY)
        .rotate({ angle: 180 });
    }
    .width('100%')
    .height(AppSpacing.XXL + AppSpacing.XL)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .border({ width: 1, color: AppColors.BORDER_LIGHT })
    .shadow(AppShadow.SM)
    .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
    .margin({ bottom: AppSpacing.SM })
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .onClick(onClick);
  }

  @Builder MenuItemLogout(title: string, icon: Resource, onClick: () => void) {
    Row() {
      // 图标背景 - 红色背景用于退出登录
      Column() {
        Image(icon)
          .width(AppIconConstants.ICON_SIZE_MD)
          .height(AppIconConstants.ICON_SIZE_MD)
          .fillColor(AppColors.ERROR);
      }
      .width(AppSpacing.XL + AppSpacing.MD)
      .height(AppSpacing.XL + AppSpacing.MD)
      .backgroundColor(AppColors.ERROR_BG)
      .border({ width: 1, color: AppColors.ERROR_BORDER })
      .borderRadius(AppRadius.LG)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center);

      // 文字信息
      Text(title)
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.ERROR)
        .margin({ left: AppSpacing.MD });

      Blank();

      // 右侧箭头
      Image(AppIconConstants.ICON_ARROW_RIGHT)
        .width(AppIconConstants.ICON_SIZE_SM)
        .height(AppIconConstants.ICON_SIZE_SM)
        .fillColor(AppColors.TEXT_TERTIARY)
        .rotate({ angle: 180 });
    }
    .width('100%')
    .height(AppSpacing.XXL + AppSpacing.XL)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .border({ width: 1, color: AppColors.BORDER_LIGHT })
    .shadow(AppShadow.SM)
    .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .onClick(onClick);
  }

  @Builder AppInfoSection() {
    Column() {
      Text('囤吧')
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .textAlign(TextAlign.Center)
        .width('100%');

      Text('版本 1.0.0')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.SM })
        .textAlign(TextAlign.Center)
        .width('100%');

      Text('© 2026 囤吧 - 您的智能囤货管家')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.XS })
        .textAlign(TextAlign.Center)
        .width('100%');
    }
    .width('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .border({ width: 1, color: AppColors.BORDER_LIGHT })
    .shadow(AppShadow.SM)
    .padding(AppSpacing.XL)
    .margin({
      top: AppSpacing.MD,
      left: AppSpacing.MD,
      right: AppSpacing.MD
    });
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = getGlobalAuthStore();
    if (!this.authStore) {
      this.authStore = createAuthStore(this.storageService);
    }
  }

  private async checkAuthentication() {
    if (!this.authStore) {
      console.error('Profile: AuthStore未初始化');
      this.navigateToLogin();
      return false;
    }

    try {
      console.log('Profile: 开始检查认证状态');
      await this.authStore.restoreSession();

      const isAuthenticated = this.authStore.isAuthenticated();
      console.log('Profile: 认证状态:', isAuthenticated);

      if (!isAuthenticated) {
        console.log('Profile: 未认证，跳转到登录页');
        this.navigateToLogin();
        return false;
      }

      const token = this.authStore.getToken();
      const user = this.authStore.getUser();

      console.log('Profile: Token存在:', !!token);
      console.log('Profile: 用户信息:', user ? JSON.stringify(user) : 'null');

      if (token) {
        itemStore.setAuthToken(token);
        return true;
      }
      return false;
    } catch (error) {
      console.error('Profile: 认证检查失败:', error);
      this.navigateToLogin();
      return false;
    }
  }

  private navigateToLogin() {
    router.replaceUrl({ url: 'pages/Login' }).catch((error: Error) => {
      console.error('导航到登录页面失败:', error);
    });
  }

  private async initializeAndLoadData() {
    this.isLoading = true;
    this.debugInfo = '正在初始化...';

    try {
      const isAuthenticated = await this.checkAuthentication();

      if (!isAuthenticated) {
        this.debugInfo = '认证失败，请重新登录';
        this.isLoading = false;
        return;
      }

      await new Promise<void>(resolve => setTimeout(resolve, 100));
      await this.loadUserInfo();
    } catch (error) {
      console.error('初始化和数据加载失败:', error);
      this.debugInfo = `初始化失败: ${error.message}`;
      this.isLoading = false;
    }
  }

  private async loadUserInfo() {
    if (!this.authStore) {
      this.debugInfo = '错误: 认证服务不可用';
      return;
    }

    this.isLoading = true;
    this.debugInfo = '正在获取用户信息...';

    try {
      console.log('Profile: 开始获取用户信息');

      // 首先尝试从本地存储获取已保存的用户信息
      let currentUser: User | null = this.authStore.getUser();

      if (currentUser) {
        console.log('Profile: 从本地获取到用户信息:', currentUser);
        this.updateUserInfo(currentUser);
      } else {
        console.log('Profile: 本地无用户信息，尝试从API获取');
        // 本地没有用户信息，尝试从API获取
        const maxRetries = 2;
        let currentRetry = 0;

        while (currentRetry < maxRetries && !currentUser) {
          try {
            currentRetry++;
            console.log(`Profile: 第 ${currentRetry} 次尝试获取用户信息`);

            await this.authStore.getCurrentUser();
            currentUser = this.authStore.getUser();

            if (currentUser) {
              console.log('Profile: 成功获取用户信息:', currentUser);
              break;
            } else if (currentRetry < maxRetries) {
              await new Promise<void>(resolve => setTimeout(resolve, 1000));
            }
          } catch (error) {
            console.error(`Profile: 第 ${currentRetry} 次获取失败:`, error);
            if (currentRetry < maxRetries) {
              await new Promise<void>(resolve => setTimeout(resolve, 1000));
            } else {
              throw error instanceof Error ? error : new Error('获取用户信息失败');
            }
          }
        }

        if (currentUser) {
          this.updateUserInfo(currentUser);
        } else {
          throw new Error('无法获取用户信息');
        }
      }

      await this.loadUserStats();

    } catch (error) {
      console.error('Profile: 加载用户信息失败:', error);
      const errorMessage = error instanceof Error ? error.message : String(error);

      if (errorMessage.includes('认证失败') || errorMessage.includes('401') || errorMessage.includes('未授权')) {
        this.debugInfo = '认证失败，请重新登录';
        setTimeout(() => {
          this.navigateToLogin();
        }, 2000);
      } else if (errorMessage.includes('网络连接失败') || errorMessage.includes('网络')) {
        this.debugInfo = '网络连接失败，请检查网络设置';
      } else {
        this.debugInfo = `加载失败: ${errorMessage}`;
      }

      this.userInfo = {
        avatar: '',
        nickname: '加载失败',
        phone: '请重试',
        email: '错误提示'
      };

      promptAction.showToast({
        message: '加载用户信息失败，请重试',
        duration: 3000
      });
    } finally {
      this.isLoading = false;
    }
  }

  private updateUserInfo(currentUser: User) {
    // 优先使用 nickname，其次 username，最后 email 作为显示名称
    const displayName = currentUser.nickname || currentUser.username || currentUser.email || '未知用户';
    const email = currentUser.email || '未设置邮箱';
    const phone = currentUser.phone || '未设置手机号';
    const avatar = currentUser.avatar || '';

    this.userInfo = {
      avatar: avatar,
      nickname: displayName,
      phone: phone,
      email: email
    };

    this.debugInfo = `用户信息已更新: ${displayName} (${email})`;
    console.log('Profile: 用户信息已更新:', this.userInfo);
  }

  private async loadUserStats() {
    try {
      if (!this.authStore || !this.authStore.isAuthenticated()) {
        this.navigateToLogin();
        return;
      }

      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
      } else {
        return;
      }

      let items: Item[] = [];
      let apiSuccess = false;
      try {
        await itemStore.fetchItems();
        items = itemStore.getItems();
        apiSuccess = true;
      } catch (apiError) {
        apiSuccess = false;
        items = await this.loadMockDataForStats();
      }

      this.debugInfo = `获取到 ${items.length} 个物品${apiSuccess ? '(API)' : '(Mock)'}`;

      try {
        const statsData = await statisticsService.getStatistics(token);
        const totalItems = statsData.overview.totalItems;
        const categories = statsData.categories?.length || new Set(items.map(i => i.category)).size;
        const expiringSoon = statsData.overview.expiringItems;
        const daysUsed = this.calculateDaysUsed(items);

        this.stats = { totalItems, categories, expiringSoon, daysUsed };
      } catch (statsError) {
        const totalItems = items.length;
        const categories = new Set(items.map(item => item.category)).size;
        const expiringSoon = this.getExpiringItemsCount(items);
        const daysUsed = this.calculateDaysUsed(items);

        this.stats = { totalItems, categories, expiringSoon, daysUsed };
      }

      if (!apiSuccess) {
        promptAction.showToast({
          message: '当前显示演示数据，请检查网络连接',
          duration: 3000
        });
      }

    } catch (error) {
      console.error('加载统计数据失败:', error);

      if (error.message.includes('认证失败') || error.message.includes('未授权') || error.message.includes('401')) {
        this.navigateToLogin();
        return;
      }

      promptAction.showToast({
        message: '加载数据失败，请重试',
        duration: 3000
      });
    }
  }

  private calculateDaysUsed(items: Item[]): number {
    if (items.length === 0) return 0;

    const oldestItem = items.reduce((oldest, item) => {
      const oldestDate = new Date(oldest.createdAt);
      const currentDate = new Date(item.createdAt);
      return currentDate < oldestDate ? item : oldest;
    }, items[0]);

    const oldestDate = new Date(oldestItem.createdAt);
    const now = new Date();
    const diffTime = Math.abs(now.getTime() - oldestDate.getTime());
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  private async loadMockDataForStats(): Promise<Item[]> {
    const mockItems: Item[] = [
      {
        id: '1',
        name: '苹果',
        category: '水果',
        quantity: 5,
        unit: '个',
        location: '冰箱',
        purchaseDate: new Date(Date.now() - 10 * 24 * 60 * 60 * 1000).toISOString(),
        expiryDate: new Date(Date.now() + 3 * 24 * 60 * 60 * 1000).toISOString(),
        status: ItemStatus.EXPIRING_SOON,
        createdAt: new Date(Date.now() - 10 * 24 * 60 * 60 * 1000).toISOString(),
        updatedAt: new Date().toISOString(),
        userId: '1',
        notes: '新鲜苹果',
        brand: ''
      },
      {
        id: '2',
        name: '牛奶',
        category: '饮品',
        quantity: 1,
        unit: '盒',
        location: '冰箱',
        purchaseDate: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString(),
        expiryDate: new Date(Date.now() + 1 * 24 * 60 * 60 * 1000).toISOString(),
        status: ItemStatus.EXPIRING_SOON,
        createdAt: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString(),
        updatedAt: new Date().toISOString(),
        userId: '1',
        notes: '纯牛奶',
        brand: ''
      },
      {
        id: '3',
        name: '面包',
        category: '主食',
        quantity: 1,
        unit: '袋',
        location: '厨房',
        purchaseDate: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString(),
        expiryDate: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(),
        status: ItemStatus.NORMAL,
        createdAt: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString(),
        updatedAt: new Date().toISOString(),
        userId: '1',
        notes: '全麦面包',
        brand: ''
      },
      {
        id: '4',
        name: '洗发水',
        category: '日用品',
        quantity: 1,
        unit: '瓶',
        location: '浴室',
        purchaseDate: new Date(Date.now() - 15 * 24 * 60 * 60 * 1000).toISOString(),
        expiryDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString(),
        status: ItemStatus.NORMAL,
        createdAt: new Date(Date.now() - 15 * 24 * 60 * 60 * 1000).toISOString(),
        updatedAt: new Date().toISOString(),
        userId: '1',
        notes: '滋润型洗发水',
        brand: ''
      },
      {
        id: '5',
        name: '鸡蛋',
        category: '蛋类',
        quantity: 12,
        unit: '个',
        location: '冰箱',
        purchaseDate: new Date(Date.now() - 20 * 24 * 60 * 60 * 1000).toISOString(),
        expiryDate: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString(),
        status: ItemStatus.EXPIRED,
        createdAt: new Date(Date.now() - 20 * 24 * 60 * 60 * 1000).toISOString(),
        updatedAt: new Date().toISOString(),
        userId: '1',
        notes: '新鲜鸡蛋',
        brand: ''
      }
    ];

    return mockItems;
  }

  private getExpiringItemsCount(items: Item[]): number {
    if (items.length === 0) return 0;

    const now = new Date();
    const sevenDaysFromNow = new Date(now.getTime() + 7 * 24 * 60 * 60 * 1000);
    let expiringCount = 0;

    items.forEach(item => {
      const isExpiringByStatus = item.status === 'expiring' ||
        item.status === 'expiring_soon' ||
        item.status === ItemStatus.EXPIRING_SOON ||
        item.status === ItemStatus.EXPIRING;

      let isExpiringByDate = false;
      if (item.expiryDate) {
        const expiryDate = new Date(item.expiryDate);
        isExpiringByDate = expiryDate <= sevenDaysFromNow && expiryDate >= now;
      }

      if (isExpiringByStatus || isExpiringByDate) {
        expiringCount++;
      }
    });

    return expiringCount;
  }

  private async handleLogout() {
    if (!this.authStore) {
      return;
    }

    try {
      promptAction.showDialog({
        title: '确认退出',
        message: '您确定要退出登录吗？',
        buttons: [
          { text: '取消', color: AppColors.TEXT_SECONDARY },
          { text: '确定', color: AppColors.ERROR }
        ]
      }).then(async (result) => {
        if (result.index === 1) {
          await this.performLogout();
        }
      });
    } catch (error) {
      console.error('显示确认对话框失败:', error);
    }
  }

  private async performLogout() {
    if (!this.authStore) {
      this.navigateToLogin();
      return;
    }

    try {
      await this.authStore.logout();
      promptAction.showToast({
        message: '已成功退出登录',
        duration: 2000
      });
      this.navigateToLogin();
    } catch (error) {
      console.error('退出登录失败:', error);
      try {
        await this.authStore.logout();
      } catch (e) {
        console.error('强制清除状态失败:', e);
      }
      this.navigateToLogin();
    }
  }

  private async refreshUserInfo() {
    promptAction.showToast({
      message: '正在刷新数据...',
      duration: 1000
    });
    await this.loadUserInfo();
    promptAction.showToast({
      message: '数据已刷新',
      duration: 2000
    });
  }
}
