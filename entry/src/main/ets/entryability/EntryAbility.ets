
import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { router } from '@kit.ArkUI';
import { createAuthStore, AuthStore, getGlobalAuthStore } from '../store/AuthStore';
import { StorageService } from '../services/StorageService';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate');
    
    // 初始化应用配置
    this.initAppConfig();
  }

  onDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // 延迟加载以避免阻塞UI
    setTimeout(() => {
      this.checkLoginAndLoadContent(windowStage);
    }, 100);
  }

  private async checkLoginAndLoadContent(windowStage: window.WindowStage) {
    try {
      // 初始化存储和认证服务
      const storageService = new StorageService(this.context);
      const authStore = createAuthStore(storageService);

      // 尝试恢复会话
      await authStore.restoreSession();

      // 检查登录状态
      const isAuthenticated = authStore.isAuthenticated();

      // 调试信息
      hilog.info(0x0000, 'testTag', 'AuthStore created, authenticated: %{public}s', isAuthenticated.toString());
      const globalStore = getGlobalAuthStore();
      hilog.info(0x0000, 'testTag', 'Global AuthStore available: %{public}s', (globalStore !== null).toString());

      // 根据登录状态加载相应页面
      const targetPage = isAuthenticated ? 'pages/Index' : 'pages/Login';

      windowStage.loadContent(targetPage, (err) => {
        if (err.code) {
          hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
          return;
        }
        hilog.info(0x0000, 'testTag', 'Succeeded in loading the content: %{public}s', targetPage);
      });

    } catch (error) {
      hilog.error(0x0000, 'testTag', 'Failed to check login status: %{public}s', JSON.stringify(error) ?? '');

      // 发生错误时默认加载登录页面
      windowStage.loadContent('pages/Login', (err) => {
        if (err.code) {
          hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
          return;
        }
        hilog.info(0x0000, 'testTag', 'Succeeded in loading the content: pages/Login');
      });
    }
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground');
  }

  private initAppConfig(): void {
    // 初始化应用配置
    // 可以在这里设置全局配置、初始化数据库等
  }
}