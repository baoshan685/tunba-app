import http from '@ohos.net.http';
import { NetworkManager, NetworkType } from './NetworkManager';
import { EnhancedHttpUtils, HttpConfig } from './EnhancedHttpUtils';

/**
 * 重试策略类型
 */
export enum RetryStrategy {
  EXPONENTIAL_BACKOFF = 'exponential_backoff',  // 指数退避
  LINEAR_BACKOFF = 'linear_backoff',             // 线性退避
  FIXED_DELAY = 'fixed_delay',                   // 固定延迟
  ADAPTIVE = 'adaptive'                          // 自适应
}

/**
 * 重试配置
 */
export interface RetryConfig {
  maxRetries: number;           // 最大重试次数
  baseDelay: number;            // 基础延迟时间 (ms)
  maxDelay: number;             // 最大延迟时间 (ms)
  strategy: RetryStrategy;      // 重试策略
  retryableErrors: string[];    // 可重试的错误类型
  nonRetryableErrors: string[]; // 不可重试的错误类型
  enableJitter: boolean;        // 是否启用抖动
  networkAware: boolean;        // 是否网络感知
}

/**
 * 重试结果
 */
export interface RetryResult {
  success: boolean;
  attempts: number;
  totalTime: number;
  lastError?: Error;
  strategy?: string;
}

/**
 * 重试上下文
 */
export interface RetryContext {
  url: string;
  method: http.RequestMethod;
  attempt: number;
  startTime: number;
  lastError?: Error;
  networkType?: NetworkType;
}

/**
 * 智能重试管理器
 * 提供智能的重试机制，支持多种策略和网络自适应
 */
export class SmartRetryManager {

  /**
   * 默认重试配置
   */
  private static readonly DEFAULT_RETRY_CONFIG: RetryConfig = {
    maxRetries: 3,
    baseDelay: 1000,
    maxDelay: 30000,
    strategy: RetryStrategy.EXPONENTIAL_BACKOFF,
    retryableErrors: [
      'timeout',
      'network',
      'connection',
      '502',
      '503',
      '504',
      '429'
    ],
    nonRetryableErrors: [
      '400',
      '401',
      '403',
      '404',
      '422'
    ],
    enableJitter: true,
    networkAware: true
  };

