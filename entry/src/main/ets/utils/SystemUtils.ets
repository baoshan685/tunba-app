/**
 * 系统工具类
 * 用于获取系统信息和UI适配
 */
import window from '@ohos.window';
import { BusinessError } from '@kit.BasicServicesKit';

export class SystemUtils {
  private static navigationBarHeight: number = 0;
  private static statusBarHeight: number = 0;
  private static isInitialized: boolean = false;
  private static mainWindow: window.Window | null = null;

  /**
   * 初始化系统尺寸信息
   */
  static async init(context: Context): Promise<void> {
    if (SystemUtils.isInitialized) {
      return;
    }

    try {
      const windowStage = await window.getLastWindow(context);
      if (windowStage) {
        SystemUtils.mainWindow = windowStage;
        const windowProperties = windowStage.getWindowProperties();

        // 获取状态栏高度
        const avoidAreaPromise = windowStage.getAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
        const avoidArea = await avoidAreaPromise;
        SystemUtils.statusBarHeight = avoidArea.topRect.height;

        // 导航栏高度使用默认值（HarmonyOS中导航栏可能不存在）
        SystemUtils.navigationBarHeight = 48;

        SystemUtils.isInitialized = true;
        console.info(`SystemUtils: 导航栏高度=${SystemUtils.navigationBarHeight}, 状态栏高度=${SystemUtils.statusBarHeight}`);
      }
    } catch (error) {
      const err = error as BusinessError;
      console.error('SystemUtils: 初始化失败', JSON.stringify(err));
      // 使用默认值
      SystemUtils.navigationBarHeight = 48; // 默认导航栏高度
      SystemUtils.statusBarHeight = 24; // 默认状态栏高度
    }
  }

  /**
   * 设置状态栏属性（沉浸式适配）
   * @param backgroundColor 状态栏背景色
   * @param isContentDark 状态栏内容是否为深色（用于自动调整文字颜色）
   */
  static async setStatusBarProperties(backgroundColor: string = '#FFFFFF', isContentDark: boolean = false): Promise<void> {
    if (!SystemUtils.mainWindow) {
      console.warn('SystemUtils: 窗口未初始化，无法设置状态栏');
      return;
    }

    try {
      const systemBarProperties: window.SystemBarProperties = {
        statusBarColor: backgroundColor,
        statusBarContentColor: isContentDark ? '#000000' : '#FFFFFF',
        navigationBarColor: '#000000',
        navigationBarContentColor: '#FFFFFF'
      };

      await SystemUtils.mainWindow.setWindowSystemBarProperties(systemBarProperties);
      console.info('SystemUtils: 状态栏属性设置成功');
    } catch (error) {
      const err = error as BusinessError;
      console.error('SystemUtils: 设置状态栏属性失败', JSON.stringify(err));
    }
  }

  /**
   * 设置全屏沉浸式模式
   */
  static async setFullScreenLayout(): Promise<void> {
    if (!SystemUtils.mainWindow) {
      console.warn('SystemUtils: 窗口未初始化，无法设置全屏');
      return;
    }

    try {
      await SystemUtils.mainWindow.setWindowLayoutFullScreen(true);
      console.info('SystemUtils: 全屏沉浸式模式设置成功');
    } catch (error) {
      const err = error as BusinessError;
      console.error('SystemUtils: 设置全屏模式失败', JSON.stringify(err));
    }
  }

  /**
   * 获取系统导航栏高度
   */
  static getNavigationBarHeight(): number {
    return SystemUtils.navigationBarHeight;
  }

  /**
   * 获取状态栏高度
   */
  static getStatusBarHeight(): number {
    return SystemUtils.statusBarHeight;
  }

  /**
   * 获取底部安全区域高度（导航栏 + 额外间距）
   */
  static getBottomSafeArea(): number {
    return SystemUtils.navigationBarHeight > 0 ? SystemUtils.navigationBarHeight + 16 : 80;
  }

  /**
   * 获取顶部安全区域高度（状态栏 + 额外间距）
   */
  static getTopSafeArea(): number {
    return SystemUtils.statusBarHeight > 0 ? SystemUtils.statusBarHeight + 8 : 48;
  }

  /**
   * 根据背景色判断是否应该使用深色文字
   */
  static isDarkBackground(color: string): boolean {
    // 简化的亮度计算
    const hex = color.replace('#', '');
    if (hex.length === 6) {
      const r = parseInt(hex.substring(0, 2), 16);
      const g = parseInt(hex.substring(2, 4), 16);
      const b = parseInt(hex.substring(4, 6), 16);
      const brightness = (r * 299 + g * 587 + b * 114) / 1000;
      return brightness < 128;
    }
    return false;
  }
}
