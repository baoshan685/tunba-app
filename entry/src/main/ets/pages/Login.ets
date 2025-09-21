import router from '@ohos.router';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';

@Entry
@Component
struct Login {
  @State username: string = '';
  @State password: string = '';
  @State loading: boolean = false;
  @State rememberMe: boolean = false;
  @State errorMessage: string = '';
  private authStore: AuthStore | null = null;
  private storageService: StorageService = new StorageService(getContext(this));

  aboutToAppear() {
    this.authStore = createAuthStore(this.storageService);
    this.loadSavedCredentials();
  }

  build() {
    Column() {
      // 顶部装饰
      Column() {
        Text('🏠')
          .fontSize(64)
          .margin({ bottom: 16 });

        Text('家庭物品管理')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .margin({ bottom: 8 });

        Text('轻松管理您的家庭物品')
          .fontSize(14)
          .fontColor('#6B7280');
      }
      .width('100%')
      .padding({ top: 60, bottom: 40 })
      .backgroundColor('#F9FAFB');

      // 登录表单
      Column() {
        Text('登录')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 24 });

        // 用户名输入
        Column() {
          Text('用户名')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#374151')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 6 });

          TextInput({ placeholder: '请输入用户名' })
            .fontSize(14)
            .fontColor('#374151')
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .padding({ left: 12, right: 12, top: 12, bottom: 12 })
            .border({ width: 1, color: this.errorMessage ? '#EF4444' : '#E5E7EB' })
            .height(44)
            .onChange((value: string) => {
              this.username = value.trim();
              this.errorMessage = '';
            });
        }
        .width('100%')
        .margin({ bottom: 16 });

        // 密码输入
        Column() {
          Text('密码')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#374151')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 6 });

          TextInput({ placeholder: '请输入密码' })
            .fontSize(14)
            .fontColor('#374151')
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .padding({ left: 12, right: 12, top: 12, bottom: 12 })
            .border({ width: 1, color: this.errorMessage ? '#EF4444' : '#E5E7EB' })
            .height(44)
            .type(InputType.Password)
            .onChange((value: string) => {
              this.password = value;
              this.errorMessage = '';
            });
        }
        .width('100%')
        .margin({ bottom: 20 });

        // 记住我
        Row() {
          Checkbox({ name: 'rememberMe', group: 'loginForm' })
            .select(this.rememberMe)
            .selectedColor('#3B82F6')
            .onChange((value: boolean) => {
              this.rememberMe = value;
            });

          Text('记住我')
            .fontSize(12)
            .fontColor('#6B7280');
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .margin({ bottom: 24 });

        // 错误信息
        if (this.errorMessage) {
          Text(this.errorMessage)
            .fontSize(12)
            .fontColor('#EF4444')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 16 });
        }

        // 登录按钮
        Button(this.loading ? '登录中...' : '登录')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor('#3B82F6')
          .borderRadius(8)
          .padding({ top: 12, bottom: 12 })
          .width('100%')
          .enabled(!this.loading)
          .onClick(() => {
            this.handleLogin();
          });

        // 注册链接
        Row() {
          Text('还没有账号？')
            .fontSize(12)
            .fontColor('#6B7280');

          Text('立即注册')
            .fontSize(12)
            .fontColor('#3B82F6')
            .fontWeight(FontWeight.Medium)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/Register'
              });
            });
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 16 });
      }
      .width('100%')
      .padding(16)
      .layoutWeight(1);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F9FAFB');
  }

  private async loadSavedCredentials() {
    try {
      const savedUsername = await this.storageService.get('saved_username');
      const savedRemember = await this.storageService.get('remember_me');
      
      if (savedRemember === 'true' && savedUsername) {
        this.username = savedUsername;
        this.rememberMe = true;
      }
    } catch (error) {
      console.error('加载保存的凭据失败:', error);
    }
  }

  private async saveCredentials() {
    try {
      if (this.rememberMe) {
        await this.storageService.put('saved_username', this.username);
        await this.storageService.put('remember_me', 'true');
      } else {
        await this.storageService.delete('saved_username');
        await this.storageService.delete('remember_me');
      }
    } catch (error) {
      console.error('保存凭据失败:', error);
    }
  }

  private validateForm(): boolean {
    if (!this.username) {
      this.errorMessage = '请输入用户名';
      return false;
    }
    
    if (!this.password) {
      this.errorMessage = '请输入密码';
      return false;
    }
    
    return true;
  }

  private async handleLogin() {
    if (!this.validateForm()) {
      return;
    }

    this.loading = true;
    this.errorMessage = '';
    
    try {
      if (this.authStore) {
        await this.authStore.login({
        username: this.username,
        password: this.password
      });
      }

      await this.saveCredentials();
      
      // 登录成功，跳转到首页
      router.replaceUrl({
        url: 'pages/Index'
      });
    } catch (error) {
      console.error('登录失败:', error);
      this.errorMessage = error instanceof Error ? error.message : '登录失败，请检查用户名和密码';
    } finally {
      this.loading = false;
    }
  }
}