import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { StatsCard } from '../components/StatsCard';
import { TabBar } from '../components/TabBar';
import { StyleConstants } from '../common/StyleConstants';
import { Icon, StatusIcon } from '../components/IconComponents';
import { Item, ItemStatus } from '../models/ItemModel';
import { eventBus } from '../common/EventBus';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import promptAction from '@ohos.prompt';
import { ModernIconConstants } from '../common/ModernIconConstants';

@Entry
@Component
struct Index {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State todayReminders: Item[] = [];
  @State isAuthenticated: boolean = false;

  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;

  aboutToAppear() {
    // 初始化服务和状态检查
    this.initializeServices();

    // 检查登录状态
    this.checkAuthentication().then((isAuthenticated) => {
      // 只有在认证成功后才加载数据
      if (isAuthenticated) {
        this.loadItems();
        this.loadTodayReminders();
      }
    });

    // 监听首页刷新事件
    eventBus.on('refreshHome', this.handleRefresh);

    // 初始化导航状态
    this.initializeNavigation();

    // 检查是否需要刷新数据（从登录页面跳转过来）
    try {
      const params = router.getParams();
      if (params && (params as Record<string, Object>)['refreshData']) {
        console.log('检测到刷新参数，重新加载数据');
        this.loadItems();
        this.loadTodayReminders();
      }
    } catch (error) {
      console.error('获取路由参数失败:', error);
    }
  }

  aboutToDisappear() {
    // 移除事件监听器
    eventBus.off('refreshHome', this.handleRefresh);
  }

