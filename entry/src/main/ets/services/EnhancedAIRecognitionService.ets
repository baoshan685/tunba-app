import http from '@ohos.net.http';
import BusinessError from '@ohos.base';
import common from '@ohos.app.ability.common';
import {
  AIRecognitionConfig,
  getAIRecognitionConfig,
  getAIRecognitionUrl,
  getAIRecognitionHeaders,
  AIRecognitionResponse,
  AIOrderRecognitionResponse,
  AIStatusResponse,
  SingleItemRecognitionResponse,
  AIItem,
  AIOrderItem
} from './AIRecognitionConfig';
import { FileUtils, UploadProgressCallback } from '../utils/FileUtils';
import { HttpUtils } from '../utils/HttpUtils';

/**
 * 改进的AI识别服务类
 */
export class EnhancedAIRecognitionService {
  private static instance: EnhancedAIRecognitionService;
  private http: http.HttpRequest;
  private config: AIRecognitionConfig;
  private context?: common.UIAbilityContext;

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
   * 设置应用上下文
   * @param context 应用上下文
   */
  setContext(context: common.UIAbilityContext): void {
    this.context = context;
  }

  /**
   * 检查AI服务状态
   * 注意：/ai/status 端点可能不存在，如果检查失败则返回默认可用状态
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
      // 如果状态检查失败（端点可能不存在），返回默认可用状态
      console.warn('AI服务状态检查失败，将尝试直接识别:', error);
      return {
        success: true,
        data: {
          aiService: {
            available: true,
            status: 'unknown'
          },
          models: {
            itemRecognition: true,
            orderRecognition: true,
            textRecognition: true
          }
        }
      };
    }
  }

  /**
   * 识别单个物品（通用商品识别 - 多商品场景）
   */
  async recognizeItem(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<AIRecognitionResponse> {
    try {
      console.log(`开始通用商品识别: ${imageUri}`);

      // 验证文件
      const filePath = FileUtils.extractFilePathFromUri(imageUri);

      if (!(await FileUtils.isValidImageType(filePath))) {
        throw new Error('不支持的图片类型，请选择JPG、PNG或WebP格式的图片');
      }

      const maxFileSize = this.config.upload.maxFileSize;
      if (FileUtils.isFileSizeExceeded(filePath, maxFileSize)) {
        throw new Error(`图片文件过大，最大支持${Math.round(maxFileSize / 1024 / 1024)}MB`);
      }

      // 使用HttpUtils上传文件到通用识别端点
      const response = await HttpUtils.uploadFile(
        getAIRecognitionUrl('recognizeItem'),
        filePath,
        'image',
        getAIRecognitionHeaders(token, true),
        progressCallback,
        this.context
      );

      const result = this.handleResponse<AIRecognitionResponse>(response);
      console.log(`通用商品识别成功: ${JSON.stringify(result).substring(0, 100)}...`);

      return result;

    } catch (error) {
      console.error('通用商品识别失败:', error);
      throw this.handleError(error);
    }
  }

  /**
   * 照片识别单个商品
   * 使用 /api/ai/photo-recognize 接口
   * 返回单个商品的结构化信息
   */
  async recognizePhoto(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<SingleItemRecognitionResponse> {
    try {
      console.log(`========== 开始照片识别单个商品 ==========`);

      // 验证文件
      const filePath = FileUtils.extractFilePathFromUri(imageUri);

      if (!(await FileUtils.isValidImageType(filePath))) {
        throw new Error('不支持的图片类型，请选择JPG、PNG或WebP格式的图片');
      }

      const maxFileSize = this.config.upload.maxFileSize;
      if (FileUtils.isFileSizeExceeded(filePath, maxFileSize)) {
        throw new Error(`图片文件过大，最大支持${Math.round(maxFileSize / 1024 / 1024)}MB`);
      }

      // 使用HttpUtils上传文件到photo-recognize端点
      const response = await HttpUtils.uploadFile(
        getAIRecognitionUrl('recognizePhoto'),
        filePath,
        'image',
        getAIRecognitionHeaders(token, true),
        progressCallback,
        this.context
      );

      const result = this.handleResponse<SingleItemRecognitionResponse>(response);
      console.log(`照片识别成功: ${result.data.name}`);

      return result;

    } catch (error) {
      console.error('照片识别失败:', error);
      throw this.handleError(error);
    }
  }

  /**
   * 识别订单/购物小票（兼容方法，调用recognizePhoto）
   * @deprecated 使用 recognizePhoto 代替
   */
  async recognizeOrder(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<SingleItemRecognitionResponse> {
    return this.recognizePhoto(imageUri, token, progressCallback);
  }

  /**
   * 识别多商品订单/购物小票
   */
  async recognizeMultiOrder(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<AIOrderRecognitionResponse> {
    try {
      console.log(`========== 开始识别多商品订单 ==========`);
      console.log(`原始图片URI: ${imageUri}`);
      console.log(`认证Token前10位: ${token.substring(0, 10)}...`);

      // 验证文件
      const filePath = FileUtils.extractFilePathFromUri(imageUri);
      console.log(`提取的文件路径: ${filePath}`);

      if (!(await FileUtils.isValidImageType(filePath))) {
        console.error(`图片类型验证失败: ${filePath}`);
        throw new Error('不支持的图片类型，请选择JPG、PNG或WebP格式的图片');
      }
      console.log('图片类型验证通过');

      const maxFileSize = this.config.upload.maxFileSize;
      console.log(`最大文件大小限制: ${Math.round(maxFileSize / 1024 / 1024)}MB`);

      if (FileUtils.isFileSizeExceeded(filePath, maxFileSize)) {
        console.error(`图片文件过大: ${filePath}`);
        throw new Error(`图片文件过大，最大支持${Math.round(maxFileSize / 1024 / 1024)}MB`);
      }
      console.log('图片大小验证通过');

      const apiUrl = getAIRecognitionUrl('recognizeMultiOrder');
      console.log(`API端点URL: ${apiUrl}`);

      const headers = getAIRecognitionHeaders(token, true);
      console.log(`请求头配置:`, JSON.stringify(headers, null, 2));

      console.log('开始上传文件到AI识别服务...');
      progressCallback?.onProgress(0, 100);

      // 使用HttpUtils上传文件到多商品识别端点
      const response = await HttpUtils.uploadFile(
        apiUrl,
        filePath,
        'image',
        headers,
        {
          onProgress: (loaded, total) => {
            console.log(`上传进度: ${loaded}/${total}`);
            progressCallback?.onProgress(loaded, total);
          },
          onComplete: () => {
            console.log('文件上传完成');
            progressCallback?.onComplete();
          },
          onError: (error) => {
            console.error('文件上传失败:', error);
            progressCallback?.onError(error);
          }
        },
        this.context
      );

      console.log(`HTTP响应状态码: ${response.responseCode}`);
      console.log(`HTTP响应内容: ${response.result.toString().substring(0, 500)}...`);

      const result = this.handleResponse<AIOrderRecognitionResponse>(response);
      console.log(`多商品订单识别成功: ${JSON.stringify(result).substring(0, 200)}...`);
      console.log(`========== 识别完成 ========== `);

      return result;

    } catch (error) {
      console.error(`========== 多商品订单识别失败 ==========`);
      console.error('错误详情:', error);
      console.error('错误消息:', error.message);
      console.error('错误类型:', typeof error);
      console.error('==========================================');
      throw this.handleError(error);
    }
  }

  /**
   * 实物商品识别
   * 专门针对商品实物包装，重点识别生产日期和保质期
   */
  async recognizePhysical(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<AIRecognitionResponse> {
    try {
      console.log(`========== 开始实物商品识别 ==========`);
      console.log(`原始图片URI: ${imageUri}`);
      console.log(`认证Token前10位: ${token.substring(0, 10)}...`);

      // 验证文件
      const filePath = FileUtils.extractFilePathFromUri(imageUri);
      console.log(`提取的文件路径: ${filePath}`);

      if (!(await FileUtils.isValidImageType(filePath))) {
        console.error(`图片类型验证失败: ${filePath}`);
        throw new Error('不支持的图片类型，请选择JPG、PNG或WebP格式的图片');
      }
      console.log('图片类型验证通过');

      const maxFileSize = this.config.upload.maxFileSize;
      console.log(`最大文件大小限制: ${Math.round(maxFileSize / 1024 / 1024)}MB`);

      if (FileUtils.isFileSizeExceeded(filePath, maxFileSize)) {
        console.error(`图片文件过大: ${filePath}`);
        throw new Error(`图片文件过大，最大支持${Math.round(maxFileSize / 1024 / 1024)}MB`);
      }
      console.log('图片大小验证通过');

      const apiUrl = getAIRecognitionUrl('recognizePhysical');
      console.log(`API端点URL: ${apiUrl}`);

      const headers = getAIRecognitionHeaders(token, true);
      console.log(`请求头配置:`, JSON.stringify(headers, null, 2));

      console.log('开始上传文件到实物识别服务...');
      progressCallback?.onProgress(0, 100);

      // 使用HttpUtils上传文件到实物识别端点
      const response = await HttpUtils.uploadFile(
        apiUrl,
        filePath,
        'image',
        headers,
        {
          onProgress: (loaded, total) => {
            console.log(`上传进度: ${loaded}/${total}`);
            progressCallback?.onProgress(loaded, total);
          },
          onComplete: () => {
            console.log('文件上传完成');
            progressCallback?.onComplete();
          },
          onError: (error) => {
            console.error('文件上传失败:', error);
            progressCallback?.onError(error);
          }
        },
        this.context
      );

      console.log(`HTTP响应状态码: ${response.responseCode}`);
      console.log(`HTTP响应内容: ${response.result.toString().substring(0, 500)}...`);

      const result = this.handleResponse<AIRecognitionResponse>(response);
      console.log(`实物商品识别成功: ${JSON.stringify(result).substring(0, 200)}...`);
      console.log(`========== 识别完成 ========== `);

      return result;

    } catch (error) {
      console.error(`========== 实物商品识别失败 ==========`);
      console.error('错误详情:', error);
      console.error('错误消息:', error.message);
      console.error('错误类型:', typeof error);
      console.error('==========================================');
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
    try {
      return await FileUtils.readFileAsArrayBuffer(filePath);
    } catch (error) {
      throw new Error(`读取图片失败: ${error.message}`);
    }
  }

  /**
   * 处理HTTP响应
   */
  private handleResponse<T>(response: http.HttpResponse): T {
    if (response.responseCode === 200) {
      const result = JSON.parse(response.result.toString()) as Record<string, Object>;
      console.log('API响应:', JSON.stringify(result).substring(0, 200));

      if (result.success as boolean) {
        return result as T;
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
    console.error('EnhancedAIRecognitionService 原始错误:', error);
    console.error('错误类型:', typeof error);
    console.error('错误消息:', error.message);
    console.error('错误堆栈:', error.stack);

    // 分析具体的错误类型并提供解决方案
    let errorMessage = error.message;

    if (errorMessage.includes('401') || errorMessage.includes('Unauthorized') || errorMessage.includes('令牌无效')) {
      return new Error('认证失败，请重新登录后再试');
    } else if (errorMessage.includes('404') || errorMessage.includes('Not Found')) {
      return new Error('AI识别服务暂时不可用，请稍后再试或联系技术支持');
    } else if (errorMessage.includes('403') || errorMessage.includes('Forbidden')) {
      return new Error('没有AI识别权限，请联系管理员');
    } else if (errorMessage.includes('429') || errorMessage.includes('Too Many Requests')) {
      return new Error('请求过于频繁，请稍后再试');
    } else if (errorMessage.includes('500') || errorMessage.includes('Internal Server Error')) {
      return new Error('服务器内部错误，请稍后再试');
    } else if (errorMessage.includes('timeout') || errorMessage.includes('Timeout')) {
      return new Error('请求超时，请检查网络连接后重试');
    } else if (errorMessage.includes('network') || errorMessage.includes('Network') || errorMessage.includes('fetch')) {
      return new Error('网络连接失败，请检查网络设置');
    } else if (errorMessage.includes('文件读取失败') || errorMessage.includes('File')) {
      return new Error(`图片读取失败: ${errorMessage}`);
    } else if (errorMessage.includes('不支持的图片类型') || errorMessage.includes('图片格式')) {
      return new Error(`图片格式不支持: ${errorMessage}`);
    } else if (errorMessage.includes('图片文件过大') || errorMessage.includes('文件大小')) {
      return new Error(`图片文件过大: ${errorMessage}`);
    }

    // 如果已经是明确的错误信息，直接返回
    if (errorMessage.includes('AI识别失败') || errorMessage.includes('认证失败')) {
      return error;
    }

    // 否则包装成更详细的错误信息
    return new Error(`AI识别失败: ${errorMessage}`);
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