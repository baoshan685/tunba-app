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
import { IconConstants } from '../common/IconConstants';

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
      .backgroundColor('#f8fafc')
      .backgroundImage('linear-gradient(158.92deg, #f8fafc 0%, #eff6ff4d 100%)');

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
          .fontSize(24)
          .fontWeight(600)
          .fontColor('#0f172b')
          .margin({ bottom: 2 });

        Text('智能管理你的物品')
          .fontSize(14)
          .fontColor('#45556c');
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 用户头像按钮
      Button() {
        Icon({
          icon: IconConstants.ICON_USER,
          iconSize: 'small',
          color: '#ffffff'
        });
      }
      .width(40)
      .height(40)
      .backgroundColor('transparent')
      .backgroundImage('linear-gradient(135deg, #2b7fff 0%, #9810fa 100%)')
      .borderRadius(20)
      .shadow({
        radius: 10,
        color: '#0000001a',
        offsetX: 0,
        offsetY: 4
      })
      .onClick(() => {
        console.log('用户头像按钮被点击');
        // TODO: 实现用户功能
      });
    }
    .width('100%')
    .height(103)
    .padding({ left: 24, right: 24 })
    .backgroundColor('#ffffffe5')
    .border({ width: 1, color: '#ffffff33' })
    .borderWidth({ bottom: 1 });
  }

  @Builder StatsOverview() {
    // 新的统计卡片设计 - 单个卡片包含三个统计项
    Row() {
      // 总物品
      Column() {
        Text('157')
          .fontSize(36)
          .fontWeight(600)
          .fontColor('#2563eb')
          .margin({ bottom: 8 });

        Text('总物品')
          .fontSize(14)
          .fontWeight(500)
          .fontColor('#45556c');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center);

      // 即将过期
      Column() {
        Text('3')
          .fontSize(36)
          .fontWeight(600)
          .fontColor('#ff6900')
          .margin({ bottom: 8 });

        Text('即将过期')
          .fontSize(14)
          .fontWeight(500)
          .fontColor('#45556c');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center);

      // 库存不足
      Column() {
        Text('2')
          .fontSize(36)
          .fontWeight(600)
          .fontColor('#ff2056')
          .margin({ bottom: 8 });

        Text('库存不足')
          .fontSize(14)
          .fontWeight(500)
          .fontColor('#45556c');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center);
    }
    .width('100%')
    .height(133)
    .padding({ left: 52, right: 52, top: 32, bottom: 32 })
    .backgroundColor('#ffffffe5')
    .border({ width: 1, color: '#ffffff33' })
    .borderRadius(24)
    .shadow({
      radius: 20,
      color: '#0000001a',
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
          .fontWeight(600)
          .fontColor('#155dfc')
          .backgroundColor('#eff6ff')
          .borderRadius(100)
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
          '#ff8904',
          '#fff7ed',
          '#ffd6a780',
          '已处理',
          '#ff6900'
        );

        // 洗发水库存不足
        this.ReminderCardNew(
          '洗发水库存不足',
          '仅剩1瓶，建议补货',
          '#2b7fff',
          '#eff6ff',
          '#bedbff80',
          '已补货',
          '#155dfc'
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
    cardBgStart: string,
    borderColor: string,
    buttonText: string,
    buttonBgColor: string
  ) {
    Row() {
      // 图标
      Row() {
        Icon({
          icon: IconConstants.ICON_WARNING,
          iconSize: 'medium',
          color: '#ffffff'
        });
      }
      .width(48)
      .height(48)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(iconBgColor)
      .backgroundImage(`linear-gradient(135deg, ${iconBgColor} 0%, ${iconBgColor}dd 100%)`)
      .borderRadius(24)
      .shadow({
        radius: 4,
        color: '#0000001a',
        offsetX: 0,
        offsetY: 2
      });

      // 内容
      Column() {
        Text(title)
          .fontSize(18)
          .fontWeight(600)
          .fontColor('#0f172b')
          .margin({ bottom: 4 });

        Text(subtitle)
          .fontSize(14)
          .fontColor('#45556c');
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 16, right: 16 });

      // 按钮
      Button(buttonText)
        .fontSize(16)
        .fontWeight(600)
        .fontColor('#ffffff')
        .backgroundColor(buttonBgColor)
        .backgroundImage(`linear-gradient(90deg, ${buttonBgColor} 0%, ${buttonBgColor}dd 100%)`)
        .borderRadius(32)
        .padding({ left: 20, right: 20, top: 9, bottom: 11 })
        .shadow({
          radius: 10,
          color: '#0000001a',
          offsetX: 0,
          offsetY: 4
        });
    }
    .width('100%')
    .height(93)
    .padding({ left: 19, right: 19 })
    .backgroundColor(cardBgStart)
    .backgroundImage(`linear-gradient(90deg, ${cardBgStart} 0%, ${cardBgStart}f0 100%)`)
    .border({ width: 1, color: borderColor })
    .borderRadius(32)
    .shadow({
      radius: 10,
      color: '#0000001a',
      offsetX: 0,
      offsetY: 4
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
          // 拍照添加 - 突出显示
          this.QuickActionCardNew(
            '拍照添加',
            IconConstants.QUICK_CAMERA,
            '#155dfc',
            true,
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

          this.QuickActionCardNew(
            '订单录入',
            IconConstants.QUICK_EDIT,
            '#314158',
            false,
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
          this.QuickActionCardNew(
            '搜索物品',
            IconConstants.QUICK_SEARCH,
            '#314158',
            false,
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

          this.QuickActionCardNew(
            '位置管理',
            IconConstants.QUICK_LOCATION,
            '#314158',
            false,
            () => {
              console.log('位置管理按钮被点击');
              // TODO: 实现位置管理功能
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
    iconColor: string,
    isHighlighted: boolean,
    onClick: () => void
  ) {
    Column() {
      // 图标
      Icon({
        icon: icon,
        iconSize: 'large',
        color: isHighlighted ? '#ffffff' : iconColor
      })
      .margin({ bottom: 16 });

      // 标题
      Text(title)
        .fontSize(16)
        .fontWeight(600)
        .fontColor(isHighlighted ? '#ffffff' : iconColor);
    }
    .width(171)
    .height(128)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(isHighlighted ? 'transparent' : '#ffffffe5')
    .backgroundImage(isHighlighted ? 'linear-gradient(126.78deg, #155dfc 0%, #9810fa 100%)' : 'none')
    .border({ width: 1, color: isHighlighted ? 'transparent' : '#ffffff33' })
    .borderRadius(24)
    .shadow({
      radius: 20,
      color: '#0000001a',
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
