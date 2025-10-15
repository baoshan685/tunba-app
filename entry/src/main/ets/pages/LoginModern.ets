/**
 * 现代化登录页面
 * 采用Material Design 3设计规范
 */

import router from '@ohos.router';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { ModernTextInput, ModernButton } from '../components/ModernFormComponents';
import { ModernColors, ModernTypography, ModernSpacing, ModernRadius, ModernShadows } from '../common/ModernDesignSystem';
import { StyleConstants } from '../common/StyleConstants';
import { IconConstants } from '../common/IconConstants';
import { Icon } from '../components/IconComponents';
import { AuthAPIService, createAuthAPIService } from '../services/AuthAPIService';
import { LoginRequest } from '../models/ApiModels';
import promptAction from '@ohos.prompt';
import { Context } from '@kit.AbilityKit';

@Entry
@Component
struct LoginModern {
  // 登录表单状态
  @State private email: string = '';
  @State private password: string = '';
  @State private loading: boolean = false;
  @State private rememberMe: boolean = false;
  @State private errorMessage: string = '';

  // 登录方式状态
  @State private showPassword: boolean = false;
  @State private autoLogin: boolean = false;

  // 服务实例
  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;
  private authAPIService: AuthAPIService | null = null;

  aboutToAppear() {
    this.initializeServices();

    // 延迟执行异步操作，避免在渲染期间修改状态
    setTimeout(() => {
      this.checkLoginStatus();
      this.loadSavedCredentials();
    }, 0);
  }

  private initializeServices() {
    this.storageService = new StorageService(this.context);
    this.authAPIService = createAuthAPIService(this.storageService);
    this.authStore = createAuthStore(this.storageService);
  }

  private async checkLoginStatus() {
    if (!this.authStore) {
      return;
    }

    try {
      await this.authStore.restoreSession();
      const isAuthenticated = this.authStore.isAuthenticated();

      if (isAuthenticated) {
        // 已登录，跳转到主页
        router.replaceUrl({
          url: 'pages/IndexModern'
        }).catch((error: Error) => {
          console.error('跳转到主页失败:', error);
        });
      }
    } catch (error) {
      console.error('检查登录状态失败:', error);
    }
  }

  private async loadSavedCredentials() {
    if (this.storageService) {
      try {
        const savedEmail = await this.storageService.get('saved_email');
        const savedRemember = await this.storageService.get('remember_me');

        if (savedRemember && savedEmail) {
          this.email = savedEmail;
          this.rememberMe = true;
        }
      } catch (error) {
        console.error('加载保存的凭据失败:', error);
      }
    }
  }

  private async saveCredentials() {
    if (this.storageService) {
      try {
        if (this.rememberMe) {
          await this.storageService.set('saved_email', this.email);
          await this.storageService.set('remember_me', 'true');
        } else {
          await this.storageService.remove('saved_email');
          await this.storageService.remove('remember_me');
        }
      } catch (error) {
        console.error('保存凭据失败:', error);
      }
    }
  }

  private async handleLogin() {
    // 表单验证
    if (!this.validateForm()) {
      return;
    }

    try {
      this.loading = true;
      this.errorMessage = '';

      const loginRequest: LoginRequest = {
        email: this.email.trim(),
        password: this.password
      };

      if (!this.authStore) {
        throw new Error('认证服务未初始化');
      }

      const success = await this.authStore.login(loginRequest);

      if (success) {
        // 保存凭据
        await this.saveCredentials();

        promptAction.showToast({
          message: '登录成功',
          duration: 2000
        });

        // 跳转到主页
        router.replaceUrl({
          url: 'pages/IndexModern'
        }).catch((error: Error) => {
          console.error('跳转失败:', error);
        });
      } else {
        this.errorMessage = '登录失败，请检查用户名和密码';
      }
    } catch (error) {
      console.error('登录失败:', error);
      this.errorMessage = '登录失败，请稍后重试';
    } finally {
      this.loading = false;
    }
  }

  private validateForm(): boolean {
    if (!this.email.trim()) {
      this.errorMessage = '请输入邮箱地址';
      return false;
    }

    if (!this.validateEmail(this.email)) {
      this.errorMessage = '请输入有效的邮箱地址';
      return false;
    }

    if (!this.password) {
      this.errorMessage = '请输入密码';
      return false;
    }

    if (this.password.length < 6) {
      this.errorMessage = '密码长度至少6位';
      return false;
    }

    return true;
  }

  private validateEmail(email: string): boolean {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  }

  private navigateToRegister() {
    router.pushUrl({
      url: 'pages/RegisterModern'
    }).catch((error: Error) => {
      console.error('跳转注册页失败:', error);
    });
  }

  private handleQuickLogin(type: string) {
    console.log('快速登录:', type);
    promptAction.showToast({
      message: `${type}登录功能开发中`,
      duration: 2000
    });
  }

