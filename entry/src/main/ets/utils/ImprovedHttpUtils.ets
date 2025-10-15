import http from '@ohos.net.http';
import { BusinessError } from '@ohos.base';
import common from '@ohos.app.ability.common';
import { UploadProgressCallback } from './FileUtils';

const TAG = 'ImprovedHttpUtils';

/**
 * 改进的HTTP请求工具类
 * 解决原始实现中的数据格式问题
 */
export class ImprovedHttpUtils {

  /**
   * 改进的文件上传方法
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
    fieldName: string = 'image',
    headers: Record<string, string>,
    progressCallback?: UploadProgressCallback,
    context?: common.UIAbilityContext
  ): Promise<http.HttpResponse> {
    try {
      console.log(`${TAG}: 开始上传文件 - URL: ${url}, 文件: ${filePath}`);

      // 读取文件数据
      const imageBuffer = await this.readFileAsArrayBuffer(filePath, context);
      const fileName = this.generateFileName(filePath);

      if (imageBuffer.byteLength === 0) {
        throw new Error('文件数据为空，无法上传');
      }

      console.log(`${TAG}: 文件读取成功 - 大小: ${imageBuffer.byteLength} bytes, 文件名: ${fileName}`);

      // 创建multipart/form-data
      const boundary = this.generateBoundary();
      const multipartData = this.createMultipartData(imageBuffer, fileName, fieldName, boundary);

      // 设置请求头
      const uploadHeaders: Record<string, string> = {
        ...headers,
        'Content-Type': `multipart/form-data; boundary=${boundary}`,
        'Content-Length': multipartData.byteLength.toString()
      };

      console.log(`${TAG}: 开始HTTP请求 - Content-Type: ${uploadHeaders['Content-Type']}, Content-Length: ${uploadHeaders['Content-Length']}`);

      // 创建HTTP请求
      const httpRequest = http.createHttp();

      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.POST,
        header: uploadHeaders,
        extraData: multipartData,
        connectTimeout: 60000, // 60秒连接超时
        readTimeout: 120000,    // 120秒读取超时
        expectDataType: http.HttpDataType.STRING
      };

      progressCallback?.onProgress(0, 100);

      // 发送请求
      console.log(`${TAG}: 发送HTTP请求到: ${url}`);
      const response = await httpRequest.request(url, options);

      console.log(`${TAG}: HTTP请求完成 - 状态码: ${response.responseCode}, 响应大小: ${response.result?.toString()?.length || 0} bytes`);

      progressCallback?.onProgress(100, 100);
      progressCallback?.onComplete();

      httpRequest.destroy();
      return response;

    } catch (error) {
      const errorObj = error instanceof Error ? error : new Error(String(error));
      console.error(`${TAG}: 文件上传失败:`, error);
      progressCallback?.onError(errorObj);
      throw errorObj;
    }
  }

  /**
   * 改进的文件读取方法
   * @param filePath 文件路径
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  private static async readFileAsArrayBuffer(filePath: string, context?: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      // 尝试使用改进的媒体文件读取器
      const { ImprovedHarmonyMediaReader } = await import('./ImprovedHarmonyMediaReader');

      if (filePath.startsWith('media/') || filePath.startsWith('file://media/')) {
        if (!context) {
          throw new Error('访问媒体文件需要应用上下文');
        }
        return await ImprovedHarmonyMediaReader.readImageAsArrayBuffer(filePath, context);
      }

      // 对于普通文件路径，使用文件系统API
      const fs = await import('@ohos.file.fs');

      // 处理file://协议
      let actualPath = filePath;
      if (filePath.startsWith('file://')) {
        actualPath = filePath.substring(7);
      }

      const file = fs.openSync(actualPath, fs.OpenMode.READ_ONLY);
      const stat = fs.statSync(actualPath);
      const fileSize = stat.size;

      if (fileSize <= 0) {
        fs.closeSync(file);
        throw new Error(`文件大小为0或无效: ${actualPath}`);
      }

      const buffer = new ArrayBuffer(fileSize);
      const readLen = fs.readSync(file.fd, buffer);
      fs.closeSync(file);

      console.log(`${TAG}: 文件读取成功 - 路径: ${actualPath}, 大小: ${readLen} bytes`);
      return buffer;

    } catch (error) {
      console.error(`${TAG}: 读取文件失败: ${filePath}`, error);
      throw new Error(`读取文件失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 创建multipart/form-data - 改进版本
   * @param imageBuffer 图片数据
   * @param fileName 文件名
   * @param fieldName 字段名
   * @param boundary 边界字符串
   * @returns ArrayBuffer
   */
  private static createMultipartData(
    imageBuffer: ArrayBuffer,
    fileName: string,
    fieldName: string,
    boundary: string
  ): ArrayBuffer {
    // 构建multipart/form-data结构
    const boundaryStr = `--${boundary}`;
    const headerPart = `${boundaryStr}\r\nContent-Disposition: form-data; name="${fieldName}"; filename="${fileName}"\r\nContent-Type: image/jpeg\r\n\r\n`;
    const footerPart = `\r\n${boundaryStr}--\r\n`;

    // 转换为字节数组
    const headerBytes = new TextEncoder().encode(headerPart);
    const footerBytes = new TextEncoder().encode(footerPart);
    const imageBytes = new Uint8Array(imageBuffer);

    // 计算总大小
    const totalSize = headerBytes.length + imageBytes.length + footerBytes.length;

    // 创建合并的ArrayBuffer
    const resultBuffer = new ArrayBuffer(totalSize);
    const resultView = new Uint8Array(resultBuffer);

    // 复制各部分数据
    resultView.set(headerBytes, 0);
    resultView.set(imageBytes, headerBytes.length);
    resultView.set(footerBytes, headerBytes.length + imageBytes.length);

    console.log(`${TAG}: multipart数据创建成功 - 总大小: ${totalSize} bytes (头: ${headerBytes.length}, 图片: ${imageBytes.length}, 尾: ${footerBytes.length})`);

    return resultBuffer;
  }

