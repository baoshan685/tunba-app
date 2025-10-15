/**
 * 统一的错误处理工具类
 * 提供错误分类、处理策略和用户友好的错误消息
 */

import { Log } from './Logger';

export enum ErrorType {
  NETWORK_ERROR = 'NETWORK_ERROR',           // 网络错误
  AUTH_ERROR = 'AUTH_ERROR',                 // 认证错误
  VALIDATION_ERROR = 'VALIDATION_ERROR',     // 验证错误
  API_ERROR = 'API_ERROR',                   // API错误
  TIMEOUT_ERROR = 'TIMEOUT_ERROR',           // 超时错误
  DATA_ERROR = 'DATA_ERROR',                 // 数据错误
  UNKNOWN_ERROR = 'UNKNOWN_ERROR',           // 未知错误
}

export interface ErrorInfo {
  type: ErrorType;
  code: string;
  message: string;
  userMessage: string;
  details?: Record<string, Object>;
  timestamp: string;
  stack?: string;
}

export interface HandleErrorResult {
  errorInfo: ErrorInfo;
  shouldRetry: boolean;
  shouldLogout: boolean;
}

export interface UserToast {
  message: string;
  duration: number;
  isError: boolean;
}

export class ErrorHandler {
  // 错误类型判断
  static classifyError(error: Error | string): ErrorType {
    const errorMessage = typeof error === 'string' ? error : error.message;

    // 网络错误
    if (errorMessage.includes('网络连接失败') ||
        errorMessage.includes('Network') ||
        errorMessage.includes('fetch') ||
        errorMessage.includes('ECONNREFUSED')) {
      return ErrorType.NETWORK_ERROR;
    }

    // 认证错误
    if (errorMessage.includes('认证失败') ||
        errorMessage.includes('401') ||
        errorMessage.includes('未授权') ||
        errorMessage.includes('Unauthorized') ||
        errorMessage.includes('token')) {
      return ErrorType.AUTH_ERROR;
    }

    // 超时错误
    if (errorMessage.includes('超时') ||
        errorMessage.includes('timeout') ||
        errorMessage.includes('TIMEOUT')) {
      return ErrorType.TIMEOUT_ERROR;
    }

    // API错误
    if (errorMessage.includes('API') ||
        errorMessage.includes('500') ||
        errorMessage.includes('502') ||
        errorMessage.includes('503') ||
        errorMessage.includes('服务器')) {
      return ErrorType.API_ERROR;
    }

    // 数据错误
    if (errorMessage.includes('数据') ||
        errorMessage.includes('格式') ||
        errorMessage.includes('解析') ||
        errorMessage.includes('JSON')) {
      return ErrorType.DATA_ERROR;
    }

    // 验证错误
    if (errorMessage.includes('验证') ||
        errorMessage.includes('缺少') ||
        errorMessage.includes('无效') ||
        errorMessage.includes('required')) {
      return ErrorType.VALIDATION_ERROR;
    }

    return ErrorType.UNKNOWN_ERROR;
  }

  // 获取用户友好的错误消息
  static getUserMessage(errorType: ErrorType, originalMessage: string): string {
    switch (errorType) {
      case ErrorType.NETWORK_ERROR:
        return '网络连接失败，请检查网络设置后重试';

      case ErrorType.AUTH_ERROR:
        return '登录已过期，请重新登录';

      case ErrorType.TIMEOUT_ERROR:
        return '请求超时，请稍后重试';

      case ErrorType.API_ERROR:
        return '服务器暂时不可用，请稍后重试';

      case ErrorType.DATA_ERROR:
        return '数据格式错误，请联系管理员';

      case ErrorType.VALIDATION_ERROR:
        return '输入数据有误，请检查后重试';

      default:
        return '操作失败，请重试';
    }
  }

  // 创建错误信息对象
  static createErrorInfo(error: Error | string, context?: string): ErrorInfo {
    const errorObj = typeof error === 'string' ? new Error(error) : error;
    const errorType = ErrorHandler.classifyError(errorObj);
    const timestamp = new Date().toISOString();

    return {
      type: errorType,
      code: ErrorHandler.getErrorCode(errorType),
      message: errorObj.message,
      userMessage: ErrorHandler.getUserMessage(errorType, errorObj.message),
      timestamp,
      stack: errorObj.stack
    };
  }

