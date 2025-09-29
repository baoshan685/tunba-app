/**
 * 统一的日志工具类
 * 提供分级的日志记录功能，便于调试和问题排查
 */

export enum LogLevel {
  DEBUG = 0,    // 调试信息
  INFO = 1,     // 一般信息
  WARN = 2,     // 警告信息
  ERROR = 3,    // 错误信息
}

export class Logger {
  private static currentLevel: LogLevel = LogLevel.DEBUG; // 默认显示所有日志

  // 设置日志级别
  static setLevel(level: LogLevel): void {
    Logger.currentLevel = level;
    console.log(`Logger: 日志级别已设置为 ${LogLevel[level]}`);
  }

  // 获取当前日志级别
  static getLevel(): LogLevel {
    return Logger.currentLevel;
  }

  // 调试日志
  static debug(tag: string, message: string, ...args: Object[]): void {
    if (Logger.currentLevel <= LogLevel.DEBUG) {
      const timestamp = new Date().toISOString();
      const logMessage = `[${timestamp}] [DEBUG] [${tag}] ${message}`;
      console.log(logMessage, ...args);
    }
  }

  // 信息日志
  static info(tag: string, message: string, ...args: Object[]): void {
    if (Logger.currentLevel <= LogLevel.INFO) {
      const timestamp = new Date().toISOString();
      const logMessage = `[${timestamp}] [INFO] [${tag}] ${message}`;
      console.log(logMessage, ...args);
    }
  }

  // 警告日志
  static warn(tag: string, message: string, ...args: Object[]): void {
    if (Logger.currentLevel <= LogLevel.WARN) {
      const timestamp = new Date().toISOString();
      const logMessage = `[${timestamp}] [WARN] [${tag}] ${message}`;
      console.warn(logMessage, ...args);
    }
  }

  // 错误日志
  static error(tag: string, message: string, ...args: Object[]): void {
    if (Logger.currentLevel <= LogLevel.ERROR) {
      const timestamp = new Date().toISOString();
      const logMessage = `[${timestamp}] [ERROR] [${tag}] ${message}`;
      console.error(logMessage, ...args);
    }
  }

  // API调用日志
  static api(method: string, url: string, data?: Object, response?: Object): void {
    if (Logger.currentLevel <= LogLevel.DEBUG) {
      const timestamp = new Date().toISOString();
      console.log(`[${timestamp}] [API] ${method} ${url}`);
      if (data) {
        console.log(`[${timestamp}] [API] 请求数据:`, data);
      }
      if (response) {
        console.log(`[${timestamp}] [API] 响应数据:`, response);
      }
    }
  }

  // 性能日志
  static performance(tag: string, operation: string, startTime: number): void {
    if (Logger.currentLevel <= LogLevel.DEBUG) {
      const duration = Date.now() - startTime;
      const timestamp = new Date().toISOString();
      console.log(`[${timestamp}] [PERF] [${tag}] ${operation} 耗时: ${duration}ms`);
    }
  }

  // 状态变更日志
  static state(component: string, state: string, value: Object): void {
    if (Logger.currentLevel <= LogLevel.DEBUG) {
      const timestamp = new Date().toISOString();
      console.log(`[${timestamp}] [STATE] [${component}] ${state} =`, value);
    }
  }

  // 用户操作日志
  static action(component: string, action: string, data?: Object): void {
    if (Logger.currentLevel <= LogLevel.INFO) {
      const timestamp = new Date().toISOString();
      console.log(`[${timestamp}] [ACTION] [${component}] ${action}`, data || '');
    }
  }

  // 数据流日志
  static dataFlow(source: string, target: string, dataType: string, count: number): void {
    if (Logger.currentLevel <= LogLevel.DEBUG) {
      const timestamp = new Date().toISOString();
      console.log(`[${timestamp}] [DATA] ${source} -> ${target}: ${dataType} x${count}`);
    }
  }

  // 错误堆栈日志
  static stack(tag: string, error: Error): void {
    if (Logger.currentLevel <= LogLevel.ERROR) {
      const timestamp = new Date().toISOString();
      console.error(`[${timestamp}] [STACK] [${tag}] 错误名称: ${error.name}`);
      console.error(`[${timestamp}] [STACK] [${tag}] 错误消息: ${error.message}`);
      if (error.stack) {
        console.error(`[${timestamp}] [STACK] [${tag}] 堆栈跟踪:`, error.stack);
      }
    }
  }
}

// 导出便捷函数
interface LogInterface {
  debug: (tag: string, message: string, ...args: Object[]) => void;
  info: (tag: string, message: string, ...args: Object[]) => void;
  warn: (tag: string, message: string, ...args: Object[]) => void;
  error: (tag: string, message: string, ...args: Object[]) => void;
  api: (method: string, url: string, data?: Object, response?: Object) => void;
  performance: (tag: string, operation: string, startTime: number) => void;
  state: (component: string, state: string, value: Object) => void;
  action: (component: string, action: string, data?: Object) => void;
  dataFlow: (source: string, target: string, dataType: string, count: number) => void;
  stack: (tag: string, error: Error) => void;
}

export const Log: LogInterface = {
  debug: (tag: string, message: string, ...args: Object[]) => Logger.debug(tag, message, ...args),
  info: (tag: string, message: string, ...args: Object[]) => Logger.info(tag, message, ...args),
  warn: (tag: string, message: string, ...args: Object[]) => Logger.warn(tag, message, ...args),
  error: (tag: string, message: string, ...args: Object[]) => Logger.error(tag, message, ...args),
  api: (method: string, url: string, data?: Object, response?: Object) => Logger.api(method, url, data, response),
  performance: (tag: string, operation: string, startTime: number) => Logger.performance(tag, operation, startTime),
  state: (component: string, state: string, value: Object) => Logger.state(component, state, value),
  action: (component: string, action: string, data?: Object) => Logger.action(component, action, data),
  dataFlow: (source: string, target: string, dataType: string, count: number) => Logger.dataFlow(source, target, dataType, count),
  stack: (tag: string, error: Error) => Logger.stack(tag, error),
};