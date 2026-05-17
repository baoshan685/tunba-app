/**
 * AI识别服务类
 * 参考文档：实物识别和订单识别API调用说明
 *
 * 提供以下功能：
 * - 实物识别：识别单个商品实物图片 (/api/v1/ai/physical-recognize)
 * - 订单识别：识别购物小票、订单截图 (/api/v1/ai/photo-recognize)
 * - 批量识别：识别多张图片
 */

import http from '@ohos.net.http';
import {
  RecognitionResponse,
  OrderRecognitionResponse,
  AIStatusResponse,
  AIItem,
  AIOrderItem,
  ConsumptionRate
} from '../models/ApiModels';
import { APIConfig } from './APIConfig';
import { FileUtils, UploadProgressCallback } from '../utils/FileUtils';
import { HttpUtils } from '../utils/HttpUtils';

// 批量识别响应接口
interface BatchRecognitionResponse {
  items: AIItem[];
  message?: string;
  success?: boolean;
  data?: { items: AIItem[] };
}

// API错误响应格式
interface ErrorResponse {
  success: boolean;
  message: string;
  code?: number;
}

/**
 * 实物识别请求参数（可选）
 */
interface PhysicalRecognizeOptions {
  enableLocationDetection?: boolean;  // 是否启用位置检测
  enableConsumptionAnalysis?: boolean; // 是否启用消耗分析
}

/**
 * AI识别错误类型
 */
export enum AIErrorType {
  NETWORK_ERROR = 'NETWORK_ERROR',
  AUTH_FAILED = 'AUTH_FAILED',
  INVALID_IMAGE = 'INVALID_IMAGE',
  FILE_TOO_LARGE = 'FILE_TOO_LARGE',
  UNSUPPORTED_FORMAT = 'UNSUPPORTED_FORMAT',
  SERVICE_UNAVAILABLE = 'SERVICE_UNAVAILABLE',
  UNKNOWN_ERROR = 'UNKNOWN_ERROR'
}

/**
 * AI识别错误类
 */
export class AIRecognitionError extends Error {
  public readonly type: AIErrorType;
  public readonly code?: number;

  constructor(type: AIErrorType, message: string, code?: number) {
    super(message);
    this.name = 'AIRecognitionError';
    this.type = type;
    this.code = code;
  }
}

/**
 * AI识别服务类
 * 提供物品识别、订单识别等功能
 */
export class AIRecognitionService {
  private static instance: AIRecognitionService;

  private constructor() {
  }

  static getInstance(): AIRecognitionService {
    if (!AIRecognitionService.instance) {
      AIRecognitionService.instance = new AIRecognitionService();
    }
    return AIRecognitionService.instance;
  }

  /**
   * 实物识别：识别单个商品实物图片
   * API: POST /api/v1/ai/physical-recognize
   *
   * 提取信息：
   * - 商品名称、分类、品牌
   * - 建议价格、数量、单位
   * - 生产日期、保质期、到期日期
   * - 推荐存放位置、建议消耗速度
   *
   * @param imageUri 图片URI
   * @param token 认证token
   * @param options 可选参数
   * @param progressCallback 上传进度回调
   * @returns Promise<RecognitionResponse> 包含识别结果
   */
  async recognizePhysicalItem(
    imageUri: string,
    token: string,
    options?: PhysicalRecognizeOptions,
    progressCallback?: UploadProgressCallback
  ): Promise<RecognitionResponse> {
    try {
      console.log(`[AI识别] 开始实物识别: ${imageUri}`);

      // 验证文件
      const filePath = await this.validateImageFile(imageUri);

      // 构建请求URL
      const url = `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_PHYSICAL_RECOGNIZE}`;
      console.log(`[AI识别] 请求URL: ${url}`);

      // 使用HttpUtils上传文件
      const response = await HttpUtils.uploadFile(
        url,
        filePath,
        'image',
        APIConfig.getUploadHeaders(token),
        progressCallback
      );

      // 处理响应
      const result = this.handleRecognitionResponse(response);
      console.log(`[AI识别] 实物识别成功，识别到 ${result.data?.items.length || 0} 个商品`);

      return result;

    } catch (error) {
      console.error('[AI识别] 实物识别失败:', error);
      throw this.handleError(error);
    }
  }