  /**
   * 生成文件名
   * @param filePath 文件路径
   * @returns 文件名
   */
  private static generateFileName(filePath: string): string {
    // 提取文件名
    let fileName = filePath.substring(filePath.lastIndexOf('/') + 1);

    // 如果没有扩展名，添加.jpg
    if (!fileName.includes('.')) {
      fileName += '.jpg';
    }

    // 生成唯一文件名
    const timestamp = Date.now();
    const random = Math.random().toString(36).substring(2);
    const extension = fileName.substring(fileName.lastIndexOf('.'));

    return `${timestamp}_${random}${extension}`;
  }

  /**
   * 生成边界字符串
   * @returns 边界字符串
   */
  private static generateBoundary(): string {
    const timestamp = Date.now();
    const random = Math.random().toString(36).substring(2);
    return `----WebKitFormBoundary${timestamp}${random}`;
  }

  /**
   * 带重试机制的请求 - 改进版本
   * @param options 请求选项
   * @param maxRetries 最大重试次数
   * @param retryDelay 重试延迟（毫秒）
   * @returns 响应
   */
  static async requestWithRetry(
    options: {
      url: string;
      method?: http.RequestMethod;
      header?: Record<string, string>;
      extraData?: string | Object | ArrayBuffer;
      connectTimeout?: number;
      readTimeout?: number;
    },
    maxRetries: number = 3,
    retryDelay: number = 1000
  ): Promise<http.HttpResponse> {
    let lastError: Error | null = null;

    for (let attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        console.log(`${TAG}: HTTP请求尝试 ${attempt}/${maxRetries}: ${options.url}`);

        const httpRequest = http.createHttp();
        const requestOptions: http.HttpRequestOptions = {
          method: options.method || http.RequestMethod.GET,
          header: options.header || {},
          extraData: options.extraData,
          connectTimeout: options.connectTimeout || 30000,
          readTimeout: options.readTimeout || 30000,
          expectDataType: http.HttpDataType.STRING
        };

        const response = await httpRequest.request(options.url, requestOptions);
        httpRequest.destroy();

        console.log(`${TAG}: HTTP请求成功 - 状态码: ${response.responseCode}`);
        return response;

      } catch (error) {
        lastError = error instanceof Error ? error : new Error(String(error));
        console.warn(`${TAG}: 请求失败，${retryDelay}ms后重试:`, lastError.message);

        if (attempt < maxRetries) {
          await this.delay(retryDelay * attempt);
        }
      }
    }

    throw lastError || new Error('请求失败');
  }

  /**
   * 安全解析JSON响应
   * @param response HTTP响应
   * @returns 解析后的对象
   */
  static safeParseJSON<T>(response: http.HttpResponse): T {
    try {
      if (typeof response.result === 'string') {
        const result = response.result as string;
        console.log(`${TAG}: 解析字符串响应 - 长度: ${result.length}`);
        return JSON.parse(result) as T;
      } else if (response.result instanceof ArrayBuffer) {
        const uint8Array = new Uint8Array(response.result);
        const jsonString = new TextDecoder().decode(uint8Array);
        console.log(`${TAG}: 解析ArrayBuffer响应 - 长度: ${uint8Array.length}`);
        return JSON.parse(jsonString) as T;
      } else {
        throw new Error(`不支持的响应数据类型: ${typeof response.result}`);
      }
    } catch (error) {
      console.error(`${TAG}: JSON解析失败:`, error);
      const errorObj = error instanceof Error ? error : new Error(String(error));
      throw new Error(`响应解析失败: ${errorObj.message}`);
    }
  }

  /**
   * 延迟函数
   * @param ms 延迟时间（毫秒）
   */
  private static delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  /**
   * 验证网络连接
   * @returns 网络状态
   */
  static async checkNetworkStatus(): Promise<boolean> {
    try {
      const network = await import('@ohos.net.connection');
      const netConnection = network.createNetConnection();

      return new Promise((resolve) => {
        netConnection.register((error, data) => {
          if (error) {
            console.error(`${TAG}: 网络状态检查失败:`, error);
            resolve(false);
          } else {
            const isConnected = data?.netId !== 0 && data?.netId !== undefined;
            console.log(`${TAG}: 网络状态: ${isConnected ? '已连接' : '未连接'}`);
            resolve(isConnected);
          }
        });

        // 设置超时
        setTimeout(() => {
          resolve(false);
        }, 5000);
      });
    } catch (error) {
      console.error(`${TAG}: 检查网络状态失败:`, error);
      return false;
    }
  }
}

/**
 * HTTP请求选项接口
 */
export interface ImprovedRequestOptions {
  url: string;
  method?: http.RequestMethod;
  header?: Record<string, string>;
  extraData?: string | Object | ArrayBuffer;
  connectTimeout?: number;
  readTimeout?: number;
}