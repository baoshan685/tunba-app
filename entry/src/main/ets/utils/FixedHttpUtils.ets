import http from '@ohos.net.http';
import { BusinessError } from '@ohos.base';
import common from '@ohos.app.ability.common';
import { MediaService } from '../services/MediaService';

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
 * 文件数据结构
 */
export interface FileData {
  buffer: ArrayBuffer;
  fileName: string;
}

/**
 * HTTP请求选项
 */
export interface HttpRequestOptions {
  url: string;
  method?: http.RequestMethod;
  headers?: Record<string, string>;
  data?: string | Object | ArrayBuffer;
  connectTimeout?: number;
  readTimeout?: number;
}

/**
 * FormData创建结果
 */
export interface FormDataResult {
  boundary: string;
  multipartData: ArrayBuffer;
}

/**
 * 多文件FormData结果
 */
export interface MultiFileFormDataResult {
  multipartData: ArrayBuffer;
}

/**
 * 修复的HTTP工具类
 * 解决HTTP请求格式和数据传输问题
 */
export class FixedHttpUtils {

  /**
   * 上传文件（修复版）
   * @param url 上传URL
   * @param filePath 文件路径
   * @param fieldName 字段名
   * @param headers 请求头
   * @param progressCallback 进度回调
   * @param context 应用上下文
   * @returns 上传响应
   */
  static async uploadFile(
    url: string,
    filePath: string,
    fieldName: string,
    headers: Record<string, string>,
    context: common.UIAbilityContext,
    progressCallback?: UploadProgressCallback
  ): Promise<http.HttpResponse> {
    try {
      console.log(`[FixedHttpUtils] 开始上传文件: ${filePath}`);

      // 1. 验证文件
      const validation = await MediaService.validateFile(filePath, context);
      if (!validation.isValid) {
        throw new Error(validation.userMessage || '文件验证失败');
      }

      console.log(`[FixedHttpUtils] 文件验证通过`);

      // 2. 读取文件
      const readResult = await MediaService.readFile(filePath, context);
      if (!readResult.success || !readResult.data) {
        throw new Error(readResult.userMessage || '文件读取失败');
      }

      const imageBuffer = readResult.data;
      const fileName = FixedHttpUtils.generateFileName(filePath);

      console.log(`[FixedHttpUtils] 文件读取成功: ${imageBuffer.byteLength} bytes`);

      // 3. 创建优化的multipart数据
      const formDataResult = FixedHttpUtils.createOptimizedFormData(
        imageBuffer,
        fileName,
        fieldName
      );

      // 4. 设置请求头
      const uploadHeaders: Record<string, string> = FixedHttpUtils.mergeHeaders(headers, {
        'Content-Type': `multipart/form-data; boundary=${formDataResult.boundary}`,
        'Content-Length': formDataResult.multipartData.byteLength.toString()
      });

      console.log(`[FixedHttpUtils] 准备发送HTTP请求: ${formDataResult.multipartData.byteLength} bytes`);

      // 5. 执行上传
      const response = await FixedHttpUtils.executeHttpRequest(
        url,
        formDataResult.multipartData,
        uploadHeaders,
        progressCallback,
        imageBuffer.byteLength
      );

      console.log(`[FixedHttpUtils] 上传完成: ${response.responseCode}`);
      return response;

    } catch (error) {
      console.error(`[FixedHttpUtils] 文件上传失败:`, error);
      const errorObj = error instanceof Error ? error : new Error(String(error));
      progressCallback?.onError(errorObj);
      throw errorObj;
    }
  }

  /**
   * 合并请求头
   * @param original 原始请求头
   * @param additional 额外请求头
   * @returns 合并后的请求头
   */
  private static mergeHeaders(
    original: Record<string, string>,
    additional: Record<string, string>
  ): Record<string, string> {
    const merged: Record<string, string> = {};

    // 复制原始请求头 - 使用Object.keys替代for...in
    const originalKeys: string[] = Object.keys(original);
    for (let i = 0; i < originalKeys.length; i++) {
      const key = originalKeys[i];
      merged[key] = original[key];
    }

    // 添加额外请求头 - 使用Object.keys替代for...in
    const additionalKeys: string[] = Object.keys(additional);
    for (let i = 0; i < additionalKeys.length; i++) {
      const key = additionalKeys[i];
      merged[key] = additional[key];
    }

    return merged;
  }

