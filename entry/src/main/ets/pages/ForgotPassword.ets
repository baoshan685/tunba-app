import router from '@ohos.router';
import promptAction from '@ohos.prompt';
import { http } from '@kit.NetworkKit';
import { APIConfig } from '../services/APIConfig';
import {
  AppColors,
  AppSpacing,
  AppRadius,
  AppFontSize,
  AppFontWeight
} from '../common/AppDesignSystem';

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
      this.HeaderSection();

      Scroll() {
        Column() {
          if (!this.emailSent) {
            this.EmailInputSection();
            this.ErrorMessageSection();
            this.SendButton();
          } else {
            this.SuccessSection();
          }

          this.BackLink();
        }
        .width('100%')
        .padding({ left: AppSpacing.LG, right: AppSpacing.LG });
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder HeaderSection() {
    Column() {
      Image($r('app.media.tbl_home'))
        .width(64)
        .height(64)
        .objectFit(ImageFit.Contain)
        .fillColor(AppColors.PRIMARY)
        .margin({ bottom: AppSpacing.LG });

      Text('忘记密码')
        .fontSize(AppFontSize.XXL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.XS });

      Text(this.emailSent ? '邮件已发送' : '请输入您的注册邮箱')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY);
    }
    .width('100%')
    .padding({ top: 60, bottom: AppSpacing.XXL })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder EmailInputSection() {
    Column() {
      Row() {
        Text('邮箱地址')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ bottom: AppSpacing.XS });
      }
      .width('100%');

      Row() {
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
      .padding(AppSpacing.MD)
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.LG);

      Text('我们将向您的邮箱发送密码重置链接')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: AppSpacing.SM });
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ top: AppSpacing.XL });
  }

  @Builder ErrorMessageSection() {
    if (this.errorMessage) {
      Row() {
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
    Button(this.loading ? '发送中...' : '发送重置邮件')
      .fontSize(AppFontSize.LG)
      .fontWeight(AppFontWeight.MEDIUM)
      .fontColor(AppColors.BG_PRIMARY)
      .backgroundColor(AppColors.PRIMARY)
      .borderRadius(AppRadius.MD)
      .width('100%')
      .height(48)
      .margin({ top: AppSpacing.XL })
      .enabled(!this.loading && this.validateEmail())
      .opacity((!this.loading && this.validateEmail()) ? 1 : 0.6)
      .onClick(() => {
        this.sendResetEmail();
      });
  }

  @Builder SuccessSection() {
    Column() {
      Row() {
        Image($r('app.media.tbl_home'))
          .width(48)
          .height(48)
          .objectFit(ImageFit.Contain)
          .fillColor(AppColors.SUCCESS)
          .margin({ right: AppSpacing.MD });
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: AppSpacing.LG });

      Text('邮件已发送')
        .fontSize(AppFontSize.LG)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.SM });

      Text(`请查收 ${this.maskEmail(this.email)} 中的邮件`)
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ bottom: AppSpacing.SM });

      Text('点击邮件中的链接即可重置密码')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY);

      if (this.countdown > 0) {
        Text(`${this.countdown}秒后可重新发送`)
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: AppSpacing.LG });
      } else {
        Button('重新发送')
          .fontSize(AppFontSize.MD)
          .fontWeight(AppFontWeight.MEDIUM)
          .fontColor(AppColors.PRIMARY)
          .backgroundColor('transparent')
          .border({ width: 1, color: AppColors.PRIMARY })
          .borderRadius(AppRadius.MD)
          .height(40)
          .margin({ top: AppSpacing.LG })
          .onClick(() => {
            this.emailSent = false;
            this.countdown = 60;
          });
      }
    }
    .width('100%')
    .padding(AppSpacing.XL)
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.LG)
    .margin({ top: AppSpacing.XL });
  }

  @Builder BackLink() {
    Text('返回登录')
      .fontSize(AppFontSize.SM)
      .fontWeight(AppFontWeight.MEDIUM)
      .fontColor(AppColors.PRIMARY)
      .margin({ top: AppSpacing.XL, bottom: AppSpacing.XL })
      .onClick(() => {
        router.back();
      });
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
        `${APIConfig.getBaseURL()}/auth/forgot`,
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
