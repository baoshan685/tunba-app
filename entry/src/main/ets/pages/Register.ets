import router from '@ohos.router';
import { StorageService } from '../services/StorageService';
import { navigationManager } from '../common/NavigationManager';
import { AuthAPIService, createAuthAPIService } from '../services/AuthAPIService';
import { RegisterRequest } from '../models/ApiModels';
import promptAction from '@ohos.prompt';
import { Context } from '@kit.AbilityKit';
import { AppColors, AppSpacing, AppRadius, AppFontSize, AppFontWeight } from '../common/AppDesignSystem';

@Entry
@Component
struct Register {
  @State username: string = '';
  @State email: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State loading: boolean = false;
  @State errorMessage: string = '';
  @State showPassword: boolean = false;
  @State agreedToTerms: boolean = false;

  private authAPIService: AuthAPIService | null = null;

  aboutToAppear() {
    navigationManager.setCurrentPageContext('pages/Register');
    this.authAPIService = createAuthAPIService(new StorageService(getContext(this)));
  }

  build() {
    Column() {
      Column() {
        Image($r('app.media.tbl_add'))
          .width(48)
          .height(48)
          .fillColor(AppColors.PRIMARY)
          .margin({ bottom: AppSpacing.MD });

        Text('创建账号')
          .fontSize(AppFontSize.XXL)
          .fontWeight(AppFontWeight.BOLD)
          .fontColor(AppColors.TEXT_PRIMARY);

        Text('加入囤吧物品管理系统')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ top: AppSpacing.XS });
      }
      .width('100%')
      .padding({ top: 48, bottom: AppSpacing.XXL })
      .backgroundColor(AppColors.BG_PRIMARY);

      Scroll() {
        Column() {
          if (this.errorMessage) {
            Row() {
              Text('⚠️').fontSize(14).margin({ right: AppSpacing.SM });
              Text(this.errorMessage).fontSize(AppFontSize.SM).fontColor(AppColors.ERROR).layoutWeight(1);
            }
            .width('100%')
            .padding(AppSpacing.MD)
            .backgroundColor(AppColors.ERROR_BG)
            .borderRadius(AppRadius.MD)
            .margin({ bottom: AppSpacing.MD });
          }

          this.InputRow('用户名', '请输入3-20个字符', $r('app.media.ext_avatar'),
            this.username, InputType.Normal, (v: string) => {
              this.username = v.trim();
              this.errorMessage = '';
            });

          this.InputRow('邮箱', '请输入邮箱地址', $r('app.media.email_icon'),
            this.email, InputType.Email, (v: string) => {
              this.email = v.trim();
              this.errorMessage = '';
            });

          this.PasswordRow();

          Row() {
            Checkbox()
              .select(this.agreedToTerms)
              .selectedColor(AppColors.PRIMARY)
              .onChange((v: boolean) => this.agreedToTerms = v);

            Text('我已阅读并同意')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ left: AppSpacing.SM });

            Text('《服务条款》')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.PRIMARY)
              .fontWeight(FontWeight.Medium)
              .onClick(() => router.pushUrl({ url: 'pages/TermsPage', params: { title: '服务条款' } }));

