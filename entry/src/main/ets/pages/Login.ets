import router from '@ohos.router';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { StyleConstants } from '../common/StyleConstants';
import { IconConstants } from '../common/IconConstants';
import { Icon } from '../components/IconComponents';
import { navigationManager } from '../common/NavigationManager';
import { AuthAPIService, createAuthAPIService } from '../services/AuthAPIService';
import { LoginRequest } from '../models/ApiModels';
import promptAction from '@ohos.prompt';
import { Context } from '@kit.AbilityKit';

@Entry
@Component
struct Login {
  // 登录表单状态
  @State private email: string = '';
  @State private password: string = '';
  @State private loading: boolean = false;
  @State private rememberMe: boolean = false;
  @State private errorMessage: string = '';

  // 登录方式状态
  @State private showPassword: boolean = false;

  // 记住登录选项
  @State private autoLogin: boolean = false;

  
  // 服务实例
  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;
  private authAPIService: AuthAPIService | null = null;

  aboutToAppear() {
    // 初始化导航状态
    navigationManager.setCurrentPageContext('pages/Login');
    navigationManager.updateCurrentIndexFromRoute();

    // 初始化服务
    this.storageService = new StorageService(this.context);
    this.authAPIService = createAuthAPIService(this.storageService);
    this.authStore = createAuthStore(this.storageService);

    // 延迟执行异步操作，避免在渲染期间修改状态
    setTimeout(() => {
      this.checkLoginStatus();
      this.loadSavedCredentials();
    }, 0);
  }

  aboutToDisappear() {
    // 清理资源
  }

  build() {
    Column() {
      // 顶部装饰区域
      this.HeaderSection();

      // 登录表单区域
      Scroll() {
        Column() {
          // 密码登录表单
          this.PasswordLoginForm();

          // 记住登录选项
          this.RememberLoginOptions();

          // 错误信息显示
          this.ErrorMessageSection();

          // 登录按钮
          this.LoginButton();

          // 其他操作链接
          this.ActionLinks();
        }
        .width('100%')
        .padding(16);
      }
      .layoutWeight(1);

      // 底部装饰
      this.FooterSection();
    }
    .width('100%')
    .height('100%')
    .backgroundColor(StyleConstants.BACKGROUND_SECONDARY);
  }

  @Builder HeaderSection() {
    Column() {
      // Logo和应用信息
      Row() {
        Icon({
          icon: IconConstants.TAB_HOME,
          iconSize: 'xlarge',
          color: StyleConstants.PRIMARY_COLOR
        })
        .margin({ right: 16 });

        Column() {
          Text('家庭物品管理')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY);

          Text('轻松管理您的家庭物品')
            .fontSize(14)
            .fontColor(StyleConstants.TEXT_SECONDARY)
            .margin({ top: 4 });
        }
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 24 });

      // 欢迎信息
      Text('欢迎回来！')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(StyleConstants.TEXT_PRIMARY)
        .margin({ bottom: 8 });

