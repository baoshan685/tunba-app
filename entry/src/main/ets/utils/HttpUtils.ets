import http from '@ohos.net.http';
import { BusinessError } from '@ohos.base';
import common from '@ohos.app.ability.common';
import { FileUtils, UploadProgressCallback } from './FileUtils';

/**
 * HTTP请求工具类
 * 提供增强的HTTP功能，包括文件上传等
 */
export class HttpUtils {

  /**
   * MIME类型映射表
   */
  private static readonly MIME_TYPES: Record<string, string> = {
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.png': 'image/png',
    '.gif': 'image/gif',
    '.webp': 'image/webp'
  };

  /**
   * 根据文件扩展名获取MIME类型
   * @param filePath 文件路径
   * @returns MIME类型
   */
  private static getMimeType(filePath: string): string {
    const extension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
    return HttpUtils.MIME_TYPES[extension] || 'image/jpeg';
  }

  /**
   * 上传文件
   * @param url 上传URL
   * @param filePath 文件路径
   * @param fieldName 字段名
   * @param headers 请求头
   * @param progressCallback 进度回调
   * @param context 应用上下文（可选，用于读取媒体文件）
   * @returns 上传响应
   */
  static async uploadFile(
    url: string,
    filePath: string,
    fieldName: string = 'file',
    headers: Record<string, string>,
    progressCallback?: UploadProgressCallback,
    context?: common.UIAbilityContext
  ): Promise<http.HttpResponse> {
    try {
      // 验证文件
      if (!(await FileUtils.isValidImageType(filePath))) {
        throw new Error('不支持的文件类型');
      }

      if (FileUtils.isFileSizeExceeded(filePath)) {
        throw new Error('文件大小超过限制');
      }

      // 读取文件
      const imageBuffer = await FileUtils.readFileAsArrayBuffer(filePath, context);
      const mimeType = HttpUtils.getMimeType(filePath);
      const extension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
      const fileName = FileUtils.generateUniqueFileName(`image${extension}`);

      // 创建multipart数据
      const boundary = HttpUtils.generateBoundary();
      const formData = HttpUtils.createFormData(imageBuffer, fileName, fieldName, boundary, mimeType);

      // 设置请求头
      const uploadHeaders: Record<string, string> = {};
      // 复制headers
      const headerKeys = Object.keys(headers);
      for (let i = 0; i < headerKeys.length; i++) {
        const key = headerKeys[i];
        uploadHeaders[key] = headers[key];
      }
      uploadHeaders['Content-Type'] = `multipart/form-data; boundary=${boundary}`;

      const httpRequest = http.createHttp();

      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.POST,
        header: uploadHeaders,
        extraData: formData,
        connectTimeout: 60000,
        readTimeout: 120000
      };

      progressCallback?.onProgress(100, 100);
      const response = await httpRequest.request(url, options);
      progressCallback?.onComplete();
      httpRequest.destroy();

      return response;

    } catch (error) {
      const errorObj = error instanceof Error ? error : new Error(String(error));
      progressCallback?.onError(errorObj);
      console.error('文件上传失败:', error);
      throw errorObj;
    }
  }

  /**
   * 上传多个文件
   * @param url 上传URL
   * @param filePaths 文件路径数组
   * @param fieldName 字段名
   * @param headers 请求头
   * @param progressCallback 进度回调
   * @param context 应用上下文（可选，用于读取媒体文件）
   * @returns 上传响应
   */
  static async uploadMultipleFiles(
    url: string,
    filePaths: string[],
    fieldName: string = 'files',
    headers: Record<string, string>,
    progressCallback?: UploadProgressCallback,
    context?: common.UIAbilityContext
  ): Promise<http.HttpResponse> {
    try {
      const boundary = HttpUtils.generateBoundary();
      let formData = '';

      // 处理每个文件
      for (let i = 0; i < filePaths.length; i++) {
        const filePath = filePaths[i];

        if (!(await FileUtils.isValidImageType(filePath))) {
          console.warn(`跳过不支持的文件: ${filePath}`);
          continue;
        }

        if (FileUtils.isFileSizeExceeded(filePath)) {
          console.warn(`跳过过大的文件: ${filePath}`);
          continue;
        }

        const imageBuffer = await FileUtils.readFileAsArrayBuffer(filePath, context);
        const mimeType = HttpUtils.getMimeType(filePath);
        const extension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
        const fileName = FileUtils.generateUniqueFileName(`image_${i}${extension}`);

        // 添加文件到FormData
        formData += `--${boundary}\r\n`;
        formData += `Content-Disposition: form-data; name="${fieldName}[${i}]"; filename="${fileName}"\r\n`;
        formData += `Content-Type: ${mimeType}\r\n\r\n`;

        // 注意：这里简化处理，实际应该使用二进制数据
        const uint8Array = new Uint8Array(imageBuffer);
        for (let j = 0; j < uint8Array.length; j++) {
          formData += String.fromCharCode(uint8Array[j]);
        }
        formData += '\r\n';
      }

      // 添加结束边界
      formData += `--${boundary}--\r\n`;

      // 设置请求头
      const uploadHeaders: Record<string, string> = {};
      // 复制headers
      const headerKeys = Object.keys(headers);
      for (let i = 0; i < headerKeys.length; i++) {
        const key = headerKeys[i];
        uploadHeaders[key] = headers[key];
      }
      uploadHeaders['Content-Type'] = `multipart/form-data; boundary=${boundary}`;

      const httpRequest = http.createHttp();

      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.POST,
        header: uploadHeaders,
        extraData: formData,
        connectTimeout: 60000,
        readTimeout: 120000
      };

      progressCallback?.onProgress(100, 100);
      const response = await httpRequest.request(url, options);
      progressCallback?.onComplete();
      httpRequest.destroy();

      return response;

    } catch (error) {
      const errorObj = error instanceof Error ? error : new Error(String(error));
      progressCallback?.onError(errorObj);
      console.error('多文件上传失败:', error);
      throw errorObj;
    }
  }

  /**
   * 带重试机制的请求
   * @param options 请求选项
   * @param maxRetries 最大重试次数
   * @param retryDelay 重试延迟（毫秒）
   * @returns 响应
   */
  static async requestWithRetry(
    options: RequestOptions,
    maxRetries: number = 3,
    retryDelay: number = 1000
  ): Promise<http.HttpResponse> {
    let lastError: Error | null = null;

    for (let attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        console.log(`HTTP请求尝试 ${attempt}/${maxRetries}: ${options.url}`);

        const httpRequest = http.createHttp();
        const requestOptions: http.HttpRequestOptions = {
          method: options.method || http.RequestMethod.GET,
          header: options.header || {} as Record<string, string>,
          extraData: options.extraData,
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
          console.warn(`请求失败，${retryDelay}ms后重试:`, lastError.message);
          await HttpUtils.delay(retryDelay * attempt);
        }
      }
    }

    throw lastError || new Error('请求失败');
  }

  /**
   * 安全地解析JSON响应
   * @param response HTTP响应
   * @returns 解析后的对象
   */
  static safeParseJSON<T>(response: http.HttpResponse): T {
    try {
      if (typeof response.result === 'string') {
        return JSON.parse(response.result) as T;
      } else if (response.result instanceof ArrayBuffer) {
        // 简化ArrayBuffer处理，转换为字符串
        const uint8Array = new Uint8Array(response.result);
        let jsonString = '';
        for (let i = 0; i < uint8Array.length; i++) {
          jsonString += String.fromCharCode(uint8Array[i]);
        }
        return JSON.parse(jsonString) as T;
      } else {
        throw new Error('不支持的响应数据类型');
      }
    } catch (error) {
      console.error('JSON解析失败:', error);
      const errorObj = error instanceof Error ? error : new Error(String(error));
      throw new Error(`响应解析失败: ${errorObj.message}`);
    }
  }

  /**
   * 生成随机边界字符串
   * @returns 边界字符串
   */
  static generateBoundary(): string {
    return '----WebKitFormBoundary' + Math.random().toString(36).substring(2);
  }

  /**
   * 将字符串转换为 Uint8Array
   * @param str 字符串
   * @returns Uint8Array
   */
  private static stringToUint8Array(str: string): Uint8Array {
    const arr: number[] = [];
    for (let i = 0; i < str.length; i++) {
      arr.push(str.charCodeAt(i) & 0xFF);
    }
    return new Uint8Array(arr);
  }

  /**
   * 合并多个 Uint8Array
   * @param arrays Uint8Array 数组
   * @returns 合并后的 ArrayBuffer
   */
  private static concatArrayBuffers(arrays: Uint8Array[]): ArrayBuffer {
    let totalLength = 0;
    for (const arr of arrays) {
      totalLength += arr.length;
    }
    const result = new Uint8Array(totalLength);
    let offset = 0;
    for (const arr of arrays) {
      result.set(arr, offset);
      offset += arr.length;
    }
    return result.buffer;
  }

  /**
   * 创建FormData（二进制安全版）
   * @param imageBuffer 图片数据
   * @param fileName 文件名
   * @param fieldName 字段名
   * @param boundary 边界
   * @param mimeType MIME类型
   * @returns ArrayBuffer 格式的 multipart form data
   */
  private static createFormData(
    imageBuffer: ArrayBuffer,
    fileName: string,
    fieldName: string,
    boundary: string,
    mimeType: string = 'image/jpeg'
  ): ArrayBuffer {
    // 构建 multipart 头部和尾部（纯文本部分）
    const header = `--${boundary}\r\nContent-Disposition: form-data; name="${fieldName}"; filename="${fileName}"\r\nContent-Type: ${mimeType}\r\n\r\n`;
    const footer = `\r\n--${boundary}--\r\n`;

    // 转换为 Uint8Array 并拼接，保证二进制数据完整性
    const headerBytes = HttpUtils.stringToUint8Array(header);
    const imageBytes = new Uint8Array(imageBuffer);
    const footerBytes = HttpUtils.stringToUint8Array(footer);

    return HttpUtils.concatArrayBuffers([headerBytes, imageBytes, footerBytes]);
  }

  /**
   * 延迟函数
   * @param ms 延迟时间（毫秒）
   */
  private static delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}

/**
 * HTTP请求选项接口
 */
export interface RequestOptions {
  url: string;
  method?: http.RequestMethod;
  header?: Record<string, string>;
  extraData?: string | Object | ArrayBuffer;
  connectTimeout?: number;
  readTimeout?: number;
}