  /**
   * 执行带智能重试的HTTP请求
   * @param options 请求选项
   * @param retryConfig 重试配置
   * @returns 请求结果
   */
  static async executeWithRetry<T>(
    options: {
      url: string;
      method?: http.RequestMethod;
      headers?: Record<string, string>;
      data?: string | Object | ArrayBuffer;
      onProgress?: (attempt: number, maxAttempts: number) => void;
    },
    retryConfig?: Partial<RetryConfig>
  ): Promise<{
    response: http.HttpResponse;
    retryResult: RetryResult;
    data?: T;
  }> {
    const config = { ...this.DEFAULT_RETRY_CONFIG, ...retryConfig };
    const startTime = Date.now();

    console.log(`[SmartRetryManager] 开始智能重试请求: ${options.url}`);
    console.log(`[SmartRetryManager] 重试配置: ${JSON.stringify(config)}`);

    const context: RetryContext = {
      url: options.url,
      method: options.method || http.RequestMethod.GET,
      attempt: 0,
      startTime
    };

    // 获取网络状态
    if (config.networkAware) {
      const networkStatus = await NetworkManager.getNetworkStatus();
      context.networkType = networkStatus.type;
      console.log(`[SmartRetryManager] 网络类型: ${context.networkType}`);
    }

    let lastError: Error | null = null;

    for (let attempt = 1; attempt <= config.maxRetries + 1; attempt++) {
      context.attempt = attempt;

      try {
        // 通知进度
        options.onProgress?.(attempt, config.maxRetries + 1);

        console.log(`[SmartRetryManager] 执行尝试 ${attempt}/${config.maxRetries + 1}: ${options.url}`);

        // 执行请求
        const response = await this.executeSingleRequest(options, config);

        // 检查响应状态
        if (this.isSuccessResponse(response)) {
          const totalTime = Date.now() - startTime;

          const retryResult: RetryResult = {
            success: true,
            attempts: attempt,
            totalTime,
            strategy: config.strategy
          };

          console.log(`[SmartRetryManager] 请求成功: ${attempt}次尝试, ${totalTime}ms`);

          // 尝试解析响应数据
          let data: T | undefined;
          try {
            data = EnhancedHttpUtils.safeParseJSON<T>(response);
          } catch (parseError) {
            console.warn(`[SmartRetryManager] 响应解析失败: ${parseError.message}`);
          }

          return {
            response,
            retryResult,
            data
          };
        }

        // HTTP错误，检查是否可重试
        const httpError = new Error(`HTTP ${response.responseCode}: ${response.result}`);
        if (!this.isRetryableError(httpError, config)) {
          throw httpError;
        }

        lastError = httpError;

      } catch (error) {
        lastError = error instanceof Error ? error : new Error(String(error));
        console.warn(`[SmartRetryManager] 尝试 ${attempt} 失败: ${lastError.message}`);

        // 检查是否可重试
        if (!this.isRetryableError(lastError, config)) {
          console.log(`[SmartRetryManager] 错误不可重试，直接返回失败`);
          break;
        }

        // 如果是最后一次尝试，直接失败
        if (attempt > config.maxRetries) {
          console.log(`[SmartRetryManager] 已达最大重试次数，停止重试`);
          break;
        }

        // 计算延迟时间并等待
        const delay = await this.calculateDelay(context, config, lastError);
        console.log(`[SmartRetryManager] 等待 ${delay}ms 后重试...`);
        await this.delay(delay);
      }
    }

    // 所有尝试都失败
    const totalTime = Date.now() - startTime;
    const retryResult: RetryResult = {
      success: false,
      attempts: context.attempt,
      totalTime,
      lastError: lastError!,
      strategy: config.strategy
    };

    console.error(`[SmartRetryManager] 请求最终失败: ${context.attempt}次尝试, ${totalTime}ms`);
    throw lastError || new Error('请求失败');
  }

  /**
   * 执行单次请求
   * @param options 请求选项
   * @param retryConfig 重试配置
   * @returns 响应
   */
  private static async executeSingleRequest(
    options: {
      url: string;
      method?: http.RequestMethod;
      headers?: Record<string, string>;
      data?: string | Object | ArrayBuffer;
    },
    retryConfig: RetryConfig
  ): Promise<http.HttpResponse> {
    const httpRequest = http.createHttp();

    try {
      // 获取网络智能配置
      const networkConfig = retryConfig.networkAware
        ? await NetworkManager.getSmartConfig()
        : {
            connectTimeout: 20000,
            readTimeout: 40000
          };

      const requestOptions: http.HttpRequestOptions = {
        method: options.method || http.RequestMethod.GET,
        header: options.headers || {},
        extraData: options.data,
        connectTimeout: networkConfig.connectTimeout,
        readTimeout: networkConfig.readTimeout
      };

      console.log(`[SmartRetryManager] 发送请求: ${options.method || 'GET'} ${options.url}`);
      const response = await httpRequest.request(options.url, requestOptions);

      return response;

    } finally {
      httpRequest.destroy();
    }
  }

  /**
   * 计算重试延迟
   * @param context 重试上下文
   * @param config 重试配置
   * @param lastError 最后一次错误
   * @returns 延迟时间 (ms)
   */
  private static async calculateDelay(
    context: RetryContext,
    config: RetryConfig,
    lastError: Error
  ): Promise<number> {
    let delay: number;

    switch (config.strategy) {
      case RetryStrategy.EXPONENTIAL_BACKOFF:
        delay = config.baseDelay * Math.pow(2, context.attempt - 1);
        break;

      case RetryStrategy.LINEAR_BACKOFF:
        delay = config.baseDelay * context.attempt;
        break;

      case RetryStrategy.FIXED_DELAY:
        delay = config.baseDelay;
        break;

      case RetryStrategy.ADAPTIVE:
        delay = await this.calculateAdaptiveDelay(context, config, lastError);
        break;

      default:
        delay = config.baseDelay;
    }

    // 限制最大延迟
    delay = Math.min(delay, config.maxDelay);

    // 添加抖动以避免雷群效应
    if (config.enableJitter) {
      delay = this.addJitter(delay);
    }

    // 网络感知调整
    if (config.networkAware && context.networkType) {
      delay = this.adjustDelayForNetworkType(delay, context.networkType);
    }

    return Math.round(delay);
  }

