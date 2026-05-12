/**
 * 提醒管理页面
 * 使用统一的AppDesignSystem设计系统
 */

import router from '@ohos.router';
import { TabBar } from '../components/TabBar';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants } from '../common/AppIconConstants';
import { navigationManager } from '../common/NavigationManager';
import { createAuthStore, AuthStore, getGlobalAuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { itemStore } from '../store/ItemStore';
import { Item, ItemStatus } from '../models/ItemModel';
import { Context } from '@kit.AbilityKit';
import promptAction from '@ohos.prompt';

interface ReminderRule {
  id: string;
  name: string;
  type: 'expiry' | 'low_stock' | 'usage';
  enabled: boolean;
  daysBefore: number;
  threshold: number;
}

interface ReminderStat {
  title: string;
  value: string | number;
  subtitle: string;
  icon: Resource;
  color: string;
}

@Entry
@Component
struct ReminderManagement {
  @State private reminderRules: ReminderRule[] = [];
  @State private loading: boolean = false;
  @State private reminderStats: ReminderStat[] = [];
  @State private expiringItems: Item[] = [];
  @State private lowStockItems: Item[] = [];
  @State private expiredItems: Item[] = [];
  @State private allItems: Item[] = [];

  private context: Context = getContext(this);
  private storageService: StorageService | null = null;
  private authStore: AuthStore | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.checkAuthentication();
    this.loadReminderData();

    navigationManager.setCurrentPageContext('pages/ReminderManagement');
    navigationManager.updateCurrentIndexFromRoute();
  }

  build() {
    Column() {
      // 顶部标题栏
      this.PageHeader();

      if (this.loading) {
        this.LoadingView();
      } else {
        this.ContentView();
      }

      // 底部Tab导航
      TabBar()
        .height(68)
        .width('100%');
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder PageHeader() {
    Row() {
      // 返回按钮
      Button() {
        Image(AppIconConstants.ICON_BACK)
          .width(AppIconConstants.ICON_SIZE_MD)
          .height(AppIconConstants.ICON_SIZE_MD)
          .fillColor(AppColors.TEXT_PRIMARY);
      }
      .width(44)
      .height(44)
      .backgroundColor('transparent')
      .borderRadius(AppRadius.ROUND)
      .onClick(() => {
        router.back();
      });

      Text('提醒管理')
        .fontSize(AppFontSize.XXL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      // 设置按钮
      Button() {
        Image(AppIconConstants.PROFILE_SETTINGS)
          .width(AppIconConstants.ICON_SIZE_MD)
          .height(AppIconConstants.ICON_SIZE_MD)
          .fillColor(AppColors.TEXT_SECONDARY);
      }
      .width(44)
      .height(44)
      .backgroundColor(Color.Transparent)
      .borderRadius(AppRadius.ROUND)
      .onClick(() => {
        this.showSettingsDialog();
      });
    }
    .width('100%')
    .height(AppSpacing.HEADER_HEIGHT)
    .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder LoadingView() {
    Column() {
      LoadingProgress()
        .width(AppSpacing.XXL + AppSpacing.XL)
        .height(AppSpacing.XXL + AppSpacing.XL)
        .color(AppColors.PRIMARY);

      Text('加载提醒数据中...')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: AppSpacing.MD });
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  @Builder ContentView() {
    Scroll() {
      Column() {
        this.ReminderStatsSection();
        this.ReminderRulesSection();
        this.ActiveRemindersSection();

        Blank()
          .height(AppSpacing.XXXL + AppSpacing.LG)
      }
      .width('100%')
      .padding({ left: AppSpacing.LG, right: AppSpacing.LG });
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off);
  }

  @Builder ReminderStatsSection() {
    if (this.reminderStats.length > 0) {
      Column() {
        Row() {
          Text('提醒统计')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.SEMIBOLD)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1);
        }
        .width('100%')
        .margin({ bottom: AppSpacing.MD });

        // 统计卡片网格 - 2列布局
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.reminderStats, (stat: ReminderStat) => {
            Column() {
              this.StatCard(stat);
            }
            .width('48.5%')
            .margin({ bottom: AppSpacing.SM });
          }, (stat: ReminderStat) => stat.title);
        }
        .width('100%');
      }
      .width('100%')
      .padding(AppSpacing.LG)
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.XXL)
      .margin({ bottom: AppSpacing.LG });
    }
  }

  @Builder
  StatCard(stat: ReminderStat): void {
    Row() {
      // 图标容器 - 统一使用浅色背景
      Row() {
        Image(stat.icon)
          .width(AppIconConstants.ICON_SIZE_SM)
          .height(AppIconConstants.ICON_SIZE_SM)
          .fillColor(stat.color);
      }
      .width(32)
      .height(32)
      .backgroundColor(AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.SM)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .margin({ right: AppSpacing.SM });

      // 内容区域
      Column() {
        // 数值
        Text(stat.value.toString())
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(stat.color)
          .maxLines(1);

        // 标题 - 独立显示
        Text(stat.title)
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.TEXT_SECONDARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        // 副标题 - 独立显示
        Text(stat.subtitle)
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.TEXT_TERTIARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 4 });
    }
    .width('100%')
    .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: AppSpacing.SM, bottom: AppSpacing.SM })
    .backgroundColor(AppColors.BG_SECONDARY)
    .borderRadius(AppRadius.LG)
    .alignItems(VerticalAlign.Center)
    .constraintSize({ minHeight: 58 });
  }

  @Builder ReminderRulesSection() {
    Column() {
      // 标题栏
      Row() {
        Text('提醒规则')
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.SEMIBOLD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1);

        if (this.reminderRules.length > 0) {
          Text(`共 ${this.reminderRules.length} 条`)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 4, bottom: 4 })
            .backgroundColor(AppColors.BG_SECONDARY)
            .borderRadius(AppRadius.FULL);
        }
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      if (this.reminderRules.length === 0) {
        this.EmptyRulesState();
      } else {
        Column() {
          ForEach(this.reminderRules, (rule: ReminderRule, index: number) => {
            ReminderRuleItem({
              rule: rule,
              isLast: index === this.reminderRules.length - 1,
              onToggle: (r: ReminderRule): void => {
                this.toggleRule(r);
              },
              onEdit: (r: ReminderRule): void => {
                this.editRule(r);
              }
            });
          }, (rule: ReminderRule) => rule.id);
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.SM)
    .margin({ bottom: AppSpacing.LG });
  }

  @Builder EmptyRulesState() {
    Column() {
      Image(AppIconConstants.PROFILE_REMINDER)
        .width(48)
        .height(48)
        .fillColor(AppColors.TEXT_TERTIARY)
        .margin({ bottom: AppSpacing.MD });

      Text('暂无提醒规则')
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ bottom: AppSpacing.XS });

      Text('系统将使用默认提醒设置')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY);
    }
    .width('100%')
    .padding({ top: AppSpacing.XL, bottom: AppSpacing.XL })
    .alignItems(HorizontalAlign.Center);
  }

  @Builder ActiveRemindersSection() {
    Column() {
      // 标题栏
      Row() {
        Text('当前提醒')
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.SEMIBOLD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1);

        if (this.expiringItems.length + this.lowStockItems.length + this.expiredItems.length > 0) {
          Text(`${this.expiringItems.length + this.lowStockItems.length + this.expiredItems.length} 项`)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY)
            .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 4, bottom: 4 })
            .backgroundColor(AppColors.BG_SECONDARY)
            .borderRadius(AppRadius.FULL);
        }
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      if (this.expiringItems.length === 0 && this.lowStockItems.length === 0 && this.expiredItems.length === 0) {
        this.EmptyRemindersState();
      } else {
        // 即将过期
        if (this.expiringItems.length > 0) {
          Column() {
            Row() {
              Image(AppIconConstants.ALERT_EXPIRING)
                .width(AppIconConstants.ICON_SIZE_SM)
                .height(AppIconConstants.ICON_SIZE_SM)
                .fillColor(AppColors.WARNING)
                .margin({ right: AppSpacing.XS });

              Text('即将过期')
                .fontSize(AppFontSize.SM)
                .fontWeight(AppFontWeight.MEDIUM)
                .fontColor(AppColors.WARNING);
            }
            .margin({ bottom: AppSpacing.SM });

            ForEach(this.expiringItems.slice(0, 3), (item: Item) => {
              this.ReminderItemCard(item, AppColors.WARNING);
            });

            if (this.expiringItems.length > 3) {
              Text(`还有 ${this.expiringItems.length - 3} 个物品...`)
                .fontSize(AppFontSize.XS)
                .fontColor(AppColors.TEXT_TERTIARY)
                .margin({ top: AppSpacing.XS });
            }
          }
          .width('100%')
          .margin({ bottom: AppSpacing.MD });
        }

        // 库存不足
        if (this.lowStockItems.length > 0) {
          Column() {
            Row() {
              Image(AppIconConstants.REMINDER_RESTOCK)
                .width(AppIconConstants.ICON_SIZE_SM)
                .height(AppIconConstants.ICON_SIZE_SM)
                .fillColor(AppColors.ERROR)
                .margin({ right: AppSpacing.XS });

              Text('库存不足')
                .fontSize(AppFontSize.SM)
                .fontWeight(AppFontWeight.MEDIUM)
                .fontColor(AppColors.ERROR);
            }
            .margin({ bottom: AppSpacing.SM });

            ForEach(this.lowStockItems.slice(0, 3), (item: Item) => {
              this.ReminderItemCard(item, AppColors.ERROR);
            });

            if (this.lowStockItems.length > 3) {
              Text(`还有 ${this.lowStockItems.length - 3} 个物品...`)
                .fontSize(AppFontSize.XS)
                .fontColor(AppColors.TEXT_TERTIARY)
                .margin({ top: AppSpacing.XS });
            }
          }
          .width('100%')
          .margin({ bottom: this.expiredItems.length > 0 ? AppSpacing.MD : 0 });
        }

        // 已过期
        if (this.expiredItems.length > 0) {
          Column() {
            Row() {
              Image(AppIconConstants.ALERT_EXPIRED)
                .width(AppIconConstants.ICON_SIZE_SM)
                .height(AppIconConstants.ICON_SIZE_SM)
                .fillColor(AppColors.TEXT_DISABLED)
                .margin({ right: AppSpacing.XS });

              Text('已过期')
                .fontSize(AppFontSize.SM)
                .fontWeight(AppFontWeight.MEDIUM)
                .fontColor(AppColors.TEXT_DISABLED);
            }
            .margin({ bottom: AppSpacing.SM });

            ForEach(this.expiredItems.slice(0, 5), (item: Item) => {
              this.ExpiredItemCard(item);
            });

            if (this.expiredItems.length > 5) {
              Text(`还有 ${this.expiredItems.length - 5} 个已过期物品...`)
                .fontSize(AppFontSize.XS)
                .fontColor(AppColors.TEXT_TERTIARY)
                .margin({ top: AppSpacing.XS });
            }
          }
          .width('100%');
        }
      }
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .shadow(AppShadow.SM);
  }

  @Builder ReminderItemCard(item: Item, color: string) {
    Row() {
      Column() {
        Text(item.name)
          .fontSize(AppFontSize.SM)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY);

        Row() {
          if (item.expiryDate) {
            Text(`${this.getDaysUntilExpiry(item.expiryDate)}天后过期`)
              .fontSize(AppFontSize.XS)
              .fontColor(color);
          }

          if (item.quantity !== undefined && item.quantity <= 3) {
            Text(` · 库存${item.quantity}${item.unit || ''}`)
              .fontSize(AppFontSize.XS)
              .fontColor(AppColors.TEXT_TERTIARY);
          }
        }
        .margin({ top: 2 });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Button('查看')
        .fontSize(AppFontSize.XS)
        .fontColor(AppColors.PRIMARY)
        .backgroundColor(AppColors.PRIMARY_BG)
        .borderRadius(AppRadius.SM)
        .height(28)
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
        .onClick(() => {
          this.viewItemDetail(item);
        });
    }
    .width('100%')
    .padding(AppSpacing.SM)
    .backgroundColor(AppColors.BG_SECONDARY)
    .borderRadius(AppRadius.MD)
    .margin({ bottom: AppSpacing.XS });
  }

  @Builder ExpiredItemCard(item: Item) {
    Row() {
      Column() {
        Text(item.name)
          .fontSize(AppFontSize.SM)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_SECONDARY);

        Row() {
          if (item.expiryDate) {
            Text(`已过期 ${this.getDaysSinceExpired(item.expiryDate)} 天`)
              .fontSize(AppFontSize.XS)
              .fontColor(AppColors.TEXT_DISABLED);
          }

          if (item.quantity !== undefined) {
            Text(` · 库存${item.quantity}${item.unit || ''}`)
              .fontSize(AppFontSize.XS)
              .fontColor(AppColors.TEXT_TERTIARY);
          }
        }
        .margin({ top: 2 });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Button('处理')
        .fontSize(AppFontSize.XS)
        .fontColor(AppColors.TEXT_DISABLED)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.SM)
        .height(28)
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
        .onClick(() => {
          this.viewItemDetail(item);
        });
    }
    .width('100%')
    .padding(AppSpacing.SM)
    .backgroundColor(AppColors.BG_TERTIARY)
    .borderRadius(AppRadius.MD)
    .margin({ bottom: AppSpacing.XS });
  }

  @Builder EmptyRemindersState() {
    Column() {
      Image(AppIconConstants.TAB_ITEMS)
        .width(48)
        .height(48)
        .fillColor(AppColors.TEXT_TERTIARY)
        .margin({ bottom: AppSpacing.MD });

      Text('暂无提醒')
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ bottom: AppSpacing.XS });

      Text('所有物品状态良好')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY);
    }
    .width('100%')
    .padding({ top: AppSpacing.XL, bottom: AppSpacing.XL })
    .alignItems(HorizontalAlign.Center);
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authStore = getGlobalAuthStore();
    if (!this.authStore) {
      this.authStore = createAuthStore(this.storageService);
    }
  }

  private async checkAuthentication() {
    if (!this.authStore) {
      router.replaceUrl({ url: 'pages/Login' });
      return;
    }

    try {
      await this.authStore.restoreSession();
      if (!this.authStore.isAuthenticated()) {
        router.replaceUrl({ url: 'pages/Login' });
        return;
      }

      const token = this.authStore.getToken();
      if (token) {
        itemStore.setAuthToken(token);
      }
    } catch (error) {
      console.error('认证检查失败:', error);
      router.replaceUrl({ url: 'pages/Login' });
    }
  }

  private async loadReminderData() {
    console.log('ReminderManagement: 开始加载提醒数据...');
    this.loading = true;

    try {
      // 加载物品数据
      await itemStore.fetchItems();
      this.allItems = itemStore.getItems();

      // 初始化默认提醒规则
      if (this.reminderRules.length === 0) {
        this.initializeDefaultRules();
      }

      this.refreshReminderView();

      console.log('ReminderManagement: 提醒数据加载完成');
    } catch (error) {
      console.error('ReminderManagement: 加载提醒数据失败:', error);
      promptAction.showToast({
        message: '加载提醒数据失败',
        duration: 3000
      });
    } finally {
      this.loading = false;
    }
  }

  private refreshReminderView() {
    this.analyzeReminderData(this.allItems);
    this.updateReminderStatsCards(this.allItems);
  }

  private getEnabledExpiryDays(): number {
    const expiryRules = this.reminderRules
      .filter(rule => rule.enabled && rule.type === 'expiry')
      .map(rule => rule.daysBefore);

    if (expiryRules.length === 0) {
      return 0;
    }

    return Math.max(...expiryRules);
  }

  private getEnabledLowStockThreshold(): number {
    const lowStockRules = this.reminderRules
      .filter(rule => rule.enabled && rule.type === 'low_stock')
      .map(rule => rule.threshold);

    if (lowStockRules.length === 0) {
      return 0;
    }

    return Math.max(...lowStockRules);
  }

  private analyzeReminderData(items: Item[]) {
    const now = new Date();
    const expiryDays = this.getEnabledExpiryDays();
    const lowStockThreshold = this.getEnabledLowStockThreshold();
    const expiryDeadline = new Date(now.getTime() + expiryDays * 24 * 60 * 60 * 1000);

    this.expiringItems = items.filter(item => {
      if (!item.expiryDate || expiryDays <= 0) {
        return false;
      }

      const expiryDate = new Date(item.expiryDate);
      return expiryDate <= expiryDeadline && expiryDate >= now;
    });

    this.lowStockItems = items.filter(item => {
      return lowStockThreshold > 0 && item.quantity !== undefined && item.quantity <= lowStockThreshold;
    });

    this.expiredItems = items.filter(item => {
      if (!item.expiryDate) {
        return false;
      }
      const expiryDate = new Date(item.expiryDate);
      return expiryDate < now;
    });
  }

  private updateReminderStatsCards(items: Item[]) {
    const totalExpiring = this.expiringItems.length;
    const totalLowStock = this.lowStockItems.length;
    const totalExpired = this.expiredItems.length;
    const activeRules = this.reminderRules.filter(r => r.enabled).length;

    this.reminderStats = [
      {
        title: '即将过期',
        value: totalExpiring,
        subtitle: '需要关注',
        icon: AppIconConstants.ALERT_EXPIRING,
        color: AppColors.WARNING
      },
      {
        title: '库存不足',
        value: totalLowStock,
        subtitle: '需要补货',
        icon: AppIconConstants.REMINDER_RESTOCK,
        color: AppColors.ERROR
      },
      {
        title: '已过期',
        value: totalExpired,
        subtitle: '建议处理',
        icon: AppIconConstants.ALERT_EXPIRED,
        color: AppColors.TEXT_DISABLED
      },
      {
        title: '总物品',
        value: items.length,
        subtitle: '全部物品',
        icon: AppIconConstants.TAB_ITEMS,
        color: AppColors.SUCCESS
      }
    ];
  }

  private initializeDefaultRules() {
    this.reminderRules = [
      {
        id: '1',
        name: '过期前7天提醒',
        type: 'expiry',
        enabled: true,
        daysBefore: 7,
        threshold: 0
      },
      {
        id: '2',
        name: '过期前3天提醒',
        type: 'expiry',
        enabled: true,
        daysBefore: 3,
        threshold: 0
      },
      {
        id: '3',
        name: '库存低于3件提醒',
        type: 'low_stock',
        enabled: true,
        daysBefore: 0,
        threshold: 3
      },
      {
        id: '4',
        name: '库存低于1件提醒',
        type: 'low_stock',
        enabled: true,
        daysBefore: 0,
        threshold: 1
      }
    ];
  }

  private toggleRule(rule: ReminderRule) {
    this.reminderRules = this.reminderRules.map(currentRule => {
      if (currentRule.id === rule.id) {
        // ArkTS不支持展开运算符，显式创建新对象
        return {
          id: currentRule.id,
          name: currentRule.name,
          type: currentRule.type,
          enabled: !currentRule.enabled,
          daysBefore: currentRule.daysBefore,
          threshold: currentRule.threshold
        };
      }
      return currentRule;
    });

    const updatedRule = this.reminderRules.find(currentRule => currentRule.id === rule.id);
    if (!updatedRule) {
      return;
    }

    this.refreshReminderView();

    promptAction.showToast({
      message: updatedRule.enabled ? '已启用提醒规则' : '已禁用提醒规则',
      duration: 2000
    });
  }

  private editRule(rule: ReminderRule) {
    promptAction.showDialog({
      title: '编辑规则',
      message: `当前规则: ${rule.name}`,
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '确定', color: AppColors.PRIMARY }
      ]
    });
  }

  private showSettingsDialog() {
    promptAction.showDialog({
      title: '提醒设置',
      message: '配置全局提醒偏好',
      buttons: [
        { text: '取消', color: AppColors.TEXT_SECONDARY },
        { text: '确定', color: AppColors.PRIMARY }
      ]
    });
  }

  private viewItemDetail(item: Item) {
    router.pushUrl({
      url: 'pages/ItemDetail',
      params: { itemId: item.id }
    }).catch((error: Error) => {
      console.error('导航到物品详情失败:', error);
    });
  }

  private getDaysUntilExpiry(expiryDateStr: string): number {
    const now = new Date();
    const expiryDate = new Date(expiryDateStr);
    const diffTime = expiryDate.getTime() - now.getTime();
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  private getDaysSinceExpired(expiryDateStr: string): number {
    const now = new Date();
    const expiryDate = new Date(expiryDateStr);
    const diffTime = now.getTime() - expiryDate.getTime();
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }
}

