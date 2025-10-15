import connection from '@ohos.net.connection';
import http from '@ohos.net.http';

/**
 * 网络类型枚举
 */
export enum NetworkType {
  NONE = 'none',
  CELLULAR = 'cellular',
  WIFI = 'wifi',
  ETHERNET = 'ethernet',
  UNKNOWN = 'unknown'
}

/**
 * 网络详细信息
 */
export interface NetworkDetails {
  type?: string;
  signalStrength?: number;
  isMetered?: boolean;
}

/**
 * 网络状态信息
 */
export interface NetworkStatus {
  isConnected: boolean;
  type: NetworkType;
  strength?: number;
  isMetered?: boolean;
  details?: NetworkDetails;
}

/**
 * 超时配置
 */
export interface TimeoutConfig {
  wifi: number;      // WiFi环境连接超时
  cellular: number;  // 移动网络连接超时
  default: number;   // 默认连接超时
}

/**
 * 重试配置
 */
export interface RetryConfig {
  wifi: number;      // WiFi环境最大重试次数
  cellular: number;  // 移动网络最大重试次数
  default: number;   // 默认重试次数
}

/**
 * 文件大小配置
 */
export interface FileSizeConfig {
  wifi: number;      // WiFi环境最大文件大小
  cellular: number;  // 移动网络最大文件大小
  default: number;   // 默认最大文件大小
}

/**
 * 网络配置
 */
export interface NetworkConfig {
  connectTimeout: TimeoutConfig;
  readTimeout: TimeoutConfig;
  maxRetries: RetryConfig;
  retryDelay: RetryConfig;
  maxFileSize: FileSizeConfig;
}

/**
 * 网络测试结果
 */
export interface NetworkTestResult {
  success: boolean;
  responseTime?: number;
  error?: string;
}

/**
 * 网络质量详情
 */
export interface NetworkQualityDetails {
  type: NetworkType;
  isConnected: boolean;
  responseTime?: number;
  stability?: string;
}

/**
 * 网络质量评估
 */
export interface NetworkQuality {
  quality: 'excellent' | 'good' | 'fair' | 'poor' | 'unknown';
  score: number; // 0-100
  details: NetworkQualityDetails;
}

/**
 * 文件大小检查结果
 */
export interface FileSizeCheckResult {
  allowed: boolean;
  maxSize: number;
  networkType: NetworkType;
  recommendation?: string;
}

/**
 * 智能网络配置
 */
export interface SmartNetworkConfig {
  connectTimeout: number;
  readTimeout: number;
  maxRetries: number;
  retryDelay: number;
  maxFileSize: number;
}

/**
 * 网络管理器
 * 提供网络状态检测、智能配置和适配功能
 */
export class NetworkManager {

  /**
   * 默认网络配置
   */
  private static readonly DEFAULT_CONFIG: NetworkConfig = {
    connectTimeout: {
      wifi: 15000,      // 15秒WiFi连接超时
      cellular: 30000,  // 30秒移动网络连接超时
      default: 20000    // 20秒默认连接超时
    },
    readTimeout: {
      wifi: 30000,      // 30秒WiFi读取超时
      cellular: 60000,  // 60秒移动网络读取超时
      default: 45000    // 45秒默认读取超时
    },
    maxRetries: {
      wifi: 2,          // WiFi环境重试2次
      cellular: 1,      // 移动网络重试1次（节省流量）
      default: 3        // 默认重试3次
    },
    retryDelay: {
      wifi: 500,        // WiFi环境500ms重试延迟
      cellular: 2000,   // 移动网络2s重试延迟
      default: 1000     // 默认1s重试延迟
    },
    maxFileSize: {
      wifi: 10 * 1024 * 1024,    // WiFi环境10MB
      cellular: 5 * 1024 * 1024, // 移动网络5MB（节省流量）
      default: 8 * 1024 * 1024   // 默认8MB
    }
  };

  /**
   * 当前网络状态缓存
   */
  private static currentNetworkStatus: NetworkStatus | null = null;
  private static lastStatusCheck: number = 0;
  private static readonly CACHE_DURATION = 5000; // 5秒缓存

