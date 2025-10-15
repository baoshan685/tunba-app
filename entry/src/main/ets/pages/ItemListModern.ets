/**
 * 现代化物品列表页面
 * 采用Material Design 3设计规范
 */

import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { TabBar } from '../components/TabBar';
import { ModernItemCard } from '../components/ModernItemCard';
import { ModernColors, ModernTypography, ModernSpacing, ModernRadius, ModernShadows } from '../common/ModernDesignSystem';
import { StyleConstants } from '../common/StyleConstants';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "../components/CompatibleIcon";
import { Icon } from '../components/IconComponents';
import { Item, ItemStatus } from '../models/ItemModel';
import { ITEM_CATEGORIES } from '../utils/Constants';
import { eventBus } from '../common/EventBus';
import { navigationManager } from '../common/NavigationManager';

interface FilterOption {
  label: string;
  value: string;
  count?: number;
}

@Entry
@Component
struct ItemListModern {
  @State items: Item[] = [];
  @State filteredItems: Item[] = [];
  @State loading: boolean = false;
  @State searchQuery: string = '';
  @State selectedCategory: string = 'all';
  @State selectedStatus: string = 'all';
  @State sortBy: string = 'name';
  @State showFilters: boolean = false;

  private categories: FilterOption[] = [
    { label: '全部', value: 'all' },
    ...ITEM_CATEGORIES.map(cat => ({ label: cat.label, value: cat.value }))
  ];

  private statusOptions: FilterOption[] = [
    { label: '全部', value: 'all' },
    { label: '正常', value: 'normal' },
    { label: '即将过期', value: 'expiring_soon' },
    { label: '已过期', value: 'expired' },
    { label: '低库存', value: 'low' },
    { label: '已用完', value: 'used_up' }
  ];

  private sortOptions: FilterOption[] = [
    { label: '名称', value: 'name' },
    { label: '有效期', value: 'expiryDate' },
    { label: '添加时间', value: 'createdAt' },
    { label: '数量', value: 'quantity' }
  ];

  aboutToAppear() {
    navigationManager.setCurrentPageContext('pages/ItemListModern');
    navigationManager.updateCurrentIndexFromRoute();
    this.loadItems();
  }

  aboutToDisappear() {
    // 清理资源
  }

  private async loadItems() {
    try {
      this.loading = true;
      await itemStore.loadItems();
      this.items = itemStore.items || [];
      this.applyFilters();
    } catch (error) {
      console.error('加载物品失败:', error);
    } finally {
      this.loading = false;
    }
  }

  private applyFilters() {
    let filtered = [...this.items];

    // 应用搜索过滤
    if (this.searchQuery.trim()) {
      const query = this.searchQuery.toLowerCase().trim();
      filtered = filtered.filter(item =>
        item.name.toLowerCase().includes(query) ||
        (item.brand && item.brand.toLowerCase().includes(query)) ||
        item.location.toLowerCase().includes(query) ||
        item.category.toLowerCase().includes(query)
      );
    }

    // 应用分类过滤
    if (this.selectedCategory !== 'all') {
      filtered = filtered.filter(item => item.category === this.selectedCategory);
    }

    // 应用状态过滤
    if (this.selectedStatus !== 'all') {
      filtered = filtered.filter(item => item.status === this.selectedStatus);
    }

    // 应用排序
    filtered.sort((a, b) => {
      switch (this.sortBy) {
        case 'name':
          return a.name.localeCompare(b.name);
        case 'expiryDate':
          if (!a.expiryDate && !b.expiryDate) return 0;
          if (!a.expiryDate) return 1;
          if (!b.expiryDate) return -1;
          return new Date(a.expiryDate).getTime() - new Date(b.expiryDate).getTime();
        case 'createdAt':
          return new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime();
        case 'quantity':
          const aQty = typeof a.quantity === 'string' ? parseFloat(a.quantity) : a.quantity;
          const bQty = typeof b.quantity === 'string' ? parseFloat(b.quantity) : b.quantity;
          return bQty - aQty;
        default:
          return 0;
      }
    });

    this.filteredItems = filtered;
  }

