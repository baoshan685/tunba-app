/**
 * 全局导航状态管理
 * 统一管理TabBar状态和页面路由
 */

import router from '@ohos.router';
import { eventBus } from './EventBus';
import { AppIconConstants } from './AppIconConstants';
import { TransitionUtils, TransitionType } from '../utils/TransitionUtils';

export interface TabInfo {
  icon: Resource;
  activeIcon: Resource;
  label: string;
  route: string;
  emojiIcon?: string;  // 表情符号图标（可选）
  emojiActiveIcon?: string;  // 激活状态表情符号（可选）
}

export interface TabChangeData {
  index: number;
}

export interface RefreshPageData {
  route: string;
  index: number;
}

export class NavigationManager {
  private static instance: NavigationManager;
  private currentIndex: number = 0;
  private isNavigating: boolean = false;
  private currentPageContext: string = ''; // 当前页面上下文
  private tabItems: TabInfo[] = [
    {
      icon: AppIconConstants.TAB_HOME,
      activeIcon: AppIconConstants.TAB_HOME_ACTIVE,
      label: '首页',
      route: 'pages/Index',
      emojiIcon: '🏠',
      emojiActiveIcon: '🏠'
    },
    {
      icon: AppIconConstants.TAB_LIST,
      activeIcon: AppIconConstants.TAB_LIST_ACTIVE,
      label: '物品',
      route: 'pages/ItemList',
      emojiIcon: '📋',
      emojiActiveIcon: '📋'
    },
    {
      icon: AppIconConstants.TAB_ADD,
      activeIcon: AppIconConstants.TAB_ADD_ACTIVE,
      label: '添加',
      route: 'pages/AddItem',
      emojiIcon: '➕',
      emojiActiveIcon: '✨'
    },
    {
      icon: AppIconConstants.TAB_CHART,
      activeIcon: AppIconConstants.TAB_CHART_ACTIVE,
      label: '统计',
      route: 'pages/Statistics',
      emojiIcon: '📊',
      emojiActiveIcon: '📈'
    },
    {
      icon: AppIconConstants.TAB_PROFILE,
      activeIcon: AppIconConstants.TAB_PROFILE_ACTIVE,
      label: '我的',
      route: 'pages/Profile',
      emojiIcon: '👤',
      emojiActiveIcon: '👤'
    }
  ];

  private constructor() {
    // 初始化时尝试从路由获取当前状态
    this.updateCurrentIndexFromRoute();
  }

  static getInstance(): NavigationManager {
    if (!NavigationManager.instance) {
      NavigationManager.instance = new NavigationManager();
    }
    return NavigationManager.instance;
  }

  /**
   * 获取当前Tab索引
   */
  getCurrentIndex(): number {
    return this.currentIndex;
  }

  /**
   * 设置当前Tab索引
   */
  setCurrentIndex(index: number): void {
    if (index >= 0 && index < this.tabItems.length && index !== this.currentIndex) {
      this.currentIndex = index;
      console.log('NavigationManager: Tab索引已更新为:', index);
      // 发送状态变更事件
      const eventData: TabChangeData = { index };
      eventBus.emit('tabIndexChanged', eventData);
    }
  }

  /**
   * 导航到指定页面
   */
  async navigateToTab(index: number): Promise<boolean> {
    console.log('NavigationManager: navigateToTab开始，索引:', index, '当前索引:', this.currentIndex);

    if (index < 0 || index >= this.tabItems.length) {
      console.error('NavigationManager: 无效的Tab索引:', index);
      return false;
    }

    // 如果已经在当前页面，只触发刷新
    if (index === this.currentIndex) {
      console.log('NavigationManager: 已经在当前页面，触发刷新');
      this.refreshCurrentPage();
      return true;
    }

    const targetRoute = this.tabItems[index].route;

    try {
      console.log('NavigationManager: 使用replaceUrl导航到:', targetRoute);

      // 使用replaceUrl进行导航，避免路由栈无限增长
      await router.replaceUrl({
        url: targetRoute,
        params: { fromTab: true }
      });

      // 导航成功后更新状态
      this.currentIndex = index;  // 直接更新索引，避免setCurrentIndex的限制
      this.setCurrentPageContext(targetRoute);

      // 发送状态变更事件
      const eventData: TabChangeData = { index };
      eventBus.emit('tabIndexChanged', eventData);

      console.log('NavigationManager: 导航成功，索引:', index);
      return true;

    } catch (error) {
      console.error('NavigationManager: 导航失败:', error);
      return false;
    }
  }