  build() {
    Column() {
      // 主内容
      Scroll() {
        Column() {
          // 头部装饰区域
          this.HeaderSection();

          // 登录表单
          this.LoginFormSection();

          // 其他操作
          this.ActionLinksSection();

          // 快速登录
          this.QuickLoginSection();

          // 底部装饰
          this.FooterSection();
        }
        .width('100%')
        .padding({ horizontal: ModernSpacing.LG });
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ModernColors.BACKGROUND_ALT);
  }

  @Builder HeaderSection() {
    Column() {
      Spacer()
        .height(ModernSpacing.XXL);

      // Logo区域
      Column() {
        // Logo图标
        Text('🏠')
          .fontSize(64)
          .margin({ bottom: ModernSpacing.MD });

        Text('家庭物品管家')
          .fontSize(ModernTypography.HEADLINE_LARGE)
          .fontWeight(ModernTypography.WEIGHT_BOLD)
          .fontColor(ModernColors.ON_SURFACE)
          .margin({ bottom: ModernSpacing.SM });

        Text('智能管理，轻松生活')
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE_VARIANT);
      }
      .margin({ bottom: ModernSpacing.XXXL });

      Spacer()
        .height(ModernSpacing.LG);
    }
    .width('100%');
  }

  @Builder LoginFormSection() {
    Column() {
      Text('欢迎回来')
        .fontSize(ModernTypography.TITLE_LARGE)
        .fontWeight(ModernTypography.WEIGHT_BOLD)
        .fontColor(ModernColors.ON_SURFACE)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.LG });

      // 邮箱输入
      ModernTextInput({
        label: '邮箱地址',
        placeholder: '请输入邮箱地址',
        text: this.email,
        type: 'text',
        required: true,
        maxLength: 50,
        icon: '📧',
        onChange: (value: string) => {
          this.email = value;
          if (this.errorMessage) {
            this.errorMessage = '';
          }
        }
      });

      // 密码输入
      ModernTextInput({
        label: '密码',
        placeholder: '请输入密码',
        text: this.password,
        type: 'password',
        required: true,
        maxLength: 20,
        icon: '🔒',
        onChange: (value: string) => {
          this.password = value;
          if (this.errorMessage) {
            this.errorMessage = '';
          }
        }
      });

      // 记住密码
      Row() {
        Row() {
          // 这里需要实现复选框组件，暂时用按钮代替
          Button(this.rememberMe ? '✓' : '')
            .fontSize(ModernTypography.BODY_SMALL)
            .width(20)
            .height(20)
            .backgroundColor(this.rememberMe ? ModernColors.PRIMARY : ModernColors.SURFACE_CONTAINER)
            .borderRadius(ModernRadius.XS)
            .border({
              width: 1,
              color: ModernColors.OUTLINE
            })
            .onClick(() => {
              this.rememberMe = !this.rememberMe;
            });

          Text('记住密码')
            .fontSize(ModernTypography.BODY_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE)
            .margin({ left: ModernSpacing.SM });
        }
        .layoutWeight(1);

        Button('忘记密码？')
          .fontSize(ModernTypography.BODY_SMALL)
          .fontColor(ModernColors.PRIMARY)
          .backgroundColor('transparent')
          .onClick(() => {
            console.log('忘记密码功能待实现');
          });
      }
      .width('100%')
      .margin({ bottom: ModernSpacing.LG });

      // 错误信息
      if (this.errorMessage) {
        Text(this.errorMessage)
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ERROR)
          .textAlign(TextAlign.Center)
          .margin({ bottom: ModernSpacing.MD });
      }

      // 登录按钮
      ModernButton({
        label: '登录',
        type: 'primary',
        size: 24,
        fullWidth: true,
        loading: this.loading,
        onClick: () => this.handleLogin()
      });
    }
    .width('100%')
    .padding(ModernSpacing.LG)
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.LG)
    .shadow(ModernShadows.MEDIUM);
  }

  @Builder ActionLinksSection() {
    Column() {
      Row() {
        Text('还没有账号？')
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.ON_SURFACE_VARIANT);

        Button('立即注册')
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontColor(ModernColors.PRIMARY)
          .backgroundColor('transparent')
          .onClick(() => this.navigateToRegister());
      }
      .justifyContent(FlexAlign.Center)
      .margin({ vertical: ModernSpacing.LG });

      Divider()
        .color(ModernColors.OUTLINE_VARIANT)
        .margin({ vertical: ModernSpacing.MD });

      Text('或使用其他方式登录')
        .fontSize(ModernTypography.BODY_MEDIUM)
        .fontColor(ModernColors.ON_SURFACE_VARIANT);
    }
    .width('100%');
  }

  @Builder QuickLoginSection() {
    Column() {
      // 快速登录按钮
      Row() {
        // 微信登录
        ModernButton({
          label: '微信',
          type: 'outline',
          size: 20,
          icon: '💬',
          fullWidth: false,
          onClick: () => this.handleQuickLogin('微信')
        });

        ModernButton({
          label: 'QQ',
          type: 'outline',
          size: 20,
          icon: '🐧',
          fullWidth: false,
          onClick: () => this.handleQuickLogin('QQ')
        });

        ModernButton({
          label: 'Apple ID',
          type: 'outline',
          size: 20,
          icon: '🍎',
          fullWidth: false,
          onClick: () => this.handleQuickLogin('Apple ID')
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%');
  }

  @Builder FooterSection() {
    Column() {
      Spacer()
        .height(ModernSpacing.XL);

      Text('登录即表示同意《用户协议》和《隐私政策》')
        .fontSize(ModernTypography.LABEL_SMALL)
        .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
        .textAlign(TextAlign.Center)
        .margin({ bottom: ModernSpacing.MD });

      Text('© 2024 家庭物品管家')
        .fontSize(ModernTypography.LABEL_SMALL)
        .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM);

      Spacer()
        .height(ModernSpacing.MD);
    }
    .width('100%');
  }
}