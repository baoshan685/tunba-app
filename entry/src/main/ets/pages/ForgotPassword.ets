import router from '@ohos.router';
import promptAction from '@ohos.prompt';
import { http } from '@kit.NetworkKit';
import { APIConfig } from '../services/APIConfig';
import {
  AppColors,
  AppSpacing,
  AppRadius,
  AppFontSize,
  AppFontWeight,
  AppShadow
} from '../common/AppDesignSystem';
import { AppIconConstants } from '../common/AppIconConstants';

@Entry
@Component
struct ForgotPassword {
  @State private email: string = '';
  @State private loading: boolean = false;
  @State private emailSent: boolean = false;
  @State private countdown: number = 60;
  @State private errorMessage: string = '';

  build() {
    Column() {
      // 顶部导航栏
      this.TopBar();

      Scroll() {
        Column() {
          if (!this.emailSent) {
            this.FormSection();
          } else {
            this.SuccessSection();
          }

          this.BackLink();
        }
        .width('100%')
        .padding({
          left: AppSpacing.LG,
          right: AppSpacing.LG,
          bottom: AppSpacing.XXL
        });
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .scrollBar(BarState.Off);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder TopBar() {
    Row() {
      // 返回按钮
      Button() {
        Image($r('app.media.ic_back_new'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor(AppColors.TEXT_PRIMARY);
      }
      .type(ButtonType.Normal)
      .backgroundColor('transparent')
      .width(40)
      .height(40)
      .onClick(() => {
        router.back();
      });

      Text('忘记密码')
        .fontSize(AppFontSize.LG)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      // 占位，保持标题居中
      Row()
        .width(40)
        .height(40);
    }
    .width('100%')
    .height(56)
    .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder FormSection() {
    Column() {
      // 说明卡片
      this.InfoCard();

      // 邮箱输入
      this.EmailInputCard();

      // 错误提示
      this.ErrorMessageSection();

      // 发送按钮
      this.SendButton();
    }
    .width('100%')
    .margin({ top: AppSpacing.LG });
  }

  @Builder InfoCard() {
    Column() {
      Row() {
        Image($r('app.media.tbl_home'))
          .width(48)
          .height(48)
          .objectFit(ImageFit.Contain)
          .fillColor(AppColors.PRIMARY)
          .margin({ right: AppSpacing.MD });

        Column() {
          Text('重置密码')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.BOLD)
            .fontColor(AppColors.TEXT_PRIMARY);

          Text('输入注册邮箱，我们将发送重置链接')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 4 });
        }
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%')
      .alignItems(VerticalAlign.Top);
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.PRIMARY_BG)
    .borderRadius(AppRadius.LG)
    .alignItems(HorizontalAlign.Start);
  }

  @Builder EmailInputCard() {
    Column() {
      Row() {
        Text('邮箱地址')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY);
      }
      .width('100%');

      Row() {
        Image(AppIconConstants.ICON_EMAIL)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(AppColors.TEXT_TERTIARY)
          .margin({ right: AppSpacing.MD });

        TextInput({ placeholder: '请输入注册邮箱', text: this.email })
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .placeholderColor(AppColors.TEXT_TERTIARY)
          .backgroundColor('transparent')
          .borderRadius(0)
          .padding(0)
          .border({ width: 0 })
          .height(44)
          .layoutWeight(1)
          .type(InputType.Normal)
          .onChange((value: string) => {
            this.email = value.trim();
            this.errorMessage = '';
          });
      }
      .width('100%')
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.LG)
      .alignItems(VerticalAlign.Center)
      .margin({ top: AppSpacing.XS });

      Text('请确保邮箱地址正确，以便接收重置链接')
        .fontSize(AppFontSize.XS)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: AppSpacing.SM });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ top: AppSpacing.LG });
  }

  @Builder ErrorMessageSection() {
    if (this.errorMessage) {
      Row() {
        Image($r('app.media.rm_delete'))
          .width(16)
          .height(16)
          .objectFit(ImageFit.Contain)
          .fillColor(AppColors.ERROR)
          .margin({ right: AppSpacing.SM });

        Text(this.errorMessage)
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.ERROR)
          .layoutWeight(1);
      }
      .width('100%')
      .padding(AppSpacing.MD)
      .backgroundColor(AppColors.ERROR_BG)
      .borderRadius(AppRadius.MD)
      .margin({ top: AppSpacing.MD });
    }
  }

  @Builder SendButton() {
    Button() {
      Row() {
        if (this.loading) {
          LoadingProgress()
            .width(20)
            .height(20)
            .color(AppColors.BG_PRIMARY)
            .margin({ right: AppSpacing.SM });
        }

        Text(this.loading ? '发送中...' : '发送重置邮件')
          .fontSize(AppFontSize.LG)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.BG_PRIMARY);
      }
    }
    .width('100%')
    .height(48)
    .backgroundColor(AppColors.PRIMARY)
    .borderRadius(AppRadius.MD)
    .margin({ top: AppSpacing.XL })
    .enabled(!this.loading && this.validateEmail())
    .opacity((!this.loading && this.validateEmail()) ? 1 : 0.6)
    .onClick(() => {
      this.sendResetEmail();
    });
  }

  @Builder SuccessSection() {
    Column() {
      // 成功图标
      Column() {
        Image($r('app.media.ext_email'))
          .width(64)
          .height(64)
          .objectFit(ImageFit.Contain)
          .fillColor(AppColors.SUCCESS);
      }
      .width(100)
      .height(100)
      .backgroundColor(AppColors.SUCCESS_BG)
      .borderRadius(AppRadius.ROUND)
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: AppSpacing.LG });

      // 成功文本
      Text('邮件已发送')
        .fontSize(AppFontSize.XXL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.SM });

      Text(`请查收 ${this.maskEmail(this.email)} 中的邮件`)
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ bottom: AppSpacing.XS });

      Text('点击邮件中的链接即可重置密码')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ bottom: AppSpacing.XL });

      // 分隔线
      Divider()
        .width('80%')
        .height(1)
        .color(AppColors.BORDER_LIGHT)
        .margin({ bottom: AppSpacing.XL });

      // 提示信息
      Column() {
        Row() {
          Image($r('app.media.rm_delete'))
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(AppColors.WARNING)
            .margin({ right: AppSpacing.SM });

          Text('没有收到邮件？')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .layoutWeight(1);
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .margin({ bottom: AppSpacing.SM });

        Text('• 请检查垃圾邮件文件夹')
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.TEXT_TERTIARY);

        Text('• 确认邮箱地址输入正确')
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.TEXT_TERTIARY);

        Text('• 稍后可能需要几分钟才能收到')
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.TEXT_TERTIARY);
      }
      .width('100%')
      .padding(AppSpacing.MD)
      .backgroundColor(AppColors.BG_TERTIARY)
      .borderRadius(AppRadius.MD)
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: AppSpacing.XL });

      // 重新发送按钮或倒计时
      if (this.countdown > 0) {
        Row() {
          Image($r('app.media.detail_date'))
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(AppColors.TEXT_TERTIARY)
            .margin({ right: AppSpacing.SM });

          Text(`${this.countdown}秒后可重新发送`)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_TERTIARY);
        }
        .width('100%')
        .padding(AppSpacing.MD)
        .backgroundColor(AppColors.BG_PRIMARY)
        .borderRadius(AppRadius.MD)
        .justifyContent(FlexAlign.Center);
      } else {
        Button('重新发送邮件')
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.PRIMARY)
          .backgroundColor('transparent')
          .border({ width: 1.5, color: AppColors.PRIMARY })
          .borderRadius(AppRadius.MD)
          .height(44)
          .width('100%')
          .onClick(() => {
            this.emailSent = false;
            this.countdown = 60;
          });
      }
    }
    .width('100%')
    .padding(AppSpacing.XXL)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.XXL)
    .margin({ top: AppSpacing.LG })
    .alignItems(HorizontalAlign.Center);
  }

  @Builder BackLink() {
    Row() {
      Text('返回登录')
        .fontSize(AppFontSize.MD)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.PRIMARY)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          router.back();
        });
    }
    .width('100%')
    .margin({ top: AppSpacing.XL });
  }

  private validateEmail(): boolean {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(this.email);
  }

  private async sendResetEmail() {
    if (!this.validateEmail()) {
      this.errorMessage = '请输入有效的邮箱地址';
      return;
    }

    this.loading = true;
    this.errorMessage = '';

    try {
      const httpRequest = http.createHttp();

      const response = await httpRequest.request(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AUTH_FORGOT}`,
        {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json'
          },
          extraData: {
            email: this.email
          },
          connectTimeout: APIConfig.TIMEOUT.CONNECT,
          readTimeout: APIConfig.TIMEOUT.REQUEST
        }
      );

      httpRequest.destroy();

      if (response.responseCode === 200) {
        this.emailSent = true;
        this.startCountdown();
        promptAction.showToast({
          message: '邮件发送成功',
          duration: 1500
        });
      } else {
        const resultStr: string = response.result as string;
        const data: Record<string, string> = JSON.parse(resultStr) as Record<string, string>;
        this.errorMessage = data.message || '发送失败，请稍后重试';
      }
    } catch (error) {
      console.error('发送重置邮件失败:', error);
      this.errorMessage = '网络错误，请检查网络连接';
    } finally {
      this.loading = false;
    }
  }

  private startCountdown() {
    this.countdown = 60;
    const timer = setInterval(() => {
      this.countdown--;
      if (this.countdown <= 0) {
        clearInterval(timer);
      }
    }, 1000);
  }

  private maskEmail(email: string): string {
    const parts = email.split('@');
    if (parts.length !== 2) {
      return email;
    }
    const name = parts[0];
    const domain = parts[1];
    if (name.length <= 2) {
      return `${name[0]}***@${domain}`;
    }
    return `${name.substring(0, 2)}***@${domain}`;
  }
}
