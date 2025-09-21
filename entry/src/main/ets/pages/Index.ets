import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { StatsCard } from '../components/StatsCard';
import { FilterBar } from '../components/FilterBar';
import { ItemCard } from '../components/ItemCard';
import { TabBar } from '../components/TabBar';
import { StyleConstants } from '../common/StyleConstants';
import { Item, ItemStatus } from '../models/ItemModel';
import { eventBus } from '../common/EventBus';

@Entry
@Component
struct Index {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State todayReminders: Item[] = [];

  aboutToAppear() {
    this.loadItems();
    this.loadTodayReminders();

    // 监听首页刷新事件
    eventBus.on('refreshHome', this.handleRefresh);
  }

  aboutToDisappear() {
    // 移除事件监听器
    eventBus.off('refreshHome', this.handleRefresh);
  }

  build() {
    Column() {
      // 主要内容区域
      Column() {
        // 顶部标题栏
        Row() {
          Text('家庭物品管理')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .layoutWeight(1);

          Image($r('app.media.ic_notification'))
            .width(24)
            .height(24)
            .onClick(() => {
              // 通知功能
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF');

      Scroll() {
        Column() {
          // 统计概览
          this.StatsOverview();
          
          // 今日提醒
          this.TodayReminders();
          
          // 快速操作
          this.QuickActions();
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off);
        
        // 底部添加按钮
        Row() {
          Button('添加物品')
            .width('100%')
            .height(48)
            .backgroundColor('#3B82F6')
            .fontColor('#FFFFFF')
            .borderRadius(24)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/AddItem'
              });
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF');
      }
      .layoutWeight(1)
      .backgroundColor(StyleConstants.BACKGROUND_SECONDARY);
      
      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  @Builder StatsOverview() {
    Column() {
      Row() {
        Text('物品统计')
          .fontSize(StyleConstants.FONT_SIZE_LARGE)
          .fontWeight(FontWeight.Bold)
          .fontColor(StyleConstants.TEXT_PRIMARY);
      }
      .width('100%')
      .margin({ bottom: 12 });

      Row() {
        StatsCard({
          title: '总物品',
          value: this.items.length,
          icon: '📦',
          color: '#3B82F6'
        })
        .layoutWeight(1)
        .margin({ right: 8 });

        StatsCard({
          title: '即将到期',
          value: this.items.filter(item => item.status === ItemStatus.EXPIRING_SOON).length,
          icon: '⚠️',
          color: '#F59E0B'
        })
        .layoutWeight(1)
        .margin({ left: 4, right: 4 });

        StatsCard({
          title: '已过期',
          value: this.items.filter(item => item.status === ItemStatus.EXPIRED).length,
          icon: '❌',
          color: '#EF4444'
        })
        .layoutWeight(1)
        .margin({ left: 8 });
      }
      .width('100%')
      .height(80)
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .padding(StyleConstants.SPACING_LG)
    .backgroundColor(StyleConstants.BACKGROUND_CARD)
    .borderRadius(StyleConstants.BORDER_RADIUS_LG)
    .margin({ left: 16, right: 16, bottom: 16 });
  }

  @Builder TodayReminders() {
    Column() {
      Row() {
        Text('今日提醒')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937');
        
        Blank();
        
        Text('查看全部')
          .fontSize(14)
          .fontColor('#3B82F6')
          .onClick(() => {
            router.pushUrl({ url: 'pages/ItemList' });
          });
      }
      .width('100%')
      .margin({ bottom: 12 });

      if (this.todayReminders.length === 0) {
        Column() {
          Text('🎉')
            .fontSize(32)
            .margin({ bottom: 8 });
          
          Text('今日无需要关注的物品')
            .fontSize(StyleConstants.FONT_SIZE_CAPTION)
            .fontColor(StyleConstants.TEXT_SECONDARY);
        }
        .width('100%')
        .padding(24)
        .justifyContent(FlexAlign.Center);
      } else {
        ForEach(this.todayReminders.slice(0, 3), (item: Item) => {
          this.ReminderCard(item);
        });
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ left: 16, right: 16, bottom: 16 });
  }

  @Builder ReminderCard(item: Item) {
    Row() {
      Column() {
        Text(item.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
          .margin({ bottom: 4 });
        
        Text(`${item.location} · ${item.quantity}${item.unit}`)
          .fontSize(12)
          .fontColor('#6B7280');
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);
      
      Column() {
        Text(item.status === ItemStatus.EXPIRED ? '已过期' : '即将到期')
          .fontSize(12)
          .fontColor('#FFFFFF')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor(item.status === ItemStatus.EXPIRED ? '#EF4444' : '#F59E0B')
          .borderRadius(4);
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#F9FAFB')
    .borderRadius(8)
    .margin({ bottom: 8 })
    .onClick(() => {
      router.pushUrl({
        url: 'pages/ItemDetail',
        params: { itemId: item.id }
      });
    });
  }

  @Builder QuickActions() {
    Column() {
      Row() {
        Text('快速操作')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937');
      }
      .width('100%')
      .margin({ bottom: 12 });

      Row() {
        // 拍照添加
        this.QuickActionButton('📷', '拍照添加', '#3B82F6', () => {
          router.pushUrl({ url: 'pages/AddItem', params: { mode: 'camera' } });
        });
        
        // 订单录入
        this.QuickActionButton('📋', '订单录入', '#10B981', () => {
          router.pushUrl({ url: 'pages/AddItem', params: { mode: 'order' } });
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 12 });
      
      Row() {
        // 搜索物品
        this.QuickActionButton('🔍', '搜索物品', '#F59E0B', () => {
          router.pushUrl({ url: 'pages/ItemList' });
        });
        
        // 位置管理
        this.QuickActionButton('📍', '位置管理', '#8B5CF6', () => {
          router.pushUrl({ url: 'pages/Settings' });
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ left: 16, right: 16, bottom: 16 });
  }

  @Builder QuickActionButton(icon: string, title: string, color: string, onClick: () => void) {
    Column() {
      Text(icon)
        .fontSize(24)
        .margin({ bottom: 8 });
      
      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F2937');
    }
    .width('48%')
    .padding(16)
    .backgroundColor(color + '10')
    .borderRadius(12)
    .border({ width: 1, color: color + '20' })
    .onClick(onClick);
  }



  private async loadItems() {
    this.loading = true;
    try {
      console.log('开始加载物品数据...');
      await itemStore.fetchItems();
      this.items = itemStore.getFilteredItems();
      console.log('物品数据加载完成，数量:', this.items.length);
    } catch (error) {
      console.error('加载物品失败:', error);
      // 如果加载失败，使用示例数据
      this.items = this.getSampleItems();
      console.log('使用示例数据，数量:', this.items.length);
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

  private getSampleItems(): Item[] {
    // 返回示例数据用于显示
    return [
      {
        id: '1',
        name: '牛奶',
        category: '食品',
        quantity: 2,
        unit: '瓶',
        location: '冰箱',
        brand: '蒙牛',
        purchaseDate: '2024-01-15',
        expiryDate: '2024-01-25',
        status: ItemStatus.EXPIRING_SOON,
        createdAt: '2024-01-15T10:30:00Z',
        updatedAt: '2024-01-15T10:30:00Z',
        userId: '1',
        notes: '',
        image: ''
      },
      {
        id: '2',
        name: '面包',
        category: '食品',
        quantity: 1,
        unit: '袋',
        location: '厨房',
        brand: '桃李',
        purchaseDate: '2024-01-18',
        expiryDate: '2024-01-22',
        status: ItemStatus.EXPIRING_SOON,
        createdAt: '2024-01-18T14:20:00Z',
        updatedAt: '2024-01-18T14:20:00Z',
        userId: '1',
        notes: '',
        image: ''
      },
      {
        id: '3',
        name: '洗发水',
        category: '日用品',
        quantity: 1,
        unit: '瓶',
        location: '卫生间',
        brand: '海飞丝',
        purchaseDate: '2024-01-10',
        status: ItemStatus.NORMAL,
        createdAt: '2024-01-10T09:15:00Z',
        updatedAt: '2024-01-10T09:15:00Z',
        userId: '1',
        notes: '',
        image: ''
      },
      {
        id: '4',
        name: '感冒药',
        category: '药品',
        quantity: 1,
        unit: '盒',
        location: '药箱',
        brand: '白加黑',
        purchaseDate: '2023-12-01',
        expiryDate: '2023-12-15',
        status: ItemStatus.EXPIRED,
        createdAt: '2023-12-01T10:30:00Z',
        updatedAt: '2023-12-01T10:30:00Z',
        userId: '1',
        notes: '',
        image: ''
      },
      {
        id: '5',
        name: '苹果',
        category: '食品',
        quantity: 6,
        unit: '个',
        location: '水果篮',
        brand: '',
        purchaseDate: '2024-01-20',
        expiryDate: '2024-01-28',
        status: ItemStatus.NORMAL,
        createdAt: '2024-01-20T15:30:00Z',
        updatedAt: '2024-01-20T15:30:00Z',
        userId: '1',
        notes: '',
        image: ''
      }
    ];
  }
}