  /**
   * 计算自适应延迟
   * @param context 重试上下文
   * @param config 重试配置
   * @param lastError 最后一次错误
   * @returns 延迟时间
   */
  private static async calculateAdaptiveDelay(
    context: RetryContext,
    config: RetryConfig,
    lastError: Error
  ): Promise<number> {
    let baseDelay = config.baseDelay;

    // 根据错误类型调整
    const errorMessage = lastError.message.toLowerCase();

    if (errorMessage.includes('timeout')) {
      baseDelay *= 2; // 超时错误需要更长的等待时间
    } else if (errorMessage.includes('network') || errorMessage.includes('connection')) {
      baseDelay *= 1.5; // 网络错误适中等待
    } else if (errorMessage.includes('429')) {
      baseDelay *= 3; // 限流错误需要更长等待
    }

    // 根据重试次数调整
    const retryMultiplier = Math.min(context.attempt * 0.5, 3);
    baseDelay *= retryMultiplier;

    return baseDelay;
  }

  /**
   * 添加抖动
   * @param delay 原始延迟
   * @returns 添加抖动后的延迟
   */
  private static addJitter(delay: number): number {
    // 添加 ±25% 的随机抖动
    const jitterRange = delay * 0.25;
    const jitter = (Math.random() - 0.5) * 2 * jitterRange;
    return Math.max(0, delay + jitter);
  }

  /**
   * 根据网络类型调整延迟
   * @param delay 原始延迟
   * @param networkType 网络类型
   * @returns 调整后的延迟
   */
  private static adjustDelayForNetworkType(delay: number, networkType: NetworkType): number {
    switch (networkType) {
      case NetworkType.WIFI:
        return delay * 0.8; // WiFi网络减少等待时间
      case NetworkType.CELLULAR:
        return delay * 1.5; // 移动网络增加等待时间
      case NetworkType.ETHERNET:
        return delay * 0.6; // 有线网络大幅减少等待时间
      default:
        return delay; // 未知网络保持原延迟
    }
  }

  /**
   * 检查响应是否成功
   * @param response HTTP响应
   * @returns 是否成功
   */
  private static isSuccessResponse(response: http.HttpResponse): boolean {
    return response.responseCode >= 200 && response.responseCode < 300;
  }

  /**
   * 检查错误是否可重试
   * @param error 错误对象
   * @param config 重试配置
   * @returns 是否可重试
   */
  private static isRetryableError(error: Error, config: RetryConfig): boolean {
    const errorMessage = error.message.toLowerCase();

    // 检查明确的不可重试错误
    for (const nonRetryableError of config.nonRetryableErrors) {
      if (errorMessage.includes(nonRetryableError.toLowerCase())) {
        console.log(`[SmartRetryManager] 错误不可重试: ${nonRetryableError}`);
        return false;
      }
    }

    // 检查明确可重试的错误
    for (const retryableError of config.retryableErrors) {
      if (errorMessage.includes(retryableError.toLowerCase())) {
        console.log(`[SmartRetryManager] 错误可重试: ${retryableError}`);
        return true;
      }
    }

    // 默认情况下，网络相关错误可重试
    return errorMessage.includes('network') ||
           errorMessage.includes('connection') ||
           errorMessage.includes('timeout') ||
           errorMessage.includes('socket');
  }

