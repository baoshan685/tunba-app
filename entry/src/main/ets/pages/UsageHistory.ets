/**
 * 使用历史记录页面
 * 显示物品的使用记录历史
 */

import router from '@ohos.router';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants, IconSize } from '../common/AppIconConstants';
import { UsageRecord } from '../models/ItemModel';
import { SystemUtils } from '../utils/SystemUtils';
import { formatRelativeTime } from '../utils/DateUtils';

interface RouterParams {
  itemId: string;
  itemName: string;
  itemUnit?: string;
}

@Entry
@Component
struct UsageHistory {
  @State private itemId: string = '';
  @State private itemName: string = '';
  @State private itemUnit: string = '个'; // 默认单位
  @State private usageRecords: UsageRecord[] = [];
  @State private loading: boolean = true;
  @State private currentPage: number = 1;
  @State private totalPages: number = 1;
  @State private bottomSafeHeight: number = 80;

  aboutToAppear() {
    this.loadRouterParams();
    this.initSystemUtils();
    this.loadUsageRecords();
  }

  private async initSystemUtils() {
    await SystemUtils.init(getContext(this));
    this.bottomSafeHeight = SystemUtils.getBottomSafeArea();
  }

  private loadRouterParams() {
    const params = router.getParams() as RouterParams;
    if (params) {
      this.itemId = params.itemId;
      this.itemName = params.itemName || '物品';
      // 尝试获取单位，如果没有则使用默认值
      this.itemUnit = params.itemUnit || '个';
    }
  }

  private async loadUsageRecords() {
    this.loading = true;
    // TODO: 从API加载使用记录
    // 目前使用模拟数据
    const record1: UsageRecord = {
      id: '1',
      itemId: this.itemId,
      quantity: 2,
      notes: '日常使用',
      usedAt: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000).toISOString()
    };
    const record2: UsageRecord = {
      id: '2',
      itemId: this.itemId,
      quantity: 1,
      notes: '早餐使用',
      usedAt: new Date(Date.now() - 3 * 24 * 60 * 60 * 1000).toISOString()
    };
    this.usageRecords = [record1, record2];
    this.loading = false;
  }

  build() {
    Column() {
      // 顶部导航栏
      this.Header();

      if (this.loading) {
        this.LoadingView();
      } else if (this.usageRecords.length === 0) {
        this.EmptyView();
      } else {
        this.RecordListView();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder Header() {
    Row() {
      // 返回按钮
      Button() {
        Image(AppIconConstants.ICON_BACK)
          .width(IconSize.MD)
          .height(IconSize.MD)
          .fillColor(AppColors.TEXT_PRIMARY);
      }
      .width(40)
      .height(40)
      .backgroundColor(AppColors.BG_CARD)
      .borderRadius(AppRadius.FULL)
      .shadow(AppShadow.SM)
      .onClick(() => {
        router.back();
      });

      // 标题
      Text('使用历史')
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1)
        .margin({ left: AppSpacing.MD });

      // 物品名称标签
      if (this.itemName) {
        Text(this.itemName)
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .padding({
            left: AppSpacing.SM,
            right: AppSpacing.SM,
            top: 4,
            bottom: 4
          })
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.FULL);
      }
    }
    .width('100%')
    .height(AppSpacing.HEADER_HEIGHT)
    .padding({
      left: AppSpacing.LG,
      right: AppSpacing.LG
    })
    .backgroundColor(AppColors.BG_CARD);
  }

  @Builder LoadingView() {
    Column() {
      LoadingProgress()
        .width(40)
        .height(40)
        .color(AppColors.PRIMARY);

      Text('加载中...')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.MD });
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  @Builder EmptyView() {
    Column() {
      Image(AppIconConstants.DETAIL_CONSUMPTION)
        .width(80)
        .height(80)
        .fillColor(AppColors.TEXT_TERTIARY)
        .opacity(0.3);

      Text('暂无使用记录')
        .fontSize(AppFontSize.XL)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.LG });

      Text('记录物品的使用情况，方便追踪库存变化')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .textAlign(TextAlign.Center)
        .margin({ top: AppSpacing.SM })
        .padding({ left: AppSpacing.XL, right: AppSpacing.XL });
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .padding({ bottom: this.bottomSafeHeight });
  }

  @Builder RecordListView() {
    Scroll() {
      Column() {
        // 统计摘要卡片
        this.SummaryCard();

        // 记录列表
        Column() {
          ForEach(this.usageRecords, (record: UsageRecord, index: number) => {
            this.RecordCard(record, index);
          }, (record: UsageRecord) => record.id);
        }
        .margin({ top: AppSpacing.MD });

        // 底部间距
        Blank()
          .height(this.bottomSafeHeight);
      }
      .width('100%')
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.MD });
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring);
  }

  @Builder SummaryCard() {
    Row() {
      // 总使用次数
      Column() {
        Text(String(this.usageRecords.length))
          .fontSize(AppFontSize.XXL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(AppColors.PRIMARY);

        Text('总使用次数')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: 2 });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 总消耗量
      Column() {
        Text(this.getTotalConsumption())
          .fontSize(AppFontSize.XXL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(AppColors.WARNING);

        Text('总消耗量')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: 2 });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.SM);
  }

  @Builder RecordCard(record: UsageRecord, index: number) {
    Column() {
      Row() {
        // 左侧：数量和图标
        Row() {
          Circle()
            .width(40)
            .height(40)
            .fill(AppColors.ERROR_BG)
            .margin({ right: AppSpacing.MD });

          Column() {
            Text(`-${record.quantity}${this.itemUnit}`)
              .fontSize(AppFontSize.XL)
              .fontWeight(AppFontWeight.BOLD)
              .fontColor(AppColors.ERROR);

            Text(formatRelativeTime(record.usedAt))
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_TERTIARY)
              .margin({ top: 2 });
          }
          .alignItems(HorizontalAlign.Start);
        }
        .layoutWeight(1);

        // 右侧：箭头
        Image(AppIconConstants.ICON_BACK)
          .width(IconSize.SM)
          .height(IconSize.SM)
          .fillColor(AppColors.TEXT_TERTIARY)
          .rotate({ angle: 180 });
      }
      .width('100%');

      // 备注（如果有）
      if (record.notes) {
        Row() {
          Image(AppIconConstants.DETAIL_INFO)
            .width(IconSize.XS)
            .height(IconSize.XS)
            .fillColor(AppColors.TEXT_TERTIARY)
            .margin({ right: 4 });

          Text(record.notes)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
        .margin({ top: AppSpacing.SM });
      }
    }
    .width('100%')
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XL)
    .margin({ bottom: AppSpacing.SM })
    .shadow(AppShadow.SM);
  }

  private getTotalConsumption(): string {
    const total = this.usageRecords.reduce((sum, record) => sum + record.quantity, 0);
    return `${total}${this.itemUnit}`;
  }
}
