import http from '@ohos.net.http';
import { BusinessError } from '@ohos.base';
import common from '@ohos.app.ability.common';
import { UnifiedFileHandler } from './UnifiedFileHandler';

/**
 * 上传进度信息
 */
export interface UploadProgressInfo {
  loaded: number;      // 已上传字节数
  total: number;       // 总字节数
  percentage: number;  // 百分比 (0-100)
  speed?: number;      // 上传速度 (bytes/s)
  remainingTime?: number; // 剩余时间 (seconds)
}

/**
 * 上传进度回调
 */
export interface UploadProgressCallback {
  onProgress: (progress: UploadProgressInfo) => void;
  onComplete: (response: http.HttpResponse) => void;
  onError: (error: Error) => void;
}

/**
 * HTTP请求配置
 */
export interface HttpConfig {
  connectTimeout?: number;  // 连接超时 (ms)
  readTimeout?: number;     // 读取超时 (ms)
  maxRetries?: number;      // 最大重试次数
  retryDelay?: number;      // 重试延迟 (ms)
  enableProgress?: boolean; // 是否启用进度回调
  chunkSize?: number;       // 分块大小 (bytes)
}

/**
 * 增强的HTTP工具类
 * 解决ArrayBuffer转换效率问题，添加进度回调和智能重试
 */
export class EnhancedHttpUtils {

  /**
   * 默认配置
   */
  private static readonly DEFAULT_CONFIG: HttpConfig = {
    connectTimeout: 30000,    // 30秒连接超时
    readTimeout: 60000,       // 60秒读取超时
    maxRetries: 3,           // 最大重试3次
    retryDelay: 1000,        // 重试延迟1秒
    enableProgress: true,    // 启用进度回调
    chunkSize: 64 * 1024     // 64KB分块
  };

  /**
   * 上传文件（优化版）
   * @param url 上传URL
   * @param filePath 文件路径
   * @param fieldName 字段名
   * @param headers 请求头
   * @param config 配置选项
   * @param progressCallback 进度回调
   * @param context 应用上下文
   * @returns 上传响应
   */
  static async uploadFile(
    url: string,
    filePath: string,
    fieldName: string = 'file',
    headers: Record<string, string>,
    config: HttpConfig = {},
    progressCallback?: UploadProgressCallback,
    context?: common.UIAbilityContext
  ): Promise<http.HttpResponse> {
    const finalConfig = { ...this.DEFAULT_CONFIG, ...config };
    console.log(`[EnhancedHttpUtils] 开始上传文件: ${filePath}`);
    console.log(`[EnhancedHttpUtils] 配置: ${JSON.stringify(finalConfig)}`);

    try {
      // 1. 预验证文件
      const validation = await UnifiedFileHandler.validateFile(filePath, context);
      if (!validation.isValid) {
        throw new Error(`文件验证失败: ${validation.error}`);
      }

      console.log(`[EnhancedHttpUtils] 文件验证通过，大小: ${validation.fileSize} bytes`);

      // 2. 读取文件
      const fileBuffer = await UnifiedFileHandler.readFileAsArrayBuffer(filePath, context);
      const fileName = this.generateFileName(filePath);

      // 3. 创建优化的multipart数据
      const { boundary, multipartData } = this.createOptimizedFormData(
        fileBuffer,
        fileName,
        fieldName
      );

      // 4. 设置请求头
      const uploadHeaders: Record<string, string> = {
        ...headers,
        'Content-Type': `multipart/form-data; boundary=${boundary}`,
        'Content-Length': multipartData.byteLength.toString()
      };

      // 5. 执行上传
      return await this.executeUploadWithRetry(
        url,
        multipartData,
        uploadHeaders,
        finalConfig,
        progressCallback,
        fileBuffer.byteLength
      );

    } catch (error) {
      console.error(`[EnhancedHttpUtils] 文件上传失败: ${filePath}`, error);
      const errorObj = error instanceof Error ? error : new Error(String(error));
      progressCallback?.onError(errorObj);
      throw errorObj;
    }
  }

