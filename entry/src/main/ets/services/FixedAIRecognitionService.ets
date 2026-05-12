import { MediaService } from './MediaService';
import { PermissionManager } from '../utils/PermissionManager';
import { FixedHttpUtils, UploadProgressCallback, UploadProgressInfo } from '../utils/FixedHttpUtils';
import { NetworkManager, NetworkStatus, NetworkQuality } from '../utils/NetworkManager';
import { APIConfig } from './APIConfig';
import { AuthAPIService, createAuthAPIService } from './AuthAPIService';
import { StorageService } from './StorageService';
import { PermissionReport } from '../utils/PermissionManager';
import common from '@ohos.app.ability.common';
import http from '@ohos.net.http';

/**
 * AI识别数据类型
 */
export type AIData = Object | string | number | boolean | null;

/**
 * AI识别响应接口
 */
export interface AIRecognitionResponse {
  success: boolean;
  data: AIData;
  message?: string;
  processingTime?: number;
}

/**
 * 网络信息
 */
export interface NetworkInfo {
  type: string;
  quality: string;
  speed?: string;
}

/**
 * 文件信息
 */
export interface FileInfo {
  size: number;
  format: string;
  uploadTime: number;
}

/**
 * 识别结果
 */
export interface RecognitionResult {
  success: boolean;
  data?: AIData;
  error?: string;
  networkInfo?: NetworkInfo;
  fileInfo?: FileInfo;
}

/**
 * API请求结果
 */
export interface ApiRequestResult {
  url: string;
  headers: Record<string, string>;
}

/**
 * 批量识别摘要
 */
export interface BatchRecognitionSummary {
  total: number;
  successful: number;
  failed: number;
  totalTime: number;
}

/**
 * 批量识别结果
 */
export interface BatchRecognitionResult {
  results: RecognitionResult[];
  summary: BatchRecognitionSummary;
}

/**
 * 服务测试结果
 */
export interface ServiceTestResult {
  networkStatus: boolean;
  permissionsStatus: boolean;
  apiConnection: boolean;
  overallStatus: boolean;
  recommendations: string[];
}

/**
 * 服务网络报告
 */
export interface ServiceNetworkReport {
  status: NetworkStatus;
  quality: NetworkQuality;
  recommendations: string[];
}

/**
 * 服务状态报告
 */
export interface ServiceStatusReport {
  timestamp: string;
  permissions: PermissionReport;
  network: ServiceNetworkReport;
  recommendations: string[];
}

/**
 * 修复版AI识别服务
 * 集成所有修复的订单识别功能
 */
export class FixedAIRecognitionService {

  /**
   * 单例实例
   */
  private static instance: FixedAIRecognitionService | null = null;

  /**
   * 获取单例实例
   */
  static getInstance(): FixedAIRecognitionService {
    if (!FixedAIRecognitionService.instance) {
      FixedAIRecognitionService.instance = new FixedAIRecognitionService();
    }
    return FixedAIRecognitionService.instance;
  }

