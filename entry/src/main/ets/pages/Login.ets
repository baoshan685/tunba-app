import router from '@ohos.router';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { AppIconConstants } from "../common/AppIconConstants";
import { IconConstants } from "../common/IconConstants";
import { navigationManager } from '../common/NavigationManager';
import { AuthAPIService, createAuthAPIService } from '../services/AuthAPIService';
import { LoginRequest } from '../models/ApiModels';
import promptAction from '@ohos.prompt';
import { Context } from '@kit.AbilityKit';
import {
  AppColors,
  AppSpacing,
  AppRadius,
  AppFontSize,
  AppFontWeight,
  AppShadow
} from '../common/AppDesignSystem';

@Entry
@Component
struct Login {
  @State private email: string = '';
  @State private password: string = '';
  @State private loading: boolean = false;
  @State private errorMessage: string = '';
  @State private passwordVisible: boolean = false;
  @State private agreedToTerms: boolean = false;

  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;
  private authAPIService: AuthAPIService | null = null;

  aboutToAppear() {
    navigationManager.setCurrentPageContext('pages/Login');
    navigationManager.updateCurrentIndexFromRoute();

    this.storageService = new StorageService(this.context);
    this.authAPIService = createAuthAPIService(this.storageService);
    this.authStore = createAuthStore(this.storageService);

    setTimeout(() => {
      this.checkLoginStatus();
    }, 0);
  }

  aboutToDisappear() {
  }

