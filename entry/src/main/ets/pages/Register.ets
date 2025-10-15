import router from '@ohos.router';
import { createAuthStore, AuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { StyleConstants } from '../common/StyleConstants';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "../components/CompatibleIcon";
import { Icon } from '../components/IconComponents';

interface RegisterFormData {
  username: string;
  email: string;
  password: string;
  confirmPassword: string;
}

interface RegisterRequestData {
  username: string;
  email: string;
  password: string;
}

@Entry
@Component
struct Register {
  @State formData: RegisterFormData = {
    username: '',
    email: '',
    password: '',
    confirmPassword: ''
  };
  @State loading: boolean = false;
  @State errorMessage: string = '';
  @State showPassword: boolean = false;
  @State showConfirmPassword: boolean = false;
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null; // 延迟初始化

  aboutToAppear() {
    // 暂时注释掉storageService，因为需要context参数
    // this.storageService = new StorageService(context);
    this.authStore = null; // 暂时禁用authStore
  }

  build() {
    Column() {
      // 顶部装饰
      Column() {
        Row() {
          Text('👤')
            .fontSize(28)
            .fontColor(StyleConstants.PRIMARY_COLOR)
          .margin({ bottom: 16 });
        }

        Text('创建账号')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .margin({ bottom: 8 });

        Text('加入家庭物品管理系统')
          .fontSize(14)
          .fontColor('#6B7280');
      }
      .width('100%')
      .padding({ top: 60, bottom: 40 })
      .backgroundColor('#F9FAFB');

      // 注册表单
      Scroll() {
        Column() {
          Text('注册')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 24 });

          // 用户名输入
          this.FormField(
            '用户名 *',
            '请输入用户名（3-20个字符）',
            this.formData.username,
            (value: string) => {
              this.formData.username = value.trim();
              this.errorMessage = '';
            },
            this.getFieldError('username')
          );

          // 邮箱输入
          this.FormField(
            '邮箱 *',
            '请输入邮箱地址',
            this.formData.email,
            (value: string) => {
              this.formData.email = value.trim();
              this.errorMessage = '';
            },
            this.getFieldError('email')
          );

          // 密码输入
          this.FormField(
            '密码 *',
            '请输入密码（至少6个字符）',
            this.formData.password,
            (value: string) => {
              this.formData.password = value;
              this.errorMessage = '';
            },
            this.getFieldError('password'),
            true
          );

          // 确认密码输入
          this.FormField(
            '确认密码 *',
            '请再次输入密码',
            this.formData.confirmPassword,
            (value: string) => {
              this.formData.confirmPassword = value;
              this.errorMessage = '';
            },
            this.getFieldError('confirmPassword'),
            true
          );

          // 错误信息
          if (this.errorMessage) {
            Text(this.errorMessage)
              .fontSize(12)
              .fontColor('#EF4444')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 });
          }

          // 注册按钮
          Button(this.loading ? '注册中...' : '注册')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor('#3B82F6')
            .borderRadius(8)
            .padding({ top: 12, bottom: 12 })
            .width('100%')
            .enabled(!this.loading)
            .onClick(() => {
              this.handleRegister();
            });

          // 登录链接
          Row() {
            Text('已有账号？')
              .fontSize(12)
              .fontColor('#6B7280');

            Text('立即登录')
              .fontSize(12)
              .fontColor('#3B82F6')
              .fontWeight(FontWeight.Medium)
              .onClick(() => {
                // 暂时注释掉，因为API已弃用
      // router.back();
              });
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 16 });

          // 服务条款
          Text('注册即表示您同意我们的服务条款和隐私政策')
            .fontSize(10)
            .fontColor('#9CA3AF')
            .textAlign(TextAlign.Center)
            .margin({ top: 24 });
        }
        .width('100%')
        .padding(16);
      }
      .layoutWeight(1);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F9FAFB');
  }

  // 判断是否为确认密码字段
  private isConfirmPassword(label: string): boolean {
    return label.includes('确认');
  }

  // 获取密码可见性状态
  private getPasswordVisibility(label: string): boolean {
    return this.isConfirmPassword(label) ? this.showConfirmPassword : this.showPassword;
  }

  // 切换密码可见性
  private togglePasswordVisibility(label: string) {
    if (this.isConfirmPassword(label)) {
      this.showConfirmPassword = !this.showConfirmPassword;
    } else {
      this.showPassword = !this.showPassword;
    }
  }

  @Builder FormField(
    label: string,
    placeholder: string,
    value: string,
    onChange: (value: string) => void,
    error?: string,
    isPassword: boolean = false
  ) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#374151')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 6 });

      if (isPassword) {
        Row() {
          TextInput({ placeholder: placeholder })
            .fontSize(14)
            .fontColor('#374151')
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .padding({ left: 12, right: 12, top: 12, bottom: 12 })
            .border({ width: 1, color: error ? '#EF4444' : '#E5E7EB' })
            .height(44)
            .type(this.getPasswordVisibility(label) ? InputType.Normal : InputType.Password)
            .onChange((value: string) => {
              onChange(value);
            })
            .layoutWeight(1);

          Button() {
            Text(this.getPasswordVisibility(label) ? '👁️' : '👁️‍🗨️')
              .fontSize(20)
              .fontColor(this.getPasswordVisibility(label) ? StyleConstants.PRIMARY_COLOR : '#9CA3AF')
          }
          .backgroundColor('transparent')
          .padding(8)
          .onClick(() => {
            this.togglePasswordVisibility(label);
          });
        }
        .width('100%');
      } else {
        TextInput({ placeholder: placeholder })
          .fontSize(14)
          .fontColor('#374151')
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .padding({ left: 12, right: 12, top: 12, bottom: 12 })
          .border({ width: 1, color: error ? '#EF4444' : '#E5E7EB' })
          .height(44)
          .onChange((value: string) => {
            onChange(value);
          });
      }

      if (error) {
        Text(error)
          .fontSize(12)
          .fontColor('#EF4444')
          .alignSelf(ItemAlign.Start)
          .margin({ top: 4 });
      }
    }
    .width('100%')
    .margin({ bottom: 16 });
  }

  private getFieldError(field: string): string {
    switch (field) {
      case 'username':
        if (!this.formData.username) {
          return '请输入用户名';
        }
        if (this.formData.username.length < 3) {
          return '用户名至少3个字符';
        }
        if (this.formData.username.length > 20) {
          return '用户名最多20个字符';
        }
        if (!/^[a-zA-Z0-9_]+$/.test(this.formData.username)) {
          return '用户名只能包含字母、数字和下划线';
        }
        break;
      
      case 'email':
        if (!this.formData.email) {
          return '请输入邮箱';
        }
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(this.formData.email)) {
          return '请输入有效的邮箱地址';
        }
        break;
      
      case 'password':
        if (!this.formData.password) {
          return '请输入密码';
        }
        if (this.formData.password.length < 6) {
          return '密码至少6个字符';
        }
        break;
      
      case 'confirmPassword':
        if (!this.formData.confirmPassword) {
          return '请确认密码';
        }
        if (this.formData.password !== this.formData.confirmPassword) {
          return '两次输入的密码不一致';
        }
        break;
    }
    return '';
  }

  private validateForm(): boolean {
    const errors = [
      this.getFieldError('username'),
      this.getFieldError('email'),
      this.getFieldError('password'),
      this.getFieldError('confirmPassword')
    ].filter(error => error);

    if (errors.length > 0) {
      this.errorMessage = errors[0];
      return false;
    }

    return true;
  }

  private handleRegister() {
    if (!this.validateForm()) {
      return;
    }

    this.loading = true;
    this.errorMessage = '';

    try {
      // 暂时禁用认证逻辑
      // const registerData: RegisterRequestData = {
      //   username: this.formData.username,
      //   email: this.formData.email,
      //   password: this.formData.password
      // };
      // if (this.authStore) {
      //   await this.authStore.register(registerData);
      // }

      // 模拟注册成功
      setTimeout(() => {
        this.loading = false;
        console.log('注册成功（模拟）');
      }, 1000);

      // 注册成功，跳转到首页
      // 暂时注释掉，因为API已弃用
      // router.replaceUrl({
      //   url: 'pages/Index'
      // });
    } catch (error) {
      console.error('注册失败:', error);
      this.errorMessage = error instanceof Error ? error.message : '注册失败，请稍后重试';
      this.loading = false;
    }
  }
}