  /**
   * 执行订单识别（修复版）
   * @param imageUri 图片URI
   * @param recognitionType 识别类型
   * @param context 应用上下文
   * @param progressCallback 进度回调
   * @returns 识别结果
   */
  async recognizeImage(
    imageUri: string,
    recognitionType: 'order' | 'multi-order' | 'item' | 'physical' = 'order',
    context: common.UIAbilityContext,
    progressCallback?: (progress: UploadProgressInfo) => void
  ): Promise<RecognitionResult> {
    const startTime = Date.now();
    console.log(`[FixedAIRecognitionService] 开始${recognitionType}识别: ${imageUri}`);

    let networkStatus: NetworkStatus | null = null;
    let networkQuality: NetworkQuality | null = null;

    try {
      // 1. 检查权限
      console.log(`[FixedAIRecognitionService] 检查必要权限...`);
      const hasPermissions = await PermissionManager.ensureRequiredPermissions(context);
      if (!hasPermissions) {
        throw new Error('缺少必要权限，请在设置中授予应用权限');
      }

      // 2. 检查网络状态
      console.log(`[FixedAIRecognitionService] 检查网络状态...`);
      networkStatus = await NetworkManager.getNetworkStatus();
      networkQuality = await NetworkManager.getNetworkQuality();

      if (!networkStatus.isConnected) {
        throw new Error('网络连接不可用，请检查网络设置');
      }

      console.log(`[FixedAIRecognitionService] 网络状态: ${networkStatus.type}, 质量: ${networkQuality.quality}`);

      // 3. 验证文件
      console.log(`[FixedAIRecognitionService] 验证图片文件...`);
      const fileValidation = await MediaService.validateFile(imageUri, context);
      if (!fileValidation.isValid) {
        throw new Error(fileValidation.userMessage || '图片验证失败');
      }

      console.log(`[FixedAIRecognitionService] 文件验证通过`);

      // 4. 检查文件大小是否适合网络
      // 注意：这里需要从读取结果中获取文件大小
      const readResult = await MediaService.readFile(imageUri, context);
      if (!readResult.success || !readResult.data) {
        throw new Error(readResult.userMessage || '图片读取失败');
      }
      const fileSize = readResult.data.byteLength;

      const sizeCheck = await NetworkManager.checkFileSizeForCurrentNetwork(fileSize);
      if (!sizeCheck.allowed) {
        const errorMsg = sizeCheck.recommendation || '文件过大，请压缩图片';
        throw new Error(errorMsg);
      }

      // 5. 准备API请求
      const apiRequestResult = await FixedAIRecognitionService.prepareApiRequest(recognitionType);

      // 6. 创建进度回调包装器
      let wrappedProgressCallback: UploadProgressCallback | undefined;
      if (progressCallback) {
        wrappedProgressCallback = {
          onProgress: (progress: UploadProgressInfo) => {
            console.log(`[FixedAIRecognitionService] 上传进度: ${progress.percentage}% (${progress.loaded}/${progress.total})`);
            progressCallback(progress);
          },
          onComplete: (response: http.HttpResponse) => {
            console.log(`[FixedAIRecognitionService] 上传完成: ${response.responseCode}`);
          },
          onError: (error: Error) => {
            console.error(`[FixedAIRecognitionService] 上传错误:`, error);
          }
        };
      }

      // 7. 执行智能重试的识别请求
      const result = await FixedAIRecognitionService.executeRecognitionWithRetry(
        apiRequestResult.url,
        imageUri,
        apiRequestResult.headers,
        recognitionType,
        context,
        wrappedProgressCallback
      );

      // 8. 处理识别结果
      const recognitionResult = await FixedAIRecognitionService.processRecognitionResult(result);

      // 9. 组装最终结果
      const totalTime = Date.now() - startTime;
      const networkInfo: NetworkInfo = {
        type: networkStatus.type,
        quality: networkQuality.quality,
        speed: networkQuality.details.responseTime ? `${networkQuality.details.responseTime}ms` : undefined
      };

      const fileInfo: FileInfo = {
        size: fileSize,
        format: FixedAIRecognitionService.getFileFormat(imageUri),
        uploadTime: totalTime
      };

      const finalResult: RecognitionResult = {
        success: true,
        data: recognitionResult,
        networkInfo: networkInfo,
        fileInfo: fileInfo
      };

      console.log(`[FixedAIRecognitionService] 识别成功完成，总耗时: ${totalTime}ms`);
      return finalResult;

    } catch (error) {
      console.error(`[FixedAIRecognitionService] 识别失败:`, error);

      const totalTime = Date.now() - startTime;
      const errorMsg = error instanceof Error ? error.message : '识别失败';

      const errorNetworkInfo: NetworkInfo = {
        type: networkStatus?.type || 'unknown',
        quality: networkQuality?.quality || 'unknown'
      };

      const errorFileInfo: FileInfo = {
        size: 0,
        format: FixedAIRecognitionService.getFileFormat(imageUri),
        uploadTime: totalTime
      };

      const errorResult: RecognitionResult = {
        success: false,
        error: errorMsg,
        networkInfo: errorNetworkInfo,
        fileInfo: errorFileInfo
      };

      return errorResult;
    }
  }