  build() {
    Column() {
      this.HeaderSection();

      Scroll() {
        Column() {
          this.PasswordLoginForm();
          this.TermsAgreementRow();
          this.ErrorMessageSection();
          this.LoginButton();
          this.RegisterAndForgotLinks();
        }
        .width('100%')
        .padding({ left: AppSpacing.LG, right: AppSpacing.LG })
        .margin({ top: -72 });
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off);

      this.FooterSection();
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder HeaderSection() {
    Column() {
      Image($r('app.media.logo'))
        .width(64)
        .height(64)
        .objectFit(ImageFit.Contain)
        .margin({ bottom: AppSpacing.MD });

      Text('欢迎使用')
        .fontSize(AppFontSize.XXL)
        .fontWeight(AppFontWeight.BOLD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ bottom: AppSpacing.XS });

      Text('囤吧-物品管理系统')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ bottom: AppSpacing.MD });

      Text('请登录您的账户继续')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY);
    }
    .width('100%')
    .padding({ top: AppSpacing.MD, bottom: AppSpacing.XS })
    .backgroundColor(AppColors.BG_PRIMARY);
  }

  @Builder PasswordLoginForm() {
    Column() {
      this.InputCard(
        '',
        this.email,
        '请输入邮箱地址',
        AppIconConstants.ICON_EMAIL,
        false,
        (value: string) => {
          this.email = value.trim();
          setTimeout(() => {
            this.errorMessage = '';
          }, 0);
        },
        InputType.Normal
      );

      this.PasswordInputCard(
        '',
        this.password,
        '请输入密码',
        true,
        (value: string) => {
          this.password = value;
          setTimeout(() => {
            this.errorMessage = '';
          }, 0);
        }
      );
    }
    .width('100%')
    .margin({ top: 0, bottom: AppSpacing.MD });
  }

  @Builder InputCard(
    label: string,
    value: string,
    placeholder: string,
    icon: Resource,
    isLast: boolean,
    onChange: (value: string) => void,
    inputType: InputType = InputType.Normal,
    rightIcon?: Resource,
    onIconClick?: () => void
  ) {
    Column() {
      if (label) {
        Row() {
          Text(label)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ bottom: AppSpacing.XS });
        }
        .width('100%');
      }

      Row() {
        Image(icon)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(AppColors.TEXT_TERTIARY)
          .margin({ right: AppSpacing.MD });

        TextInput({ placeholder: placeholder, text: value })
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .placeholderColor(AppColors.TEXT_TERTIARY)
          .backgroundColor('transparent')
          .borderRadius(0)
          .padding(0)
          .border({ width: 0 })
          .height(36)
          .layoutWeight(1)
          .type(inputType)
          .onChange(onChange);

        if (rightIcon && onIconClick) {
          Image(rightIcon)
            .width(20)
            .height(20)
            .objectFit(ImageFit.Contain)
            .fillColor(AppColors.TEXT_TERTIARY)
            .margin({ left: AppSpacing.SM })
            .onClick(onIconClick);
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM })
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.LG)
    .margin({ bottom: isLast ? 0 : AppSpacing.MD });
  }

  @Builder PasswordInputCard(
    label: string,
    value: string,
    placeholder: string,
    isLast: boolean,
    onChange: (value: string) => void
  ) {
    Column() {
      if (label) {
        Row() {
          Text(label)
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ bottom: AppSpacing.XS });
        }
        .width('100%');
      }

      Row() {
        Image(AppIconConstants.ICON_PASSWORD)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .margin({ right: AppSpacing.MD });

        TextInput({ placeholder: placeholder, text: value })
          .key('password-input')
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .placeholderColor(AppColors.TEXT_TERTIARY)
          .backgroundColor('transparent')
          .borderRadius(0)
          .padding(0)
          .border({ width: 0 })
          .height(36)
          .layoutWeight(1)
          .type(this.passwordVisible ? InputType.Normal : InputType.Password)
          .showPasswordIcon(false)
          .onChange((value: string) => {
            onChange(value);
          });

        if (this.passwordVisible) {
          Image(AppIconConstants.PASSWORD_SHOW)
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain)
            .margin({ left: AppSpacing.SM })
            .key('password-show')
            .onClick(() => {
              this.passwordVisible = false;
            });
        } else {
          Image(AppIconConstants.PASSWORD_HIDE)
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain)
            .margin({ left: AppSpacing.SM })
            .key('password-hide')
            .onClick(() => {
              this.passwordVisible = true;
            });
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .padding({ left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM })
    .backgroundColor(AppColors.BG_PRIMARY)
    .borderRadius(AppRadius.LG)
    .margin({ bottom: isLast ? 0 : AppSpacing.MD });
  }

  @Builder TermsAgreementRow() {
    Row() {
      Checkbox()
        .select(this.agreedToTerms)
        .selectedColor(AppColors.PRIMARY)
        .onChange((v: boolean) => {
          this.agreedToTerms = v;
          setTimeout(() => {
            this.errorMessage = '';
          }, 0);
        });

      Text('我已阅读并同意')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ left: AppSpacing.SM });

      Text('《服务条款》')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.PRIMARY)
        .fontWeight(AppFontWeight.MEDIUM)
        .onClick(() => {
          router.pushUrl({ url: 'pages/TermsPage', params: { title: '服务条款' } });
        });

      Text('和')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ left: 4, right: 4 });

      Text('《隐私政策》')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.PRIMARY)
        .fontWeight(AppFontWeight.MEDIUM)
        .onClick(() => {
          router.pushUrl({ url: 'pages/PrivacyPage', params: { title: '隐私政策' } });
        });
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .margin({ top: AppSpacing.SM, bottom: AppSpacing.MD });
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

        if (this.errorMessage.includes('网络')) {
          Button('重试')
            .fontSize(AppFontSize.SM)
            .fontColor(AppColors.PRIMARY)
            .backgroundColor('transparent')
            .height(28)
            .padding({ left: AppSpacing.SM, right: AppSpacing.SM })
            .onClick(() => {
              this.retryLogin();
            });
        }
      }
      .width('100%')
      .padding(AppSpacing.MD)
      .backgroundColor(AppColors.ERROR_BG)
      .borderRadius(AppRadius.MD)
      .margin({ bottom: AppSpacing.LG });
    }
  }

  @Builder LoginButton() {
    Button(this.loading ? '登录中...' : '登录')
      .fontSize(AppFontSize.LG)
      .fontWeight(AppFontWeight.MEDIUM)
      .fontColor(AppColors.BG_PRIMARY)
      .backgroundColor(AppColors.PRIMARY)
      .borderRadius(AppRadius.MD)
      .width('100%')
      .height(48)
      .enabled(this.canSubmit())
      .opacity(this.canSubmit() ? 1 : 0.6)
      .onClick(() => {
        this.handleLogin();
      });
  }

  @Builder RegisterAndForgotLinks() {
    Row() {
      Text('立即注册')
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.PRIMARY)
        .onClick(() => {
          this.navigateToRegister();
        });

      Blank();

      Text('忘记密码')
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.PRIMARY)
        .onClick(() => {
          this.navigateToForgotPassword();
        });
    }
    .width('100%')
    .margin({ top: AppSpacing.MD });
  }

  @Builder ActionLinks() {
    Column() {
      Row() {
        Divider()
          .height(1)
          .layoutWeight(1)
          .color(AppColors.BORDER_LIGHT);

        Text('其他登录方式')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ left: AppSpacing.MD, right: AppSpacing.MD });

        Divider()
          .height(1)
          .layoutWeight(1)
          .color(AppColors.BORDER_LIGHT);
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .margin({ top: AppSpacing.XL, bottom: AppSpacing.LG });

      Button() {
        Row() {
          Image($r('app.media.pf_settings'))
            .width(20)
            .height(20)
            .objectFit(ImageFit.Contain)
            .fillColor(AppColors.BG_PRIMARY)
            .margin({ right: AppSpacing.SM });

          Text('微信登录')
            .fontSize(AppFontSize.MD)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.BG_PRIMARY);
        }
      }
      .width('100%')
      .height(48)
      .backgroundColor('#07C160')
      .borderRadius(AppRadius.MD)
      .onClick(() => {
        this.loginWithWechat();
      });
    }
    .width('100%')
    .margin({ top: AppSpacing.LG });
  }

  @Builder FooterSection() {
    Column()
      .width('100%')
      .height(0);
  }

  private validateForm(): boolean {
    if (!this.email.trim()) {
      return false;
    }
    if (!this.password) {
      return false;
    }
    return true;
  }

  private canSubmit(): boolean {
    return !this.loading && this.validateForm() && this.agreedToTerms;
  }

  private async handleLogin() {
    if (!this.validateForm()) {
      this.errorMessage = '请填写完整的登录信息';
      return;
    }

    if (!this.agreedToTerms) {
      this.errorMessage = '请先阅读并同意服务条款和隐私政策';
      return;
    }

    this.loading = true;

    setTimeout(() => {
      this.errorMessage = '';
    }, 0);

    try {
      await this.handlePasswordLogin();
    } catch (error) {
      console.error('登录失败:', error);
      this.errorMessage = error instanceof Error ? error.message : '登录失败，请重试';
    } finally {
      this.loading = false;
    }
  }

  private async handlePasswordLogin() {
    if (!this.authAPIService || !this.email || !this.password) {
      throw new Error('请填写完整的登录信息');
    }

    const loginRequest: LoginRequest = {
      email: this.email,
      password: this.password
    };

    console.log('密码登录:', { email: this.email });

    const loginResponse = await this.authAPIService.login(loginRequest);

    if (!loginResponse.success) {
      throw new Error('登录响应异常');
    }

    this.navigateToHome();
  }

  private async retryLogin() {
    this.errorMessage = '';
    await this.handleLogin();
  }

  private navigateToHome() {
    console.log('登录成功，准备跳转到首页');
    router.replaceUrl({
      url: 'pages/Index',
      params: { refreshData: true }
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  private navigateToRegister() {
    router.pushUrl({
      url: 'pages/Register'
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  private navigateToForgotPassword() {
    router.pushUrl({
      url: 'pages/ForgotPassword'
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  private loginWithWechat() {
    console.log('微信登录');
  }

  private loginWithQQ() {
    console.log('QQ登录');
  }

  private async checkLoginStatus() {
    if (!this.authAPIService) {
      return;
    }

    try {
      const isLoggedIn = await this.authAPIService.isAuthenticated();
      if (isLoggedIn) {
        console.log('用户已登录，自动跳转到首页');
        this.navigateToHome();
      }
    } catch (error) {
      console.error('检查登录状态失败:', error);
    }
  }
}