  // 获取错误代码
  private static getErrorCode(errorType: ErrorType): string {
    switch (errorType) {
      case ErrorType.NETWORK_ERROR:
        return 'NETWORK_001';
      case ErrorType.AUTH_ERROR:
        return 'AUTH_001';
      case ErrorType.TIMEOUT_ERROR:
        return 'TIMEOUT_001';
      case ErrorType.API_ERROR:
        return 'API_001';
      case ErrorType.DATA_ERROR:
        return 'DATA_001';
      case ErrorType.VALIDATION_ERROR:
        return 'VALIDATION_001';
      default:
        return 'UNKNOWN_001';
    }
  }

  // 记录错误
  static logError(error: Error | string, tag: string = 'ErrorHandler', context?: string): ErrorInfo {
    const errorInfo = ErrorHandler.createErrorInfo(error, context);

    Log.error(tag, `错误类型: ${errorInfo.type}, 错误代码: ${errorInfo.code}`);
    Log.error(tag, `错误消息: ${errorInfo.message}`);
    Log.error(tag, `用户消息: ${errorInfo.userMessage}`);

    if (errorInfo.details) {
      Log.error(tag, `错误详情:`, errorInfo.details);
    }

    if (errorInfo.stack) {
      Log.error(tag, `错误堆栈: ${errorInfo.stack}`);
    }

    return errorInfo;
  }

  // 处理错误并返回是否需要重试
  static handleError(error: Error | string, tag: string = 'ErrorHandler'): HandleErrorResult {
    const errorInfo = ErrorHandler.logError(error, tag);

    let shouldRetry = false;
    let shouldLogout = false;

    switch (errorInfo.type) {
      case ErrorType.NETWORK_ERROR:
      case ErrorType.TIMEOUT_ERROR:
      case ErrorType.API_ERROR:
        shouldRetry = true;
        break;

      case ErrorType.AUTH_ERROR:
        shouldLogout = true;
        break;

      default:
        shouldRetry = false;
        break;
    }

    return { errorInfo, shouldRetry, shouldLogout };
  }

  // 重试机制
  static async retry<T>(
    operation: () => Promise<T>,
    maxRetries: number = 3,
    delayMs: number = 1000,
    tag: string = 'RetryHandler'
  ): Promise<T> {
    let lastError: Error | null = null;

    for (let attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        Log.info(tag, `尝试第 ${attempt} 次操作`);
        const result = await operation();
        Log.info(tag, `第 ${attempt} 次操作成功`);
        return result;
      } catch (error) {
        lastError = error instanceof Error ? error : new Error(String(error));
        const errorInfo = ErrorHandler.logError(lastError, tag, `第 ${attempt} 次尝试`);

        if (attempt === maxRetries) {
          Log.error(tag, `已达到最大重试次数 ${maxRetries}，放弃重试`);
          break;
        }

        // 如果是认证错误，不进行重试
        if (errorInfo.type === ErrorType.AUTH_ERROR) {
          Log.error(tag, '认证错误，不进行重试');
          break;
        }

        // 延迟后重试
        const delay = delayMs * attempt; // 递增延迟
        Log.info(tag, `等待 ${delay}ms 后重试...`);
        await ErrorHandler.delay(delay);
      }
    }

    throw lastError || new Error('重试失败');
  }

  // 延迟函数
  private static delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  // 检查是否需要导航到登录页
  static shouldNavigateToLogin(error: Error | string): boolean {
    const errorType = ErrorHandler.classifyError(error);
    return errorType === ErrorType.AUTH_ERROR;
  }

  // 创建用户友好的提示
  static createUserToast(error: Error | string): UserToast {
    const errorInfo = ErrorHandler.createErrorInfo(error);

    return {
      message: errorInfo.userMessage,
      duration: errorInfo.type === ErrorType.NETWORK_ERROR ? 4000 : 3000,
      isError: true,
    };
  }
}

// 导出便捷函数
export const handleError = (error: Error | string, tag?: string) => ErrorHandler.logError(error, tag);
export const shouldRetry = (error: Error | string) => ErrorHandler.handleError(error).shouldRetry;
export const shouldLogout = (error: Error | string) => ErrorHandler.handleError(error).shouldLogout;