  /**
   * 准备API请求
   * @param recognitionType 识别类型
   * @returns URL和请求头
   */
  private static async prepareApiRequest(recognitionType: string): Promise<ApiRequestResult> {
    // 获取API端点
    let endpoint: string;
    switch (recognitionType) {
      case 'order':
        endpoint = APIConfig.ENDPOINTS.AI_RECOGNIZE_ORDER;
        break;
      case 'multi-order':
        endpoint = APIConfig.ENDPOINTS.AI_RECOGNIZE_MULTI_ORDER;
        break;
      case 'item':
        endpoint = APIConfig.ENDPOINTS.AI_RECOGNIZE_ITEM;
        break;
      case 'physical':
        endpoint = APIConfig.ENDPOINTS.AI_PHYSICAL_RECOGNIZE;
        break;
      default:
        endpoint = APIConfig.ENDPOINTS.AI_RECOGNIZE_ORDER;
    }

    const url = `${APIConfig.getAPIBaseURL()}${endpoint}`;
    console.log(`[FixedAIRecognitionService] API URL: ${url}`);

    // 获取认证头 - 注意：这里需要传入正确的context
    // 由于静态方法中无法直接获取context，这里使用默认token或从其他地方获取
    const token = 'Bearer_token_placeholder'; // 实际使用时需要从适当的地方获取
    const headers: Record<string, string> = {
      'Authorization': token,
      'Content-Type': 'multipart/form-data'
    };

    console.log(`[FixedAIRecognitionService] 请求头准备完成`);
    return { url, headers };
  }

  /**
   * 执行带智能重试的识别请求
   * @param url API URL
   * @param imageUri 图片URI
   * @param headers 请求头
   * @param recognitionType 识别类型
   * @param context 应用上下文
   * @param progressCallback 进度回调
   * @returns HTTP响应
   */
  private static async executeRecognitionWithRetry(
    url: string,
    imageUri: string,
    headers: Record<string, string>,
    recognitionType: string,
    context: common.UIAbilityContext,
    progressCallback?: UploadProgressCallback
  ): Promise<http.HttpResponse> {
    console.log(`[FixedAIRecognitionService] 开始识别请求`);

    // 使用修复的HTTP工具执行上传 - 更新参数顺序
    const response = await FixedHttpUtils.uploadFile(
      url,
      imageUri,
      'image',
      headers,
      context,
      progressCallback
    );

    return response;
  }

  /**
   * 处理识别结果
   * @param response HTTP响应
   * @returns 处理后的数据
   */
  private static async processRecognitionResult(response: http.HttpResponse): Promise<AIData> {
    console.log(`[FixedAIRecognitionService] 处理识别结果: ${response.responseCode}`);

    if (response.responseCode >= 200 && response.responseCode < 300) {
      try {
        const result = FixedHttpUtils.safeParseJSON<AIRecognitionResponse>(response);

        if (result.success) {
          console.log(`[FixedAIRecognitionService] 识别成功: ${JSON.stringify(result.data)}`);
          return result.data;
        } else {
          const errorMsg = result.message || 'AI识别失败';
          throw new Error(errorMsg);
        }
      } catch (parseError) {
        console.error(`[FixedAIRecognitionService] 结果解析失败:`, parseError);
        const errorObj = parseError as Error;
        throw new Error(`识别结果解析失败: ${errorObj.message}`);
      }
    } else {
      throw new Error(`API请求失败: HTTP ${response.responseCode}`);
    }
  }

  /**
   * 获取文件格式
   * @param filePath 文件路径
   * @returns 文件格式
   */
  private static getFileFormat(filePath: string): string {
    const lastDot = filePath.lastIndexOf('.');
    if (lastDot !== -1) {
      return filePath.substring(lastDot + 1).toLowerCase();
    }
    return 'unknown';
  }

