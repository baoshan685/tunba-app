import router from '@ohos.router';
import { AppColors, AppSpacing, AppRadius, AppFontSize, AppFontWeight, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants } from '../common/AppIconConstants';

interface FAQItem {
  question: string;
  answer: string;
  icon: Resource;
}

interface HelpSection {
  title: string;
  items: FAQItem[];
}

@Entry
@Component
struct HelpCenter {
  @State private currentIndex: number = 0;
  @State private expandedIndex: number = -1;

  private helpSections: HelpSection[] = [
    {
      title: '常见问题',
      items: [
        {
          question: '如何添加物品？',
          answer: '点击首页右下角的"+"按钮，选择"添加物品"，填写物品信息后点击保存即可。',
          icon: AppIconConstants.ICON_ADD_NEW
        },
        {
          question: '如何设置过期提醒？',
          answer: '在添加或编辑物品时，设置"有效期"日期。系统会在物品即将过期前自动提醒您。',
          icon: AppIconConstants.ALERT_EXPIRING
        },
        {
          question: '物品状态说明？',
          answer: '正常：物品在有效期内\n即将过期：7天内过期\n已过期：超过有效期\n已用完：数量为0',
          icon: AppIconConstants.TAB_ITEMS
        },
        {
          question: '如何管理存放位置？',
          answer: '在"我的"页面点击"位置管理"，可以添加、编辑或删除物品存放位置。',
          icon: AppIconConstants.PROFILE_LOCATION
        }
      ]
    },
    {
      title: '功能使用',
      items: [
        {
          question: '如何使用AI识别？',
          answer: '添加物品时，点击相机图标拍照，系统会自动识别物品信息并填充表单。',
          icon: AppIconConstants.QUICK_CAMERA
        },
        {
          question: '如何查看统计数据？',
          answer: '点击底部导航栏的"统计"标签，可查看物品数量、分类统计、过期趋势等数据。',
          icon: AppIconConstants.TAB_STATS
        },
        {
          question: '如何搜索物品？',
          answer: '在物品列表页面，点击顶部搜索框，输入物品名称或分类关键词即可快速查找。',
          icon: AppIconConstants.QUICK_SEARCH
        }
      ]
    },
    {
      title: '账户与安全',
      items: [
        {
          question: '如何修改个人信息？',
          answer: '在"我的"页面点击用户头像区域，进入"编辑资料"页面修改个人信息。',
          icon: AppIconConstants.PROFILE_EDIT
        },
        {
          question: '如何退出登录？',
          answer: '在"我的"页面底部点击"退出登录"按钮，确认后即可退出当前账户。',
          icon: AppIconConstants.PROFILE_LOGOUT
        },
        {
          question: '忘记密码怎么办？',
          answer: '在登录页面点击"忘记密码"，通过注册邮箱重置密码。',
          icon: AppIconConstants.PROFILE_SETTINGS
        }
      ]
    }
  ];

  build() {
    Column() {
      this.Header();

      Tabs({ barPosition: BarPosition.Start }) {
        ForEach(this.helpSections, (section: HelpSection, index: number) => {
          TabContent() {
            Column() {
              this.FAQList(section.items);
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Start)
            .alignItems(HorizontalAlign.Start);
          }
          .tabBar(this.TabBarBuilder(section.title));
        })
      }
      .barHeight(48)
      .animationDuration(200)
      .onChange((index: number) => {
        this.currentIndex = index;
        this.expandedIndex = -1;
      })
      .layoutWeight(1);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder Header() {
    Row() {
      Image($r('app.media.ic_back_new'))
        .width(24)
        .height(24)
        .onClick(() => router.back());

      Text('帮助中心')
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Blank()
        .width(24);
    }
    .width('100%')
    .height(56)
    .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
    .backgroundColor(AppColors.BG_PRIMARY)
    .border({ width: { bottom: 1 }, color: AppColors.BORDER_LIGHT });
  }

  @Builder TabBarBuilder(title: string) {
    Text(title)
      .fontSize(AppFontSize.MD)
      .fontWeight(this.currentIndex === this.helpSections.findIndex(s => s.title === title) ?
        AppFontWeight.BOLD : AppFontWeight.MEDIUM)
      .fontColor(this.currentIndex === this.helpSections.findIndex(s => s.title === title) ?
        AppColors.PRIMARY : AppColors.TEXT_SECONDARY)
      .width('100%')
      .textAlign(TextAlign.Center)
      .padding(AppSpacing.SM);
  }

  @Builder FAQList(items: FAQItem[]) {
    Scroll() {
      Column() {
        ForEach(items, (item: FAQItem, index: number) => {
          this.FAQItem(item, index);
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.MD, bottom: 100 });
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .align(Alignment.Top)
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder FAQItem(item: FAQItem, index: number) {
    Column() {
      Row() {
        Image(item.icon)
          .width(AppIconConstants.ICON_SIZE_MD)
          .height(AppIconConstants.ICON_SIZE_MD)
          .fillColor(AppColors.PRIMARY)
          .margin({ right: AppSpacing.MD });

        Text(item.question)
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1);

        Image(AppIconConstants.ICON_ARROW_RIGHT)
          .width(AppIconConstants.ICON_SIZE_SM)
          .height(AppIconConstants.ICON_SIZE_SM)
          .fillColor(AppColors.TEXT_TERTIARY)
          .rotate({ angle: this.expandedIndex === index ? 270 : 180 });
      }
      .width('100%')
      .height(AppSpacing.XXL + AppSpacing.MD)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .onClick(() => {
        this.expandedIndex = this.expandedIndex === index ? -1 : index;
      });

      if (this.expandedIndex === index) {
        Row() {
          Text(item.answer)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .lineHeight(22);
        }
        .width('100%')
        .padding({
          left: AppSpacing.XXL + AppSpacing.MD,
          right: AppSpacing.MD,
          top: AppSpacing.SM,
          bottom: AppSpacing.MD
        })
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .margin({ left: AppSpacing.MD, right: AppSpacing.MD, bottom: AppSpacing.SM });
      }
    }
    .width('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XL)
    .margin({ bottom: AppSpacing.SM })
    .shadow(AppShadow.SM)
    .border({ width: 1, color: AppColors.BORDER_LIGHT });
  }

  @Builder ContactSection() {
    Column() {
      Text('仍有问题？')
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.SM });

      Text('联系我们的客服团队获取帮助')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ bottom: AppSpacing.MD });

      Row() {
        Button('在线客服')
          .layoutWeight(1)
          .height(44)
          .backgroundColor(AppColors.PRIMARY)
          .fontColor(AppColors.ON_PRIMARY)
          .borderRadius(AppRadius.LG)
          .margin({ right: AppSpacing.SM })
          .onClick(() => {
            console.log('联系客服');
          });

        Button('意见反馈')
          .layoutWeight(1)
          .height(44)
          .backgroundColor(AppColors.BG_TERTIARY)
          .fontColor(AppColors.TEXT_PRIMARY)
          .borderRadius(AppRadius.LG)
          .border({ width: 1, color: AppColors.BORDER_LIGHT })
          .margin({ left: AppSpacing.SM })
          .onClick(() => {
            console.log('意见反馈');
          });
      }
      .width('100%');
    }
    .width('100%')
    .padding(AppSpacing.XL)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XL)
    .margin({ top: AppSpacing.MD, left: AppSpacing.MD, right: AppSpacing.MD })
    .shadow(AppShadow.SM)
    .border({ width: 1, color: AppColors.BORDER_LIGHT });
  }
}