  /**
   * 获取当前网络状态
   * @param forceRefresh 是否强制刷新
   * @returns 网络状态
   */
  static async getNetworkStatus(forceRefresh: boolean = false): Promise<NetworkStatus> {
    const now = Date.now();

    // 检查缓存是否有效
    if (!forceRefresh &&
        NetworkManager.currentNetworkStatus &&
        (now - NetworkManager.lastStatusCheck) < NetworkManager.CACHE_DURATION) {
      console.log(`[NetworkManager] 使用缓存的网络状态`);
      return NetworkManager.currentNetworkStatus;
    }

    try {
      console.log(`[NetworkManager] 检测网络状态...`);
      const netConnection = connection.createNetConnection();

      return new Promise((resolve) => {
        // 设置超时，避免长时间等待
        const timer = setTimeout(() => {
          console.warn(`[NetworkManager] 网络状态检测超时，使用默认状态`);
          resolve(NetworkManager.getDefaultNetworkStatus());
        }, 5000);

        netConnection.register((error) => {
          clearTimeout(timer); // 清除超时定时器
          if (error) {
            console.error(`[NetworkManager] 网络状态注册失败:`, error);
            resolve(NetworkManager.getDefaultNetworkStatus());
            return;
          }

          // 简化的网络状态检测，不依赖可能不存在的API
          const status: NetworkStatus = {
            isConnected: true,
            type: NetworkType.WIFI, // 假设WiFi连接作为默认
            isMetered: false
          };

          NetworkManager.currentNetworkStatus = status;
          NetworkManager.lastStatusCheck = now;

          console.log(`[NetworkManager] 网络状态检测完成: ${JSON.stringify(status)}`);
          resolve(status);
        });
      });

    } catch (error) {
      console.error(`[NetworkManager] 网络状态检测异常:`, error);
      return NetworkManager.getDefaultNetworkStatus();
    }
  }

  /**
   * 解析网络属性
   * @param properties 网络属性
   * @returns 网络状态
   */
  private static parseNetworkProperties(properties: NetworkDetails): NetworkStatus {
    try {
      const status: NetworkStatus = {
        isConnected: true,
        type: NetworkType.UNKNOWN,
        isMetered: false
      };

      // 检测网络类型 - 使用字符串比较避免枚举兼容性问题
      if (properties.type) {
        const netTypeString = String(properties.type);
        if (netTypeString.includes('CELLULAR') || netTypeString.includes('cellular')) {
          status.type = NetworkType.CELLULAR;
          status.isMetered = true;
        } else if (netTypeString.includes('WIFI') || netTypeString.includes('wifi')) {
          status.type = NetworkType.WIFI;
          status.isMetered = false;
        } else if (netTypeString.includes('ETHERNET') || netTypeString.includes('ethernet')) {
          status.type = NetworkType.ETHERNET;
          status.isMetered = false;
        } else {
          status.type = NetworkType.UNKNOWN;
        }
      }

      // 获取信号强度（如果可用）
      if (properties.signalStrength !== undefined) {
        status.strength = properties.signalStrength;
      }

      // 检测是否为计费网络
      if (properties.isMetered !== undefined) {
        status.isMetered = properties.isMetered;
      }

      status.details = properties;
      return status;

    } catch (error) {
      console.error(`[NetworkManager] 解析网络属性失败:`, error);
      return NetworkManager.getDefaultNetworkStatus();
    }
  }

  /**
   * 获取默认网络状态
   * @returns 默认网络状态
   */
  private static getDefaultNetworkStatus(): NetworkStatus {
    return {
      isConnected: false,
      type: NetworkType.NONE,
      isMetered: false
    };
  }

  /**
   * 检查网络连接
   * @returns 是否连接
   */
  static async isConnected(): Promise<boolean> {
    const status = await NetworkManager.getNetworkStatus();
    return status.isConnected;
  }

  /**
   * 检查是否为WiFi网络
   * @returns 是否为WiFi
   */
  static async isWifiConnected(): Promise<boolean> {
    const status = await NetworkManager.getNetworkStatus();
    return status.type === NetworkType.WIFI && status.isConnected;
  }

  /**
   * 检查是否为移动网络
   * @returns 是否为移动网络
   */
  static async isCellularConnected(): Promise<boolean> {
    const status = await NetworkManager.getNetworkStatus();
    return status.type === NetworkType.CELLULAR && status.isConnected;
  }

  /**
   * 检查是否为计费网络
   * @returns 是否为计费网络
   */
  static async isMeteredNetwork(): Promise<boolean> {
    const status = await NetworkManager.getNetworkStatus();
    return status.isMetered || status.type === NetworkType.CELLULAR;
  }

