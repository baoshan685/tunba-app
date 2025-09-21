import router from '@ohos.router';
import { ItemCard } from '../components/ItemCard';
import { TabBar } from '../components/TabBar';
import { StyleConstants } from '../common/StyleConstants';
import { ItemStatus, Item } from '../models/ItemModel';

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
    this.loadItems();
  }

  @Builder EmptyMessage() {
    Column() {
      Text('暂无物品')
        .fontSize(StyleConstants.FONT_SIZE_BODY)
        .fontColor(StyleConstants.TEXT_PLACEHOLDER)
        .margin({ bottom: 8 });
      
      Text('点击右上角添加按钮开始添加物品')
        .fontSize(14)
        .fontColor('#9CA3AF')
        .textAlign(TextAlign.Center);
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  build() {
    Column() {
      // 主要内容区域
      Column() {
        // 顶部标题栏
        Row() {
          Image($r('app.media.ic_back'))
            .width(24)
            .height(24)
            .onClick(() => {
              router.back();
            });

          Text('物品管理')
            .fontSize(StyleConstants.FONT_SIZE_TITLE)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center);

          Image($r('app.media.ic_add'))
            .width(24)
            .height(24)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/AddItem'
              });
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor(StyleConstants.BACKGROUND_CARD);

        // 搜索栏
        Row() {
          Row() {
            Image($r('app.media.ic_search'))
              .width(20)
              .height(20)
              .margin({ right: 8 });

            TextInput({ placeholder: '搜索物品名称、品牌或位置' })
              .layoutWeight(1)
              .backgroundColor('transparent')
              .border({ width: 0 })
              .fontSize(14)
              .onChange((value: string) => {
                this.searchKeyword = value;
                this.filterItems();
              });

            if (this.searchKeyword) {
              Image($r('app.media.ic_clear'))
                .width(20)
                .height(20)
                .onClick(() => {
                  this.searchKeyword = '';
                  this.filterItems();
                });
            }
          }
          .width('85%')
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .backgroundColor('#F3F4F6')
          .borderRadius(20);

          // 扫码按钮
          Image($r('app.media.ic_scan'))
            .width(24)
            .height(24)
            .margin({ left: 12 })
            .onClick(() => {
              // 扫码功能
            });
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 12 })
        .backgroundColor('#FFFFFF');

        // 分类标签栏
        Row() {
          Scroll() {
            Row() {
              this.TabItem('全部', '', this.selectedCategory === '');
              this.TabItem('食品', 'food', this.selectedCategory === 'food');
              this.TabItem('日用品', 'cosmetics', this.selectedCategory === 'cosmetics');
              this.TabItem('药品', 'medicine', this.selectedCategory === 'medicine');
              this.TabItem('其他', 'other', this.selectedCategory === 'other');
            }
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off);
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 16 })
        .backgroundColor('#FFFFFF');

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
          .justifyContent(FlexAlign.Center);
        } else if (this.filteredItems.length === 0) {
          this.EmptyMessage();
        } else {
          Column() {
            // 结果统计
            Row() {
              Text(`共找到 ${this.filteredItems.length} 个物品`)
                .fontSize(14)
                .fontColor('#6B7280');

              Blank();

              // 排序按钮
              Row() {
                Text('排序')
                  .fontSize(14)
                  .fontColor('#3B82F6')
                  .margin({ right: 4 });

                Image($r('app.media.ic_sort'))
                  .width(16)
                  .height(16);
              }
              .onClick(() => {
                // 排序功能
              });
            }
            .width('100%')
            .padding({ left: 16, right: 16, bottom: 12 });

            // 物品列表
            List() {
              ForEach(this.filteredItems, (item: Item) => {
                ListItem() {
                  this.EnhancedItemCard(item);
                }
                .margin({ left: 16, right: 16, bottom: 12 });
              });
            }
            .width('100%')
            .layoutWeight(1)
            .onReachEnd(() => {
              // 可以在这里实现分页加载
            });
          }
          .layoutWeight(1);
        }
      }
      .layoutWeight(1)
      .backgroundColor(StyleConstants.BACKGROUND_SECONDARY);

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  @Builder TabItem(title: string, category: string, isSelected: boolean) {
    Text(title)
      .fontSize(14)
      .fontWeight(isSelected ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(isSelected ? '#FFFFFF' : '#6B7280')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .backgroundColor(isSelected ? '#3B82F6' : 'transparent')
      .borderRadius(16)
      .margin({ right: 8 })
      .onClick(() => {
        this.selectedCategory = category;
        this.filterItems();
      });
  }

  @Builder EnhancedItemCard(item: Item) {
    Row() {
      // 物品图标或图片
      Column() {
        Text(this.getCategoryIcon(item.category))
          .fontSize(24);
      }
      .width(48)
      .height(48)
      .backgroundColor('#F3F4F6')
      .borderRadius(8)
      .justifyContent(FlexAlign.Center)
      .margin({ right: 12 });
      
      // 物品信息
      Column() {
        Row() {
          Text(item.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .layoutWeight(1);
          
          // 状态标签
          Text(this.getStatusText(item.status))
            .fontSize(10)
            .fontColor('#FFFFFF')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .backgroundColor(this.getStatusColor(item.status))
            .borderRadius(4);
        }
        .width('100%')
        .margin({ bottom: 4 });
        
        if (item.brand) {
          Text(item.brand)
            .fontSize(14)
            .fontColor('#6B7280')
            .margin({ bottom: 4 });
        }
        
        Row() {
          Text(`📍 ${item.location}`)
            .fontSize(12)
            .fontColor('#9CA3AF')
            .margin({ right: 12 });
          
          Text(`📦 ${item.quantity}${item.unit}`)
            .fontSize(12)
            .fontColor('#9CA3AF');
          
          if (item.expiryDate) {
            Text(`⏰ ${this.formatDate(item.expiryDate)}`)
              .fontSize(12)
              .fontColor('#9CA3AF')
              .margin({ left: 12 });
          }
        }
        .width('100%');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
      
      // 操作按钮
      Image($r('app.media.ic_more'))
        .width(20)
        .height(20)
        .onClick(() => {
          // 更多操作
        });
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .border({ width: 1, color: '#E5E7EB' })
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

  private getCategoryIcon(category: string): string {
    switch (category) {
      case 'food': return '🍎';
      case 'cosmetics': return '🧴';
      case 'medicine': return '💊';
      case 'other': return '📦';
      default: return '📦';
    }
  }

  private getStatusText(status: ItemStatus): string {
    switch (status) {
      case ItemStatus.NORMAL: return '正常';
      case ItemStatus.EXPIRING_SOON: return '即将到期';
      case ItemStatus.EXPIRED: return '已过期';
      case ItemStatus.USED_UP: return '已用完';
      default: return '正常';
    }
  }

  private getStatusColor(status: ItemStatus): string {
    switch (status) {
      case ItemStatus.NORMAL: return '#10B981';
      case ItemStatus.EXPIRING_SOON: return '#F59E0B';
      case ItemStatus.EXPIRED: return '#EF4444';
      case ItemStatus.USED_UP: return '#6B7280';
      default: return '#10B981';
    }
  }

  private formatDate(dateString: string): string {
    const date = new Date(dateString);
    const now = new Date();
    const diffTime = date.getTime() - now.getTime();
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    
    if (diffDays < 0) {
      return `已过期${Math.abs(diffDays)}天`;
    } else if (diffDays === 0) {
      return '今天到期';
    } else if (diffDays <= 7) {
      return `${diffDays}天后到期`;
    } else {
      return date.toLocaleDateString();
    }
  }



  private async loadItems() {
    this.loading = true;
    try {
      // 模拟加载数据
      // 实际项目中应该从itemStore获取数据
      this.items = [
        {
          id: '1',
          name: '牛奶',
          category: 'food',
          quantity: 2,
          unit: '瓶',
          location: '冰箱',
          brand: '蒙牛',
          purchaseDate: '2024-01-15',
          expiryDate: '2024-01-25',
          status: ItemStatus.EXPIRING_SOON,
          createdAt: '2024-01-15T10:30:00Z',
          updatedAt: '2024-01-15T10:30:00Z',
          userId: '1'
        },
        {
          id: '2',
          name: '面包',
          category: 'food',
          quantity: 1,
          unit: '袋',
          location: '厨房',
          brand: '桃李',
          purchaseDate: '2024-01-18',
          expiryDate: '2024-01-22',
          status: ItemStatus.EXPIRING_SOON,
          createdAt: '2024-01-18T14:20:00Z',
          updatedAt: '2024-01-18T14:20:00Z',
          userId: '1'
        },
        {
          id: '3',
          name: '洗发水',
          category: 'cosmetics',
          quantity: 1,
          unit: '瓶',
          location: '卫生间',
          brand: '海飞丝',
          purchaseDate: '2024-01-10',
          status: ItemStatus.NORMAL,
          createdAt: '2024-01-10T09:15:00Z',
          updatedAt: '2024-01-10T09:15:00Z',
          userId: '1'
        }
      ];
      this.filteredItems = this.items;
    } catch (error) {
      console.error('加载物品失败:', error);
    } finally {
      this.loading = false;
    }
  }

  private async onRefresh() {
    this.refreshing = true;
    try {
      await this.loadItems();
    } finally {
      this.refreshing = false;
    }
  }
}