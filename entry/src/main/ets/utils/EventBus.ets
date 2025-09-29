/**
 * 事件总线工具类
 * 用于组件间的通信和数据同步
 */

import { Log } from './Logger';

export interface EventData {
  timestamp: string;
  count?: number;
  isMockData?: boolean;
  item?: Object;
  itemId?: string;
}

export type EventHandler = (data: EventData) => void;

interface EventSubscription {
  event: string;
  handler: EventHandler;
  once: boolean;
}

export class EventBus {
  private static instance: EventBus;
  private handlers: Map<string, EventHandler[]> = new Map();
  private subscriptions: EventSubscription[] = [];

  // 单例模式
  static getInstance(): EventBus {
    if (!EventBus.instance) {
      EventBus.instance = new EventBus();
    }
    return EventBus.instance;
  }

  // 订阅事件
  on(event: string, handler: EventHandler): void {
    if (!this.handlers.has(event)) {
      this.handlers.set(event, []);
    }

    this.handlers.get(event)!.push(handler);
    this.subscriptions.push({ event, handler, once: false });

    Log.debug('EventBus', `订阅事件: ${event}, 当前订阅者数量: ${this.handlers.get(event)!.length}`);
  }

  // 订阅一次性事件
  once(event: string, handler: EventHandler): void {
    if (!this.handlers.has(event)) {
      this.handlers.set(event, []);
    }

    const onceHandler: EventHandler = (data: EventData) => {
      handler(data);
      this.off(event, onceHandler);
    };

    this.handlers.get(event)!.push(onceHandler);
    this.subscriptions.push({ event, handler: onceHandler, once: true });

    Log.debug('EventBus', `订阅一次性事件: ${event}, 当前订阅者数量: ${this.handlers.get(event)!.length}`);
  }

  // 取消订阅
  off(event: string, handler: EventHandler): void {
    const eventHandlers = this.handlers.get(event);
    if (eventHandlers) {
      const index = eventHandlers.indexOf(handler);
      if (index > -1) {
        eventHandlers.splice(index, 1);
        Log.debug('EventBus', `取消订阅事件: ${event}, 剩余订阅者数量: ${eventHandlers.length}`);
      }
    }

    // 从订阅列表中移除
    this.subscriptions = this.subscriptions.filter(
      sub => !(sub.event === event && sub.handler === handler)
    );
  }

  // 发布事件
  emit(event: string, data: EventData = { timestamp: new Date().toISOString() }): void {
    Log.debug('EventBus', `发布事件: ${event}, 数据:`, data);

    const eventHandlers = this.handlers.get(event);
    if (eventHandlers && eventHandlers.length > 0) {
      // 创建副本以避免在迭代过程中修改数组
      const handlersCopy = [...eventHandlers];

      handlersCopy.forEach(handler => {
        try {
          handler(data);
        } catch (error) {
          Log.error('EventBus', `事件处理器执行失败: ${event}`, error);
        }
      });
    } else {
      Log.debug('EventBus', `事件 ${event} 没有订阅者`);
    }
  }

  // 获取事件订阅者数量
  listenerCount(event: string): number {
    return this.handlers.get(event)?.length || 0;
  }

  // 获取所有事件名称
  eventNames(): string[] {
    return Array.from(this.handlers.keys());
  }

  // 清除所有订阅
  removeAllListeners(): void {
    this.handlers.clear();
    this.subscriptions = [];
    Log.info('EventBus', '清除所有事件订阅');
  }

  // 清除特定事件的所有订阅
  removeAllListenersForEvent(event: string): void {
    this.handlers.delete(event);
    this.subscriptions = this.subscriptions.filter(sub => sub.event !== event);
    Log.info('EventBus', `清除事件 ${event} 的所有订阅`);
  }
}

// 事件类型常量
interface AppEventsType {
  readonly USER_LOGGED_IN: string;
  readonly USER_LOGGED_OUT: string;
  readonly TOKEN_REFRESHED: string;
  readonly ITEMS_LOADED: string;
  readonly ITEM_CREATED: string;
  readonly ITEM_UPDATED: string;
  readonly ITEM_DELETED: string;
  readonly STATS_UPDATED: string;
  readonly TIME_RANGE_CHANGED: string;
  readonly PAGE_CHANGED: string;
  readonly TAB_CHANGED: string;
  readonly NETWORK_ERROR: string;
  readonly API_ERROR: string;
  readonly DATA_SYNCED: string;
  readonly DATA_REFRESHED: string;
}

const AppEvents: AppEventsType = {
  // 认证相关
  USER_LOGGED_IN: 'user:logged_in',
  USER_LOGGED_OUT: 'user:logged_out',
  TOKEN_REFRESHED: 'token:refreshed',

  // 物品相关
  ITEMS_LOADED: 'items:loaded',
  ITEM_CREATED: 'item:created',
  ITEM_UPDATED: 'item:updated',
  ITEM_DELETED: 'item:deleted',

  // 统计相关
  STATS_UPDATED: 'stats:updated',
  TIME_RANGE_CHANGED: 'time_range:changed',

  // 页面相关
  PAGE_CHANGED: 'page:changed',
  TAB_CHANGED: 'tab:changed',

  // 网络相关
  NETWORK_ERROR: 'network:error',
  API_ERROR: 'api:error',

  // 数据相关
  DATA_SYNCED: 'data:synced',
  DATA_REFRESHED: 'data:refreshed',
};

export { AppEvents };

// 导出单例实例
export const eventBus = EventBus.getInstance();

// 导出便捷函数
export const emit = (event: string, data?: EventData) => eventBus.emit(event, data);
export const on = (event: string, handler: EventHandler) => eventBus.on(event, handler);
export const once = (event: string, handler: EventHandler) => eventBus.once(event, handler);
export const off = (event: string, handler: EventHandler) => eventBus.off(event, handler);