            Text('和')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ left: 4, right: 4 });

            Text('《隐私政策》')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.PRIMARY)
              .fontWeight(FontWeight.Medium)
              .onClick(() => router.pushUrl({ url: 'pages/PrivacyPage', params: { title: '隐私政策' } }));
          }
          .width('100%')
          .margin({ bottom: AppSpacing.LG });

          Button(this.loading ? '注册中...' : '注册')
            .width('100%')
            .height(50)
            .fontSize(16)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.ON_PRIMARY)
            .backgroundColor(AppColors.PRIMARY)
            .borderRadius(AppRadius.ROUND)
            .enabled(!this.loading && this.agreedToTerms && this.isFormValid())
            .onClick(() => this.handleRegister());

          Row() {
            Text('已有账号？').fontSize(AppFontSize.SM).fontColor(AppColors.TEXT_SECONDARY);
            Text('立即登录')
              .fontSize(AppFontSize.SM)
              .fontColor(AppColors.PRIMARY)
              .fontWeight(AppFontWeight.MEDIUM)
              .onClick(() => router.back());
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: AppSpacing.LG });
        }
        .padding(AppSpacing.LG);
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder InputRow(
    label: string,
    placeholder: string,
    icon: Resource,
    value: string,
    type: InputType,
    onChange: (value: string) => void
  ) {
    Column() {
      Row() {
        Image(icon)
          .width(20)
          .height(20)
          .fillColor(AppColors.TEXT_TERTIARY)
          .margin({ right: AppSpacing.MD });

        TextInput({ placeholder, text: value })
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .placeholderColor(AppColors.TEXT_TERTIARY)
          .backgroundColor('transparent')
          .type(type)
          .layoutWeight(1)
          .onChange(onChange);

        if (value) {
          Text('✓')
            .fontSize(16)
            .fontColor(AppColors.SUCCESS)
            .margin({ left: AppSpacing.SM });
        }
      }
      .height(48)
      .width('100%')
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.LG);
    }
    .margin({ bottom: AppSpacing.MD });
  }

  @Builder PasswordRow() {
    Column() {
      Row() {
        Image($r('app.media.reg_password'))
          .width(20)
          .height(20)
          .margin({ right: AppSpacing.MD });

        TextInput({ placeholder: '请输入密码（至少6位）', text: this.password })
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .placeholderColor(AppColors.TEXT_TERTIARY)
          .backgroundColor('transparent')
          .type(this.showPassword ? InputType.Normal : InputType.Password)
          .showPasswordIcon(false)
          .layoutWeight(1)
          .onChange((v: string) => {
            this.password = v;
            this.errorMessage = '';
          });

        Image(this.showPassword ? $r('app.media.pwd_show_new') : $r('app.media.pwd_hide_new'))
          .width(20)
          .height(20)
          .onClick(() => this.showPassword = !this.showPassword);
      }
      .height(48)
      .width('100%')
      .padding({ left: AppSpacing.MD, right: AppSpacing.SM })
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.LG)
      .margin({ bottom: AppSpacing.SM });

      Row() {
        Image($r('app.media.reg_password'))
          .width(20)
          .height(20)
          .margin({ right: AppSpacing.MD });

        TextInput({ placeholder: '确认密码', text: this.confirmPassword })
          .fontSize(AppFontSize.MD)
          .fontColor(AppColors.TEXT_PRIMARY)
          .placeholderColor(AppColors.TEXT_TERTIARY)
          .backgroundColor('transparent')
          .type(this.showPassword ? InputType.Normal : InputType.Password)
          .showPasswordIcon(false)
          .layoutWeight(1)
          .onChange((v: string) => {
            this.confirmPassword = v;
            this.errorMessage = '';
          });

        if (this.confirmPassword && this.password === this.confirmPassword) {
          Text('✓').fontSize(16).fontColor(AppColors.SUCCESS).margin({ left: AppSpacing.SM });
        }
      }
      .height(48)
      .width('100%')
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.LG);
    }
    .margin({ bottom: AppSpacing.MD });
  }

  private isFormValid(): boolean {
    if (!this.username || this.username.length < 3 || this.username.length > 20) return false;
    if (!this.email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(this.email)) return false;
    if (!this.password || this.password.length < 6) return false;
    if (!this.confirmPassword || this.password !== this.confirmPassword) return false;
    return true;
  }

  private async handleRegister() {
    if (!this.agreedToTerms) {
      this.errorMessage = '请先阅读并同意服务条款和隐私政策';
      return;
    }

    this.loading = true;
    this.errorMessage = '';

    try {
      if (!this.authAPIService) throw new Error('服务未初始化');

      const request: RegisterRequest = {
        username: this.username,
        email: this.email,
        password: this.password
      };

      const response = await this.authAPIService.register(request);

      if (response.success) {
        promptAction.showToast({ message: '注册成功，请登录' });
        router.back();
      } else {
        this.errorMessage = '注册失败，请稍后重试';
      }
    } catch (error) {
      this.errorMessage = error instanceof Error ? error.message : '注册失败，请稍后重试';
    } finally {
      this.loading = false;
    }
  }
}
