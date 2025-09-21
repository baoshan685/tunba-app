/**
 * 应用事件总线
 * 用于组件间通信
 */

export type EventHandler = (data?: Object) => void;

export class EventBus {
  private static instance: EventBus;
  private events: Map<string, EventHandler[]> = new Map();

  private constructor() {}

  static getInstance(): EventBus {
    if (!EventBus.instance) {
      EventBus.instance = new EventBus();
    }
    return EventBus.instance;
  }

  // 订阅事件
  on(event: string, handler: EventHandler): void {
    if (!this.events.has(event)) {
      this.events.set(event, []);
    }
    this.events.get(event)!.push(handler);
  }

  // 取消订阅
  off(event: string, handler: EventHandler): void {
    const handlers = this.events.get(event);
    if (handlers) {
      const index = handlers.indexOf(handler);
      if (index > -1) {
        handlers.splice(index, 1);
      }
    }
  }

  // 触发事件
  emit(event: string, data?: Object): void {
    const handlers = this.events.get(event);
    if (handlers) {
      handlers.forEach(handler => {
        try {
          handler(data);
        } catch (error) {
          console.error(`Event handler error for event '${event}':`, error);
        }
      });
    }
  }

  // 清除所有事件监听器
  clear(): void {
    this.events.clear();
  }
}

// 导出单例实例
export const eventBus = EventBus.getInstance();