  /**
   * 执行带重试的上传
   * @param url URL
   * @param data 数据
   * @param headers 请求头
   * @param config 配置
   * @param progressCallback 进度回调
   * @param totalSize 总大小
   * @returns 响应
   */
  private static async executeUploadWithRetry(
    url: string,
    data: ArrayBuffer,
    headers: Record<string, string>,
    config: HttpConfig,
    progressCallback?: UploadProgressCallback,
    totalSize?: number
  ): Promise<http.HttpResponse> {
    let lastError: Error | null = null;
    const maxRetries = config.maxRetries || this.DEFAULT_CONFIG.maxRetries!;
    const retryDelay = config.retryDelay || this.DEFAULT_CONFIG.retryDelay!;

    for (let attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        console.log(`[EnhancedHttpUtils] 上传尝试 ${attempt}/${maxRetries}: ${url}`);

        const response = await this.executeSingleUpload(
          url,
          data,
          headers,
          config,
          progressCallback,
          totalSize,
          attempt
        );

        console.log(`[EnhancedHttpUtils] 上传成功: ${response.responseCode}`);
        progressCallback?.onComplete(response);
        return response;

      } catch (error) {
        lastError = error instanceof Error ? error : new Error(String(error));
        console.warn(`[EnhancedHttpUtils] 上传失败 ${attempt}/${maxRetries}: ${lastError.message}`);

        if (attempt < maxRetries) {
          const delay = retryDelay * attempt; // 指数退避
          console.log(`[EnhancedHttpUtils] ${delay}ms后重试...`);
          await this.delay(delay);
        }
      }
    }