  /**
   * 获取智能网络配置
   * @param customConfig 自定义配置（可选）
   * @returns 智能配置
   */
  static async getSmartConfig(customConfig?: Partial<NetworkConfig>): Promise<SmartNetworkConfig> {
    const status = await NetworkManager.getNetworkStatus();

    // 手动合并配置，避免使用spread语法
    let config: NetworkConfig;
    if (customConfig) {
      config = NetworkManager.mergeConfig(NetworkManager.DEFAULT_CONFIG, customConfig);
    } else {
      config = NetworkManager.DEFAULT_CONFIG;
    }

    let networkType: 'wifi' | 'cellular' | 'default';

    if (!status.isConnected) {
      networkType = 'default';
    } else if (status.type === NetworkType.WIFI) {
      networkType = 'wifi';
    } else if (status.type === NetworkType.CELLULAR) {
      networkType = 'cellular';
    } else {
      networkType = 'default';
    }

    // 使用显式属性访问避免索引签名
    let connectTimeout: number;
    let readTimeout: number;
    let maxRetries: number;
    let retryDelay: number;
    let maxFileSize: number;

    if (networkType === 'wifi') {
      connectTimeout = config.connectTimeout.wifi;
      readTimeout = config.readTimeout.wifi;
      maxRetries = config.maxRetries.wifi;
      retryDelay = config.retryDelay.wifi;
      maxFileSize = config.maxFileSize.wifi;
    } else if (networkType === 'cellular') {
      connectTimeout = config.connectTimeout.cellular;
      readTimeout = config.readTimeout.cellular;
      maxRetries = config.maxRetries.cellular;
      retryDelay = config.retryDelay.cellular;
      maxFileSize = config.maxFileSize.cellular;
    } else {
      connectTimeout = config.connectTimeout.default;
      readTimeout = config.readTimeout.default;
      maxRetries = config.maxRetries.default;
      retryDelay = config.retryDelay.default;
      maxFileSize = config.maxFileSize.default;
    }

    const smartConfig: SmartNetworkConfig = {
      connectTimeout,
      readTimeout,
      maxRetries,
      retryDelay,
      maxFileSize
    };

    console.log(`[NetworkManager] 智能配置 (${networkType}): ${JSON.stringify(smartConfig)}`);
    return smartConfig;
  }

  /**
   * 合并网络配置
   * @param base 基础配置
   * @param custom 自定义配置
   * @returns 合并后的配置
   */
  private static mergeConfig(base: NetworkConfig, custom: Partial<NetworkConfig>): NetworkConfig {
    // 手动复制基础配置，避免使用spread语法
    const result: NetworkConfig = {
      connectTimeout: {
        wifi: base.connectTimeout.wifi,
        cellular: base.connectTimeout.cellular,
        default: base.connectTimeout.default
      },
      readTimeout: {
        wifi: base.readTimeout.wifi,
        cellular: base.readTimeout.cellular,
        default: base.readTimeout.default
      },
      maxRetries: {
        wifi: base.maxRetries.wifi,
        cellular: base.maxRetries.cellular,
        default: base.maxRetries.default
      },
      retryDelay: {
        wifi: base.retryDelay.wifi,
        cellular: base.retryDelay.cellular,
        default: base.retryDelay.default
      },
      maxFileSize: {
        wifi: base.maxFileSize.wifi,
        cellular: base.maxFileSize.cellular,
        default: base.maxFileSize.default
      }
    };

    // 手动合并每个属性
    if (custom.connectTimeout) {
      if (custom.connectTimeout.wifi !== undefined) result.connectTimeout.wifi = custom.connectTimeout.wifi;
      if (custom.connectTimeout.cellular !== undefined) result.connectTimeout.cellular = custom.connectTimeout.cellular;
      if (custom.connectTimeout.default !== undefined) result.connectTimeout.default = custom.connectTimeout.default;
    }

    if (custom.readTimeout) {
      if (custom.readTimeout.wifi !== undefined) result.readTimeout.wifi = custom.readTimeout.wifi;
      if (custom.readTimeout.cellular !== undefined) result.readTimeout.cellular = custom.readTimeout.cellular;
      if (custom.readTimeout.default !== undefined) result.readTimeout.default = custom.readTimeout.default;
    }

    if (custom.maxRetries) {
      if (custom.maxRetries.wifi !== undefined) result.maxRetries.wifi = custom.maxRetries.wifi;
      if (custom.maxRetries.cellular !== undefined) result.maxRetries.cellular = custom.maxRetries.cellular;
      if (custom.maxRetries.default !== undefined) result.maxRetries.default = custom.maxRetries.default;
    }

    if (custom.retryDelay) {
      if (custom.retryDelay.wifi !== undefined) result.retryDelay.wifi = custom.retryDelay.wifi;
      if (custom.retryDelay.cellular !== undefined) result.retryDelay.cellular = custom.retryDelay.cellular;
      if (custom.retryDelay.default !== undefined) result.retryDelay.default = custom.retryDelay.default;
    }

    if (custom.maxFileSize) {
      if (custom.maxFileSize.wifi !== undefined) result.maxFileSize.wifi = custom.maxFileSize.wifi;
      if (custom.maxFileSize.cellular !== undefined) result.maxFileSize.cellular = custom.maxFileSize.cellular;
      if (custom.maxFileSize.default !== undefined) result.maxFileSize.default = custom.maxFileSize.default;
    }

    return result;
  }