  /**
   * 执行HTTP请求
   * @param url URL
   * @param data 数据
   * @param headers 请求头
   * @param progressCallback 进度回调
   * @param totalSize 总大小
   * @returns 响应
   */
  private static async executeHttpRequest(
    url: string,
    data: ArrayBuffer,
    headers: Record<string, string>,
    progressCallback?: UploadProgressCallback,
    totalSize?: number
  ): Promise<http.HttpResponse> {
    const httpRequest = http.createHttp();

    try {
      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: data,
        connectTimeout: 30000,  // 30秒连接超时
        readTimeout: 60000      // 60秒读取超时
      };

      // 模拟进度更新
      if (progressCallback && totalSize) {
        FixedHttpUtils.simulateProgress(progressCallback, totalSize);
      }

      const response = await httpRequest.request(url, options);
      return response;

    } finally {
      httpRequest.destroy();
    }
  }

  /**
   * 模拟进度更新
   * @param callback 进度回调
   * @param totalSize 总大小
   */
  private static simulateProgress(
    callback: UploadProgressCallback,
    totalSize: number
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
  ): FormDataResult {
    const boundary = FixedHttpUtils.generateBoundary();

    // 构建multipart数据
    const header = `--${boundary}\r\nContent-Disposition: form-data; name="${fieldName}"; filename="${fileName}"\r\nContent-Type: image/jpeg\r\n\r\n`;
    const footer = `\r\n--${boundary}--\r\n`;

    // 转换为字节数组
    const headerBytes = FixedHttpUtils.stringToUint8Array(header);
    const footerBytes = FixedHttpUtils.stringToUint8Array(footer);
    const fileBytes = new Uint8Array(fileBuffer);

    // 合并数据
    const totalLength = headerBytes.length + fileBytes.length + footerBytes.length;
    const multipartData = new ArrayBuffer(totalLength);
    const view = new Uint8Array(multipartData);

    // 写入数据
    view.set(headerBytes, 0);
    view.set(fileBytes, headerBytes.length);
    view.set(footerBytes, headerBytes.length + fileBytes.length);

    console.log(`[FixedHttpUtils] FormData创建成功: ${totalLength} bytes`);
    return { boundary, multipartData };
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
    const extension = FixedHttpUtils.getFileExtension(originalPath) || 'jpg';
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
   * 安全解析JSON响应
   * @param response HTTP响应
   * @returns 解析后的对象
   */
  static safeParseJSON<T>(response: http.HttpResponse): T {
    try {
      console.log(`[FixedHttpUtils] 解析响应，类型: ${typeof response.result}`);

      if (typeof response.result === 'string') {
        return JSON.parse(response.result) as T;
      } else if (response.result instanceof ArrayBuffer) {
        // 使用兼容的ArrayBuffer解码
        const jsonString = FixedHttpUtils.arrayBufferToString(response.result);
        return JSON.parse(jsonString) as T;
      } else {
        throw new Error(`不支持的响应数据类型: ${typeof response.result}`);
      }
    } catch (error) {
      console.error(`[FixedHttpUtils] JSON解析失败:`, error);
      const errorMsg = error instanceof Error ? error.message : String(error);
      throw new Error(`响应解析失败: ${errorMsg}`);
    }
  }

  /**
   * 上传多个文件（修复版）
   * @param url 上传URL
   * @param filePaths 文件路径数组
   * @param fieldName 字段名
   * @param headers 请求头
   * @param progressCallback 进度回调
   * @param context 应用上下文
   * @returns 上传响应
   */
  static async uploadMultipleFiles(
    url: string,
    filePaths: string[],
    fieldName: string,
    headers: Record<string, string>,
    context: common.UIAbilityContext,
    progressCallback?: UploadProgressCallback
  ): Promise<http.HttpResponse> {
    try {
      console.log(`[FixedHttpUtils] 开始上传多个文件: ${filePaths.length}个`);

      const boundary = FixedHttpUtils.generateBoundary();
      const allFileData: FileData[] = [];
      let totalSize = 0;

      // 验证和读取所有文件
      for (let i = 0; i < filePaths.length; i++) {
        const filePath = filePaths[i];

        // 验证文件
        const validation = await MediaService.validateFile(filePath, context);
        if (!validation.isValid) {
          console.warn(`[FixedHttpUtils] 跳过无效文件: ${filePath} - ${validation.error}`);
          continue;
        }

        // 读取文件
        const readResult = await MediaService.readFile(filePath, context);
        if (!readResult.success || !readResult.data) {
          console.warn(`[FixedHttpUtils] 跳过读取失败的文件: ${filePath} - ${readResult.userMessage}`);
          continue;
        }

        const buffer = readResult.data;
        const fileName = FixedHttpUtils.generateFileName(`${filePath}_${i}`);

        allFileData.push({ buffer, fileName });
        totalSize += buffer.byteLength;
      }

      if (allFileData.length === 0) {
        throw new Error('没有有效的文件可上传');
      }

      console.log(`[FixedHttpUtils] 文件准备完成: ${allFileData.length}个, 总大小: ${totalSize} bytes`);

      // 创建multipart数据
      const formDataResult = FixedHttpUtils.createMultiFileFormData(allFileData, fieldName, boundary);

      // 设置请求头
      const uploadHeaders: Record<string, string> = FixedHttpUtils.mergeHeaders(headers, {
        'Content-Type': `multipart/form-data; boundary=${boundary}`,
        'Content-Length': formDataResult.multipartData.byteLength.toString()
      });

      console.log(`[FixedHttpUtils] 准备发送多文件HTTP请求: ${formDataResult.multipartData.byteLength} bytes`);

      // 执行上传
      const response = await FixedHttpUtils.executeHttpRequest(
        url,
        formDataResult.multipartData,
        uploadHeaders,
        progressCallback,
        totalSize
      );

      console.log(`[FixedHttpUtils] 多文件上传完成: ${response.responseCode}`);
      return response;

    } catch (error) {
      console.error(`[FixedHttpUtils] 多文件上传失败:`, error);
      const errorObj = error instanceof Error ? error : new Error(String(error));
      progressCallback?.onError(errorObj);
      throw errorObj;
    }
  }

  /**
   * 创建多文件FormData
   * @param fileData 文件数据数组
   * @param fieldName 字段名
   * @param boundary 边界
   * @returns FormData数据
   */
  private static createMultiFileFormData(
    fileData: FileData[],
    fieldName: string,
    boundary: string
  ): MultiFileFormDataResult {
    const parts: Uint8Array[] = [];
    let totalLength = 0;

    // 为每个文件创建multipart部分
    fileData.forEach((file, index) => {
      const header = `--${boundary}\r\nContent-Disposition: form-data; name="${fieldName}[${index}]"; filename="${file.fileName}"\r\nContent-Type: image/jpeg\r\n\r\n`;
      const footer = '\r\n';

      const headerBytes = FixedHttpUtils.stringToUint8Array(header);
      const footerBytes = FixedHttpUtils.stringToUint8Array(footer);
      const fileBytes = new Uint8Array(file.buffer);

      parts.push(headerBytes);
      parts.push(fileBytes);
      parts.push(footerBytes);

      totalLength += headerBytes.length + fileBytes.length + footerBytes.length;
    });

    // 添加结束边界
    const endBoundary = FixedHttpUtils.stringToUint8Array(`--${boundary}--\r\n`);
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

    console.log(`[FixedHttpUtils] 多文件FormData创建成功: ${totalLength} bytes`);
    return { multipartData };
  }

  /**
   * 带重试机制的请求
   * @param options 请求选项
   * @param maxRetries 最大重试次数
   * @param retryDelay 重试延迟（毫秒）
   * @returns 响应
   */
  static async requestWithRetry(
    options: HttpRequestOptions,
    maxRetries: number = 3,
    retryDelay: number = 1000
  ): Promise<http.HttpResponse> {
    let lastError: Error | null = null;

    for (let attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        console.log(`[FixedHttpUtils] HTTP请求尝试 ${attempt}/${maxRetries}: ${options.url}`);

        const httpRequest = http.createHttp();

        // 准备请求头
        const defaultHeaders: Record<string, string> = {};
        const requestHeaders = options.headers || defaultHeaders;

        // 准备请求数据
        let requestData: string | Object | ArrayBuffer = '';
        if (options.data) {
          requestData = options.data;
        }

        const requestOptions: http.HttpRequestOptions = {
          method: options.method || http.RequestMethod.GET,
          header: requestHeaders,
          extraData: requestData,
          connectTimeout: options.connectTimeout || 30000,
          readTimeout: options.readTimeout || 30000
        };

        const response = await httpRequest.request(options.url, requestOptions);
        httpRequest.destroy();

        if (response.responseCode >= 200 && response.responseCode < 300) {
          return response;
        }

        if (response.responseCode >= 400 && response.responseCode < 500) {
          throw new Error(`HTTP ${response.responseCode}: ${response.result}`);
        }

        throw new Error(`HTTP ${response.responseCode}: ${response.result}`);

      } catch (error) {
        lastError = error instanceof Error ? error : new Error(String(error));

        if (attempt < maxRetries) {
          console.warn(`[FixedHttpUtils] 请求失败，${retryDelay}ms后重试:`, lastError.message);
          await FixedHttpUtils.delay(retryDelay * attempt);
        }
      }
    }

    throw lastError || new Error('请求失败');
  }

  /**
   * 延迟函数
   * @param ms 延迟时间（毫秒）
   */
  private static delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  /**
   * 字符串转Uint8Array（兼容OpenHarmony）
   * @param str 字符串
   * @returns Uint8Array
   */
  private static stringToUint8Array(str: string): Uint8Array {
    const result = new Uint8Array(str.length);
    for (let i = 0; i < str.length; i++) {
      result[i] = str.charCodeAt(i);
    }
    return result;
  }

  /**
   * ArrayBuffer转字符串（兼容OpenHarmony）
   * @param buffer ArrayBuffer
   * @returns 字符串
   */
  private static arrayBufferToString(buffer: ArrayBuffer): string {
    const uint8Array = new Uint8Array(buffer);
    let result = '';
    for (let i = 0; i < uint8Array.length; i++) {
      result += String.fromCharCode(uint8Array[i]);
    }
    return result;
  }
}