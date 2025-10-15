import router from '@ohos.router';
import { TabBar } from '../components/TabBar';
import { StyleConstants } from '../common/StyleConstants';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "../components/CompatibleIcon";
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore, getGlobalAuthStore } from '../store/AuthStore';
import { itemStore } from '../store/ItemStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { ItemStatus, Item, User } from '../models/ItemModel';
import promptAction from '@ohos.prompt';
import { StatusIcon, Icon } from '../components/IconComponents';
import { statisticsService } from '../services/StatisticsService';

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

  // 调试信息
  @State private debugInfo: string = '等待加载数据...';

  // 加载状态
  @State private isLoading: boolean = false;

  // 重试计数器
  @State private retryCount: number = 0;

  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;

  aboutToAppear() {
    // 初始化服务和状态
    this.initializeServices();

    // 初始化导航状态
    navigationManager.setCurrentPageContext('pages/Profile');
    navigationManager.updateCurrentIndexFromRoute();

    // 先检查认证状态，然后再加载用户信息
    this.initializeAndLoadData();
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('我的')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor('#0F172B')

        Blank()

        // 设置按钮
        Button() {
          Text('⚙️')
            .fontSize(20)
            .fontColor('#666666')
        }
        .width(28)
        .height(28)
        .backgroundColor(Color.Transparent)
        .borderRadius(20)
        .padding(4)
        .onClick(() => {
          // 设置按钮点击事件
          console.log('设置按钮被点击');
        })
      }
      .width('100%')
      .height(61)
      .backgroundColor('#FFFFFF')
      .border({ width: { bottom: 1 }, color: '#E2E8F0' })
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 主要内容区域
      Scroll() {
        Column() {
          // 用户信息卡片
          Column() {
            // 用户基本信息
            Row() {
              // 头像
              Column() {
                Text('👤')
                  .fontSize(32)
              }
              .width(64)
              .height(64)
              .backgroundColor('#EFF6FF')
              .border({ width: 1, color: '#DBEAFE' })
              .borderRadius(32)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)

              // 用户信息
              Column() {
                Row() {
                  Text('张三')
                    .fontSize(18)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#0F172B')

                  Blank()

                  // 右侧箭头
                  Text('➡️')
                    .fontSize(20)
                    .fontColor('#94A3B8')
                }
                .width('100%')

                Text('zhang@example.com')
                  .fontSize(14)
                  .fontColor('#62748E')
                  .margin({ top: 4 })
                  .textAlign(TextAlign.Start)
                  .width('100%')

                // 在线状态
                Row() {
                  Circle({ width: 8, height: 8 })
                    .fill('#00C950')

                  Text('在线')
                    .fontSize(12)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#00A63E')
                    .margin({ left: 8 })
                }
                .margin({ top: 8 })
                .alignItems(VerticalAlign.Center)
              }
              .layoutWeight(1)
              .margin({ left: 16 })
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding(23)
            .alignItems(VerticalAlign.Center)

            // 分割线
            Divider()
              .color('#F1F5F9')
              .strokeWidth(1)
              .margin({ left: 0, right: 25 })

            // 统计数据
            Row() {
              // 总物品
              Column() {
                Text('156')
                  .fontSize(20)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#155DFC')

                Text('总物品')
                  .fontSize(12)
                  .fontColor('#62748E')
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Center)

              // 利用率
              Column() {
                Text('85%')
                  .fontSize(20)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#00A63E')

                Text('利用率')
                  .fontSize(12)
                  .fontColor('#62748E')
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Center)
              .margin({ left: 16 })

              // 提醒
              Column() {
                Text('12')
                  .fontSize(20)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#E17100')

                Text('提醒')
                  .fontSize(12)
                  .fontColor('#62748E')
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Center)
              .margin({ left: 16 })
            }
            .width('100%')
            .padding({ top: 16, bottom: 23, left: 23, right: 25 })
            .justifyContent(FlexAlign.Start)
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius(28)
          .border({ width: 1, color: '#F1F5F9' })
          .shadow({
            radius: 3,
            color: '#0000001A',
            offsetX: 0,
            offsetY: 1
          })
          .margin({ top: 16, left: 16, right: 16 })

          // 功能菜单
          this.MenuSection()

          // 底部信息卡片
          this.AppInfoSection()
        }
        .width('100%')
        .padding({ bottom: 100 }) // 为底部导航留出空间
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#F8FAFC')
      .scrollBar(BarState.Off)

      // 底部导航
      TabBar()
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [['#F8FAFC', 0.0], ['#EFF6FF4D', 1.0]]
    })
  }



  @Builder MenuSection() {
    Column() {
      // 编辑资料
      this.MenuItem('编辑资料', '修改个人信息', '✏️', () => {
        console.log('编辑资料');
      });

      // 位置管理
      this.MenuItem('位置管理', '管理存放位置', '📍', () => {
        console.log('位置管理');
      });

      // 提醒管理
      this.MenuItem('提醒管理', '管理提醒规则设置', '🔔', () => {
        console.log('提醒管理');
      });

      // 应用设置
      this.MenuItem('应用设置', '偏好和配置', '⚙️', () => {
        console.log('应用设置');
      });

      // 帮助中心
      this.MenuItem('帮助中心', '常见问题和支持', '❓', () => {
        console.log('帮助中心');
      });

      // 隐私设置
      this.MenuItem('隐私设置', '数据和隐私管理', '🔒', () => {
        console.log('隐私设置');
      });

      // 退出登录
      this.MenuItemLogout('退出登录', '🚪', () => {
        this.handleLogout();
      });
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
    .margin({ top: 16 })
  }

  @Builder MenuItem(title: string, subtitle: string, icon: Resource | string, onClick: () => void) {
    Row() {
      // 图标背景
      Column() {
        // 优先使用表情符号图标
        if (typeof icon === 'string' && icon.length <= 2) {
          Text(icon)
            .fontSize(20)
            .fontColor('#666666');
        } else {
          Text('📋')
              .fontSize(20)
              .fontColor('#666666')
        }
      }
      .width(40)
      .height(40)
      .backgroundColor('#F8FAFC')
      .border({ width: 1, color: '#F1F5F9' })
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // 文字信息
      Column() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#0F172B')
          .textAlign(TextAlign.Start)
          .width('100%')

        Text(subtitle)
          .fontSize(12)
          .fontColor('#62748E')
          .margin({ top: 4 })
          .textAlign(TextAlign.Start)
          .width('100%')
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)

      // 右侧箭头
      Text('➡️')
        .fontSize(16)
        .fontColor('#94A3B8')
    }
    .width('100%')
    .height(73)
    .backgroundColor('#FFFFFF')
    .borderRadius(28)
    .border({ width: 1, color: '#F1F5F9' })
    .shadow({
      radius: 3,
      color: '#0000001A',
      offsetX: 0,
      offsetY: 1
    })
    .padding({ left: 16, right: 16 })
    .margin({ bottom: 8 })
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .onClick(onClick)
  }

  @Builder MenuItemLogout(title: string, icon: Resource | string, onClick: () => void) {
    Row() {
      // 图标背景 - 红色背景用于退出登录
      Column() {
        // 优先使用表情符号图标
        if (typeof icon === 'string' && icon.length <= 2) {
          Text(icon)
            .fontSize(20)
            .fontColor('#E7000B');
        } else {
          Text('🚪')
              .fontSize(20)
              .fontColor('#E7000B')
        }
      }
      .width(40)
      .height(40)
      .backgroundColor('#FEF2F2')
      .border({ width: 1, color: '#FFE2E2' })
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // 文字信息
      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#E7000B')
        .margin({ left: 12 })

      Blank()

      // 右侧箭头
      Text('➡️')
        .fontSize(16)
        .fontColor('#94A3B8')
    }
    .width('100%')
    .height(73)
    .backgroundColor('#FFFFFF')
    .borderRadius(28)
    .border({ width: 1, color: '#F1F5F9' })
    .shadow({
      radius: 3,
      color: '#0000001A',
      offsetX: 0,
      offsetY: 1
    })
    .padding({ left: 16, right: 16 })
    .margin({ bottom: 8 })
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .onClick(onClick)
  }



  @Builder AppInfoSection() {
    Column() {
      Text('家庭物品管理')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#0F172B')
        .textAlign(TextAlign.Center)
        .width('100%')

      Text('版本 1.0.0')
        .fontSize(14)
        .fontColor('#62748E')
        .margin({ top: 8 })
        .textAlign(TextAlign.Center)
        .width('100%')

      Text('© 2024 Family Manager')
        .fontSize(14)
        .fontColor('#62748E')
        .margin({ top: 4 })
        .textAlign(TextAlign.Center)
        .width('100%')
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(28)
    .border({ width: 1, color: '#F1F5F9' })
    .shadow({
      radius: 3,
      color: '#0000001A',
      offsetX: 0,
      offsetY: 1
    })
    .padding(23)
    .margin({ top: 16, left: 16, right: 16 })
  }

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
      return false;
    }

    try {
      // 尝试恢复会话
      await this.authStore.restoreSession();

      // 检查是否已认证
      const isAuthenticated = this.authStore.isAuthenticated();
      if (!isAuthenticated) {
        // 未登录，跳转到登录页面
        this.navigateToLogin();
        return false;
      }

      // 已认证，设置ItemStore的认证令牌
      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
        console.log('Profile页面: 认证检查完成，已设置ItemStore令牌');
        return true;
      } else {
        console.warn('Profile页面: 认证成功但获取令牌失败');
        return false;
      }
    } catch (error) {
      console.error('Profile页面: 认证检查失败:', error);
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

  private async initializeAndLoadData() {
    console.log('Profile页面: 开始初始化和数据加载...');

    this.isLoading = true;
    this.debugInfo = '正在初始化...';

    try {
      // 首先检查认证状态
      const isAuthenticated = await this.checkAuthentication();

      if (!isAuthenticated) {
        console.log('Profile页面: 认证失败，停止数据加载');
        this.debugInfo = '认证失败，请重新登录';
        this.isLoading = false;
        return;
      }

      console.log('Profile页面: 认证成功，开始加载用户信息...');
      // 等待一小段时间确保认证令牌已经设置到ItemStore
      await new Promise<void>(resolve => setTimeout(resolve, 100));
      await this.loadUserInfo();
    } catch (error) {
      console.error('Profile页面: 初始化和数据加载失败:', error);
      this.debugInfo = `初始化失败: ${error.message}`;
      this.isLoading = false;
    }
  }

  private async loadUserInfo() {
    console.log('Profile页面: 开始加载用户信息...');

    if (!this.authStore) {
      console.error('Profile页面: authStore为空');
      this.debugInfo = '错误: 认证服务不可用';
      return;
    }

    this.isLoading = true;
    this.debugInfo = '正在获取用户信息...';

    try {
      const maxRetries = 3;
      let currentRetry = 0;
      let user: User | null = null;

      // 重试机制获取用户信息
      let currentUser: User | null = null;
      while (currentRetry < maxRetries && !currentUser) {
        try {
          currentRetry++;
          console.log(`Profile页面: 尝试获取用户信息 (第${currentRetry}次)`);

          // 首先尝试获取最新的用户信息
          await this.authStore.getCurrentUser();

          // 获取当前用户信息
          currentUser = this.authStore.getUser();
          console.log('Profile页面: 获取用户信息结果:', currentUser ? '成功' : '失败');

          if (currentUser) {
            console.log('Profile页面: 用户原始数据:', JSON.stringify(currentUser));
            break;
          } else if (currentRetry < maxRetries) {
            console.log(`Profile页面: 用户信息为空，等待重试...`);
            // 等待一段时间再重试
            await new Promise<void>(resolve => setTimeout(resolve, 1000));
          }
        } catch (error) {
          console.error(`Profile页面: 获取用户信息失败 (第${currentRetry}次):`, error);
          if (currentRetry < maxRetries) {
            // 等待一段时间再重试
            await new Promise<void>(resolve => setTimeout(resolve, 1000));
          } else {
            throw new Error(error instanceof Error ? error.message : String(error));
          }
        }
      }
      user = currentUser;

      if (user) {
        console.log('Profile页面: 更新UI用户信息...');
        console.log('Profile页面: 用户对象类型:', typeof user);
        console.log('Profile页面: 用户对象键:', Object.keys(user));

        // 安全地访问用户属性，添加类型检查
        const username = typeof user.username === 'string' ? user.username : 
                        (typeof user.email === 'string' ? user.email : '未知用户');
        const email = typeof user.email === 'string' ? user.email : '未设置邮箱';
        const avatar = typeof user.avatar === 'string' ? user.avatar : '';

        this.userInfo = {
          avatar: avatar,
          nickname: username,
          phone: '未设置手机号',
          email: email
        };

        console.log('Profile页面: 用户信息更新完成:', this.userInfo);
        this.debugInfo = `用户信息已更新: ${username} (${email})`;
      } else {
        console.warn('Profile页面: 重试次数已用完，仍无法获取用户信息');
        this.debugInfo = '警告: 无法获取用户信息，请检查网络连接';

        // 使用默认信息而不是示例信息
        this.userInfo = {
          avatar: '',
          nickname: '加载失败',
          phone: '请重试',
          email: '联系管理员'
        };
      }

      // 加载统计数据
      console.log('Profile页面: 开始加载统计数据...');
      await this.loadUserStats();

    } catch (error) {
      console.error('Profile页面: 加载用户信息失败:', error);
      const errorMessage = error instanceof Error ? error.message : String(error);
      console.error('Profile页面: 错误详情:', errorMessage);

      // 根据错误类型设置不同的提示信息
      if (errorMessage.includes('认证失败') || errorMessage.includes('401') || errorMessage.includes('未授权')) {
        this.debugInfo = '认证失败，请重新登录';
        // 延迟跳转到登录页面
        setTimeout(() => {
          console.log('Profile页面: 认证失败，跳转到登录页面');
          this.navigateToLogin();
        }, 2000);
      } else if (errorMessage.includes('网络连接失败') || errorMessage.includes('网络')) {
        this.debugInfo = '网络连接失败，请检查网络设置';
      } else if (errorMessage.includes('超时')) {
        this.debugInfo = '请求超时，请稍后重试';
      } else {
        this.debugInfo = `加载失败: ${errorMessage}`;
      }

      // 显示错误状态的用户信息
      this.userInfo = {
        avatar: '',
        nickname: '加载失败',
        phone: '请重试',
        email: '错误提示'
      };

      // 显示错误提示
      promptAction.showToast({
        message: '加载用户信息失败，请重试',
        duration: 3000
      });
    } finally {
      this.isLoading = false;
    }
  }

  private async loadUserStats() {
    console.log('Profile页面: 开始加载统计数据...');

    try {
      // 检查认证状态
      if (!this.authStore || !this.authStore.isAuthenticated()) {
        console.warn('Profile页面: 用户未认证，无法加载统计数据');
        this.debugInfo = '用户未认证，请重新登录';
        this.navigateToLogin();
        return;
      }

      // 确保ItemStore有认证令牌
      const token = this.authStore.getToken();
      if (token) {
        console.log('Profile页面: 设置认证令牌到ItemStore');
        itemStore.setAuthToken(token);
      } else {
        console.warn('Profile页面: 获取认证令牌失败');
        this.debugInfo = '认证令牌获取失败，请重新登录';
        return;
      }

      // 1) 先确保物品数据已加载（用于统计fallback和“使用天数”计算）
      let items: Item[] = [];
      let apiSuccess = false;
      try {
        console.log('Profile页面: 正在从ItemStore获取物品数据...');
        await itemStore.fetchItems();
        items = itemStore.getItems();
        apiSuccess = true;
        console.log('Profile页面: API获取成功，物品数量:', items.length);
      } catch (apiError) {
        console.error('Profile页面: API获取失败，尝试使用mock数据:', apiError);
        apiSuccess = false;
        // 使用mock数据作为备选
        items = await this.loadMockDataForStats();
        console.log('Profile页面: 使用mock数据，物品数量:', items.length);
      }

      console.log('Profile页面: 获取到物品数量:', items.length);
      this.debugInfo = `获取到 ${items.length} 个物品${apiSuccess ? '(API)' : '(Mock)'}`;

      // 输出物品详情用于调试
      if (items.length > 0) {
        console.log('Profile页面: 前3个物品详情:');
        items.slice(0, 3).forEach((item, index) => {
          console.log(`物品${index + 1}:`, {
            id: item.id,
            name: item.name,
            category: item.category,
            status: item.status,
            createdAt: item.createdAt,
            expiryDate: item.expiryDate
          });
        });
      } else {
        console.warn('Profile页面: 没有获取到任何物品数据');
      }

      // 2) 优先从统计服务获取概览数据（更接近后端真实统计）
      try {
        const statsData = await statisticsService.getStatistics(token);
        const totalItems = statsData.overview.totalItems;
        const categories = statsData.categories?.length || new Set(items.map(i => i.category)).size;
        const expiringSoon = statsData.overview.expiringItems;
        const daysUsed = this.calculateDaysUsed(items); // 使用已加载的物品计算使用天数

        this.stats = { totalItems, categories, expiringSoon, daysUsed };
        console.log('Profile页面: 使用后端统计服务更新数据:', this.stats);
      } catch (statsError) {
        console.warn('Profile页面: 获取后端统计失败，改为本地计算:', statsError);

        // 本地计算统计数据
        const totalItems = items.length;
        const categories = new Set(items.map(item => item.category)).size;
        const expiringSoon = this.getExpiringItemsCount(items);
        const daysUsed = this.calculateDaysUsed(items);

        this.stats = { totalItems, categories, expiringSoon, daysUsed };
        console.log('Profile页面: 使用本地计算更新数据:', this.stats);
      }

      console.log('Profile页面: 统计数据更新完成:', this.stats);
      this.debugInfo = `统计完成: ${this.stats.totalItems}个物品, ${this.stats.categories}个分类, ${this.stats.expiringSoon}个即将到期`;

      // 如果使用的是mock数据，显示提示
      if (!apiSuccess) {
        promptAction.showToast({
          message: '当前显示演示数据，请检查网络连接',
          duration: 3000
        });
      }

    } catch (error) {
      console.error('Profile页面: 加载统计数据失败:', error);
      console.error('Profile页面: 错误详情:', error.message);

      // 更新调试信息
      this.debugInfo = `加载失败: ${error.message}`;

      // 根据错误类型设置用户友好的错误信息
      if (error.message.includes('认证失败') || error.message.includes('未授权') || error.message.includes('401')) {
        console.log('Profile页面: 检测到认证错误，跳转到登录页面');
        this.navigateToLogin();
        return;
      } else if (error.message.includes('网络连接失败') || error.message.includes('网络')) {
        this.debugInfo = '网络连接失败，请检查网络设置';
      } else if (error.message.includes('超时')) {
        this.debugInfo = '请求超时，请稍后重试';
      } else {
        this.debugInfo = `加载数据失败: ${error.message}`;
      }

      // 显示错误提示
      promptAction.showToast({
        message: '加载数据失败，请重试',
        duration: 3000
      });
    }
  }

  private calculateDaysUsed(items: Item[]): number {
    if (items.length === 0) return 0;

    // 找到最早创建的物品
    const oldestItem = items.reduce((oldest, item) => {
      const oldestDate = new Date(oldest.createdAt);
      const currentDate = new Date(item.createdAt);
      return currentDate < oldestDate ? item : oldest;
    }, items[0]);

    const oldestDate = new Date(oldestItem.createdAt);
    const now = new Date();
    const diffTime = Math.abs(now.getTime() - oldestDate.getTime());
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    return diffDays;
  }

  private async loadMockDataForStats(): Promise<Item[]> {
    console.log('Profile页面: 加载mock数据用于统计...');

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

    console.log('Profile页面: Mock数据加载完成，物品数量:', mockItems.length);
    return mockItems;
  }

  private getExpiringItemsCount(items: Item[]): number {
    if (items.length === 0) return 0;

    const now = new Date();
    const sevenDaysFromNow = new Date(now.getTime() + 7 * 24 * 60 * 60 * 1000);

    let expiringCount = 0;

    items.forEach(item => {
      // 检查状态字段
      const isExpiringByStatus = item.status === 'expiring' || 
                               item.status === 'expiring_soon' || 
                               item.status === ItemStatus.EXPIRING_SOON || 
                               item.status === ItemStatus.EXPIRING;

      // 检查过期日期
      let isExpiringByDate = false;
      if (item.expiryDate) {
        const expiryDate = new Date(item.expiryDate);
        // 如果过期日期在未来7天内或已经过期
        isExpiringByDate = expiryDate <= sevenDaysFromNow && expiryDate >= now;
      }

      // 如果状态或日期任一条件满足，则计算为即将到期
      if (isExpiringByStatus || isExpiringByDate) {
        expiringCount++;
        console.log(`即将到期物品: ${item.name}, 状态: ${item.status}, 过期日期: ${item.expiryDate}`);
      }
    });

    console.log(`Profile页面: 即将到期物品数量: ${expiringCount}/${items.length}`);
    return expiringCount;
  }

  private async handleLogout() {
    if (!this.authStore) {
      return;
    }

    try {
      // 显示确认对话框
      promptAction.showDialog({
        title: '确认退出',
        message: '您确定要退出登录吗？',
        buttons: [
          {
            text: '取消',
            color: '#666666'
          },
          {
            text: '确定',
            color: '#FF4444'
          }
        ]
      }).then(async (result) => {
        if (result.index === 1) { // 用户点击了"确定"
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
      // 调用退出登录
      await this.authStore.logout();

      // 显示退出成功提示
      promptAction.showToast({
        message: '已成功退出登录',
        duration: 2000
      });

      // 跳转到登录页面
      this.navigateToLogin();

    } catch (error) {
      console.error('退出登录失败:', error);

      // 即使退出失败，也清除本地状态并跳转到登录页
      try {
        await this.authStore.logout();
      } catch (e) {
        console.error('强制清除状态失败:', e);
      }

      this.navigateToLogin();
    }
  }

  // 刷新用户信息
  private async refreshUserInfo() {
    console.log('Profile页面: 开始刷新用户信息...');

    // 显示刷新提示
    promptAction.showToast({
      message: '正在刷新数据...',
      duration: 1000
    });

    // 重新加载用户信息
    await this.loadUserInfo();

    // 刷新完成提示
    promptAction.showToast({
      message: '数据已刷新',
      duration: 2000
    });
  }
}