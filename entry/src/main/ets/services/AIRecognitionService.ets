import http from '@ohos.net.http';
import BusinessError from '@ohos.base';
import {
  RecognitionResponse,
  OrderRecognitionResponse,
  AIStatusResponse,
  AIItem,
  AIOrderItem
} from '../models/ApiModels';
import { APIConfig } from './APIConfig';

// 内部接口定义
interface APIResponse<T> {
  success: boolean;
  data: T;
  message?: string;
}

/**
 * AI识别服务类
 * 提供物品识别、订单识别等功能
 */
export class AIRecognitionService {
  private static instance: AIRecognitionService;
  private http: http.HttpRequest;

  private constructor() {
    this.http = http.createHttp();
  }

  static getInstance(): AIRecognitionService {
    if (!AIRecognitionService.instance) {
      AIRecognitionService.instance = new AIRecognitionService();
    }
    return AIRecognitionService.instance;
  }

  /**
   * 检查AI服务状态
   */
  async checkAIStatus(token: string): Promise<AIStatusResponse> {
    try {
      const response = await this.http.request(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_STATUS}`,
        {
          method: http.RequestMethod.GET,
          header: APIConfig.getAuthHeaders(token),
          connectTimeout: APIConfig.TIMEOUT.CONNECT,
          readTimeout: APIConfig.TIMEOUT.REQUEST,
        }
      );

      return this.handleResponse<AIStatusResponse>(response);
    } catch (error) {
      throw this.handleError(error);
    }
  }

  /**
   * 识别单个物品
   * @param imageUri 图片URI
   * @param token 认证token
   */
  async recognizeItem(imageUri: string, token: string): Promise<RecognitionResponse> {
    try {
      const formData = await this.createImageFormData(imageUri, 'item.jpg');

      const response = await this.http.request(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_RECOGNIZE_ITEM}`,
        {
          method: http.RequestMethod.POST,
          header: APIConfig.getUploadHeaders(token),
          extraData: formData,
          connectTimeout: APIConfig.TIMEOUT.CONNECT,
          readTimeout: APIConfig.TIMEOUT.UPLOAD,
        }
      );

      return this.handleResponse<RecognitionResponse>(response);
    } catch (error) {
      throw this.handleError(error);
    }
  }

  /**
   * 识别订单/购物小票
   * @param imageUri 图片URI
   * @param token 认证token
   */
  async recognizeOrder(imageUri: string, token: string): Promise<OrderRecognitionResponse> {
    try {
      const formData = await this.createImageFormData(imageUri, 'order.jpg');

      const response = await this.http.request(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_RECOGNIZE_ORDER}`,
        {
          method: http.RequestMethod.POST,
          header: APIConfig.getUploadHeaders(token),
          extraData: formData,
          connectTimeout: APIConfig.TIMEOUT.CONNECT,
          readTimeout: APIConfig.TIMEOUT.UPLOAD,
        }
      );

      return this.handleResponse<OrderRecognitionResponse>(response);
    } catch (error) {
      throw this.handleError(error);
    }
  }

  /**
   * 批量识别多个物品
   * @param imageUris 图片URI数组
   * @param token 认证token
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
   * @param imageUri 图片URI
   * @param fileName 文件名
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
   * @param filePath 文件路径
   */
  private async readFileAsArrayBuffer(filePath: string): Promise<ArrayBuffer> {
    // 这里需要根据鸿蒙系统的文件系统API来实现
    // 临时返回空buffer，实际项目中需要实现文件读取
    return new ArrayBuffer(0);
  }

  /**
   * 处理HTTP响应
   * @param response HTTP响应
   */
  private handleResponse<T>(response: http.HttpResponse): T {
    if (response.responseCode === 200) {
      const result = JSON.parse(response.result.toString()) as APIResponse<T>;

      if (result.success) {
        return result.data;
      } else {
        throw new Error(result.message || 'API请求失败');
      }
    } else {
      throw new Error(`HTTP ${response.responseCode}`);
    }
  }

  /**
   * 处理错误
   * @param error 错误对象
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
   * @param fn 要执行的函数
   * @param maxAttempts 最大尝试次数
   */
  private async retry<T>(
    fn: () => Promise<T>,
    maxAttempts: number = APIConfig.RETRY.MAX_ATTEMPTS
  ): Promise<T> {
    let lastError: Error;

    for (let attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        return await fn();
      } catch (error) {
        lastError = error;

        if (attempt < maxAttempts) {
          const delay = APIConfig.RETRY.DELAY_BASE * Math.pow(2, attempt - 1);
          await this.sleep(delay);
        }
      }
    }

    throw lastError!;
  }

  /**
   * 延迟函数
   * @param ms 延迟时间（毫秒）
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
export const aiRecognitionService = AIRecognitionService.getInstance();