  /**
   * 刷新当前页面
   */
  private refreshCurrentPage(): void {
    const currentTab = this.tabItems[this.currentIndex];
    console.log('NavigationManager: 刷新当前页面:', currentTab.label);

    // 发送页面刷新事件
    if (this.currentIndex === 0) {
      eventBus.emit('refreshHome');
    }

    // 可以根据不同页面发送不同的刷新事件
    const refreshData: RefreshPageData = {
      route: currentTab.route,
      index: this.currentIndex
    };
    eventBus.emit('refreshPage', refreshData);
  }

  /**
   * 根据路由更新当前索引
   */
  updateCurrentIndexFromRoute(): void {
    try {
      // 使用简单的路由匹配策略，避免使用可能不稳定的API
      const currentUrl = this.getCurrentUrl();
      console.log('NavigationManager: 当前URL:', currentUrl);

      // 根据URL匹配对应的Tab
      for (let i = 0; i < this.tabItems.length; i++) {
        const routeName = this.tabItems[i].route.replace('pages/', '');
        if (currentUrl.includes(routeName)) {
          this.setCurrentIndex(i);
          return;
        }
      }

      // 如果无法从URL获取，尝试从页面上下文获取
      if (this.currentPageContext) {
        for (let i = 0; i < this.tabItems.length; i++) {
          if (this.currentPageContext.includes(this.tabItems[i].route)) {
            this.setCurrentIndex(i);
            return;
          }
        }
      }

      // 默认选中首页
      this.setCurrentIndex(0);
    } catch (error) {
      console.error('NavigationManager: 获取路由状态失败:', error);
      // 默认选中首页
      this.setCurrentIndex(0);
    }
  }

  /**
   * 设置当前页面上下文
   */
  setCurrentPageContext(context: string): void {
    this.currentPageContext = context;
    console.log('NavigationManager: 设置页面上下文:', context);
    this.updateCurrentIndexFromRoute();
  }

  /**
   * 获取当前URL的简化方法
   */
  private getCurrentUrl(): string {
    try {
      // 使用router.getState()获取当前路由状态
      const routerState = router.getState();
      console.log('NavigationManager: Router state:', JSON.stringify(routerState));

      // 从routerState中提取当前页面名称
      if (routerState && routerState.path) {
        return routerState.path;
      } else if (routerState && routerState.name) {
        return routerState.name;
      }

      // 如果无法获取，尝试从当前页面推断
      return this.getCurrentPageFromContext();
    } catch (error) {
      console.error('NavigationManager: 获取路由状态失败:', error);
      return '';
    }
  }

  /**
   * 从当前上下文推断页面名称
   */
  private getCurrentPageFromContext(): string {
    // 这是一个备用方法，通过当前页面状态推断页面名称
    // 在实际应用中，可以通过页面堆栈或其他方式获取
    return '';
  }

  /**
   * 获取Tab信息列表
   */
  getTabItems(): TabInfo[] {
    return this.tabItems;
  }

  /**
   * 获取指定索引的Tab信息
   */
  getTabInfo(index: number): TabInfo | null {
    if (index >= 0 && index < this.tabItems.length) {
      return this.tabItems[index];
    }
    return null;
  }

  /**
   * 带转场的页面跳转
   * @param url 目标页面路径
   * @param params 路由参数
   * @param transitionType 转场类型
   */
  async navigateWithTransition(
    url: string,
    params?: Record<string, Object>,
    transitionType: TransitionType = TransitionType.HORIZONTAL
  ): Promise<boolean> {
    try {
      await TransitionUtils.push(url, params, transitionType);
      return true;
    } catch (error) {
      console.error('NavigationManager: 转场导航失败:', error);
      return false;
    }
  }

  /**
   * 返回上一页
   */
  async navigateBack(): Promise<void> {
    await TransitionUtils.back();
  }

  /**
   * 替换当前页面
   */
  async replacePage(
    url: string,
    params?: Record<string, Object>
  ): Promise<boolean> {
    try {
      await TransitionUtils.replace(url, params);
      return true;
    } catch (error) {
      console.error('NavigationManager: 替换页面失败:', error);
      return false;
    }
  }
}

// 导出单例实例
export const navigationManager = NavigationManager.getInstance();