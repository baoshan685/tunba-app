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
import { CategoryOption } from '../utils/Constants';

interface ReminderRule {
  id: string;
  name: string;
  type: 'expiry' | 'low_stock' | 'usage';
  enabled: boolean;
  daysBefore: number;
  reminderTime: string;
  categories: string[];
  threshold: number;
}

interface ReminderStat {
  title: string;
  value: string | number;
  subtitle: string;
  icon: Resource;
  color: string;
}

const EXPIRY_DAY_OPTIONS: number[] = [1, 3, 7, 14, 30];
const LOW_STOCK_THRESHOLD_OPTIONS: number[] = [1, 3, 5, 10];
const REMINDER_TIME_OPTIONS: string[] = ['09:00', '10:00', '14:00', '18:00', '20:00'];

type EditorFieldType = 'daysBefore' | 'reminderTime' | 'threshold' | 'basis';

const REMINDER_CATEGORY_OPTIONS: CategoryOption[] = [
  { value: 'food', label: '食品' },
  { value: 'daily', label: '日用品' },
  { value: 'skincare', label: '护肤品' },
  { value: 'cosmetics', label: '化妆品' },
  { value: 'medicine', label: '药品' },
  { value: 'cleaning', label: '清洁用品' },
  { value: 'other', label: '其他' }
];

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
  @State private creatingRule: boolean = false;
  @State private ruleEditorVisible: boolean = false;
  @State private optionSelectorVisible: boolean = false;
  @State private optionSelectorTitle: string = '';
  @State private optionSelectorField: 'daysBefore' | 'time' | 'threshold' | 'ruleType' = 'daysBefore';
  @State private optionSelectorOptions: string[] = [];
  @State private optionSelectorValue: string = '';
  @State private editingRuleId: string = '';
  @State private editingRuleType: 'expiry' | 'low_stock' | 'usage' = 'expiry';
  @State private editingRuleName: string = '';
  @State private editingRuleEnabled: boolean = true;
  @State private editingDaysBefore: number = 7;
  @State private editingReminderTime: string = '14:00';
  @State private editingCategories: string[] = [];
  @State private editingThreshold: number = 3;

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
    Stack({ alignContent: Alignment.Bottom }) {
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
      .height('100%');

      if (this.ruleEditorVisible) {
        this.RuleEditorOverlay();
      }

      if (this.optionSelectorVisible) {
        this.OptionSelectorOverlay();
      }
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

      // 新建按钮
      Button() {
        Image(AppIconConstants.ICON_ADD)
          .width(AppIconConstants.ICON_SIZE_MD)
          .height(AppIconConstants.ICON_SIZE_MD)
          .fillColor(AppColors.TEXT_PRIMARY);
      }
      .width(44)
      .height(44)
      .backgroundColor(Color.Transparent)
      .borderRadius(AppRadius.ROUND)
      .onClick(() => {
        this.showCreateRuleTypeSelector();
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
          Text(`已启用 ${this.reminderRules.filter(rule => rule.enabled).length}/${this.reminderRules.length}`)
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
          }, (rule: ReminderRule) => `${rule.id}-${rule.enabled ? 'enabled' : 'disabled'}`);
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

  @Builder RuleEditorOverlay() {
    Column() {
      Blank()
        .layoutWeight(1);

      Column() {
        Row() {
          Text(this.getRuleEditorTitle())
            .fontSize(AppFontSize.XL)
            .fontWeight(AppFontWeight.BOLD)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1);

          Button() {
            Image(AppIconConstants.ICON_CLOSE)
              .width(AppIconConstants.ICON_SIZE_SM)
              .height(AppIconConstants.ICON_SIZE_SM)
              .fillColor(AppColors.TEXT_SECONDARY);
          }
          .width(36)
          .height(36)
          .backgroundColor(AppColors.BG_SECONDARY)
          .borderRadius(AppRadius.ROUND)
          .onClick(() => {
            this.closeRuleEditor();
          });
        }
        .width('100%')
        .margin({ bottom: AppSpacing.MD });

        Text(this.getRuleEditorDescription())
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ bottom: AppSpacing.LG });

        this.RuleEditorSummaryCard();

        if (this.editingRuleType === 'expiry') {
          this.ExpiryRuleEditorFields();
        } else if (this.editingRuleType === 'low_stock') {
          this.LowStockRuleEditorFields();
        }

        Row() {
          Button('取消')
            .layoutWeight(1)
            .height(44)
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.TEXT_SECONDARY)
            .backgroundColor(AppColors.BG_SECONDARY)
            .borderRadius(AppRadius.XL)
            .onClick(() => {
              this.closeRuleEditor();
            });

          Blank()
            .width(AppSpacing.MD);

          Button(this.creatingRule ? '创建规则' : '保存')
            .layoutWeight(1)
            .height(44)
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.SEMIBOLD)
            .fontColor(AppColors.BG_PRIMARY)
            .backgroundColor(AppColors.PRIMARY)
            .borderRadius(AppRadius.XL)
            .onClick(() => {
              this.saveRuleEdits();
            });
        }
        .width('100%')
        .margin({ top: AppSpacing.XL });
      }
      .width('100%')
      .padding({
        left: AppSpacing.LG,
        right: AppSpacing.LG,
        top: AppSpacing.LG,
        bottom: AppSpacing.XL
      })
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.XXL)
      .shadow(AppShadow.LG);
    }
    .width('100%')
    .height('100%')
    .padding({
      left: AppSpacing.MD,
      right: AppSpacing.MD,
      top: AppSpacing.XXL,
      bottom: AppSpacing.XXL + 68
    })
    .justifyContent(FlexAlign.End)
    .backgroundColor('rgba(0, 0, 0, 0.32)');
  }

  @Builder RuleEditorSummaryCard() {
    Row() {
      Row() {
        Circle()
          .width(12)
          .height(12)
          .fill(this.editingRuleEnabled ? AppColors.SUCCESS : AppColors.TEXT_DISABLED)
          .margin({ right: AppSpacing.MD });

        Column() {
          Text(this.editingRuleType === 'expiry' ? '到期提醒' : '库存提醒')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.SEMIBOLD)
            .fontColor(AppColors.TEXT_PRIMARY);

          Text(this.getEditingRulePreview())
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 4 });
        }
        .alignItems(HorizontalAlign.Start);
      }
      .layoutWeight(1)
      .alignItems(VerticalAlign.Center);

      this.RuleSwitch(this.editingRuleEnabled, () => {
        this.editingRuleEnabled = !this.editingRuleEnabled;
      });

      if (!this.creatingRule) {
        Button() {
          Image(AppIconConstants.REMINDER_DELETE)
            .width(AppIconConstants.ICON_SIZE_SM)
            .height(AppIconConstants.ICON_SIZE_SM)
            .fillColor(AppColors.TEXT_SECONDARY);
        }
        .width(36)
        .height(36)
        .margin({ left: AppSpacing.SM })
        .backgroundColor(AppColors.BG_PRIMARY)
        .borderRadius(AppRadius.ROUND)
        .border({
          width: 1,
          color: AppColors.BORDER_BASE
        })
        .onClick(() => {
          this.deleteEditingRule();
        });
      }
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor('#F7F8FA')
    .borderRadius(AppRadius.XL)
    .margin({ bottom: AppSpacing.LG });
  }

  @Builder ExpiryRuleEditorFields() {
    Column() {
      Row() {
        this.EditorSelectField('提前天数', 'daysBefore', () => {
          this.openOptionSelector(
            '选择提前天数',
            'daysBefore',
            EXPIRY_DAY_OPTIONS.map((item: number) => `${item}天`),
            `${this.editingDaysBefore}天`
          );
        });

        Blank()
          .width(AppSpacing.MD);

        this.EditorSelectField('提醒时间', 'reminderTime', () => {
          this.openOptionSelector(
            '选择提醒时间',
            'time',
            REMINDER_TIME_OPTIONS,
            this.editingReminderTime
          );
        });
      }
      .width('100%')
      .alignItems(VerticalAlign.Top);

      Column() {
        Text('适用类别')
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ bottom: AppSpacing.MD });

        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(REMINDER_CATEGORY_OPTIONS, (category: CategoryOption) => {
            this.CategoryChip(category.label);
          }, (category: CategoryOption) => category.value);
        }
        .width('100%');

        Text(this.getEditingCategoryHelperText())
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: AppSpacing.MD });
      }
      .width('100%')
      .padding(AppSpacing.LG)
      .backgroundColor(AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.XL)
      .margin({ top: AppSpacing.LG });
    }
    .width('100%');
  }

  @Builder LowStockRuleEditorFields() {
    Column() {
      Row() {
        this.EditorSelectField('提醒依据', 'basis', () => {
          this.openOptionSelector(
            '选择提醒依据',
            'threshold',
            ['剩余数量'],
            '剩余数量'
          );
        });

        Blank()
          .width(AppSpacing.MD);

        this.EditorSelectField('阈值', 'threshold', () => {
          this.openOptionSelector(
            '选择库存阈值',
            'threshold',
            LOW_STOCK_THRESHOLD_OPTIONS.map((item: number) => `${item}`),
            `${this.editingThreshold}`
          );
        });
      }
      .width('100%')
      .alignItems(VerticalAlign.Top);

      Column() {
        Row() {
          Image(AppIconConstants.PROFILE_REMINDER)
            .width(AppIconConstants.ICON_SIZE_SM)
            .height(AppIconConstants.ICON_SIZE_SM)
            .fillColor(AppColors.TEXT_SECONDARY)
            .margin({ right: AppSpacing.XS });

          Text('提醒时间')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .width('100%')
        .margin({ bottom: AppSpacing.MD })
        .alignItems(VerticalAlign.Center);

        this.EditorSelectField('提醒时间', 'reminderTime', () => {
          this.openOptionSelector(
            '选择提醒时间',
            'time',
            REMINDER_TIME_OPTIONS,
            this.editingReminderTime
          );
        });
      }
      .width('100%')
      .padding(AppSpacing.LG)
      .backgroundColor(AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.XL)
      .margin({ top: AppSpacing.LG });

      Column() {
        Text('适用类别')
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ bottom: AppSpacing.MD });

        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(REMINDER_CATEGORY_OPTIONS, (category: CategoryOption) => {
            this.CategoryChip(category.label);
          }, (category: CategoryOption) => category.value);
        }
        .width('100%');

        Text(this.getEditingCategoryHelperText())
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: AppSpacing.MD });
      }
      .width('100%')
      .padding(AppSpacing.LG)
      .backgroundColor(AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.XL)
      .margin({ top: AppSpacing.LG });
    }
    .width('100%');
  }

  @Builder EditorSelectField(title: string, fieldType: EditorFieldType, onClick: () => void) {
    Column() {
      Text(title)
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.SM });

      Button() {
        Row() {
          Text(this.getEditorSelectFieldValue(fieldType))
            .fontSize(AppFontSize.MD)
            .fontColor(AppColors.TEXT_PRIMARY)
            .layoutWeight(1);

          Image(AppIconConstants.ICON_ARROW_DOWN)
            .width(AppIconConstants.ICON_SIZE_SM)
            .height(AppIconConstants.ICON_SIZE_SM)
            .fillColor(AppColors.TEXT_TERTIARY);
        }
        .width('100%');
      }
      .width('100%')
      .height(44)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.MD)
      .border({
        width: 1,
        color: AppColors.BORDER_BASE
      })
      .onClick(() => {
        onClick();
      });
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start);
  }

  @Builder CategoryChip(label: string) {
    Button(label)
      .fontSize(AppFontSize.SM)
      .fontColor(this.editingCategories.includes(label) ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
      .backgroundColor(this.editingCategories.includes(label) ? AppColors.PRIMARY_BG : AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.FULL)
      .border({
        width: 1,
        color: this.editingCategories.includes(label) ? AppColors.PRIMARY : AppColors.BORDER_BASE
      })
      .height(32)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .margin({ right: AppSpacing.XS, bottom: AppSpacing.XS })
      .onClick(() => {
        this.toggleEditingCategory(label);
      });
  }

  @Builder OptionSelectorOverlay() {
    Column() {
      Blank()
        .layoutWeight(1)
        .onClick(() => {
          this.optionSelectorVisible = false;
        });

      Column() {
        Text(this.optionSelectorTitle)
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.SEMIBOLD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ bottom: AppSpacing.MD });

        Column() {
          ForEach(this.optionSelectorOptions, (option: string) => {
            Row() {
              Text(option)
                .fontSize(AppFontSize.MD)
                .fontColor(AppColors.TEXT_PRIMARY)
                .layoutWeight(1);

              if (this.optionSelectorValue === option) {
                Text('已选')
                  .fontSize(AppFontSize.SM)
                  .fontColor(AppColors.PRIMARY)
                  .fontWeight(AppFontWeight.MEDIUM);
              }
            }
            .width('100%')
            .padding({
              left: AppSpacing.MD,
              right: AppSpacing.MD,
              top: AppSpacing.MD,
              bottom: AppSpacing.MD
            })
            .backgroundColor(this.optionSelectorValue === option ? AppColors.PRIMARY_BG : AppColors.BG_PRIMARY)
            .borderRadius(AppRadius.MD)
            .margin({ bottom: AppSpacing.SM })
            .onClick(() => {
              this.applySelectedOption(option);
            });
          }, (option: string) => option);
        }
        .width('100%');
      }
      .width('100%')
      .padding(AppSpacing.LG)
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.XXL)
      .shadow(AppShadow.LG);
    }
    .width('100%')
    .height('100%')
    .padding({
      left: AppSpacing.MD,
      right: AppSpacing.MD,
      top: AppSpacing.XXL,
      bottom: AppSpacing.XXL + 68
    })
    .justifyContent(FlexAlign.End)
    .backgroundColor('rgba(0, 0, 0, 0.24)');
  }

  @Builder RuleSwitch(enabled: boolean, onClick: () => void) {
    Row() {
      Circle()
        .width(20)
        .height(20)
        .fill(AppColors.BG_PRIMARY)
        .shadow(AppShadow.SM)
        .animation({
          duration: 180,
          curve: Curve.EaseInOut
        });
    }
    .width(50)
    .height(30)
    .justifyContent(enabled ? FlexAlign.End : FlexAlign.Start)
    .alignItems(VerticalAlign.Center)
    .padding({ left: 4, right: 4 })
    .backgroundColor(enabled ? AppColors.PRIMARY : '#D7DCE3')
    .borderRadius(AppRadius.FULL)
    .border({
      width: 1,
      color: enabled ? AppColors.PRIMARY : '#CBD2DA'
    })
    .onClick(() => {
      onClick();
    })
    .animation({
      duration: 180,
      curve: Curve.EaseInOut
    });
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
    const enabledExpiryRules = this.reminderRules.filter(
      (rule: ReminderRule) => rule.enabled && rule.type === 'expiry'
    );
    const enabledLowStockRules = this.reminderRules.filter(
      (rule: ReminderRule) => rule.enabled && rule.type === 'low_stock'
    );

    this.expiringItems = items.filter(item => {
      if (!item.expiryDate || enabledExpiryRules.length === 0) {
        return false;
      }

      const expiryDate = new Date(item.expiryDate);
      if (expiryDate < now) {
        return false;
      }

      return enabledExpiryRules.some((rule: ReminderRule) => {
        return this.matchesExpiryRule(item, expiryDate, now, rule);
      });
    });

    this.lowStockItems = items.filter(item => {
      return enabledLowStockRules.some((rule: ReminderRule) => {
        return this.matchesLowStockRule(item, rule);
      });
    });

    this.expiredItems = items.filter(item => {
      if (!item.expiryDate) {
        return false;
      }
      const expiryDate = new Date(item.expiryDate);
      return expiryDate < now;
    });
  }

  private matchesExpiryRule(item: Item, expiryDate: Date, now: Date, rule: ReminderRule): boolean {
    if (rule.daysBefore <= 0) {
      return false;
    }

    const itemCategory = this.normalizeCategoryLabel(item.category);
    const allowedCategories = rule.categories.length > 0
      ? rule.categories
      : this.getDefaultReminderCategories();

    if (!allowedCategories.includes(itemCategory)) {
      return false;
    }

    const expiryDeadline = new Date(now.getTime() + rule.daysBefore * 24 * 60 * 60 * 1000);
    return expiryDate <= expiryDeadline;
  }

  private matchesLowStockRule(item: Item, rule: ReminderRule): boolean {
    if (rule.threshold <= 0 || item.quantity === undefined || item.quantity === null || item.quantity === '') {
      return false;
    }

    const quantity = Number(item.quantity);
    if (!Number.isFinite(quantity)) {
      return false;
    }

    const itemCategory = this.normalizeCategoryLabel(item.category);
    const allowedCategories = rule.categories.length > 0
      ? rule.categories
      : this.getDefaultReminderCategories();

    return quantity <= rule.threshold && allowedCategories.includes(itemCategory);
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
        reminderTime: '14:00',
        categories: this.getDefaultReminderCategories(),
        threshold: 0
      },
      {
        id: '2',
        name: '过期前3天提醒',
        type: 'expiry',
        enabled: true,
        daysBefore: 3,
        reminderTime: '10:00',
        categories: this.getDefaultReminderCategories(),
        threshold: 0
      },
      {
        id: '3',
        name: '库存低于3件提醒',
        type: 'low_stock',
        enabled: true,
        daysBefore: 0,
        reminderTime: '09:00',
        categories: this.getDefaultReminderCategories(),
        threshold: 3
      },
      {
        id: '4',
        name: '库存低于1件提醒',
        type: 'low_stock',
        enabled: true,
        daysBefore: 0,
        reminderTime: '09:00',
        categories: this.getDefaultReminderCategories(),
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
          reminderTime: currentRule.reminderTime,
          categories: currentRule.categories.slice(),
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
    this.openRuleEditor(rule);
  }

  private showCreateRuleTypeSelector() {
    this.openOptionSelector(
      '选择提醒类型',
      'ruleType',
      ['过期提醒', '库存提醒'],
      ''
    );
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

  private getDefaultReminderCategories(): string[] {
    return REMINDER_CATEGORY_OPTIONS.map((category: CategoryOption) => category.label);
  }

  private normalizeCategoryLabel(categoryValue: string): string {
    const key = (categoryValue || '').trim().toLowerCase();
    const categoryMap: Record<string, string> = {
      'food': '食品',
      '食品': '食品',
      'daily': '日用品',
      'daily_use': '日用品',
      '日用品': '日用品',
      'skincare': '护肤品',
      '护肤品': '护肤品',
      'cosmetics': '化妆品',
      '化妆品': '化妆品',
      'medicine': '药品',
      '药品': '药品',
      'cleaning': '清洁用品',
      '清洁用品': '清洁用品',
      'other': '其他',
      '其他': '其他'
    };

    return categoryMap[key] || categoryValue;
  }

  private openRuleEditor(rule: ReminderRule) {
    this.creatingRule = false;
    this.editingRuleId = rule.id;
    this.editingRuleType = rule.type;
    this.editingRuleName = rule.name;
    this.editingRuleEnabled = rule.enabled;
    this.editingDaysBefore = rule.daysBefore > 0 ? rule.daysBefore : 7;
    this.editingReminderTime = rule.reminderTime || (rule.type === 'low_stock' ? '09:00' : '14:00');
    this.editingCategories = rule.categories && rule.categories.length > 0
      ? rule.categories.slice()
      : this.getDefaultReminderCategories();
    this.editingThreshold = rule.threshold > 0 ? rule.threshold : 3;
    this.ruleEditorVisible = true;
  }

  private openNewRuleEditor(type: 'expiry' | 'low_stock') {
    this.creatingRule = true;
    this.editingRuleId = this.generateRuleId();
    this.editingRuleType = type;
    this.editingRuleName = '';
    this.editingRuleEnabled = true;
    this.editingDaysBefore = 7;
    this.editingReminderTime = type === 'low_stock' ? '09:00' : '14:00';
    this.editingCategories = this.getDefaultReminderCategories();
    this.editingThreshold = 3;
    this.ruleEditorVisible = true;
  }

  private closeRuleEditor() {
    this.creatingRule = false;
    this.ruleEditorVisible = false;
    this.optionSelectorVisible = false;
  }

  private openOptionSelector(
    title: string,
    field: 'daysBefore' | 'time' | 'threshold' | 'ruleType',
    options: string[],
    currentValue: string
  ) {
    this.optionSelectorTitle = title;
    this.optionSelectorField = field;
    this.optionSelectorOptions = options;
    this.optionSelectorValue = currentValue;
    this.optionSelectorVisible = true;
  }

  private applySelectedOption(option: string) {
    this.optionSelectorValue = option;

    if (this.optionSelectorField === 'daysBefore') {
      this.editingDaysBefore = parseInt(option.replace('天', ''), 10);
    } else if (this.optionSelectorField === 'time') {
      this.editingReminderTime = option;
    } else if (this.optionSelectorField === 'threshold' && option !== '剩余数量') {
      this.editingThreshold = parseInt(option, 10);
    } else if (this.optionSelectorField === 'ruleType') {
      this.optionSelectorVisible = false;
      this.openNewRuleEditor(option === '库存提醒' ? 'low_stock' : 'expiry');
      return;
    }

    this.optionSelectorVisible = false;
  }

  private toggleEditingCategory(label: string) {
    if (this.editingCategories.includes(label)) {
      if (this.editingCategories.length === 1) {
        promptAction.showToast({
          message: '至少保留一个适用类别',
          duration: 2000
        });
        return;
      }
      this.editingCategories = this.editingCategories.filter((item: string) => item !== label);
      return;
    }

    this.editingCategories = this.editingCategories.concat([label]);
  }

  private saveRuleEdits() {
    const isCreatingRule = this.creatingRule;
    const updatedRule: ReminderRule = {
      id: this.editingRuleId,
      name: this.buildRuleName(this.editingRuleType),
      type: this.editingRuleType,
      enabled: this.editingRuleEnabled,
      daysBefore: this.editingRuleType === 'expiry' ? this.editingDaysBefore : 0,
      reminderTime: this.editingReminderTime,
      categories: this.editingRuleType === 'usage'
        ? []
        : this.editingCategories.slice(),
      threshold: this.editingRuleType === 'low_stock' ? this.editingThreshold : 0
    };

    if (this.creatingRule) {
      this.reminderRules = [updatedRule].concat(this.reminderRules);
    } else {
      this.reminderRules = this.reminderRules.map((rule: ReminderRule) => {
        if (rule.id !== this.editingRuleId) {
          return rule;
        }
        return updatedRule;
      });
    }

    this.refreshReminderView();
    this.closeRuleEditor();
    promptAction.showToast({
      message: isCreatingRule ? '提醒规则已创建' : '提醒规则已更新',
      duration: 2000
    });
  }

  private deleteEditingRule() {
    const ruleCountByType = this.reminderRules.filter(
      (rule: ReminderRule) => rule.type === this.editingRuleType
    ).length;

    if (ruleCountByType <= 1) {
      promptAction.showToast({
        message: '请至少保留一条同类型提醒规则',
        duration: 2000
      });
      return;
    }

    this.reminderRules = this.reminderRules.filter((rule: ReminderRule) => rule.id !== this.editingRuleId);
    this.refreshReminderView();
    this.closeRuleEditor();
    promptAction.showToast({
      message: '提醒规则已删除',
      duration: 2000
    });
  }

  private buildRuleName(type: 'expiry' | 'low_stock' | 'usage'): string {
    if (type === 'expiry') {
      return `过期前${this.editingDaysBefore}天提醒`;
    }

    if (type === 'low_stock') {
      return `库存低于${this.editingThreshold}件提醒`;
    }

    return this.editingRuleName;
  }

  private getEditingRulePreview(): string {
    if (this.editingRuleType === 'expiry') {
      return `提前 ${this.editingDaysBefore} 天提醒 · ${this.editingReminderTime}`;
    }

    if (this.editingRuleType === 'low_stock') {
      return `剩余数量 ≤ ${this.editingThreshold} 件 · ${this.editingReminderTime}`;
    }

    return this.editingRuleName;
  }

  private getEditingCategoryHelperText(): string {
    return `已选择 ${this.editingCategories.length} 个类别，提醒只在对应物品范围内触发。`;
  }

  private getRuleEditorTitle(): string {
    if (this.creatingRule) {
      return this.editingRuleType === 'expiry' ? '新建过期提醒' : '新建库存提醒';
    }
    return this.editingRuleType === 'expiry' ? '编辑过期提醒' : '编辑库存提醒';
  }

  private getRuleEditorDescription(): string {
    if (this.editingRuleType === 'expiry') {
      return this.creatingRule
        ? '参考现有过期提醒配置，设置提前天数、触达时间和适用类别后即可创建新规则。'
        : '按提醒频率、触达时间和适用类别精细配置到期提醒。';
    }

    return this.creatingRule
      ? '参考现有库存提醒配置，设置提醒依据、库存阈值、触达时间和适用类别后即可创建新规则。'
      : '按提醒依据、库存阈值、触达时间和适用类别精细配置补货提醒。';
  }

  private generateRuleId(): string {
    return `rule_${Date.now()}_${this.reminderRules.length + 1}`;
  }

  private getEditorSelectFieldValue(fieldType: EditorFieldType): string {
    switch (fieldType) {
      case 'daysBefore':
        return `${this.editingDaysBefore}天`;
      case 'reminderTime':
        return this.editingReminderTime;
      case 'threshold':
        return `${this.editingThreshold}`;
      case 'basis':
        return '剩余数量';
      default:
        return '';
    }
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
        Row() {
          // 左侧图标
          Row() {
            Image(this.getRuleIcon(this.rule.type))
              .width(AppIconConstants.ICON_SIZE_SM)
              .height(AppIconConstants.ICON_SIZE_SM)
              .fillColor(this.rule.enabled ? AppColors.PRIMARY : AppColors.TEXT_DISABLED);
          }
          .width(44)
          .height(44)
          .backgroundColor(this.rule.enabled ? AppColors.PRIMARY_BG : AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.LG)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .margin({ right: AppSpacing.MD });

          // 中间内容
          Column() {
            Row() {
              Text(this.rule.name)
                .fontSize(AppFontSize.MD)
                .fontWeight(AppFontWeight.MEDIUM)
                .fontColor(AppColors.TEXT_PRIMARY)
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis });

              Text(this.rule.enabled ? '启用中' : '已关闭')
                .fontSize(AppFontSize.XS)
                .fontColor(this.rule.enabled ? AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .backgroundColor(this.rule.enabled ? AppColors.PRIMARY_BG : AppColors.BG_SECONDARY)
                .borderRadius(AppRadius.FULL)
                .border({
                  width: 1,
                  color: this.rule.enabled ? AppColors.PRIMARY_LIGHT : AppColors.BORDER_DARK
                })
                .margin({ left: AppSpacing.XS });
            }
            .width('100%')
            .alignItems(VerticalAlign.Center);

            Text(this.getRuleDescription(this.rule))
              .fontSize(AppFontSize.SM)
              .fontColor(this.rule.enabled ? AppColors.TEXT_SECONDARY : AppColors.TEXT_TERTIARY)
              .margin({ top: 4 });

            Row() {
              Text(this.getRuleTypeLabel(this.rule))
                .fontSize(AppFontSize.XS)
                .fontColor(this.rule.enabled ? AppColors.PRIMARY_DARK : AppColors.TEXT_TERTIARY)
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .backgroundColor(this.rule.enabled ? '#F4F8FF' : AppColors.BG_SECONDARY)
                .borderRadius(AppRadius.FULL)
                .margin({ right: AppSpacing.XS });

              Text(this.getRuleHint(this.rule))
                .fontSize(AppFontSize.XS)
                .fontColor(this.rule.enabled ? AppColors.PRIMARY_DARK : AppColors.TEXT_DISABLED)
                .layoutWeight(1);
            }
            .width('100%')
            .margin({ top: 6 })
            .alignItems(VerticalAlign.Center);
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1);
        }
        .layoutWeight(1)
        .margin({ right: AppSpacing.MD });

        Column() {
          // 右侧开关
          Row() {
            Circle()
              .width(20)
              .height(20)
              .fill(AppColors.BG_PRIMARY)
              .shadow(AppShadow.SM)
              .animation({
                duration: 180,
                curve: Curve.EaseInOut
              });
          }
          .width(50)
          .height(30)
          .justifyContent(this.rule.enabled ? FlexAlign.End : FlexAlign.Start)
          .alignItems(VerticalAlign.Center)
          .backgroundColor(this.rule.enabled ? AppColors.PRIMARY : '#D7DCE3')
          .borderRadius(AppRadius.FULL)
          .padding({ left: 4, right: 4 })
          .border({
            width: 1,
            color: this.rule.enabled ? AppColors.PRIMARY : '#CBD2DA'
          })
          .onClick(() => {
            this.onToggle(this.rule);
          })
          .animation({
            duration: 180,
            curve: Curve.EaseInOut
          });

          Button('编辑')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_SECONDARY)
            .height(28)
            .backgroundColor(AppColors.BG_PRIMARY)
            .borderRadius(AppRadius.FULL)
            .border({
              width: 1,
              color: AppColors.BORDER_BASE
            })
            .padding({ left: 10, right: 10 })
            .margin({ top: AppSpacing.SM })
            .onClick(() => {
              this.onEdit(this.rule);
            });
        }
        .alignItems(HorizontalAlign.End);
      }
      .width('100%')
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.MD, bottom: AppSpacing.MD })
      .backgroundColor(this.rule.enabled ? '#FAFCFF' : AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.XL)
      .border({
        width: 1,
        color: this.rule.enabled ? '#D7E6FF' : AppColors.BORDER_LIGHT
      })
      .shadow(this.rule.enabled ? AppShadow.SM : {
        radius: 0,
        color: 'transparent',
        offsetX: 0,
        offsetY: 0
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
        return `提前${rule.daysBefore}天提醒 · ${rule.reminderTime}`;
      case 'low_stock':
        return `剩余数量 ≤ ${rule.threshold} 件 · ${rule.reminderTime}`;
      default:
        return '自定义规则';
    }
  }

  private getRuleHint(rule: ReminderRule): string {
    if (!rule.enabled) {
      return '关闭后不会参与当前提醒计算';
    }

    switch (rule.type) {
      case 'expiry':
        return rule.categories.length > 0
          ? `覆盖 ${rule.categories.length} 个类别，建议保留至少一条过期提醒规则`
          : '建议保持至少一条过期提醒规则启用';
      case 'low_stock':
        return rule.categories.length > 0
          ? `适用 ${rule.categories.slice(0, 3).join('、')}${rule.categories.length > 3 ? '等类别' : ''}`
          : '覆盖全部类别，缺货前及时提醒';
      default:
        return '启用后会参与当前提醒计算';
    }
  }

  private getRuleTypeLabel(rule: ReminderRule): string {
    switch (rule.type) {
      case 'expiry':
        return '保质期提醒';
      case 'low_stock':
        return '库存提醒';
      default:
        return '通用规则';
    }
  }
}
