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
import { FileUtils, UploadProgressCallback } from '../utils/FileUtils';
import { HttpUtils } from '../utils/HttpUtils';

// 批量识别响应接口
interface BatchRecognitionResponse {
  items: AIItem[];
}

// 内部响应类
export class APIResponse<T> {
  public readonly success: boolean;
  public readonly data: T;
  public readonly message?: string;

  constructor(success: boolean, data: T, message?: string) {
    this.success = success;
    this.data = data;
    this.message = message;
  }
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
   * @param progressCallback 进度回调
   */
  async recognizeItem(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<RecognitionResponse> {
    try {
      console.log(`开始识别物品: ${imageUri}`);

      // 验证文件
      const filePath = FileUtils.extractFilePathFromUri(imageUri);
      console.log(`提取的文件路径: ${filePath}`);

      // 验证图片类型
      const isValidType = await FileUtils.isValidImageType(filePath);
      if (!isValidType) {
        console.error(`图片类型验证失败: ${filePath}`);
        throw new Error('图片格式不支持，请选择JPG、JPEG、PNG或WEBP格式的图片');
      }
      console.log('图片类型验证通过');

      // 验证文件大小
      if (FileUtils.isFileSizeExceeded(filePath)) {
        const maxSizeMB = Math.round(APIConfig.UPLOAD.MAX_FILE_SIZE / 1024 / 1024);
        console.error(`图片文件过大: ${filePath}`);
        throw new Error(`图片文件过大，请选择小于${maxSizeMB}MB的图片`);
      }
      console.log('图片大小验证通过');

      // 使用HttpUtils上传文件
      const response = await HttpUtils.uploadFile(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_RECOGNIZE_ITEM}`,
        filePath,
        'image',
        APIConfig.getUploadHeaders(token),
        progressCallback
      );

      const result = this.handleResponse<RecognitionResponse>(response);
      console.log(`物品识别成功: ${JSON.stringify(result).substring(0, 100)}...`);

      return result;

    } catch (error) {
      console.error('物品识别失败:', error);
      throw this.handleError(error);
    }
  }

  /**
   * 识别订单/购物小票（单商品）
   * @param imageUri 图片URI
   * @param token 认证token
   * @param progressCallback 进度回调
   */
  async recognizeOrder(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<OrderRecognitionResponse> {
    try {
      console.log(`开始识别订单: ${imageUri}`);

      // 验证文件
      const filePath = FileUtils.extractFilePathFromUri(imageUri);
      console.log(`提取的文件路径: ${filePath}`);

      // 验证图片类型
      const isValidType = await FileUtils.isValidImageType(filePath);
      if (!isValidType) {
        console.error(`订单图片类型验证失败: ${filePath}`);
        throw new Error('订单图片格式不支持，请选择JPG、JPEG、PNG或WEBP格式的图片');
      }
      console.log('订单图片类型验证通过');

      // 验证文件大小
      if (FileUtils.isFileSizeExceeded(filePath)) {
        const maxSizeMB = Math.round(APIConfig.UPLOAD.MAX_FILE_SIZE / 1024 / 1024);
        console.error(`订单图片文件过大: ${filePath}`);
        throw new Error(`订单图片文件过大，请选择小于${maxSizeMB}MB的图片`);
      }
      console.log('订单图片大小验证通过');

      // 使用HttpUtils上传文件
      const response = await HttpUtils.uploadFile(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_RECOGNIZE_ORDER}`,
        filePath,
        'image',
        APIConfig.getUploadHeaders(token),
        progressCallback
      );

      const result = this.handleResponse<OrderRecognitionResponse>(response);
      console.log(`订单识别成功: ${JSON.stringify(result).substring(0, 100)}...`);

      return result;

    } catch (error) {
      console.error('订单识别失败:', error);
      throw this.handleError(error);
    }
  }