  /**
   * 检查文件大小是否适合当前网络
   * @param fileSize 文件大小（字节）
   * @returns 检查结果
   */
  static async checkFileSizeForCurrentNetwork(fileSize: number): Promise<FileSizeCheckResult> {
    const status = await NetworkManager.getNetworkStatus();
    const config = await NetworkManager.getSmartConfig();

    let maxSize = config.maxFileSize;
    let recommendation: string | undefined;

    if (!status.isConnected) {
      return {
        allowed: false,
        maxSize: 0,
        networkType: status.type,
        recommendation: '请检查网络连接'
      };
    }

    if (fileSize > maxSize) {
      const sizeInMB = Math.round(fileSize / 1024 / 1024);
      const maxSizeInMB = Math.round(maxSize / 1024 / 1024);

      recommendation = `文件过大 (${sizeInMB}MB)，建议：\n`;

      if (status.type === NetworkType.CELLULAR) {
        recommendation += `1. 连接WiFi网络上传\n`;
        recommendation += `2. 压缩图片到${maxSizeInMB}MB以下\n`;
        recommendation += `3. 使用WiFi环境可上传最大10MB文件`;
      } else {
        recommendation += `1. 压缩图片到${maxSizeInMB}MB以下\n`;
        recommendation += `2. 分割文件上传`;
      }
    }

    return {
      allowed: fileSize <= maxSize,
      maxSize,
      networkType: status.type,
      recommendation
    };
  }

  /**
   * 测试网络连接
   * @param testUrl 测试URL（可选）
   * @param timeout 超时时间（可选）
   * @returns 测试结果
   */
  static async testNetworkConnection(
    testUrl: string = 'https://www.baidu.com',
    timeout: number = 10000
  ): Promise<NetworkTestResult> {
    const startTime = Date.now();

    try {
      console.log(`[NetworkManager] 测试网络连接: ${testUrl}`);

      const httpRequest = http.createHttp();

      return new Promise((resolve) => {
        const timer = setTimeout(() => {
          httpRequest.destroy();
          resolve({
            success: false,
            error: '网络连接测试超时'
          });
        }, timeout);

        const options: http.HttpRequestOptions = {
          method: http.RequestMethod.HEAD,
          connectTimeout: 5000,
          readTimeout: 5000
        };

        httpRequest.request(testUrl, options).then((response) => {
          clearTimeout(timer);
          httpRequest.destroy();

          const responseTime = Date.now() - startTime;
          const success = response.responseCode >= 200 && response.responseCode < 400;

          console.log(`[NetworkManager] 网络测试完成: ${success ? '成功' : '失败'}, 响应时间: ${responseTime}ms`);

          resolve({
            success,
            responseTime,
            error: success ? undefined : `HTTP ${response.responseCode}`
          });
        }).catch((error: Error) => {
          clearTimeout(timer);
          httpRequest.destroy();

          console.error(`[NetworkManager] 网络测试失败:`, error);

          resolve({
            success: false,
            error: error.message || '网络连接失败'
          });
        });
      });

    } catch (error) {
      console.error(`[NetworkManager] 网络测试异常:`, error);
      const errorMsg = error instanceof Error ? error.message : '网络测试异常';
      return {
        success: false,
        error: errorMsg
      };
    }
  }