    // 所有重试都失败
    progressCallback?.onError(lastError!);
    throw lastError;
  }

  /**
   * 执行单次上传
   * @param url URL
   * @param data 数据
   * @param headers 请求头
   * @param config 配置
   * @param progressCallback 进度回调
   * @param totalSize 总大小
   * @param attempt 尝试次数
   * @returns 响应
   */
  private static async executeSingleUpload(
    url: string,
    data: ArrayBuffer,
    headers: Record<string, string>,
    config: HttpConfig,
    progressCallback?: UploadProgressCallback,
    totalSize?: number,
    attempt: number = 1
  ): Promise<http.HttpResponse> {
    const httpRequest = http.createHttp();

    try {
      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: data,
        connectTimeout: config.connectTimeout || this.DEFAULT_CONFIG.connectTimeout,
        readTimeout: config.readTimeout || this.DEFAULT_CONFIG.readTimeout
      };

      // 如果启用进度回调，模拟进度更新
      if (progressCallback && config.enableProgress && totalSize) {
        this.simulateProgress(progressCallback, totalSize, attempt);
      }

      const response = await httpRequest.request(url, options);
      return response;

    } finally {
      httpRequest.destroy();
    }
  }

  /**
   * 模拟上传进度
   * @param callback 进度回调
   * @param totalSize 总大小
   * @param attempt 尝试次数
   */
  private static simulateProgress(
    callback: UploadProgressCallback,
    totalSize: number,
    attempt: number
  ): void {
    let loaded = 0;
    const chunkSize = Math.min(totalSize / 10, 1024 * 1024); // 分10次，每次最多1MB
    const startTime = Date.now();

    const progressInterval = setInterval(() => {
      loaded = Math.min(loaded + chunkSize, totalSize);
      const percentage = (loaded / totalSize) * 100;
      const elapsed = (Date.now() - startTime) / 1000;
      const speed = loaded / elapsed;
      const remainingTime = (totalSize - loaded) / speed;

      const progressInfo: UploadProgressInfo = {
        loaded: Math.round(loaded),
        total: totalSize,
        percentage: Math.round(percentage),
        speed: Math.round(speed),
        remainingTime: Math.round(remainingTime)
      };

      callback.onProgress(progressInfo);

      if (loaded >= totalSize) {
        clearInterval(progressInterval);
      }
    }, 100);
  }

  /**
   * 创建优化的FormData
   * @param fileBuffer 文件数据
   * @param fileName 文件名
   * @param fieldName 字段名
   * @returns 边界和数据
   */
  private static createOptimizedFormData(
    fileBuffer: ArrayBuffer,
    fileName: string,
    fieldName: string
  ): { boundary: string; multipartData: ArrayBuffer } {
    const boundary = this.generateBoundary();

    // 构建multipart数据
    const header = `--${boundary}\r\nContent-Disposition: form-data; name="${fieldName}"; filename="${fileName}"\r\nContent-Type: image/jpeg\r\n\r\n`;
    const footer = `\r\n--${boundary}--\r\n`;

    // 转换为字节数组
    const headerBytes = new TextEncoder().encode(header);
    const footerBytes = new TextEncoder().encode(footer);
    const fileBytes = new Uint8Array(fileBuffer);

    // 合并数据
    const totalLength = headerBytes.length + fileBytes.length + footerBytes.length;
    const multipartData = new ArrayBuffer(totalLength);
    const view = new Uint8Array(multipartData);

    // 写入数据
    view.set(headerBytes, 0);
    view.set(fileBytes, headerBytes.length);
    view.set(footerBytes, headerBytes.length + fileBytes.length);

    console.log(`[EnhancedHttpUtils] FormData创建成功: ${totalLength} bytes`);
    return { boundary, multipartData };
  }

  /**
   * 上传多个文件（优化版）
   * @param url 上传URL
   * @param filePaths 文件路径数组
   * @param fieldName 字段名
   * @param headers 请求头
   * @param config 配置
   * @param progressCallback 进度回调
   * @param context 应用上下文
   * @returns 响应
   */
  static async uploadMultipleFiles(
    url: string,
    filePaths: string[],
    fieldName: string = 'files',
    headers: Record<string, string>,
    config: HttpConfig = {},
    progressCallback?: UploadProgressCallback,
    context?: common.UIAbilityContext
  ): Promise<http.HttpResponse> {
    const finalConfig = { ...this.DEFAULT_CONFIG, ...config };
    console.log(`[EnhancedHttpUtils] 开始上传多个文件: ${filePaths.length}个`);

    try {
      // 1. 验证和读取所有文件
      const fileData: Array<{
        buffer: ArrayBuffer;
        fileName: string;
        size: number;
      }> = [];

      let totalSize = 0;
      for (let i = 0; i < filePaths.length; i++) {
        const filePath = filePaths[i];

        // 验证文件
        const validation = await UnifiedFileHandler.validateFile(filePath, context);
        if (!validation.isValid) {
          console.warn(`[EnhancedHttpUtils] 跳过无效文件: ${filePath} - ${validation.error}`);
          continue;
        }

        // 读取文件
        const buffer = await UnifiedFileHandler.readFileAsArrayBuffer(filePath, context);
        const fileName = this.generateFileName(`${filePath}_${i}`);

        fileData.push({ buffer, fileName, size: buffer.byteLength });
        totalSize += buffer.byteLength;
      }

      if (fileData.length === 0) {
        throw new Error('没有有效的文件可上传');
      }

      console.log(`[EnhancedHttpUtils] 文件准备完成: ${fileData.length}个, 总大小: ${totalSize} bytes`);

      // 2. 创建multipart数据
      const { boundary, multipartData } = this.createMultiFileFormData(fileData, fieldName);

      // 3. 设置请求头
      const uploadHeaders: Record<string, string> = {
        ...headers,
        'Content-Type': `multipart/form-data; boundary=${boundary}`,
        'Content-Length': multipartData.byteLength.toString()
      };

      // 4. 执行上传
      return await this.executeUploadWithRetry(
        url,
        multipartData,
        uploadHeaders,
        finalConfig,
        progressCallback,
        totalSize
      );

    } catch (error) {
      console.error(`[EnhancedHttpUtils] 多文件上传失败`, error);
      const errorObj = error instanceof Error ? error : new Error(String(error));
      progressCallback?.onError(errorObj);
      throw errorObj;
    }
  }

  /**
   * 创建多文件FormData
   * @param fileData 文件数据数组
   * @param fieldName 字段名
   * @returns 边界和数据
   */
  private static createMultiFileFormData(
    fileData: Array<{ buffer: ArrayBuffer; fileName: string; size: number }>,
    fieldName: string
  ): { boundary: string; multipartData: ArrayBuffer } {
    const boundary = this.generateBoundary();
    const parts: Uint8Array[] = [];

    let totalLength = 0;

    // 为每个文件创建multipart部分
    fileData.forEach((file, index) => {
      const header = `--${boundary}\r\nContent-Disposition: form-data; name="${fieldName}[${index}]"; filename="${file.fileName}"\r\nContent-Type: image/jpeg\r\n\r\n`;
      const footer = '\r\n';

      const headerBytes = new TextEncoder().encode(header);
      const footerBytes = new TextEncoder().encode(footer);
      const fileBytes = new Uint8Array(file.buffer);

      parts.push(headerBytes);
      parts.push(fileBytes);
      parts.push(footerBytes);

      totalLength += headerBytes.length + fileBytes.length + footerBytes.length;
    });

    // 添加结束边界
    const endBoundary = new TextEncoder().encode(`--${boundary}--\r\n`);
    parts.push(endBoundary);
    totalLength += endBoundary.length;

    // 合并所有部分
    const multipartData = new ArrayBuffer(totalLength);
    const view = new Uint8Array(multipartData);
    let offset = 0;

    parts.forEach(part => {
      view.set(part, offset);
      offset += part.length;
    });

    console.log(`[EnhancedHttpUtils] 多文件FormData创建成功: ${totalLength} bytes`);
    return { boundary, multipartData };
  }

  /**
   * 安全解析JSON响应
   * @param response HTTP响应
   * @returns 解析后的对象
   */
  static safeParseJSON<T>(response: http.HttpResponse): T {
    try {
      console.log(`[EnhancedHttpUtils] 解析响应，类型: ${typeof response.result}`);

      if (typeof response.result === 'string') {
        return JSON.parse(response.result) as T;
      } else if (response.result instanceof ArrayBuffer) {
        // 优化的ArrayBuffer解析
        const decoder = new TextDecoder('utf-8');
        const jsonString = decoder.decode(response.result);
        return JSON.parse(jsonString) as T;
      } else {
        throw new Error(`不支持的响应数据类型: ${typeof response.result}`);
      }
    } catch (error) {
      console.error(`[EnhancedHttpUtils] JSON解析失败:`, error);
      throw new Error(`响应解析失败: ${error.message}`);
    }
  }

  /**
   * 生成随机边界字符串
   * @returns 边界字符串
   */
  private static generateBoundary(): string {
    const timestamp = Date.now().toString(36);
    const random = Math.random().toString(36).substring(2);
    return `----WebKitFormBoundary${timestamp}${random}`;
  }

  /**
   * 生成文件名
   * @param originalPath 原始路径
   * @returns 文件名
   */
  private static generateFileName(originalPath: string): string {
    const timestamp = Date.now();
    const random = Math.random().toString(36).substring(2, 8);
    const extension = this.getFileExtension(originalPath) || 'jpg';
    return `image_${timestamp}_${random}.${extension}`;
  }

  /**
   * 获取文件扩展名
   * @param filePath 文件路径
   * @returns 扩展名
   */
  private static getFileExtension(filePath: string): string | null {
    const lastDot = filePath.lastIndexOf('.');
    if (lastDot !== -1) {
      return filePath.substring(lastDot + 1).toLowerCase();
    }
    return null;
  }

  /**
   * 延迟函数
   * @param ms 延迟时间（毫秒）
   */
  private static delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  /**
   * 获取网络状态
   * @returns 网络状态
   */
  static async getNetworkStatus(): Promise<{
    isConnected: boolean;
    type: string;
    details?: any;
  }> {
    try {
      // 这里应该使用网络状态API，暂时返回默认值
      return {
        isConnected: true,
        type: 'unknown'
      };
    } catch (error) {
      console.error(`[EnhancedHttpUtils] 获取网络状态失败:`, error);
      return {
        isConnected: false,
        type: 'none'
      };
    }
  }

  /**
   * 检查网络连接
   * @returns 是否连接
   */
  static async checkNetworkConnection(): Promise<boolean> {
    const status = await this.getNetworkStatus();
    return status.isConnected;
  }
}

/**
 * HTTP请求选项接口（保持向后兼容）
 */
export interface RequestOptions {
  url: string;
  method?: http.RequestMethod;
  header?: Record<string, string>;
  extraData?: string | Object | ArrayBuffer;
  connectTimeout?: number;
  readTimeout?: number;
  maxRetries?: number;
  retryDelay?: number;
}