  private navigateToAddItem() {
    router.pushUrl({
      url: 'pages/AddItem'
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  private navigateToItemDetail(item: Item) {
    router.pushUrl({
      url: 'pages/ItemDetail',
      params: { itemId: item.id }
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  build() {
    Column() {
      // 页面头部
      this.ModernPageHeader();

      // 搜索和过滤栏
      this.SearchAndFilterBar();

      // 内容区域
      if (this.loading) {
        this.LoadingView();
      } else if (this.filteredItems.length === 0) {
        this.EmptyState();
      } else {
        this.ItemsList();
      }

      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ModernColors.BACKGROUND_ALT);
  }

  @Builder ModernPageHeader() {
    Row() {
      Column() {
        Text('物品列表')
          .fontSize(ModernTypography.HEADLINE_LARGE)
          .fontWeight(ModernTypography.WEIGHT_BOLD)
          .fontColor(ModernColors.ON_SURFACE);

        Text(`共 ${this.filteredItems.length} 件物品`)
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE_VARIANT);
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 添加物品按钮
      Button() {
        Text('+')
          .fontSize(20)
          .fontColor(ModernColors.ON_PRIMARY);
      }
      .width(44)
      .height(44)
      .backgroundColor(ModernColors.PRIMARY)
      .borderRadius(ModernRadius.FULL)
      .shadow(ModernShadows.MEDIUM)
      .onClick(() => this.navigateToAddItem());
    }
    .width('100%')
    .padding({
      horizontal: ModernSpacing.MD,
      vertical: ModernSpacing.LG
    })
    .backgroundColor(ModernColors.SURFACE)
    .shadow(ModernShadows.LIGHT);
  }

  @Builder SearchAndFilterBar() {
    Column() {
      // 搜索框
      Row() {
        Text('🔍')
          .fontSize(20)
          .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
        .margin({ right: ModernSpacing.SM });

        TextInput({
          placeholder: '搜索物品名称、品牌、位置...',
          text: this.searchQuery
        })
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE)
          .backgroundColor('transparent')
          .layoutWeight(1)
          .onChange((value: string) => {
            this.searchQuery = value;
            this.applyFilters();
          });

        if (this.searchQuery) {
          Button() {
            Text('✕')
              .fontSize(16)
              .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM);
          }
          .width(32)
          .height(32)
          .backgroundColor('transparent')
          .onClick(() => {
            this.searchQuery = '';
            this.applyFilters();
          });
        }
      }
      .width('100%')
      .padding(ModernSpacing.MD)
      .backgroundColor(ModernColors.SURFACE)
      .borderRadius(ModernRadius.MD)
      .margin({ bottom: ModernSpacing.SM });

      // 过滤器行
      Row() {
        // 分类过滤器
        Scroll() {
          Row() {
            ForEach(this.categories, (category: FilterOption) => {
              Button(category.label)
                .fontSize(ModernTypography.BODY_SMALL)
                .fontColor(this.selectedCategory === category.value ?
                  ModernColors.ON_PRIMARY : ModernColors.ON_SURFACE_VARIANT)
                .backgroundColor(this.selectedCategory === category.value ?
                  ModernColors.PRIMARY : ModernColors.SURFACE_CONTAINER)
                .borderRadius(ModernRadius.FULL)
                .padding({
                  horizontal: ModernSpacing.MD,
                  vertical: ModernSpacing.SM
                })
                .margin({ right: ModernSpacing.XS })
                .onClick(() => {
                  this.selectedCategory = category.value;
                  this.applyFilters();
                });
            });
          }
          .padding({ horizontal: ModernSpacing.SM });
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .layoutWeight(1);

        // 筛选按钮
        Button() {
          Text('⚙️')
            .fontSize(20)
            .fontColor(this.showFilters ? ModernColors.ON_PRIMARY : ModernColors.ON_SURFACE_VARIANT);
        }
        .width(44)
        .height(44)
        .backgroundColor(this.showFilters ? ModernColors.PRIMARY : ModernColors.SURFACE_CONTAINER)
        .borderRadius(ModernRadius.MD)
        .margin({ left: ModernSpacing.SM })
        .onClick(() => {
          this.showFilters = !this.showFilters;
        });
      }
      .width('100%');

      // 展开的过滤器面板
      if (this.showFilters) {
        Column() {
          // 状态过滤器
          Row() {
            Text('状态')
              .fontSize(ModernTypography.BODY_MEDIUM)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.ON_SURFACE)
              .margin({ right: ModernSpacing.MD });

            Scroll() {
              Row() {
                ForEach(this.statusOptions, (status: FilterOption) => {
                  Button(status.label)
                    .fontSize(ModernTypography.BODY_SMALL)
                    .fontColor(this.selectedStatus === status.value ?
                      ModernColors.ON_PRIMARY : ModernColors.ON_SURFACE_VARIANT)
                    .backgroundColor(this.selectedStatus === status.value ?
                      ModernColors.PRIMARY : ModernColors.SURFACE_CONTAINER)
                    .borderRadius(ModernRadius.FULL)
                    .padding({
                      horizontal: ModernSpacing.MD,
                      vertical: ModernSpacing.SM
                    })
                    .margin({ right: ModernSpacing.XS })
                    .onClick(() => {
                      this.selectedStatus = status.value;
                      this.applyFilters();
                    });
                });
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .layoutWeight(1);
          }
          .width('100%')
          .margin({ bottom: ModernSpacing.SM });

          // 排序选项
          Row() {
            Text('排序')
              .fontSize(ModernTypography.BODY_MEDIUM)
              .fontWeight(ModernTypography.WEIGHT_MEDIUM)
              .fontColor(ModernColors.ON_SURFACE)
              .margin({ right: ModernSpacing.MD });

            ForEach(this.sortOptions, (sort: FilterOption, index: number) => {
              Button(sort.label)
                .fontSize(ModernTypography.BODY_SMALL)
                .fontColor(this.sortBy === sort.value ?
                  ModernColors.ON_PRIMARY : ModernColors.ON_SURFACE_VARIANT)
                .backgroundColor(this.sortBy === sort.value ?
                  ModernColors.PRIMARY : ModernColors.SURFACE_CONTAINER)
                .borderRadius(ModernRadius.FULL)
                .padding({
                  horizontal: ModernSpacing.MD,
                  vertical: ModernSpacing.SM
                })
                .margin({ right: index < this.sortOptions.length - 1 ? ModernSpacing.XS : 0 })
                .onClick(() => {
                  this.sortBy = sort.value;
                  this.applyFilters();
                });
            });
          }
          .width('100%');
        }
        .width('100%')
        .padding(ModernSpacing.MD)
        .backgroundColor(ModernColors.SURFACE)
        .borderRadius(ModernRadius.MD)
        .margin({ top: ModernSpacing.SM });
      }
    }
    .width('100%')
    .padding({ horizontal: ModernSpacing.MD, vertical: ModernSpacing.SM });
  }

  @Builder LoadingView() {
    Column() {
      Text('加载中...')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT);
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  @Builder EmptyState() {
    Column() {
      Text('📦')
      .fontSize(48)
      .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
      .margin({ bottom: ModernSpacing.MD });

      Text(this.searchQuery ? '没有找到匹配的物品' : '还没有添加任何物品')
        .fontSize(ModernTypography.TITLE_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .margin({ bottom: ModernSpacing.SM });

      Text(this.searchQuery ? '尝试调整搜索条件或过滤器' : '点击右上角的加号添加第一个物品')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT)
        .textAlign(TextAlign.Center)
        .margin({ bottom: ModernSpacing.LG });

      if (!this.searchQuery) {
        Button('添加第一个物品')
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_PRIMARY)
          .backgroundColor(ModernColors.PRIMARY)
          .borderRadius(ModernRadius.LG)
          .padding({
            horizontal: ModernSpacing.LG,
            vertical: ModernSpacing.MD
          })
          .onClick(() => this.navigateToAddItem());
      }
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .padding(ModernSpacing.MD);
  }

  @Builder ItemsList() {
    Column() {
      ForEach(this.filteredItems, (item: Item) => {
        ModernItemCard({
          item: item,
          compact: false,
          onTap: () => this.navigateToItemDetail(item)
        })
        .margin({ bottom: ModernSpacing.SM });
      });
    }
    .width('100%')
    .layoutWeight(1)
    .padding({ horizontal: ModernSpacing.MD, bottom: ModernSpacing.MD });
  }
}