  /**
   * 延迟函数
   * @param ms 延迟时间（毫秒）
   */
  private static delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  /**
   * 创建断路器模式的重试管理器
   * @param failureThreshold 失败阈值
   * @param recoveryTime 恢复时间
   * @returns 断路器配置
   */
  static createCircuitBreaker(
    failureThreshold: number = 5,
    recoveryTime: number = 60000
  ): {
    executeWithCircuitBreaker: <T>(fn: () => Promise<T>) => Promise<T>;
    reset: () => void;
    getState: () => 'closed' | 'open' | 'half-open';
  } {
    let state: 'closed' | 'open' | 'half-open' = 'closed';
    let failureCount = 0;
    let lastFailureTime = 0;

    return {
      async executeWithCircuitBreaker<T>(fn: () => Promise<T>): Promise<T> {
        const now = Date.now();

        // 检查断路器状态
        if (state === 'open') {
          if (now - lastFailureTime > recoveryTime) {
            state = 'half-open';
            console.log(`[SmartRetryManager] 断路器半开状态，尝试恢复`);
          } else {
            throw new Error('断路器开启，请求被拒绝');
          }
        }

        try {
          const result = await fn();

          // 成功时重置断路器
          if (state === 'half-open') {
            state = 'closed';
            failureCount = 0;
            console.log(`[SmartRetryManager] 断路器恢复，状态关闭`);
          }

          return result;

        } catch (error) {
          failureCount++;
          lastFailureTime = now;

          // 检查是否需要开启断路器
          if (failureCount >= failureThreshold) {
            state = 'open';
            console.log(`[SmartRetryManager] 断路器开启，失败次数: ${failureCount}`);
          }

          throw error;
        }
      },

      reset(): void {
        state = 'closed';
        failureCount = 0;
        lastFailureTime = 0;
        console.log(`[SmartRetryManager] 断路器手动重置`);
      },

      getState(): 'closed' | 'open' | 'half-open' {
        return state;
      }
    };
  }

  /**
   * 获取重试统计信息
   * @returns 统计信息
   */
  static getRetryStatistics(): {
    totalRequests: number;
    successfulRequests: number;
    failedRequests: number;
    averageRetries: number;
    totalRetryTime: number;
  } {
    // 这里可以实现统计功能，暂时返回默认值
    return {
      totalRequests: 0,
      successfulRequests: 0,
      failedRequests: 0,
      averageRetries: 0,
      totalRetryTime: 0
    };
  }

  /**
   * 优化的重试配置生成器
   * @param networkType 网络类型
   * @param requestType 请求类型
   * @returns 优化的配置
   */
  static createOptimizedConfig(
    networkType?: NetworkType,
    requestType: 'upload' | 'download' | 'api' = 'api'
  ): Partial<RetryConfig> {
    const baseConfig: Partial<RetryConfig> = {
      strategy: RetryStrategy.EXPONENTIAL_BACKOFF,
      enableJitter: true,
      networkAware: true
    };

    // 根据网络类型调整
    if (networkType) {
      switch (networkType) {
        case NetworkType.WIFI:
          baseConfig.maxRetries = 3;
          baseConfig.baseDelay = 500;
          baseConfig.maxDelay = 8000;
          break;
        case NetworkType.CELLULAR:
          baseConfig.maxRetries = 2;
          baseConfig.baseDelay = 1500;
          baseConfig.maxDelay = 15000;
          break;
        case NetworkType.ETHERNET:
          baseConfig.maxRetries = 4;
          baseConfig.baseDelay = 300;
          baseConfig.maxDelay = 5000;
          break;
        default:
          baseConfig.maxRetries = 2;
          baseConfig.baseDelay = 1000;
          baseConfig.maxDelay = 10000;
      }
    }

    // 根据请求类型调整
    switch (requestType) {
      case 'upload':
        baseConfig.maxRetries = (baseConfig.maxRetries || 3) + 1; // 上传多一次重试
        baseConfig.baseDelay = (baseConfig.baseDelay || 1000) * 1.5; // 更长的延迟
        break;
      case 'download':
        baseConfig.maxRetries = Math.max(baseConfig.maxRetries || 3, 2);
        break;
      case 'api':
        // 使用默认配置
        break;
    }

    return baseConfig;
  }
}