  /**
   * 识别多商品订单/购物小票
   * @param imageUri 图片URI
   * @param token 认证token
   * @param progressCallback 进度回调
   */
  async recognizeMultiOrder(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<OrderRecognitionResponse> {
    try {
      console.log(`开始识别多商品订单: ${imageUri}`);

      // 验证文件
      const filePath = FileUtils.extractFilePathFromUri(imageUri);
      console.log(`提取的文件路径: ${filePath}`);

      // 验证图片类型
      const isValidType = await FileUtils.isValidImageType(filePath);
      if (!isValidType) {
        console.error(`多商品订单图片类型验证失败: ${filePath}`);
        throw new Error('订单图片格式不支持，请选择JPG、JPEG、PNG或WEBP格式的图片');
      }
      console.log('多商品订单图片类型验证通过');

      // 验证文件大小
      if (FileUtils.isFileSizeExceeded(filePath)) {
        const maxSizeMB = Math.round(APIConfig.UPLOAD.MAX_FILE_SIZE / 1024 / 1024);
        console.error(`多商品订单图片文件过大: ${filePath}`);
        throw new Error(`订单图片文件过大，请选择小于${maxSizeMB}MB的图片`);
      }
      console.log('多商品订单图片大小验证通过');

      // 使用HttpUtils上传文件到多商品识别端点
      const response = await HttpUtils.uploadFile(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_RECOGNIZE_MULTI_ORDER}`,
        filePath,
        'image',
        APIConfig.getUploadHeaders(token),
        progressCallback
      );

      const result = this.handleResponse<OrderRecognitionResponse>(response);
      console.log(`多商品订单识别成功: ${JSON.stringify(result).substring(0, 100)}...`);

      return result;

    } catch (error) {
      console.error('多商品订单识别失败:', error);
      throw this.handleError(error);
    }
  }

  /**
   * 处理API响应
   */
  private handleResponse<T>(response: http.HttpResponse): T {
    try {
      const responseCode = response.responseCode;
      if (responseCode >= 200 && responseCode < 300) {
        const result = response.result as string;
        return JSON.parse(result) as T;
      } else {
        throw new Error(`HTTP ${responseCode}: ${response.result}`);
      }
    } catch (error) {
      console.error('响应处理失败:', error);
      throw new Error(`响应处理失败: ${error.message}`);
    }
  }

  /**
   * 处理错误
   */
  private handleError(error: Error | Object | string): Error {
    console.error('AI识别服务错误:', error);

    if (error instanceof Error) {
      return error;
    }

    if (typeof error === 'string') {
      return new Error(error);
    }

    if (error && typeof error === 'object' && (error as Error).message) {
      return new Error((error as Error).message);
    }

    return new Error('AI识别服务发生未知错误');
  }

  /**
   * 批量识别多个物品
   * @param imageUris 图片URI数组
   * @param token 认证token
   * @param progressCallback 进度回调
   */
  async recognizeMultipleItems(
    imageUris: string[],
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<AIItem[]> {
    console.log(`开始批量识别: ${imageUris.length} 张图片`);
    const results: AIItem[] = [];
    const validFilePaths: string[] = [];

    // 验证所有文件
    for (const imageUri of imageUris) {
      try {
        const filePath = FileUtils.extractFilePathFromUri(imageUri);

        if (await FileUtils.isValidImageType(filePath) && !FileUtils.isFileSizeExceeded(filePath)) {
          validFilePaths.push(filePath);
        } else {
          console.warn(`跳过无效文件: ${imageUri}`);
        }
      } catch (error) {
        console.error(`验证文件失败: ${imageUri}`, error);
      }
    }

    if (validFilePaths.length === 0) {
      throw new Error('没有有效的图片文件可以识别');
    }

    try {
      // 使用批量上传
      const response = await HttpUtils.uploadMultipleFiles(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_RECOGNIZE_ITEM}`,
        validFilePaths,
        'images',
        APIConfig.getUploadHeaders(token),
        progressCallback
      );

      const result = this.handleResponse<BatchRecognitionResponse>(response);
      results.push(...result.items);

      console.log(`批量识别完成: 识别出 ${results.length} 个物品`);

    } catch (error) {
      console.error('批量上传失败，尝试逐个识别:', error);

      // 如果批量上传失败，回退到逐个识别
      for (const filePath of validFilePaths) {
        try {
          const response = await HttpUtils.uploadFile(
            `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_RECOGNIZE_ITEM}`,
            filePath,
            'image',
            APIConfig.getUploadHeaders(token)
          );

          const result = this.handleResponse<BatchRecognitionResponse>(response);
          results.push(...result.items);

        } catch (error) {
          console.error(`识别失败: ${filePath}`, error);
          // 继续处理其他图片
        }
      }
    }

    return results;
  }

  /**
   * 获取图片信息
   * @param imageUri 图片URI
   */
  async getImageInfo(imageUri: string): Promise<ImageInfo> {
    try {
      const filePath = FileUtils.extractFilePathFromUri(imageUri);
      const info = await FileUtils.getImageInfo(filePath);
      return new ImageInfo(info.width, info.height, info.size);
    } catch (error) {
      console.error('获取图片信息失败:', error);
      throw new Error(`获取图片信息失败: ${error.message}`);
    }
  }
}

// 图片信息类
export class ImageInfo {
  public readonly width: number;
  public readonly height: number;
  public readonly size: number;

  constructor(width: number, height: number, size: number) {
    this.width = width;
    this.height = height;
    this.size = size;
  }
}

// 导出单例实例
export const aiRecognitionService = AIRecognitionService.getInstance();