  /**
   * 批量识别多张图片
   * @param imageUris 图片URI数组
   * @param recognitionType 识别类型
   * @param context 应用上下文
   * @param progressCallback 进度回调
   * @returns 批量识别结果
   */
  async recognizeMultipleImages(
    imageUris: string[],
    recognitionType: 'multi-order' = 'multi-order',
    context: common.UIAbilityContext,
    progressCallback?: (current: number, total: number, currentImage: string) => void
  ): Promise<BatchRecognitionResult> {
    const startTime = Date.now();
    console.log(`[FixedAIRecognitionService] 开始批量识别: ${imageUris.length}张图片`);

    const results: RecognitionResult[] = [];
    let successful = 0;
    let failed = 0;

    for (let i = 0; i < imageUris.length; i++) {
      const imageUri = imageUris[i];
      progressCallback?.(i + 1, imageUris.length, imageUri);

      console.log(`[FixedAIRecognitionService] 处理第${i + 1}/${imageUris.length}张图片`);

      try {
        const result = await this.recognizeImage(imageUri, recognitionType, context);
        results.push(result);

        if (result.success) {
          successful++;
        } else {
          failed++;
        }
      } catch (error) {
        console.error(`[FixedAIRecognitionService] 第${i + 1}张图片识别失败:`, error);
        const errorMsg = error instanceof Error ? error.message : '识别失败';
        results.push({
          success: false,
          error: errorMsg
        });
        failed++;
      }

      // 添加延迟避免API限制
      if (i < imageUris.length - 1) {
        await FixedAIRecognitionService.delay(500);
      }
    }

    const totalTime = Date.now() - startTime;
    const summary: BatchRecognitionSummary = {
      total: imageUris.length,
      successful,
      failed,
      totalTime
    };

    console.log(`[FixedAIRecognitionService] 批量识别完成: ${successful}/${imageUris.length}成功, 耗时: ${totalTime}ms`);

    return { results, summary };
  }

  /**
   * 测试识别服务
   * @param context 应用上下文
   * @returns 测试结果
   */
  async testRecognitionService(context: common.UIAbilityContext): Promise<ServiceTestResult> {
    console.log(`[FixedAIRecognitionService] 开始服务测试...`);

    const recommendations: string[] = [];

    // 1. 测试权限
    console.log(`[FixedAIRecognitionService] 测试权限状态...`);
    const permissionsStatus = await PermissionManager.ensureRequiredPermissions(context);
    if (!permissionsStatus) {
      recommendations.push('请在系统设置中授予应用必要权限');
    }

    // 2. 测试网络
    console.log(`[FixedAIRecognitionService] 测试网络连接...`);
    const networkTestResult = await NetworkManager.testNetworkConnection();
    const networkStatus = networkTestResult.success;
    if (!networkStatus) {
      recommendations.push('请检查网络连接');
    }

    // 3. 测试API连接
    console.log(`[FixedAIRecognitionService] 测试API连接...`);
    let apiConnection = false;
    try {
      const testUrl = `${APIConfig.getBaseURL()}/health`;
      const testResult = await NetworkManager.testNetworkConnection(testUrl, 5000);
      apiConnection = testResult.success;
      if (!apiConnection) {
        recommendations.push(`API连接失败: ${testResult.error}`);
      }
    } catch (error) {
      const errorObj = error as Error;
      recommendations.push(`API连接异常: ${errorObj.message}`);
    }

    const overallStatus = permissionsStatus && networkStatus && apiConnection;

    console.log(`[FixedAIRecognitionService] 服务测试完成: ${overallStatus ? '通过' : '失败'}`);

    return {
      networkStatus,
      permissionsStatus,
      apiConnection,
      overallStatus,
      recommendations
    };
  }

  /**
   * 获取服务状态报告
   * @param context 应用上下文
   * @returns 状态报告
   */
  async getServiceStatusReport(context: common.UIAbilityContext): Promise<ServiceStatusReport> {
    const timestamp = new Date().toISOString();

    // 权限报告
    const permissions = await PermissionManager.generatePermissionReport(context);

    // 网络报告
    const networkStatus = await NetworkManager.getNetworkStatus();
    const networkQuality = await NetworkManager.getNetworkQuality();
    const networkRecommendations = await NetworkManager.getNetworkRecommendations();

    const network: ServiceNetworkReport = {
      status: networkStatus,
      quality: networkQuality,
      recommendations: networkRecommendations
    };

    // 综合建议
    const recommendations: string[] = [];

    if (permissions.summary.grantedRequired < permissions.summary.totalRequired) {
      recommendations.push('存在未授权的必要权限，可能影响识别功能');
    }

    if (!networkStatus.isConnected) {
      recommendations.push('网络连接不可用，请检查网络设置');
    } else if (networkQuality.quality === 'poor') {
      recommendations.push('网络质量较差，建议切换到更好的网络环境');
    }

    if (recommendations.length === 0) {
      recommendations.push('服务状态良好，可以正常使用识别功能');
    }

    return {
      timestamp,
      permissions,
      network,
      recommendations
    };
  }

  /**
   * 延迟函数
   * @param ms 延迟时间（毫秒）
   */
  private static delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}