/**
 * 提醒规则项组件
 */
@Component
struct ReminderRuleItem {
  @Prop rule: ReminderRule;
  @Prop isLast: boolean = false;
  onToggle: (rule: ReminderRule) => void = () => {};
  onEdit: (rule: ReminderRule) => void = () => {};

  build() {
    Column() {
      Row() {
        // 左侧图标
        Row() {
          Image(this.getRuleIcon(this.rule.type))
            .width(AppIconConstants.ICON_SIZE_SM)
            .height(AppIconConstants.ICON_SIZE_SM)
            .fillColor(this.rule.enabled ? AppColors.PRIMARY : AppColors.TEXT_DISABLED)
            .opacity(1);
        }
        .width(40)
        .height(40)
        .backgroundColor(this.rule.enabled ? AppColors.PRIMARY_BG : AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .margin({ right: AppSpacing.MD });

        // 中间内容
        Column() {
          Row() {
            Text(this.rule.name)
              .fontSize(AppFontSize.MD)
              .fontWeight(AppFontWeight.MEDIUM)
              .fontColor(this.rule.enabled ? AppColors.TEXT_PRIMARY : AppColors.TEXT_SECONDARY)
              .layoutWeight(1);

            Text(this.rule.enabled ? '已启用' : '已禁用')
              .fontSize(AppFontSize.XS)
              .fontColor(this.rule.enabled ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor(this.rule.enabled ? AppColors.PRIMARY_BG : AppColors.BG_PRIMARY)
              .borderRadius(4)
              .border({
                width: 1,
                color: this.rule.enabled ? AppColors.PRIMARY_LIGHT : AppColors.BORDER_DARK
              })
              .margin({ left: AppSpacing.XS });
          }
          .width('100%');

          Text(this.getRuleDescription(this.rule))
            .fontSize(AppFontSize.XS)
            .fontColor(this.rule.enabled ? AppColors.TEXT_TERTIARY : AppColors.TEXT_SECONDARY)
            .margin({ top: 2 });

          if (!this.rule.enabled) {
            Text('关闭后不会参与当前提醒计算')
              .fontSize(AppFontSize.XS)
              .fontColor(AppColors.TEXT_DISABLED)
              .margin({ top: 4 });
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 开关
        Row() {
          Circle({ width: 18, height: 18 })
            .fill(this.rule.enabled ? AppColors.BG_PRIMARY : AppColors.TEXT_SECONDARY)
            .offset({ x: this.rule.enabled ? 11 : -11 });
        }
        .width(44)
        .height(26)
        .backgroundColor(this.rule.enabled ? AppColors.PRIMARY : AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.FULL)
        .padding(3)
        .border({
          width: 1,
          color: this.rule.enabled ? AppColors.PRIMARY : AppColors.BORDER_DARK
        })
        .onClick(() => {
          this.onToggle(this.rule);
        });
      }
      .width('100%')
      .padding(AppSpacing.MD)
      .backgroundColor(this.rule.enabled ? AppColors.BG_PRIMARY : AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.LG)
      .border({
        width: 1,
        color: this.rule.enabled ? AppColors.PRIMARY_BG : AppColors.BORDER_BASE
      })
      .onClick(() => {
        this.onEdit(this.rule);
      });

      // 分割线
      if (!this.isLast) {
        Divider()
          .color(AppColors.BORDER_LIGHT)
          .margin({ top: AppSpacing.SM, bottom: AppSpacing.SM });
      }
    }
  }

  private getRuleIcon(type: string): Resource {
    switch (type) {
      case 'expiry':
        return AppIconConstants.ALERT_EXPIRING;
      case 'low_stock':
        return AppIconConstants.REMINDER_RESTOCK;
      default:
        return AppIconConstants.PROFILE_REMINDER;
    }
  }

  private getRuleDescription(rule: ReminderRule): string {
    switch (rule.type) {
      case 'expiry':
        return `提前${rule.daysBefore}天提醒`;
      case 'low_stock':
        return `低于${rule.threshold}件时提醒`;
      default:
        return '自定义规则';
    }
  }
}
