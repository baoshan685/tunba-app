import http from '@ohos.net.http';
import BusinessError from '@ohos.base';
import {
  AIRecognitionConfig,
  getAIRecognitionConfig,
  getAIRecognitionUrl,
  getAIRecognitionHeaders,
  AIRecognitionResponse,
  AIOrderRecognitionResponse,
  AIStatusResponse,
  AIItem,
  AIOrderItem
} from './AIRecognitionConfig';

/**
 * 改进的AI识别服务类
 */
export class EnhancedAIRecognitionService {
  private static instance: EnhancedAIRecognitionService;
  private http: http.HttpRequest;
  private config: AIRecognitionConfig;

  private constructor() {
    this.http = http.createHttp();
    this.config = getAIRecognitionConfig();
  }

  static getInstance(): EnhancedAIRecognitionService {
    if (!EnhancedAIRecognitionService.instance) {
      EnhancedAIRecognitionService.instance = new EnhancedAIRecognitionService();
    }
    return EnhancedAIRecognitionService.instance;
  }

  /**
   * 检查AI服务状态
   */
  async checkAIStatus(token: string): Promise<AIStatusResponse> {
    try {
      const response = await this.http.request(
        getAIRecognitionUrl('status'),
        {
          method: http.RequestMethod.GET,
          header: getAIRecognitionHeaders(token),
          connectTimeout: this.config.timeout.connect,
          readTimeout: this.config.timeout.request,
        }
      );

      return this.handleResponse<AIStatusResponse>(response);
    } catch (error) {
      throw this.handleError(error);
    }
  }

  /**
   * 识别单个物品
   */
  async recognizeItem(imageUri: string, token: string): Promise<AIRecognitionResponse> {
    try {
      const formData = await this.createImageFormData(imageUri, 'item.jpg');

      const response = await this.http.request(
        getAIRecognitionUrl('recognizeItem'),
        {
          method: http.RequestMethod.POST,
          header: getAIRecognitionHeaders(token, true),
          extraData: formData,
          connectTimeout: this.config.timeout.connect,
          readTimeout: this.config.timeout.upload,
        }
      );

      return this.handleResponse<AIRecognitionResponse>(response);
    } catch (error) {
      throw this.handleError(error);
    }
  }

  /**
   * 识别订单/购物小票
   */
  async recognizeOrder(imageUri: string, token: string): Promise<AIOrderRecognitionResponse> {
    try {
      const formData = await this.createImageFormData(imageUri, 'order.jpg');

      const response = await this.http.request(
        getAIRecognitionUrl('recognizeOrder'),
        {
          method: http.RequestMethod.POST,
          header: getAIRecognitionHeaders(token, true),
          extraData: formData,
          connectTimeout: this.config.timeout.connect,
          readTimeout: this.config.timeout.upload,
        }
      );

      return this.handleResponse<AIOrderRecognitionResponse>(response);
    } catch (error) {
      throw this.handleError(error);
    }
  }

  /**
   * 批量识别多个物品
   */
  async recognizeMultipleItems(imageUris: string[], token: string): Promise<AIItem[]> {
    const results: AIItem[] = [];

    for (const imageUri of imageUris) {
      try {
        const response = await this.recognizeItem(imageUri, token);
        results.push(...response.data.items);
      } catch (error) {
        console.error(`识别失败: ${imageUri}`, error);
        // 继续处理其他图片
      }
    }

    return results;
  }

  /**
   * 创建图片FormData
   */
  private async createImageFormData(imageUri: string, fileName: string): Promise<ArrayBuffer> {
    try {
      // 这里需要实现图片文件读取逻辑
      // 在实际项目中，需要根据具体的文件系统API来实现
      return await this.readFileAsArrayBuffer(imageUri);
    } catch (error) {
      throw new Error(`读取图片失败: ${error.message}`);
    }
  }

  /**
   * 读取文件为ArrayBuffer
   */
  private async readFileAsArrayBuffer(filePath: string): Promise<ArrayBuffer> {
    // 这里需要根据鸿蒙系统的文件系统API来实现
    // 临时返回空buffer，实际项目中需要实现文件读取
    return new ArrayBuffer(0);
  }

  /**
   * 处理HTTP响应
   */
  private handleResponse<T>(response: http.HttpResponse): T {
    if (response.responseCode === 200) {
      const result = JSON.parse(response.result.toString()) as Record<string, Object>;

      if (result.success as boolean) {
        return result.data as T;
      } else {
        throw new Error(String(result.message) || 'API请求失败');
      }
    } else {
      throw new Error(`HTTP ${response.responseCode}`);
    }
  }

  /**
   * 处理错误
   */
  private handleError(error: Error): Error {
    if (error.message) {
      return new Error(`网络错误: ${error.message}`);
    } else {
      return error;
    }
  }

  /**
   * 重试机制
   */
  private async retry<T>(
    fn: () => Promise<T>,
    maxAttempts: number = this.config.retry.maxAttempts
  ): Promise<T> {
    let lastError: Error;

    for (let attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        return await fn();
      } catch (error) {
        lastError = error;

        if (attempt < maxAttempts) {
          const delay = this.config.retry.delayBase * Math.pow(2, attempt - 1);
          await this.sleep(delay);
        }
      }
    }

    throw lastError!;
  }

  /**
   * 延迟函数
   */
  private sleep(ms: number): Promise<void> {
    return new Promise<void>(resolve => setTimeout(resolve, ms));
  }

  /**
   * 销毁HTTP实例
   */
  destroy(): void {
    this.http.destroy();
  }
}

// 导出单例实例
export const enhancedAIRecognitionService = EnhancedAIRecognitionService.getInstance();