  /**
   * 识别单个物品（通用方法，向后兼容）
   * 使用实物识别接口
   */
  async recognizeItem(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<RecognitionResponse> {
    return this.recognizePhysicalItem(imageUri, token, undefined, progressCallback);
  }

  /**
   * 订单识别：识别购物小票、订单截图或多商品图片
   * API: POST /api/v1/ai/photo-recognize
   *
   * 服务端会先做图片标准化预处理，再调用AI进行识别
   *
   * @param imageUri 图片URI
   * @param token 认证token
   * @param progressCallback 上传进度回调
   * @returns Promise<OrderRecognitionResponse> 包含订单识别结果
   */
  async recognizeOrder(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<OrderRecognitionResponse> {
    try {
      console.log(`[AI识别] 开始订单识别: ${imageUri}`);

      // 验证文件
      const filePath = await this.validateImageFile(imageUri);

      // 构建请求URL
      const url = `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_RECOGNIZE_ORDER}`;
      console.log(`[AI识别] 请求URL: ${url}`);

      // 使用HttpUtils上传文件
      const response = await HttpUtils.uploadFile(
        url,
        filePath,
        'image',
        APIConfig.getUploadHeaders(token),
        progressCallback
      );

      // 处理响应
      const result = this.handleOrderRecognitionResponse(response);
      console.log(`[AI识别] 订单识别成功，识别到 ${result.data?.items.length || 0} 个商品`);

      return result;

    } catch (error) {
      console.error('[AI识别] 订单识别失败:', error);
      throw this.handleError(error);
    }
  }

  /**
   * 识别多商品订单/购物小票（使用photo-recognize接口）
   * @param imageUri 图片URI
   * @param token 认证token
   * @param progressCallback 上传进度回调
   */
  async recognizeMultiOrder(
    imageUri: string,
    token: string,
    progressCallback?: UploadProgressCallback
  ): Promise<OrderRecognitionResponse> {
    // 多商品识别使用相同的photo-recognize接口
    return this.recognizeOrder(imageUri, token, progressCallback);
  }

  /**
   * 验证图片文件
   * @param imageUri 图片URI
   * @returns 文件路径
   * @throws AIRecognitionError
   */
  private async validateImageFile(imageUri: string): Promise<string> {
    // 提取文件路径
    const filePath = FileUtils.extractFilePathFromUri(imageUri);
    console.log(`[AI识别] 提取的文件路径: ${filePath}`);

    // 验证图片类型
    const isValidType = await FileUtils.isValidImageType(filePath);
    if (!isValidType) {
      const supportedTypes = APIConfig.UPLOAD.ALLOWED_TYPES.join(', ');
      throw new AIRecognitionError(
        AIErrorType.UNSUPPORTED_FORMAT,
        `图片格式不支持，请选择以下格式：${supportedTypes}`
      );
    }
    console.log('[AI识别] 图片类型验证通过');

    // 验证文件大小
    if (FileUtils.isFileSizeExceeded(filePath)) {
      const maxSizeMB = Math.round(APIConfig.UPLOAD.MAX_FILE_SIZE / 1024 / 1024);
      throw new AIRecognitionError(
        AIErrorType.FILE_TOO_LARGE,
        `图片文件过大，请选择小于${maxSizeMB}MB的图片`
      );
    }
    console.log('[AI识别] 图片大小验证通过');

    return filePath;
  }

  /**
   * 处理实物识别响应
   * 支持多种响应格式：
   * - 格式1: {success: true, data: {items: [...], message: "..."}}
   * - 格式2: {success: true, items: [...]}
   */
  private handleRecognitionResponse(response: http.HttpResponse): RecognitionResponse {
    try {
      const responseCode = response.responseCode;

      // 成功响应 (200-299)
      if (responseCode >= 200 && responseCode < 300) {
        const result = response.result as string;
        const parsed = JSON.parse(result);

        // 格式1: 标准格式 {success, data, message}
        if (parsed.success !== undefined && parsed.data !== undefined) {
          return {
            success: parsed.success,
            data: this.normalizeRecognitionData(parsed.data),
            message: parsed.message
          };
        }
        // 格式2: 直接包含items
        else if (parsed.items !== undefined) {
          return {
            success: true,
            data: this.normalizeRecognitionData({ items: parsed.items }),
            message: parsed.message || '识别成功'
          };
        }
        // 格式3: 其他格式，尝试适配
        else {
          return {
            success: true,
            data: this.normalizeRecognitionData(parsed),
            message: '识别成功'
          };
        }
      } else {
        return this.handleErrorResponse(responseCode, response.result as string);
      }
    } catch (error) {
      console.error('[AI识别] 响应处理失败:', error);
      throw new AIRecognitionError(
        AIErrorType.UNKNOWN_ERROR,
        `响应处理失败: ${error instanceof Error ? error.message : String(error)}`
      );
    }
  }

  /**
   * 处理订单识别响应
   */
  private handleOrderRecognitionResponse(response: http.HttpResponse): OrderRecognitionResponse {
    try {
      const responseCode = response.responseCode;

      // 成功响应 (200-299)
      if (responseCode >= 200 && responseCode < 300) {
        const result = response.result as string;
        const parsed = JSON.parse(result);

        // 标准格式 {success, data, message}
        if (parsed.success !== undefined && parsed.data !== undefined) {
          return {
            success: parsed.success,
            data: this.normalizeOrderRecognitionData(parsed.data),
            message: parsed.message
          };
        }
        // 直接包含items
        else if (parsed.items !== undefined) {
          return {
            success: true,
            data: this.normalizeOrderRecognitionData({
              items: parsed.items,
              totalItems: parsed.totalItems,
              processingTime: parsed.processingTime
            }),
            message: parsed.message || '识别成功'
          };
        }
        // 其他格式
        else {
          return {
            success: true,
            data: this.normalizeOrderRecognitionData(parsed),
            message: '识别成功'
          };
        }
      } else {
        return this.handleErrorResponse(responseCode, response.result as string);
      }
    } catch (error) {
      console.error('[AI识别] 响应处理失败:', error);
      throw new AIRecognitionError(
        AIErrorType.UNKNOWN_ERROR,
        `响应处理失败: ${error instanceof Error ? error.message : String(error)}`
      );
    }
  }

  /**
   * 处理错误响应
   * 根据HTTP状态码返回相应的错误信息
   */
  private handleErrorResponse(responseCode: number, result: string): any {
    let errorType = AIErrorType.UNKNOWN_ERROR;
    let message = '请求失败';

    // 解析错误响应
    let parsedError: ErrorResponse | null = null;
    try {
      parsedError = JSON.parse(result) as ErrorResponse;
    } catch {
      // 忽略解析错误
    }

    switch (responseCode) {
      case 400:
        errorType = AIErrorType.INVALID_IMAGE;
        message = parsedError?.message || '参数错误、未上传图片、图片无效或格式不支持';
        break;
      case 401:
        errorType = AIErrorType.AUTH_FAILED;
        message = parsedError?.message || '未登录、Token无效或Token过期';
        break;
      case 500:
        errorType = AIErrorType.SERVICE_UNAVAILABLE;
        message = parsedError?.message || '服务端异常或AI服务暂时不可用';
        break;
      default:
        message = parsedError?.message || `HTTP ${responseCode}: 请求失败`;
    }

    return {
      success: false,
      message: message
    };
  }

  /**
   * 标准化实物识别数据
   * 确保所有字段都符合预期的数据结构
   */
  private normalizeRecognitionData(data: any): any {
    if (!data) return { items: [], message: '无数据' };

    // 处理items数组
    if (data.items && Array.isArray(data.items)) {
      data.items = data.items.map((item: any) => this.normalizeAIItem(item));
    }

    return data;
  }

  /**
   * 标准化订单识别数据
   */
  private normalizeOrderRecognitionData(data: any): any {
    if (!data) return { items: [], totalItems: 0 };

    // 处理items数组
    if (data.items && Array.isArray(data.items)) {
      data.items = data.items.map((item: any) => this.normalizeAIOrderItem(item));
    }

    // 确保有totalItems
    if (data.totalItems === undefined && data.items) {
      data.totalItems = data.items.length;
    }

    return data;
  }

  /**
   * 标准化AIItem对象
   */
  private normalizeAIItem(item: any): AIItem {
    return {
      name: item.name || '未知商品',
      category: item.category || 'uncategorized',
      subCategory: item.subCategory,
      brand: item.brand,
      suggestedPrice: item.suggestedPrice || item.price,
      quantity: item.quantity || 1,
      unit: item.unit || '个',
      productionDate: item.productionDate,
      shelfLife: item.shelfLife,
      shelfLifeUnit: item.shelfLifeUnit,
      expiryDate: item.expiryDate,
      location: item.location,
      subLocation: item.subLocation,
      consumptionRate: this.normalizeConsumptionRate(item.consumptionRate),
      confidence: item.confidence || 0
    };
  }

  /**
   * 标准化AIOrderItem对象
   */
  private normalizeAIOrderItem(item: any): AIOrderItem {
    return {
      name: item.name || '未知商品',
      category: item.category || 'uncategorized',
      brand: item.brand,
      price: item.price,
      quantity: item.quantity || 1,
      unit: item.unit || '个',
      purchaseDate: item.purchaseDate,
      confidence: item.confidence || 0,
      productionDate: item.productionDate,
      expiryDate: item.expiryDate,
      shelfLife: item.shelfLife,
      shelfLifeUnit: item.shelfLifeUnit
    };
  }

  /**
   * 标准化ConsumptionRate对象
   */
  private normalizeConsumptionRate(rate: any): ConsumptionRate | undefined {
    if (!rate) return undefined;

    return {
      quantity: rate.quantity || 1,
      unit: rate.unit || '个',
      period: rate.period || '每周'
    };
  }

  /**
   * 处理错误
   */
  private handleError(error: Error | Object | string): AIRecognitionError {
    console.error('[AI识别] 服务错误:', error);

    if (error instanceof AIRecognitionError) {
      return error;
    }

    if (error instanceof Error) {
      // 根据错误消息判断错误类型
      if (error.message.includes('网络') || error.message.includes('连接')) {
        return new AIRecognitionError(AIErrorType.NETWORK_ERROR, error.message);
      }
      if (error.message.includes('认证') || error.message.includes('登录')) {
        return new AIRecognitionError(AIErrorType.AUTH_FAILED, error.message);
      }
      return new AIRecognitionError(AIErrorType.UNKNOWN_ERROR, error.message);
    }

    if (typeof error === 'string') {
      return new AIRecognitionError(AIErrorType.UNKNOWN_ERROR, error);
    }

    return new AIRecognitionError(AIErrorType.UNKNOWN_ERROR, 'AI识别服务发生未知错误');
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
    console.log(`[AI识别] 开始批量识别: ${imageUris.length} 张图片`);
    const results: AIItem[] = [];
    const validFilePaths: string[] = [];

    // 验证所有文件
    for (const imageUri of imageUris) {
      try {
        const filePath = await this.validateImageFile(imageUri);
        validFilePaths.push(filePath);
      } catch (error) {
        console.error(`[AI识别] 跳过无效文件: ${imageUri}`, error);
      }
    }

    if (validFilePaths.length === 0) {
      throw new AIRecognitionError(
        AIErrorType.INVALID_IMAGE,
        '没有有效的图片文件可以识别'
      );
    }

    try {
      // 使用实物识别接口逐个识别
      for (const filePath of validFilePaths) {
        try {
          const response = await HttpUtils.uploadFile(
            `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AI_PHYSICAL_RECOGNIZE}`,
            filePath,
            'image',
            APIConfig.getUploadHeaders(token),
            progressCallback
          );

          const result = this.handleRecognitionResponse(response);
          if (result.data?.items) {
            results.push(...result.data.items);
          }

        } catch (error) {
          console.error(`[AI识别] 识别失败: ${filePath}`, error);
          // 继续处理其他图片
        }
      }

      console.log(`[AI识别] 批量识别完成: 识别出 ${results.length} 个物品`);

    } catch (error) {
      console.error('[AI识别] 批量识别失败:', error);
      throw this.handleError(error);
    }

    return results;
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
