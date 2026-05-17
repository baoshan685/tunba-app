import router from '@ohos.router';
import { createAuthStore, AuthStore, getGlobalAuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';
import { Context } from '@kit.AbilityKit';
import { User } from '../models/ItemModel';
import promptAction from '@ohos.prompt';
import { AppColors, AppFontSize, AppFontWeight, AppSpacing, AppRadius, AppShadow } from '../common/AppDesignSystem';
import { AppIconConstants, IconSize } from '../common/AppIconConstants';
import { authAPI } from '../services/ApiService';

interface EditProfileFormData {
  username: string;
  email: string;
  avatar: string;
}

interface EditProfileErrors {
  username?: string;
  email?: string;
}

@Entry
@Component
struct EditProfile {
  @State formData: EditProfileFormData = {
    username: '',
    email: '',
    avatar: ''
  };
  @State loading: boolean = false;
  @State saving: boolean = false;
  @State errors: EditProfileErrors = {};
  @State currentUser: User | null = null;

  private context: Context = getContext(this);
  private authStore: AuthStore | null = null;
  private storageService: StorageService | null = null;

  aboutToAppear() {
    this.initializeServices();
    this.loadUserData();
  }

  build() {
    Column() {
      // 顶部导航栏
      this.ModernHeader();

      // 主要内容区域
      Scroll() {
        Column() {
          // 头像编辑区域
          this.AvatarSection();

          // 基本信息卡片
          this.BasicInfoCard();

          // 底部间距
          Blank()
            .height(80)
        }
        .width('100%')
        .padding({ left: AppSpacing.MD, right: AppSpacing.MD });
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder ModernHeader() {
    Row() {
      // 左侧：返回按钮
      Button() {
        Row() {
          Image(AppIconConstants.ICON_BACK)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.TEXT_PRIMARY);
        }
      }
      .width(36)
      .height(36)
      .backgroundColor(AppColors.BG_CARD)
      .borderRadius(AppRadius.FULL)
      .shadow(AppShadow.SM)
      .onClick(() => {
        router.back();
      });

      // 标题
      Text('编辑资料')
        .fontSize(AppFontSize.XL)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_PRIMARY)
        .layoutWeight(1)
        .margin({ left: AppSpacing.MD });

      // 右侧：操作按钮
      Row() {
        // 取消按钮
        Button('取消')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.TEXT_SECONDARY)
          .backgroundColor(AppColors.BG_TERTIARY)
          .borderRadius(AppRadius.FULL)
          .padding({
            left: AppSpacing.MD,
            right: AppSpacing.MD,
            top: AppSpacing.SM,
            bottom: AppSpacing.SM
          })
          .onClick(() => {
            router.back();
          });

        // 保存按钮
        Button('保存')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.BG_CARD)
          .backgroundColor(AppColors.PRIMARY)
          .borderRadius(AppRadius.FULL)
          .shadow(AppShadow.SM)
          .padding({
            left: AppSpacing.MD,
            right: AppSpacing.MD,
            top: AppSpacing.SM,
            bottom: AppSpacing.SM
          })
          .margin({ left: AppSpacing.SM })
          .opacity(this.saving ? 0.6 : 1)
          .onClick(() => {
            if (!this.saving) {
              this.saveProfile();
            }
          });
      }
    }
    .width('100%')
    .padding({
      left: AppSpacing.MD,
      right: AppSpacing.MD,
      top: AppSpacing.MD,
      bottom: AppSpacing.MD
    })
    .backgroundColor(AppColors.BG_CARD);
  }

  @Builder AvatarSection() {
    Column() {
      // 头像
      Stack() {
        if (this.formData.avatar) {
          Image(this.formData.avatar)
            .width(80)
            .height(80)
            .borderRadius(AppRadius.ROUND)
            .objectFit(ImageFit.Cover);
        } else {
          Image(AppIconConstants.ICON_AVATAR)
            .width(80)
            .height(80)
            .borderRadius(AppRadius.ROUND)
            .fillColor(AppColors.PRIMARY)
            .backgroundColor(AppColors.PRIMARY_LIGHT);
        }

        // 编辑按钮
        Button() {
          Image(AppIconConstants.PROFILE_EDIT)
            .width(IconSize.SM)
            .height(IconSize.SM)
            .fillColor(AppColors.BG_CARD);
        }
        .width(28)
        .height(28)
        .backgroundColor(AppColors.PRIMARY)
        .borderRadius(AppRadius.FULL)
        .shadow(AppShadow.SM)
        .position({ x: 56, y: 56 })
        .onClick(() => {
          promptAction.showToast({
            message: '头像上传功能开发中',
            duration: 2000
          });
        });
      }
      .width(80)
      .height(80)
      .margin({ top: AppSpacing.LG, bottom: AppSpacing.MD });

      Text('点击更换头像')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY);
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM)
    .alignItems(HorizontalAlign.Center);
  }

  @Builder BasicInfoCard() {
    Column() {
      // 卡片标题
      Row() {
        Row() {
          Image(AppIconConstants.PROFILE_EDIT)
            .width(IconSize.MD)
            .height(IconSize.MD)
            .fillColor(AppColors.PRIMARY)
            .margin({ right: AppSpacing.SM });

          Text('基本信息')
            .fontSize(AppFontSize.LG)
            .fontWeight(AppFontWeight.MEDIUM)
            .fontColor(AppColors.TEXT_PRIMARY);
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: AppSpacing.MD });

      // 用户名输入
      this.InputField('用户名', this.formData.username, (value: string) => {
        this.formData.username = value.trim();
        this.errors.username = this.validateUsername(value.trim()) ? '' : '用户名长度应为3-20个字符';
      }, this.errors.username);

      // 邮箱输入
      this.InputField('邮箱', this.formData.email, (value: string) => {
        this.formData.email = value.trim();
        this.errors.email = this.validateEmail(value.trim()) ? '' : '请输入有效的邮箱地址';
      }, this.errors.email, '请输入邮箱地址');
    }
    .width('100%')
    .padding(AppSpacing.LG)
    .backgroundColor(AppColors.BG_CARD)
    .borderRadius(AppRadius.XXL)
    .margin({ bottom: AppSpacing.MD })
    .shadow(AppShadow.SM);
  }

  @Builder InputField(label: string, value: string, onChange: (value: string) => void,
    error?: string, placeholder?: string) {
    Column() {
      Text(label)
        .fontSize(AppFontSize.SM)
        .fontWeight(AppFontWeight.MEDIUM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: AppSpacing.XS });

      TextInput({
        placeholder: placeholder || `请输入${label}`,
        text: value || ''
      })
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .backgroundColor(AppColors.BG_TERTIARY)
        .borderRadius(AppRadius.MD)
        .border({ width: error ? 1 : 0, color: AppColors.ERROR })
        .padding({ left: AppSpacing.SM, right: AppSpacing.SM, top: 8, bottom: 8 })
        .height(48)
        .onChange((value: string) => {
          onChange(value);
        });

      if (error) {
        Text(error)
          .fontSize(AppFontSize.XS)
          .fontColor(AppColors.ERROR)
          .alignSelf(ItemAlign.Start)
          .margin({ top: AppSpacing.XS });
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: AppSpacing.MD });
  }

  // ========== 业务逻辑方法 ==========

  private initializeServices() {
    try {
      this.storageService = new StorageService(this.context);
      this.authStore = getGlobalAuthStore();
      if (!this.authStore) {
        this.authStore = createAuthStore(this.storageService);
      }
    } catch (error) {
      console.error('初始化服务失败:', error);
    }
  }

  private async loadUserData() {
    if (!this.authStore) {
      promptAction.showToast({
        message: '认证服务不可用',
        duration: 2000
      });
      router.back();
      return;
    }

    this.loading = true;

    try {
      // 首先尝试从本地存储获取用户信息
      let localUser: User | null = this.authStore.getUser();

      if (localUser) {
        console.log('EditProfile: 从本地获取用户信息:', localUser);
        this.currentUser = localUser;
        this.updateFormData(localUser);
      }

      // 尝试从API获取最新用户信息
      try {
        await this.authStore.getCurrentUser();
        const apiUser = this.authStore.getUser();

        if (apiUser) {
          console.log('EditProfile: 从API获取最新用户信息:', apiUser);
          this.currentUser = apiUser;
          this.updateFormData(apiUser);
        }
      } catch (apiError) {
        console.warn('EditProfile: API获取用户信息失败，使用本地数据:', apiError);
        // API失败时，如果已有本地数据则继续使用，否则提示错误
        if (!localUser) {
          throw new Error(typeof apiError === 'string' ? apiError : String(apiError));
        }
      }
    } catch (error) {
      console.error('EditProfile: 加载用户数据完全失败:', error);

      // 最后尝试从存储服务直接恢复
      try {
        if (this.storageService) {
          const storedUser = await this.storageService.getObject<User>('user_info');
          if (storedUser) {
            console.log('EditProfile: 从存储服务恢复用户信息:', storedUser);
            this.currentUser = storedUser;
            this.updateFormData(storedUser);
            promptAction.showToast({
              message: '使用离线数据',
              duration: 1500
            });
            return;
          }
        }
      } catch (storageError) {
        console.error('EditProfile: 从存储恢复失败:', storageError);
      }

      promptAction.showToast({
        message: '加载用户数据失败',
        duration: 2000
      });
      router.back();
    } finally {
      this.loading = false;
    }
  }

  private updateFormData(user: User): void {
    this.formData = {
      username: typeof user.username === 'string' ? user.username : '',
      email: typeof user.email === 'string' ? user.email : '',
      avatar: typeof user.avatar === 'string' ? user.avatar : ''
    };
  }

  private async saveProfile() {
    if (!this.validateForm()) {
      return;
    }

    if (!this.currentUser) {
      promptAction.showToast({
        message: '用户数据加载失败',
        duration: 2000
      });
      return;
    }

    if (!this.authStore || !this.authStore.isAuthenticated()) {
      promptAction.showToast({
        message: '请先登录',
        duration: 2000
      });
      return;
    }

    this.saving = true;

    try {
      // 构建更新数据
      const updateData: Partial<User> = {
        username: this.formData.username,
        email: this.formData.email,
        avatar: this.formData.avatar
      };

      console.log('EditProfile: 保存用户资料:', JSON.stringify(updateData));

      // 获取token并调用API更新用户信息
      const token = this.authStore.getToken();
      if (!token) {
        throw new Error('未找到认证令牌');
      }

      const response = await authAPI.updateUser(updateData, token);

      if (response.success) {
        // 更新本地用户数据
        if (this.authStore && response.data) {
          const updatedUser = response.data as User;
          this.authStore.updateUser(updatedUser);
          // 同时更新本地存储
          if (this.storageService) {
            await this.storageService.putObject('user_info', updatedUser);
          }
        }

        promptAction.showToast({
          message: '资料保存成功',
          duration: 2000
        });

        // 返回上一页
        setTimeout(() => {
          router.back();
        }, 500);
      } else {
        throw new Error(response.message || '保存失败');
      }
    } catch (error) {
      console.error('EditProfile: 保存用户资料失败:', error);
      const errorMessage = error instanceof Error ? error.message : '保存失败';
      promptAction.showToast({
        message: errorMessage,
        duration: 2000
      });
    } finally {
      this.saving = false;
    }
  }

  // ========== 验证方法 ==========

  private validateForm(): boolean {
    const errors: EditProfileErrors = {};

    if (!this.validateUsername(this.formData.username)) {
      errors.username = '用户名长度应为3-20个字符';
    }

    if (!this.validateEmail(this.formData.email)) {
      errors.email = '请输入有效的邮箱地址';
    }

    this.errors = errors;
    return Object.keys(errors).length === 0;
  }

  private validateUsername(username: string): boolean {
    if (!username) return false;
    return username.length >= 3 && username.length <= 20;
  }

  private validateEmail(email: string): boolean {
    if (!email) return false;
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  }
}
