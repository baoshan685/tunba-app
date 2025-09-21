import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { StatsCard } from '../components/StatsCard';
import { ItemStatus, Item } from '../models/ItemModel';
import { TabBar } from '../components/TabBar';
import { StyleConstants } from '../common/StyleConstants';

interface CategoryStat {
  name: string;
  value: string;
  color: string;
}

interface StatItem {
  name: string;
  count: number;
  percentage: number;
  color: string;
}

interface CategoryCount {
  location: string;
  count: number;
}

@Entry
@Component
struct Statistics {
  @State items: Item[] = [];
  @State loading: boolean = false;
  @State timeRange: string = 'month'; // week, month, year

  aboutToAppear() {
    this.loadItems();
  }

  build() {
    Column() {
      // 主要内容区域
      Column() {
        // 顶部标题栏
        Row() {
          Text('统计分析')
            .fontSize(StyleConstants.FONT_SIZE_TITLE)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center);

          Image($r('app.media.ic_export'))
            .width(24)
            .height(24)
            .onClick(() => {
              // 导出统计报告
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor(StyleConstants.BACKGROUND_CARD);

        // 时间范围选择
        Row() {
          Column() {
            Text('本周')
              .fontSize(14)
              .fontWeight(this.timeRange === 'week' ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.timeRange === 'week' ? StyleConstants.PRIMARY_COLOR : StyleConstants.TEXT_SECONDARY)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 });
          }
          .backgroundColor(this.timeRange === 'week' ? StyleConstants.GRAY_50 : 'transparent')
          .borderRadius(16)
          .onClick(() => {
            this.timeRange = 'week';
          });

          Column() {
            Text('本月')
              .fontSize(14)
              .fontWeight(this.timeRange === 'month' ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.timeRange === 'month' ? '#3B82F6' : '#6B7280')
              .padding({ left: 16, right: 16, top: 8, bottom: 8 });
          }
          .backgroundColor(this.timeRange === 'month' ? '#EFF6FF' : 'transparent')
          .borderRadius(16)
          .onClick(() => {
            this.timeRange = 'month';
          });

          Column() {
            Text('本年')
              .fontSize(14)
              .fontWeight(this.timeRange === 'year' ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.timeRange === 'year' ? '#3B82F6' : '#6B7280')
              .padding({ left: 16, right: 16, top: 8, bottom: 8 });
          }
          .backgroundColor(this.timeRange === 'year' ? '#EFF6FF' : 'transparent')
          .borderRadius(16)
          .onClick(() => {
            this.timeRange = 'year';
          });
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 16 })
        .backgroundColor('#FFFFFF');

        Scroll() {
          Column() {
            // 基础统计
            Column() {
              Row() {
                Text('基础统计')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2937')
                  .layoutWeight(1);
                
                Text('查看详情')
                  .fontSize(12)
                  .fontColor('#3B82F6')
                  .onClick(() => {
                    // 查看详细统计
                  });
              }
              .width('100%')
              .margin({ bottom: 12 });

              // 统计卡片网格
              Column() {
                Row() {
                  this.StatCard('📦', '总物品', this.items.length.toString(), '当前总数', '#3B82F6');
                  this.StatCard('✅', '正常物品', this.items.filter(item => item.status === ItemStatus.NORMAL).length.toString(), this.getPercentage(this.items.filter(item => item.status === ItemStatus.NORMAL).length) + '%', '#10B981');
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
                .margin({ bottom: 12 });
                
                Row() {
                  this.StatCard('⚠️', '即将到期', this.items.filter(item => item.status === ItemStatus.EXPIRING_SOON).length.toString(), this.getPercentage(this.items.filter(item => item.status === ItemStatus.EXPIRING_SOON).length) + '%', '#F59E0B');
                  this.StatCard('❌', '已过期', this.items.filter(item => item.status === ItemStatus.EXPIRED).length.toString(), this.getPercentage(this.items.filter(item => item.status === ItemStatus.EXPIRED).length) + '%', '#EF4444');
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween);
              }
              .width('100%');
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ left: 16, right: 16, bottom: 16 });

            // 分类统计
            Column() {
              Row() {
                Text('分类统计')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2937')
                  .layoutWeight(1);
                
                Text('管理分类')
                  .fontSize(12)
                  .fontColor('#3B82F6')
                  .onClick(() => {
                    // 管理分类
                  });
              }
              .width('100%')
              .margin({ bottom: 16 });

              // 分类饼图区域
              this.CategoryChart();
              
              // 分类列表
              Column() {
                ForEach(this.getCategoryStats(), (categoryStat: StatItem) => {
                  Row() {
                    Row() {
                      Circle({ width: 12, height: 12 })
                        .fill(categoryStat.color)
                        .margin({ right: 8 });
                      
                      Text(categoryStat.name)
                        .fontSize(14)
                        .fontColor('#374151')
                        .width('80px');
                    }
                    .alignItems(VerticalAlign.Center);

                    Stack() {
                      // 背景条
                      Row()
                        .width('100%')
                        .height(6)
                        .backgroundColor('#F3F4F6')
                        .borderRadius(3);

                      // 进度条
                      Row()
                        .width(categoryStat.percentage + '%')
                        .height(6)
                        .backgroundColor(categoryStat.color)
                        .borderRadius(3);
                    }
                    .layoutWeight(1)
                    .margin({ left: 12, right: 12 });

                    Column() {
                      Text(categoryStat.count + '个')
                        .fontSize(12)
                        .fontColor('#6B7280');
                      
                      Text(categoryStat.percentage + '%')
                        .fontSize(12)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#374151');
                    }
                    .alignItems(HorizontalAlign.End);
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.Start)
                  .alignItems(VerticalAlign.Center)
                  .padding({ top: 8, bottom: 8 });
                });
              }
              .width('100%');
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ left: 16, right: 16, bottom: 16 });

          // 位置统计
          Column() {
            Text('位置统计')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
              .margin({ bottom: 12 });

            Column() {
              ForEach(this.getLocationStats(), (locationStat: StatItem) => {
                Row() {
                  Text(locationStat.name)
                    .fontSize(14)
                    .fontColor('#374151')
                    .width('80px');

                  Stack() {
                    // 背景条
                    Row()
                      .width('100%')
                      .height(8)
                      .backgroundColor('#F3F4F6')
                      .borderRadius(4);

                    // 进度条
                    Row()
                      .width(locationStat.percentage + '%')
                      .height(8)
                      .backgroundColor(locationStat.color)
                      .borderRadius(4);
                  }
                  .layoutWeight(1);

                  Text(locationStat.count + '个')
                    .fontSize(12)
                    .fontColor('#6B7280')
                    .margin({ left: 8 });

                  Text(locationStat.percentage + '%')
                    .fontSize(12)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#374151')
                    .margin({ left: 4 });
                }
                .width('100%')
                .justifyContent(FlexAlign.Start)
                .alignItems(VerticalAlign.Center)
                .margin({ bottom: 8 });
              });
            }
            .width('100%');
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .margin({ left: 16, right: 16, bottom: 16 });

          // 到期提醒
          Column() {
            Text('即将到期提醒')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
              .margin({ bottom: 12 });

            Column() {
              // 显示即将到期的物品
              ForEach(this.items.filter(item => item.status === ItemStatus.EXPIRING_SOON).slice(0, 5), (item: Item) => {
                Row() {
                  Column() {
                    Text(item.name)
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#374151');

                    Text(item.location)
                      .fontSize(12)
                      .fontColor('#6B7280');
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1);

                  Column() {
                    Text(this.getDaysRemaining(item.expiryDate) + '天后到期')
                      .fontSize(12)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#F59E0B');

                    Text(item.expiryDate)
                      .fontSize(10)
                      .fontColor('#9CA3AF');
                  }
                  .alignItems(HorizontalAlign.End);
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
                .alignItems(VerticalAlign.Center)
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(6)
                .border({ width: 1, color: '#FEE2E2' })
                .margin({ bottom: 8 });
              });

              // 如果没有即将到期的物品
              if (this.items.filter(item => item.status === ItemStatus.EXPIRING_SOON).length === 0) {
                Text('暂无即将到期的物品')
                  .fontSize(14)
                  .fontColor('#6B7280')
                  .textAlign(TextAlign.Center)
                  .margin({ top: 16, bottom: 16 });
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .margin({ left: 16, right: 16, bottom: 32 });
          }
          .width('100%');
          }
          .width('100%');
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off);
      }
      .layoutWeight(1)
      .backgroundColor('#F3F4F6');
      
      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  private async loadItems() {
    this.loading = true;
    try {
      await itemStore.fetchItems();
      this.items = itemStore.getItems();
    } catch (error) {
      console.error('加载物品失败:', error);
    } finally {
      this.loading = false;
    }
  }

  private getPercentage(count: number): number {
    if (this.items.length === 0) return 0;
    return Math.round((count / this.items.length) * 100);
  }

  private getCategoryStats(): StatItem[] {
    const categories: CategoryStat[] = [
      { name: '食品', value: 'food', color: '#3B82F6' },
      { name: '药品', value: 'medicine', color: '#10B981' },
      { name: '化妆品', value: 'cosmetics', color: '#F59E0B' },
      { name: '清洁用品', value: 'cleaning', color: '#EF4444' },
      { name: '其他', value: 'other', color: '#6B7280' }
    ];

    return categories.map(category => {
      const count = this.items.filter(item => item.category === category.value).length;
      const percentage = this.getPercentage(count);
      const stat: StatItem = {
        name: category.name,
        count,
        percentage,
        color: category.color
      };
      return stat;
    }).filter(stat => stat.count > 0);
  }

  private getLocationStats(): StatItem[] {
    const locationCountMap = new Map<string, number>();

    this.items.forEach(item => {
      const location = item.location;
      const currentCount = locationCountMap.get(location) || 0;
      locationCountMap.set(location, currentCount + 1);
    });

    const colors = ['#3B82F6', '#10B981', '#F59E0B', '#EF4444', '#6B7280', '#8B5CF6', '#EC4899', '#14B8A6'];

    const locationStats: StatItem[] = [];
    let index = 0;

    locationCountMap.forEach((count, name) => {
      const stat: StatItem = {
        name,
        count,
        percentage: this.getPercentage(count),
        color: colors[index % colors.length]
      };
      locationStats.push(stat);
      index++;
    });

    return locationStats.sort((a, b) => b.count - a.count);
  }

  private getDaysRemaining(expiryDate: string): number {
    const today = new Date();
    const expiry = new Date(expiryDate);
    const diffTime = expiry.getTime() - today.getTime();
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    return diffDays;
  }

  @Builder StatCard(icon: string, title: string, value: string, subtitle: string, color: string) {
    Column() {
      Row() {
        Text(icon)
          .fontSize(20)
          .margin({ right: 8 });
        
        Column() {
          Text(title)
            .fontSize(12)
            .fontColor('#6B7280')
            .width('100%')
            .margin({ bottom: 2 });
          
          Text(value)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .width('100%')
            .margin({ bottom: 2 });
          
          Text(subtitle)
            .fontSize(10)
            .fontColor('#9CA3AF')
            .width('100%');
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('48%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .border({ width: 1, color: '#F3F4F6' })
    .shadow({ radius: 2, color: '#00000010', offsetX: 0, offsetY: 1 });
  }

  @Builder CategoryChart() {
    Column() {
      // 简化的饼图展示
      Row() {
        ForEach(this.getCategoryStats().slice(0, 5), (categoryStat: StatItem, index: number) => {
          Column() {
            Circle({ width: 40, height: 40 })
              .fill(categoryStat.color)
              .margin({ bottom: 4 });
            
            Text(categoryStat.name)
              .fontSize(10)
              .fontColor('#6B7280')
              .textAlign(TextAlign.Center);
            
            Text(categoryStat.percentage + '%')
              .fontSize(10)
              .fontWeight(FontWeight.Medium)
              .fontColor('#374151')
              .textAlign(TextAlign.Center);
          }
          .width('18%')
          .alignItems(HorizontalAlign.Center);
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .margin({ bottom: 16 });
    }
    .width('100%');
  }
}