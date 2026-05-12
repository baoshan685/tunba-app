/**
 * ModernStatsCard
 * 现代化统计卡片组件别名
 * 重新导出 StatsCard 以保持向后兼容
 */

import { StatsCard } from './StatsCard';

// 导出原有的 StatsCard
export { StatsCard } from './StatsCard';

// 同时导出 ModernStatsCard 作为别名
export const ModernStatsCard = StatsCard;

// ========== 统计数据类型定义 ==========
export class Trend {
  value: number;
  isPositive: boolean;

  constructor(value: number, isPositive: boolean) {
    this.value = value;
    this.isPositive = isPositive;
  }
}

export class StatData {
  title: string;
  value: string | number;
  subtitle?: string;
  trend?: Trend;
  icon?: string | Resource;
  color?: string;

  constructor(
    title: string,
    value: string | number,
    subtitle?: string,
    trend?: Trend,
    icon?: string | Resource,
    color?: string
  ) {
    this.title = title;
    this.value = value;
    this.subtitle = subtitle;
    this.trend = trend;
    this.icon = icon;
    this.color = color;
  }
}

// ========== 现代化统计网格组件 ==========
@Component
export struct ModernStatsGrid {
  @Prop stats: StatData[] = [];
  @Prop columns: number = 2;
  @Prop compact: boolean = false;

  // 获取行数据
  private getRows(): StatData[][] {
    const rows: StatData[][] = [];
    for (let i = 0; i < this.stats.length; i += this.columns) {
      rows.push(this.stats.slice(i, i + this.columns));
    }
    return rows;
  }

  build() {
    Column() {
      ForEach(this.getRows(), (row: StatData[], rowIndex: number) => {
        Flex({ wrap: FlexWrap.NoWrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(row, (stat: StatData) => {
            StatsCard({
              title: stat.title,
              value: stat.value,
              subtitle: stat.subtitle || '',
              icon: stat.icon || '📊',
              color: stat.color || '#4A90E2'
            })
            .layoutWeight(1)
          }, (stat: StatData) => stat.title)
        }
        .width('100%')
        .margin({ bottom: 8 })
      }, (row: StatData[], rowIndex: number) => `row-${rowIndex}`)
    }
    .width('100%')
  }
}

// ========== 现代化图表卡片组件 ==========
@Component
export struct ModernChartCard {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @BuilderParam content: () => void;

  @Builder
  defaultContent() {
    Text('暂无数据')
      .fontSize(14)
      .fontColor('#999999');
  }

  build() {
    Column() {
      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 8 });

      if (this.subtitle) {
        Text(this.subtitle)
          .fontSize(12)
          .fontColor('#666666')
          .margin({ bottom: 12 });
      }

      if (this.content) {
        this.content();
      } else {
        this.defaultContent();
      }
    }
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .width('100%');
  }
}
