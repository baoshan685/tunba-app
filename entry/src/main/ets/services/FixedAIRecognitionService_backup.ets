import { WorkingMediaReader } from '../utils/WorkingMediaReader';
import { PermissionManager } from '../utils/PermissionManager';
import { FixedHttpUtils, UploadProgressCallback, UploadProgressInfo } from '../utils/FixedHttpUtils';
import { NetworkManager } from '../utils/NetworkManager';
import { APIConfig } from './APIConfig';
import { AuthAPIService, createAuthAPIService } from './AuthAPIService';
import { StorageService } from './StorageService';
import common from '@ohos.app.ability.common';
import http from '@ohos.net.http';

/**
 * AI识别响应接口
 */
export interface AIRecognitionResponse {
  success: boolean;
  data: any;
  message?: string;
  processingTime?: number;
}

/**
 * 识别结果
 */
export interface RecognitionResult {
  success: boolean;
  data?: any;
  error?: string;
  networkInfo?: {
    type: string;
    quality: string;
    speed?: string;
  };
  fileInfo?: {
    size: number;
    format: string;
    uploadTime: number;
  };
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
    if (!this.instance) {
      this.instance = new FixedAIRecognitionService();
    }
    return this.instance;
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

    let networkStatus: any;
    let networkQuality: any;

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
      const fileValidation = await WorkingMediaReader.validateMediaFile(imageUri, context);
      if (!fileValidation.isValid) {
        throw new Error(`图片验证失败: ${fileValidation.error}`);
      }

      console.log(`[FixedAIRecognitionService] 文件验证通过: ${fileValidation.fileSize} bytes`);

      // 4. 检查文件大小是否适合网络
      const sizeCheck = await NetworkManager.checkFileSizeForCurrentNetwork(fileValidation.fileSize!);
      if (!sizeCheck.allowed) {
        throw new Error(sizeCheck.recommendation || '文件过大，请压缩图片');
      }

      // 5. 准备API请求
      const { url, headers } = await this.prepareApiRequest(recognitionType);

      // 6. 创建进度回调包装器
      const wrappedProgressCallback = progressCallback ? {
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
      } : undefined;

      // 7. 执行智能重试的识别请求
      const result = await this.executeRecognitionWithRetry(
        url,
        imageUri,
        headers,
        recognitionType,
        context,
        wrappedProgressCallback
      );

      // 8. 处理识别结果
      const recognitionResult = await this.processRecognitionResult(result);

      // 9. 组装最终结果
      const totalTime = Date.now() - startTime;
      const finalResult: RecognitionResult = {
        success: true,
        data: recognitionResult,
        networkInfo: {
          type: networkStatus.type,
          quality: networkQuality.quality,
          speed: networkQuality.details.responseTime ? `${networkQuality.details.responseTime}ms` : undefined
        },
        fileInfo: {
          size: fileValidation.fileSize!,
          format: this.getFileFormat(imageUri),
          uploadTime: totalTime
        }
      };

      console.log(`[FixedAIRecognitionService] 识别成功完成，总耗时: ${totalTime}ms`);
      return finalResult;

    } catch (error) {
      console.error(`[FixedAIRecognitionService] 识别失败:`, error);

      const totalTime = Date.now() - startTime;
      return {
        success: false,
        error: error.message || '识别失败',
        networkInfo: {
          type: networkStatus?.type || 'unknown',
          quality: networkQuality?.quality || 'unknown'
        },
        fileInfo: {
          size: 0,
          format: this.getFileFormat(imageUri),
          uploadTime: totalTime
        }
      };
    }
  }

  /**
   * 准备API请求
   * @param recognitionType 识别类型
   * @returns URL和请求头
   */
  private async prepareApiRequest(recognitionType: string): Promise<{
    url: string;
    headers: Record<string, string>;
  }> {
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

    const url = `${APIConfig.getBaseURL()}${endpoint}`;
    console.log(`[FixedAIRecognitionService] API URL: ${url}`);

    // 获取认证头
    const authService = createAuthAPIService(new StorageService(getContext(this) as common.UIAbilityContext));
    const token = await authService.getToken();
    const headers = {
      'Authorization': `Bearer ${token}`,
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
  private async executeRecognitionWithRetry(
    url: string,
    imageUri: string,
    headers: Record<string, string>,
    recognitionType: string,
    context: common.UIAbilityContext,
    progressCallback?: UploadProgressCallback
  ): Promise<http.HttpResponse> {
    console.log(`[FixedAIRecognitionService] 开始识别请求`);

    // 使用修复的HTTP工具执行上传
    const response = await FixedHttpUtils.uploadFile(
      url,
      imageUri,
      'file',
      headers,
      progressCallback,
      context
    );

    return response;
  }

  /**
   * 处理识别结果
   * @param response HTTP响应
   * @returns 处理后的数据
   */
  private async processRecognitionResult(response: http.HttpResponse): Promise<any> {
    console.log(`[FixedAIRecognitionService] 处理识别结果: ${response.responseCode}`);

    if (response.responseCode >= 200 && response.responseCode < 300) {
      try {
        const result = FixedHttpUtils.safeParseJSON<AIRecognitionResponse>(response);

        if (result.success) {
          console.log(`[FixedAIRecognitionService] 识别成功: ${JSON.stringify(result.data)}`);
          return result.data;
        } else {
          throw new Error(result.message || 'AI识别失败');
        }
      } catch (parseError) {
        console.error(`[FixedAIRecognitionService] 结果解析失败:`, parseError);
        throw new Error(`识别结果解析失败: ${parseError.message}`);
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
  private getFileFormat(filePath: string): string {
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
  ): Promise<{
    results: RecognitionResult[];
    summary: {
      total: number;
      successful: number;
      failed: number;
      totalTime: number;
    };
  }> {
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
        results.push({
          success: false,
          error: error.message || '识别失败'
        });
        failed++;
      }

      // 添加延迟避免API限制
      if (i < imageUris.length - 1) {
        await this.delay(500);
      }
    }

    const totalTime = Date.now() - startTime;
    const summary = {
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
  async testRecognitionService(context: common.UIAbilityContext): Promise<{
    networkStatus: boolean;
    permissionsStatus: boolean;
    apiConnection: boolean;
    overallStatus: boolean;
    recommendations: string[];
  }> {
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
      recommendations.push(`API连接异常: ${error.message}`);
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
  async getServiceStatusReport(context: common.UIAbilityContext): Promise<{
    timestamp: string;
    permissions: any;
    network: any;
    recommendations: string[];
  }> {
    const timestamp = new Date().toISOString();

    // 权限报告
    const permissions = await PermissionManager.generatePermissionReport(context);

    // 网络报告
    const networkStatus = await NetworkManager.getNetworkStatus();
    const networkQuality = await NetworkManager.getNetworkQuality();
    const network = {
      status: networkStatus,
      quality: networkQuality,
      recommendations: await NetworkManager.getNetworkRecommendations()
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
  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}