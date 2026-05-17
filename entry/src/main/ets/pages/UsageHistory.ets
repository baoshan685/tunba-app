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
import { usageRecordAPI } from '../services/ApiService';
import { getGlobalAuthStore } from '../store/AuthStore';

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
    try {
      if (!this.itemId) {
        this.loading = false;
        return;
      }

      const authStore = getGlobalAuthStore();
      const token: string | null = authStore ? authStore.getToken() : null;
      const response = await usageRecordAPI.getItemUsageRecords(this.itemId, this.currentPage, 50, token || undefined);

      if (response.success && response.data) {
        this.usageRecords = response.data;
      } else {
        this.usageRecords = [];
      }
    } catch (error) {
      console.error('加载使用记录失败:', JSON.stringify(error));
      this.usageRecords = [];
    } finally {
      this.loading = false;
    }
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
      .width(36)
      .height(36)
      .backgroundColor(AppColors.BG_TERTIARY)
      .borderRadius(AppRadius.FULL)
      .onClick(() => {
        router.back();
      });

      // 中间内容
      Column() {
        // 标题
        Text('使用历史')
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY);

        // 物品名称（如果有）
        if (this.itemName) {
          Text(this.itemName)
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 2 });
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: AppSpacing.MD })
      .padding({ right: AppSpacing.MD });

      // 统计徽章
      if (!this.loading && this.usageRecords.length > 0) {
        Text(`${this.usageRecords.length}条`)
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.PRIMARY)
          .padding({
            left: AppSpacing.SM,
            right: AppSpacing.SM,
            top: 4,
            bottom: 4
          })
          .backgroundColor(AppColors.PRIMARY_BG)
          .borderRadius(AppRadius.FULL);
      }
    }
    .width('100%')
    .height(AppSpacing.HEADER_HEIGHT)
    .padding({
      left: AppSpacing.LG,
      right: AppSpacing.LG
    })
    .backgroundColor(AppColors.BG_PRIMARY);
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
      // 空状态图标
      Row() {
        Image(AppIconConstants.DETAIL_CONSUMPTION)
          .width(48)
          .height(48)
          .fillColor(AppColors.TEXT_TERTIARY);
      }
      .width(100)
      .height(100)
      .backgroundColor(AppColors.BG_TERTIARY)
      .borderRadius(AppRadius.FULL)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .margin({ bottom: AppSpacing.LG });

      Text('暂无使用记录')
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.XS });

      Text('记录每次使用物品的情况')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .textAlign(TextAlign.Center)
        .margin({ bottom: AppSpacing.XL });

      // 提示卡片
      Row() {
        Image(AppIconConstants.DETAIL_INFO)
          .width(IconSize.SM)
          .height(IconSize.SM)
          .fillColor(AppColors.PRIMARY)
          .margin({ right: AppSpacing.SM });

        Text('在物品详情页点击"记录使用"添加记录')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .layoutWeight(1);
      }
      .width('100%')
      .padding(AppSpacing.MD)
      .backgroundColor(AppColors.BG_CARD)
      .borderRadius(AppRadius.LG)
      .border({
        width: 1,
        color: AppColors.BORDER_LIGHT
      });
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .padding({ left: AppSpacing.XL, right: AppSpacing.XL, bottom: this.bottomSafeHeight });
  }

  @Builder RecordListView() {
    Scroll() {
      Column() {
        // 统计摘要卡片
        this.SummaryCard();

        // 时间线标题
        Row() {
          Text('使用记录')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);

          Text(`共${this.usageRecords.length}条`)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ left: AppSpacing.XS });
        }
        .width('100%')
        .margin({ top: AppSpacing.LG, bottom: AppSpacing.MD });

        // 记录列表 - 时间线风格
        Column() {
          ForEach(this.usageRecords, (record: UsageRecord, index: number) => {
            this.RecordCard(record, index);
          }, (record: UsageRecord) => record.id);
        }
        .padding({ left: AppSpacing.SM });

        // 底部间距
        Blank()
          .height(this.bottomSafeHeight);
      }
      .width('100%')
      .padding({ left: AppSpacing.LG, right: AppSpacing.LG, top: AppSpacing.MD });
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring);
  }

  @Builder SummaryCard() {
    Row() {
      // 左侧：总使用次数
      Row() {
        // 图标背景
        Row() {
          Image(AppIconConstants.DETAIL_CONSUMPTION)
            .width(IconSize.SM)
            .height(IconSize.SM)
            .fillColor(AppColors.ON_PRIMARY);
        }
        .width(36)
        .height(36)
        .backgroundColor(AppColors.PRIMARY)
        .borderRadius(AppRadius.LG)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center);

        Column() {
          Text(String(this.usageRecords.length))
            .fontSize(AppFontSize.XL)
            .fontWeight(AppFontWeight.BOLD)
            .fontColor(AppColors.TEXT_PRIMARY);

          Text('使用次数')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY);
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: AppSpacing.SM });
      }
      .layoutWeight(1)
      .alignItems(VerticalAlign.Center);

      // 分隔线
      Row()
        .width(1)
        .height(40)
        .backgroundColor(AppColors.BORDER_LIGHT)
        .margin({ left: AppSpacing.MD, right: AppSpacing.MD });

      // 右侧：总消耗量
      Row() {
        Column() {
          Text(this.getTotalConsumption())
            .fontSize(AppFontSize.XL)
            .fontWeight(AppFontWeight.BOLD)
            .fontColor(AppColors.TEXT_PRIMARY);

          Text('累计消耗')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY);
        }
        .alignItems(HorizontalAlign.Start);

        // 图标背景
        Row() {
          Text('-')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.BOLD)
            .fontColor(AppColors.ON_PRIMARY);
        }
        .width(36)
        .height(36)
        .backgroundColor(AppColors.ERROR)
        .borderRadius(AppRadius.LG)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .margin({ left: AppSpacing.SM });
      }
      .layoutWeight(1)
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.End);
    }
    .width('100%')
    .padding(AppSpacing.MD)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XL)
    .shadow(AppShadow.SM);
  }

  @Builder RecordCard(record: UsageRecord, index: number) {
    Row() {
      // 时间线
      Column() {
        // 时间点
        Circle()
          .width(12)
          .height(12)
          .fill(AppColors.ERROR)
          .stroke(AppColors.BG_CARD)
          .strokeWidth(3);

        // 连接线（不是最后一条）
        if (index < this.usageRecords.length - 1) {
          Row()
            .width(2)
            .height(60)
            .backgroundColor(AppColors.BORDER_LIGHT)
            .margin({ top: 4 });
        }
      }
      .width(30)
      .alignItems(HorizontalAlign.Center);

      // 记录内容
      Column() {
        Row() {
          // 数量标签
          Text(`-${record.quantity}${this.itemUnit}`)
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.BOLD)
            .fontColor(AppColors.ERROR)
            .padding({
              left: AppSpacing.SM,
              right: AppSpacing.SM,
              top: 4,
              bottom: 4
            })
            .backgroundColor(AppColors.ERROR_BG)
            .borderRadius(AppRadius.MD);

          // 时间
          Text(formatRelativeTime(record.usedAt))
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ left: AppSpacing.SM });
        }
        .width('100%')
        .margin({ bottom: AppSpacing.XS });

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
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1);
          }
          .width('100%');
        }
      }
      .layoutWeight(1)
      .padding(AppSpacing.MD)
      .backgroundColor(AppColors.BG_CARD)
      .borderRadius(AppRadius.LG)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .margin({ bottom: AppSpacing.MD });
  }

  private getTotalConsumption(): string {
    const total = this.usageRecords.reduce((sum, record) => sum + record.quantity, 0);
    return `${total}${this.itemUnit}`;
  }
}
