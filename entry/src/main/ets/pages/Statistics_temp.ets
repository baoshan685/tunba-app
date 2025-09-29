import router from '@ohos.router';
import { itemStore } from '../store/ItemStore';
import { StatsCard } from '../components/StatsCard';
import { ItemStatus, Item } from '../models/ItemModel';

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
      // 顶部标题栏
      Row() {
        Text('统计分析')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .layoutWeight(1);
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF');

      // 时间范围选择
      Row() {
        Column() {
          Text('本周')
            .fontSize(14)
            .fontWeight(this.timeRange === 'week' ? FontWeight.Medium : FontWeight.Normal)
            .fontColor(this.timeRange === 'week' ? '#3B82F6' : '#6B7280')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 });
        }
        .backgroundColor(this.timeRange === 'week' ? '#EFF6FF' : 'transparent')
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
            Text('基础统计')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
              .margin({ bottom: 12 });

            Row() {
              StatsCard({
                title: '总物品',
                value: this.items.length,
                subtitle: '当前总数',
                icon: 'app.media.ic_list',
                color: '#3B82F6'
              });

              StatsCard({
                title: '正常物品',
                value: this.items.filter(item => item.status === ItemStatus.NORMAL).length,
                subtitle: this.getPercentage(this.items.filter(item => item.status === ItemStatus.NORMAL).length) + '%',
                icon: 'app.media.ic_add',
                color: '#10B981'
              });

              StatsCard({
                title: '即将到期',
                value: this.items.filter(item => item.status === ItemStatus.EXPIRING_SOON).length,
                subtitle: this.getPercentage(this.items.filter(item => item.status === ItemStatus.EXPIRING_SOON).length) + '%',
                icon: 'app.media.ic_notification',
                color: '#F59E0B'
              });

              StatsCard({
                title: '已过期',
                value: this.items.filter(item => item.status === ItemStatus.EXPIRED).length,
                subtitle: this.getPercentage(this.items.filter(item => item.status === ItemStatus.EXPIRED).length) + '%',
                icon: 'app.media.ic_clear',
                color: '#EF4444'
              });
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween);
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .margin({ left: 16, right: 16, bottom: 16 });

          // 分类统计
          Column() {
            Text('分类统计')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
              .margin({ bottom: 12 });

            Column() {
              ForEach(this.getCategoryStats(), (categoryStat: StatItem) => {
                Row() {
                  Text(categoryStat.name)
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
                      .width(categoryStat.percentage + '%')
                      .height(8)
                      .backgroundColor(categoryStat.color)
                      .borderRadius(4);
                  }
                  .layoutWeight(1);

                  Text(categoryStat.count + '个')
                    .fontSize(12)
                    .fontColor('#6B7280')
                    .margin({ left: 8 });

                  Text(categoryStat.percentage + '%')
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
      .layoutWeight(1);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F9FAFB');
  }