      Text('请登录您的账户继续使用')
        .fontSize(16)
        .fontColor(StyleConstants.TEXT_SECONDARY);
    }
    .width('100%')
    .padding({ top: 60, bottom: 40 })
    .backgroundColor(StyleConstants.BACKGROUND_CARD);
  }

  
  @Builder PasswordLoginForm() {
    Column() {
      // 用户名输入
      Column() {
        Text('用户名')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(StyleConstants.GRAY_700)
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 6 });

        Row() {
          Icon({
            icon: IconConstants.USER_PROFILE,
            iconSize: 'small',
            color: StyleConstants.TEXT_SECONDARY
          })
          .margin({ right: 8 });

          TextInput({ placeholder: '请输入邮箱', text: this.email })
            .fontSize(14)
            .fontColor(StyleConstants.GRAY_700)
            .backgroundColor(StyleConstants.BACKGROUND_INPUT)
            .borderRadius(8)
            .padding({ left: 12, right: 12, top: 12, bottom: 12 })
            .border({ width: 1, color: this.errorMessage ? StyleConstants.DANGER_COLOR : StyleConstants.GRAY_200 })
            .height(44)
            .layoutWeight(1)
            .onChange((value: string) => {
              this.email = value.trim();
              setTimeout(() => {
                this.errorMessage = '';
              }, 0);
            });
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);
      }
      .width('100%')
      .margin({ bottom: 16 });

      // 密码输入
      Column() {
        Text('密码')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(StyleConstants.GRAY_700)
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 6 });

        Row() {
          Icon({
            icon: IconConstants.USER_PASSWORD,
            iconSize: 'small',
            color: StyleConstants.TEXT_SECONDARY
          })
          .margin({ right: 8 });

          TextInput({ placeholder: '请输入密码', text: this.password })
            .fontSize(14)
            .fontColor(StyleConstants.GRAY_700)
            .backgroundColor(StyleConstants.BACKGROUND_INPUT)
            .borderRadius(8)
            .padding({ left: 12, right: 12, top: 12, bottom: 12 })
            .border({ width: 1, color: this.errorMessage ? StyleConstants.DANGER_COLOR : StyleConstants.GRAY_200 })
            .height(44)
            .layoutWeight(1)
            .type(this.showPassword ? InputType.Normal : InputType.Password)
            .onChange((value: string) => {
              this.password = value;
              setTimeout(() => {
                this.errorMessage = '';
              }, 0);
            });

          Button() {
            Icon({
              icon: this.showPassword ? IconConstants.STATUS_SUCCESS : IconConstants.STATUS_ERROR,
              iconSize: 'small',
              color: StyleConstants.TEXT_SECONDARY
            });
          }
          .backgroundColor('transparent')
          .width(32)
          .height(32)
          .onClick(() => {
            this.showPassword = !this.showPassword;
          });
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);
      }
      .width('100%')
      .margin({ bottom: 16 });
    }
    .width('100%');
  }

  
  
  @Builder RememberLoginOptions() {
    Column() {
      // 记住我
      Row() {
        Checkbox({ name: 'rememberMe', group: 'loginForm' })
          .select(this.rememberMe)
          .selectedColor(StyleConstants.PRIMARY_COLOR)
          .onChange((value: boolean) => {
            this.rememberMe = value;
          });

        Text('记住我')
          .fontSize(12)
          .fontColor(StyleConstants.TEXT_SECONDARY);

        Blank();

        Checkbox({ name: 'autoLogin', group: 'loginForm' })
          .select(this.autoLogin)
          .selectedColor(StyleConstants.PRIMARY_COLOR)
          .onChange((value: boolean) => {
            this.autoLogin = value;
          });

        Text('自动登录')
          .fontSize(12)
          .fontColor(StyleConstants.TEXT_SECONDARY);
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 16 });
    }
    .width('100%');
  }

  @Builder ErrorMessageSection() {
    if (this.errorMessage) {
      Column() {
        Row() {
          Icon({
            icon: IconConstants.STATUS_ERROR,
            iconSize: 'small',
            color: StyleConstants.DANGER_COLOR
          })
          .margin({ right: 8 });

          Text(this.errorMessage)
            .fontSize(12)
            .fontColor(StyleConstants.DANGER_COLOR)
            .layoutWeight(1);
        }
        .width('100%')
        .margin({ bottom: 8 });

        // 如果是网络错误，显示重试按钮
        if (this.errorMessage.includes('网络连接失败') || this.errorMessage.includes('网络')) {
          Button('重试连接')
            .fontSize(12)
            .fontColor(StyleConstants.TEXT_WHITE)
            .backgroundColor(StyleConstants.PRIMARY_COLOR)
            .borderRadius(6)
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .onClick(() => {
              this.retryLogin();
            });
        }
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#FEF2F2')
      .borderRadius(6)
      .border({ width: 1, color: '#FECACA' })
      .margin({ bottom: 16 });
    }
  }

  @Builder LoginButton() {
    Column() {
      Button(this.loading ? '登录中...' : '登录')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(StyleConstants.TEXT_WHITE)
        .backgroundColor(StyleConstants.PRIMARY_COLOR)
        .borderRadius(8)
        .padding({ left: 24, right: 24, top: 12, bottom: 12 })
        .width('100%')
        .enabled(!this.loading && this.validateForm())
        .onClick(() => {
          this.handleLogin();
        });
    }
    .width('100%')
    .margin({ bottom: 16 });
  }

  @Builder ActionLinks() {
    Column() {
      // 主要操作链接
      Row() {
        Text('还没有账号？')
          .fontSize(12)
          .fontColor(StyleConstants.TEXT_SECONDARY);

        Text('立即注册')
          .fontSize(12)
          .fontColor(StyleConstants.PRIMARY_COLOR)
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            this.navigateToRegister();
          });

        Blank();

        Text('忘记密码？')
          .fontSize(12)
          .fontColor(StyleConstants.PRIMARY_COLOR)
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            this.navigateToForgotPassword();
          });
      }
      .width('100%')
      .justifyContent(FlexAlign.Center);

      // 其他登录方式
      Row() {
        Text('其他登录方式：')
          .fontSize(12)
          .fontColor(StyleConstants.TEXT_SECONDARY);

        Blank();

        Button('微信')
          .fontSize(12)
          .fontColor(StyleConstants.TEXT_WHITE)
          .backgroundColor('#07C160')
          .borderRadius(6)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .margin({ right: 8 })
          .onClick(() => {
            this.loginWithWechat();
          });

        Button('QQ')
          .fontSize(12)
          .fontColor(StyleConstants.TEXT_WHITE)
          .backgroundColor('#12B7F5')
          .borderRadius(6)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .onClick(() => {
            this.loginWithQQ();
          });
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ top: 16 });
    }
    .width('100%');
  }

  @Builder FooterSection() {
    Column() {
      Text('© 2024 家庭物品管理系统')
        .fontSize(12)
        .fontColor(StyleConstants.TEXT_SECONDARY);

      Text('版本 1.0.0')
        .fontSize(10)
        .fontColor(StyleConstants.TEXT_SECONDARY)
        .margin({ top: 4 });
    }
    .width('100%')
    .padding({ top: 20, bottom: 20 })
    .backgroundColor(StyleConstants.BACKGROUND_CARD);
  }

  // 验证表单
  private validateForm(): boolean {
    // 延迟清空错误消息，避免在渲染过程中修改状态
    setTimeout(() => {
      this.errorMessage = '';
    }, 0);

    if (!this.email.trim()) {
      this.errorMessage = '请输入邮箱';
      return false;
    }

    if (!this.password) {
      this.errorMessage = '请输入密码';
      return false;
    }

    return true;
  }

  
  // 处理登录
  private async handleLogin() {
    if (!this.validateForm()) {
      return;
    }

    this.loading = true;

    // 延迟清空错误消息，避免在渲染过程中修改状态
    setTimeout(() => {
      this.errorMessage = '';
    }, 0);

    try {
      // 密码登录
      await this.handlePasswordLogin();

      // 登录成功，handlePasswordLogin 已经处理了保存凭据和导航

    } catch (error) {
      console.error('登录失败:', error);
      this.errorMessage = error instanceof Error ? error.message : '登录失败，请重试';
    } finally {
      this.loading = false;
    }
  }

  // 密码登录
  private async handlePasswordLogin() {
    if (!this.authAPIService || !this.email || !this.password) {
      throw new Error('请填写完整的登录信息');
    }

    const loginRequest: LoginRequest = {
      email: this.email,
      password: this.password
    };

    console.log('密码登录:', { email: this.email });

    // 调用API登录
    const loginResponse = await this.authAPIService.login(loginRequest);

    // AuthAPIService已经处理了状态存储，这里只需要验证登录成功
    if (!loginResponse.success) {
      throw new Error('登录响应异常');
    }

    // 保存用户凭据（如果选择了记住我）
    if (this.rememberMe) {
      await this.saveCredentials();
    }

    // 登录成功，导航到首页
    this.navigateToHome();
  }

  
  // 导航功能
  // 重试登录
  private async retryLogin() {
    this.errorMessage = '';
    await this.handleLogin();
  }

  private navigateToHome() {
    // 导航到首页
    console.log('登录成功，准备跳转到首页');
    router.replaceUrl({
      url: 'pages/Index',
      params: { refreshData: true } // 传递刷新参数
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  private navigateToRegister() {
    // 导航到注册页面
    router.pushUrl({
      url: 'pages/Register'
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  private navigateToForgotPassword() {
    // 导航到忘记密码页面
    router.pushUrl({
      url: 'pages/ForgotPassword'
    }).catch((error: Error) => {
      console.error('导航失败:', error);
    });
  }

  // 第三方登录
  private loginWithWechat() {
    console.log('微信登录');
    // 实际应用中这里会调用微信登录API
  }

  private loginWithQQ() {
    console.log('QQ登录');
    // 实际应用中这里会调用QQ登录API
  }

  
  // 凭据管理方法
  private async saveCredentials() {
    if (!this.storageService) {
      return;
    }

    try {
      await this.storageService.put('saved_email', this.email);
      await this.storageService.put('remember_me', this.rememberMe.toString());
      await this.storageService.put('auto_login', this.autoLogin.toString());
    } catch (error) {
      console.error('保存凭据失败:', error);
    }
  }

  private async loadSavedCredentials() {
    if (!this.storageService) {
      return;
    }

    try {
      const savedEmail = await this.storageService.get('saved_email', '');
      const rememberMe = await this.storageService.get('remember_me', 'false');
      const autoLogin = await this.storageService.get('auto_login', 'false');

      if (savedEmail) {
        this.email = savedEmail;
        this.rememberMe = rememberMe === 'true';
        this.autoLogin = autoLogin === 'true';
      }
    } catch (error) {
      console.error('加载凭据失败:', error);
    }
  }

  private async clearCredentials() {
    if (!this.storageService) {
      return;
    }

    try {
      await this.storageService.delete('saved_email');
      await this.storageService.delete('remember_me');
      await this.storageService.delete('auto_login');
    } catch (error) {
      console.error('清除凭据失败:', error);
    }
  }

  // 登录状态检查
  private async checkLoginStatus() {
    if (!this.authAPIService) {
      return;
    }

    try {
      const isLoggedIn = await this.authAPIService.isAuthenticated();
      if (isLoggedIn) {
        // 如果已登录，直接导航到首页
        console.log('用户已登录，自动跳转到首页');
        this.navigateToHome();
      }
    } catch (error) {
      console.error('检查登录状态失败:', error);
      // 静默失败，不显示错误信息
    }
  }
}