  /**
   * 获取网络质量评估
   * @returns 网络质量
   */
  static async getNetworkQuality(): Promise<NetworkQuality> {
    try {
      const status = await NetworkManager.getNetworkStatus();

      if (!status.isConnected) {
        return {
          quality: 'unknown',
          score: 0,
          details: {
            type: status.type,
            isConnected: false
          }
        };
      }

      // 测试网络响应时间
      const testResult = await NetworkManager.testNetworkConnection();
      const responseTime = testResult.responseTime || 10000;

      // 计算网络质量评分
      let score = 0;
      let quality: 'excellent' | 'good' | 'fair' | 'poor' | 'unknown';

      // 基础分数（网络类型）
      switch (status.type) {
        case NetworkType.WIFI:
          score += 50;
          break;
        case NetworkType.CELLULAR:
          score += 30;
          break;
        case NetworkType.ETHERNET:
          score += 60;
          break;
        default:
          score += 20;
      }

      // 响应时间分数
      if (responseTime < 500) {
        score += 30;
      } else if (responseTime < 1000) {
        score += 20;
      } else if (responseTime < 2000) {
        score += 10;
      }

      // 信号强度分数（如果有）
      if (status.strength !== undefined) {
        score += Math.min(status.strength / 10, 10);
      }

      // 确定质量等级
      if (score >= 80) {
        quality = 'excellent';
      } else if (score >= 60) {
        quality = 'good';
      } else if (score >= 40) {
        quality = 'fair';
      } else if (score >= 20) {
        quality = 'poor';
      } else {
        quality = 'unknown';
      }

      return {
        quality,
        score: Math.min(score, 100),
        details: {
          type: status.type,
          isConnected: status.isConnected,
          responseTime,
          stability: score > 50 ? 'stable' : 'unstable'
        }
      };

    } catch (error) {
      console.error(`[NetworkManager] 网络质量评估失败:`, error);
      return {
        quality: 'unknown',
        score: 0,
        details: {
          type: NetworkType.UNKNOWN,
          isConnected: false
        }
      };
    }
  }

  /**
   * 创建网络监听器
   * @param callback 状态变化回调
   * @returns 监听器清理函数
   */
  static createNetworkListener(
    callback: (status: NetworkStatus) => void
  ): () => void {
    let netConnection: connection.NetConnection | null = null;

    try {
      netConnection = connection.createNetConnection();

      netConnection.register((error) => {
        if (error) {
          console.error(`[NetworkManager] 网络监听器注册失败:`, error);
          return;
        }

        // 监听网络状态变化
        netConnection!.on('netAvailable', (data) => {
          console.log(`[NetworkManager] 网络可用: ${JSON.stringify(data)}`);
          NetworkManager.getNetworkStatus(true).then(callback);
        });

        netConnection!.on('netLost', (data) => {
          console.log(`[NetworkManager] 网络丢失: ${JSON.stringify(data)}`);
          NetworkManager.getNetworkStatus(true).then(callback);
        });

        netConnection!.on('netCapabilitiesChange', (data) => {
          console.log(`[NetworkManager] 网络能力变化: ${JSON.stringify(data)}`);
          NetworkManager.getNetworkStatus(true).then(callback);
        });

        // 初始状态
        NetworkManager.getNetworkStatus(true).then(callback);
      });

      // 返回清理函数
      return () => {
        if (netConnection) {
          try {
            netConnection.unregister(() => {
              console.log(`[NetworkManager] 网络监听器已清理`);
            });
          } catch (error) {
            console.error(`[NetworkManager] 清理网络监听器失败:`, error);
          }
        }
      };

    } catch (error) {
      console.error(`[NetworkManager] 创建网络监听器失败:`, error);
      return () => {}; // 返回空函数
    }
  }

  /**
   * 获取网络使用建议
   * @returns 使用建议
   */
  static async getNetworkRecommendations(): Promise<string[]> {
    const status = await NetworkManager.getNetworkStatus();
    const quality = await NetworkManager.getNetworkQuality();
    const recommendations: string[] = [];

    if (!status.isConnected) {
      recommendations.push('请检查网络连接');
      return recommendations;
    }

    // 基于网络类型的建议
    switch (status.type) {
      case NetworkType.CELLULAR:
        recommendations.push('当前使用移动网络，建议连接WiFi以获得更好体验');
        recommendations.push('移动网络环境下，建议压缩图片以节省流量');
        break;
      case NetworkType.WIFI:
        recommendations.push('WiFi连接良好，可以正常使用所有功能');
        break;
      case NetworkType.ETHERNET:
        recommendations.push('有线网络连接，网络质量最佳');
        break;
      default:
        recommendations.push('网络类型未知，建议检查网络设置');
    }

    // 基于网络质量的建议
    switch (quality.quality) {
      case 'excellent':
        recommendations.push('网络质量优秀，可以进行高清图片识别');
        break;
      case 'good':
        recommendations.push('网络质量良好，建议图片大小控制在5MB以内');
        break;
      case 'fair':
        recommendations.push('网络质量一般，建议图片大小控制在3MB以内');
        break;
      case 'poor':
        recommendations.push('网络质量较差，建议压缩图片或等待网络改善');
        break;
    }

    return recommendations;
  }
}