  private initializeNavigation() {
    // 在页面显示时更新导航状态
    navigationManager.setCurrentPageContext('pages/Index');
    navigationManager.updateCurrentIndexFromRoute();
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
      // 尝试恢复会话
      await this.authStore.restoreSession();

      // 检查是否已认证
      this.isAuthenticated = this.authStore.isAuthenticated();

      if (!this.isAuthenticated) {
        // 未登录，跳转到登录页面
        console.log('用户未认证，跳转到登录页面');
        this.navigateToLogin();
        return false;
      }

      // 设置 ItemStore 的认证令牌
      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
        console.log('认证令牌已设置');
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
      // 主要内容区域
      Column() {
        // 新的页面头部设计
        this.PageHeader();

        Scroll() {
          Column() {
            // 重新设计的统计概览
            this.StatsOverview();

            // 改进的今日提醒
            this.TodayReminders();

            // 重新设计的快速操作
            this.QuickActions();

            // 底部间距，避免内容被TabBar遮挡
            Blank()
              .height(80)
          }
          .width('100%')
          .padding({ left: 24, right: 24 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off);
      }
      .layoutWeight(1)
      .backgroundColor('#f8fafc');

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  @Builder PageHeader() {
    Row() {
      Column() {
        Text('我的家')
          .fontSize(32)
          .fontWeight(700)
          .fontColor('#0f172b')
          .margin({ bottom: 8 });

        Text('智能管理你的物品')
          .fontSize(14)
          .fontWeight(500)
          .fontColor('#6b7280');
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 用户头像按钮
      Button() {
        Text('👤')
          .fontSize(16)
          .fontColor('#ffffff');
      }
      .width(40)
      .height(40)
      .backgroundColor('transparent')
      .backgroundImage('linear-gradient(135deg, #2b7fff 0%, #9810fa 100%)')
      .borderRadius(20)
      .shadow({
        radius: 10,
        color: 'rgba(0, 0, 0, 0.1)',
        offsetX: 0,
        offsetY: 4
      })
      .onClick(() => {
        console.log('用户头像按钮被点击');
        try {
          router.pushUrl({
            url: 'pages/Profile'
          }).catch((error: Error) => {
            console.error('导航失败:', error);
          });
        } catch (error) {
          console.error('导航异常:', error);
        }
      });
    }
    .width('100%')
    .height(103)
    .padding({ left: 24, right: 24, top: 24, bottom: 24 })
    .backgroundColor('#ffffff')
    .borderRadius(0);
  }

  @Builder StatsOverview() {
    // 统计概览卡片 - 三个独立的圆形统计卡片
    Row() {
      // 总物品
      Column() {
        Text('157')
          .fontSize(40)
          .fontWeight(700)
          .fontColor('#2563eb')
          .margin({ bottom: 12 });

        Text('总物品')
          .fontSize(14)
          .fontWeight(500)
          .fontColor('#6b7280');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .height(68)
      .backgroundColor('#eff6ff')
      .borderRadius(16);

      // 即将过期
      Column() {
        Text('3')
          .fontSize(40)
          .fontWeight(700)
          .fontColor('#f59e0b')
          .margin({ bottom: 12 });

        Text('即将过期')
          .fontSize(14)
          .fontWeight(500)
          .fontColor('#6b7280');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .height(68)
      .backgroundColor('#fef3c7')
      .borderRadius(16)
      .margin({ left: 8, right: 8 });

      // 库存不足
      Column() {
        Text('2')
          .fontSize(40)
          .fontWeight(700)
          .fontColor('#ef4444')
          .margin({ bottom: 12 });

        Text('库存不足')
          .fontSize(14)
          .fontWeight(500)
          .fontColor('#6b7280');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .height(68)
      .backgroundColor('#fee2e2')
      .borderRadius(16);
    }
    .width('100%')
    .height(134)
    .padding({ left: 33, right: 33, top: 33, bottom: 33 })
    .backgroundColor('#ffffff')
    .borderRadius(28)
    .shadow({
      radius: 20,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 8
    })
    .margin({ bottom: 32 });
  }

  @Builder TodayReminders() {
    Column() {
      // 标题行
      Row() {
        Text('今日提醒')
          .fontSize(20)
          .fontWeight(600)
          .fontColor('#0f172b');

        Blank();

        Button('查看全部')
          .fontSize(14)
          .fontWeight(500)
          .fontColor('#155dfc')
          .backgroundColor('transparent')
          .borderRadius(8)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .onClick(() => {
            console.log('查看全部按钮被点击');
            try {
              router.pushUrl({
                url: 'pages/ItemList'
              }).catch((error: Error) => {
                console.error('导航失败:', error);
              });
            } catch (error) {
              console.error('导航异常:', error);
            }
          });
      }
      .width('100%')
      .height(36)
      .margin({ bottom: 24 });

      // 提醒卡片
      Column() {
        // 牛奶即将过期
        this.ReminderCardNew(
          '牛奶即将过期',
          '明天到期，请尽快食用',
          '#fef3c7',
          '#f59e0b',
          '已处理',
          '#f59e0b'
        );

        // 洗发水库存不足
        this.ReminderCardNew(
          '洗发水库存不足',
          '仅剩1瓶，建议补货',
          '#dbeafe',
          '#3b82f6',
          '已补货',
          '#3b82f6'
        );
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .margin({ bottom: 32 });
  }

  @Builder ReminderCardNew(
    title: string,
    subtitle: string,
    iconBgColor: string,
    iconColor: string,
    buttonText: string,
    buttonColor: string
  ) {
    Row() {
      // 图标
      Row() {
        Text('⚠️')
          .fontSize(24)
          .fontColor(iconColor);
      }
      .width(48)
      .height(48)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(iconBgColor)
      .borderRadius(12);

      // 内容
      Column() {
        Text(title)
          .fontSize(18)
          .fontWeight(600)
          .fontColor('#0f172b')
          .margin({ bottom: 8 });

        Text(subtitle)
          .fontSize(14)
          .fontColor('#6b7280');
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 16, right: 16 });

      // 按钮
      Button(buttonText)
        .fontSize(16)
        .fontWeight(500)
        .fontColor(buttonColor)
        .backgroundColor('transparent')
        .border({ width: 1, color: buttonColor })
        .borderRadius(8)
        .padding({ left: 20, right: 20, top: 10, bottom: 10 });
    }
    .width('100%')
    .height(94)
    .padding({ left: 21, right: 21 })
    .backgroundColor('#ffffff')
    .borderRadius(24)
    .shadow({
      radius: 20,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 8
    })
    .margin({ bottom: 16 });
  }

  @Builder QuickActions() {
    Column() {
      // 标题
      Text('快速操作')
        .fontSize(20)
        .fontWeight(600)
        .fontColor('#0f172b')
        .width('100%')
        .margin({ bottom: 24 });

      // 2x2 网格布局
      Column() {
        // 第一行
        Row() {
          // 拍照添加
          this.QuickActionCardNew(
            '拍照添加',
            '📷',
            () => {
              console.log('拍照添加按钮被点击');
              try {
                router.pushUrl({
                  url: 'pages/AddItem',
                  params: { mode: 'camera' }
                }).catch((error: Error) => {
                  console.error('导航失败:', error);
                });
              } catch (error) {
                console.error('导航异常:', error);
              }
            }
          );

          // 订单录入
          this.QuickActionCardNew(
            '订单录入',
            '✏️',
            () => {
              console.log('订单录入按钮被点击');
              try {
                router.pushUrl({
                  url: 'pages/AddItem',
                  params: { mode: 'order' }
                }).catch((error: Error) => {
                  console.error('导航失败:', error);
                });
              } catch (error) {
                console.error('导航异常:', error);
              }
            }
          );
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: 16 });

        // 第二行
        Row() {
          // 搜索物品
          this.QuickActionCardNew(
            '搜索物品',
            '🔍',
            () => {
              console.log('搜索物品按钮被点击');
              try {
                router.pushUrl({
                  url: 'pages/ItemList'
                }).catch((error: Error) => {
                  console.error('导航失败:', error);
                });
              } catch (error) {
                console.error('导航异常:', error);
              }
            }
          );

          // 位置管理
          this.QuickActionCardNew(
            '位置管理',
            '📍',
            () => {
              console.log('位置管理按钮被点击');
              try {
                router.pushUrl({
                  url: 'pages/LocationManagement'
                }).catch((error: Error) => {
                  console.error('导航失败:', error);
                });
              } catch (error) {
                console.error('导航异常:', error);
              }
            }
          );
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween);
      }
      .width('100%');
    }
    .width('100%');
  }

  @Builder QuickActionCardNew(
    title: string,
    icon: Resource | string,
    onClick: () => void
  ) {
    Column() {
      // 图标 - 支持表情符号和资源图标
      if (typeof icon === 'string' && icon.length <= 2) {
        // 表情符号图标
        Text(icon)
          .fontSize(28)
          .margin({ bottom: 16 });
      } else {
        // 资源图标
        Text('📋')
          .fontSize(24)
          .fontColor('#6b7280')
        .margin({ bottom: 16 });
      }

      // 标题
      Text(title)
        .fontSize(16)
        .fontWeight(500)
        .fontColor('#6b7280');
    }
    .width(185)
    .height(128)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#ffffff')
    .borderRadius(24)
    .shadow({
      radius: 20,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 8
    })
    .onClick(onClick);
  }



  private async loadItems() {
    // 检查认证状态
    if (!this.isAuthenticated || !this.authStore) {
      console.log('用户未认证，跳过物品数据加载');
      this.items = [];
      return;
    }

    this.loading = true;
    try {
      console.log('开始加载物品数据...');

      // 确保认证令牌已设置
      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
      }

      await itemStore.fetchItems();
      this.items = itemStore.getFilteredItems();
      console.log('物品数据加载完成，数量:', this.items.length);
    } catch (error) {
      console.error('加载物品失败:', error);
      // 加载失败时显示空列表，不再使用示例数据
      this.items = [];

      // 根据错误类型显示不同的提示
      let errorMessage = '加载物品数据失败，请检查网络连接';
      if (error.message.includes('401') || error.message.includes('未授权')) {
        errorMessage = '登录已过期，请重新登录';
        // 清除认证状态并跳转到登录页面
        await this.authStore.logout();
        this.navigateToLogin();
      } else if (error.message.includes('网络')) {
        errorMessage = '网络连接失败，请检查网络设置';
      }

      promptAction.showToast({
        message: errorMessage,
        duration: 3000
      });
    } finally {
      this.loading = false;
    }
  }

  private async loadTodayReminders() {
    try {
      // 获取今日需要关注的物品（即将过期和已过期）
      this.todayReminders = this.items.filter(item =>
        item.status === ItemStatus.EXPIRING_SOON || item.status === ItemStatus.EXPIRED
      );
    } catch (error) {
      console.error('加载今日提醒失败:', error);
    }
  }

  private handleRefresh() {
    // 处理首页刷新事件
    console.log('首页刷新事件触发');
    this.loadItems();
    this.loadTodayReminders();
  }
}
