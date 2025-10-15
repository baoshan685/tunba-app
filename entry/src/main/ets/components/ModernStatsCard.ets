/**
 * 现代化统计卡片组件
 * 基于Material Design 3设计规范
 */

import { ModernColors, ModernTypography, ModernSpacing, ModernRadius, ModernShadows } from '../common/ModernDesignSystem';
import { ModernIconConstants } from '../common/ModernIconConstants';
import { CompatibleIcon } from "./CompatibleIcon";
import { Icon } from './IconComponents';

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
  icon?: string;
  color?: string;

  constructor(
    title: string,
    value: string | number,
    subtitle?: string,
    trend?: Trend,
    icon?: string,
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

@Component
export struct ModernStatsCard {
  @Prop data: StatData;
  @Prop compact: boolean = false;
  onTap?: () => void;

  build() {
    Column() {
      if (this.compact) {
        this.CompactView();
      } else {
        this.StandardView();
      }
    }
    .width('100%')
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.MD)
    .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.1)', offsetX: 0, offsetY: 2 })
    .padding(ModernSpacing.MD);
  }

  @Builder CompactView() {
    Row() {
      // 左侧：图标
      if (this.data.icon) {
        Column() {
          Text(this.data.icon)
            .fontSize(ModernIconConstants.ICON_SIZE_LG)
            .fontColor(this.data.color || ModernColors.PRIMARY);
        }
        .width(40)
        .height(40)
        .backgroundColor((this.data.color || ModernColors.PRIMARY) + '15')
        .borderRadius(ModernRadius.MD)
        .justifyContent(FlexAlign.Center)
        .margin({ right: ModernSpacing.MD });
      }

      // 中间：数值和标题
      Column() {
        Text(this.data.value.toString())
          .fontSize(ModernTypography.TITLE_LARGE)
          .fontWeight(ModernTypography.WEIGHT_BOLD)
          .fontColor(ModernColors.ON_SURFACE);

        Text(this.data.title)
          .fontSize(ModernTypography.BODY_SMALL)
          .fontColor(ModernColors.ON_SURFACE_VARIANT)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 右侧：趋势指示器
      if (this.data.trend) {
        this.TrendIndicator();
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center);
  }

  @Builder StandardView() {
    Column() {
      // 顶部：标题和图标
      Row() {
        Text(this.data.title)
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontWeight(ModernTypography.WEIGHT_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE_VARIANT)
          .layoutWeight(1);

        if (this.data.icon) {
          Text(this.data.icon)
            .fontSize(ModernIconConstants.ICON_SIZE_SM)
            .fontColor(this.data.color || ModernColors.PRIMARY);
        }
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.SM });

      // 中间：主要数值
      Text(this.data.value.toString())
        .fontSize(ModernTypography.HEADLINE_LARGE)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .margin({ bottom: ModernSpacing.XS });

      // 底部：副标题和趋势
      Row() {
        if (this.data.subtitle) {
          Text(this.data.subtitle)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }

        if (this.data.trend) {
          this.TrendIndicator();
        }
      }
      .width('100%');
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%');
  }

  @Builder TrendIndicator() {
    Row() {
      Text(this.data.trend?.isPositive ? '📈' : '📉')
        .fontSize(ModernIconConstants.ICON_SIZE_SM)
        .fontColor(this.data.trend?.isPositive ? ModernColors.SUCCESS : ModernColors.DANGER)
        .margin({ right: ModernSpacing.XS });

      Text(`${Math.abs(this.data.trend?.value || 0)}%`)
        .fontSize(ModernTypography.LABEL_SMALL)
        .fontWeight(ModernTypography.WEIGHT_MEDIUM)
        .fontColor(this.data.trend?.isPositive ? ModernColors.SUCCESS : ModernColors.DANGER);
    }
    .padding({
      left: ModernSpacing.XS,
      right: ModernSpacing.XS,
      top: 2,
      bottom: 2
    })
    .backgroundColor((this.data.trend?.isPositive ? ModernColors.SUCCESS : ModernColors.DANGER) + '15')
    .borderRadius(ModernRadius.FULL);
  }
}

// 现代化统计网格组件
@Component
export struct ModernStatsGrid {
  @Prop stats: StatData[];
  @Prop columns: number = 2;
  @Prop compact: boolean = false;

  build() {
    Column() {
      // 网格布局
      Grid() {
        ForEach(this.stats, (stat: StatData, index: number) => {
          GridItem() {
            ModernStatsCard({
              data: stat,
              compact: this.compact
            })
              .onClick(() => {
                console.log('统计卡片点击:', stat.title);
              });
          }
        });
      }
      .columnsTemplate(`1fr `.repeat(this.columns))
      .rowsGap(ModernSpacing.SM)
      .columnsGap(ModernSpacing.SM);
    }
    .width('100%');
  }
}

// 现代化图表卡片组件
@Component
export struct ModernChartCard {
  @Prop title: string;
  @Prop subtitle: string = '';
  @Prop chartHeight: number = 200;

  build() {
    Column() {
      // 标题区域
      Column() {
        Text(this.title)
          .fontSize(ModernTypography.TITLE_MEDIUM)
          .fontWeight(ModernTypography.WEIGHT_BOLD)
          .fontColor(ModernColors.ON_SURFACE);

        if (this.subtitle) {
          Text(this.subtitle)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT)
            .margin({ top: ModernSpacing.XS });
        }
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .margin({ bottom: ModernSpacing.MD });

      // 图表区域
      Column() {
        // 这里可以集成具体的图表组件
        Text('图表区域')
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE_VARIANT)
          .textAlign(TextAlign.Center);
      }
      .width('100%')
      .height(this.chartHeight)
      .backgroundColor(ModernColors.SURFACE_CONTAINER)
      .borderRadius(ModernRadius.MD)
      .justifyContent(FlexAlign.Center);
    }
    .width('100%')
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.MD)
    .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.1)', offsetX: 0, offsetY: 2 })
    .padding(ModernSpacing.MD);
  }
}