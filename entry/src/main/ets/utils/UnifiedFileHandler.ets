import fs from '@ohos.file.fs';
import image from '@ohos.multimedia.image';
import common from '@ohos.app.ability.common';
import picker from '@ohos.file.picker';
import { BusinessError } from '@ohos.base';

/**
 * 统一文件处理器
 * 解决OpenHarmony文件系统复杂性问题，统一处理各种URI格式
 */
export class UnifiedFileHandler {

  /**
   * 支持的URI格式类型
   */
  static readonly URI_TYPES = {
    FILE: 'file://',
    INTERNAL: 'internal://',
    EXTERNAL: 'external://',
    MEDIA: 'media/',
    DATASHARE: 'datashare://',
    CONTENT: 'content://'
  } as const;

  /**
   * 支持的图片格式
   */
  static readonly SUPPORTED_FORMATS = ['.jpg', '.jpeg', '.png', '.webp', '.bmp', '.gif'] as const;

  /**
   * 最大文件大小（10MB）
   */
  static readonly MAX_FILE_SIZE = 10 * 1024 * 1024;

  /**
   * 读取文件为ArrayBuffer
   * @param filePath 文件路径或URI
   * @param context 应用上下文（可选，用于媒体文件处理）
   * @returns ArrayBuffer
   */
  static async readFileAsArrayBuffer(filePath: string, context?: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      console.log(`[UnifiedFileHandler] 开始读取文件: ${filePath}`);

      // 1. 预处理和验证URI
      const normalizedPath = this.normalizeUri(filePath);
      console.log(`[UnifiedFileHandler] 标准化路径: ${normalizedPath}`);

      // 2. 验证文件格式
      if (!this.isValidImageFormat(normalizedPath)) {
        throw new Error(`不支持的图片格式: ${normalizedPath}`);
      }

      // 3. 根据URI类型选择处理策略
      const uriType = this.getUriType(normalizedPath);
      console.log(`[UnifiedFileHandler] URI类型: ${uriType}`);

      switch (uriType) {
        case 'media':
          return await this.handleMediaUri(normalizedPath, context);
        case 'datashare':
          return await this.handleDatashareUri(normalizedPath, context);
        case 'file':
        case 'internal':
        case 'external':
          return await this.handleFileUri(normalizedPath);
        default:
          return await this.handleDefaultUri(normalizedPath, context);
      }

    } catch (error) {
      console.error(`[UnifiedFileHandler] 文件读取失败: ${filePath}`, error);
      throw this.createDetailedError(error, filePath);
    }
  }

  /**
   * 标准化URI路径
   * @param uri 原始URI
   * @returns 标准化后的路径
   */
  private static normalizeUri(uri: string): string {
    if (!uri || typeof uri !== 'string') {
      throw new Error('无效的文件路径或URI');
    }

    // 移除前后空格
    uri = uri.trim();

    // 如果已经是标准格式，直接返回
    if (uri.startsWith(this.URI_TYPES.FILE) ||
        uri.startsWith(this.URI_TYPES.INTERNAL) ||
        uri.startsWith(this.URI_TYPES.EXTERNAL) ||
        uri.startsWith(this.URI_TYPES.MEDIA) ||
        uri.startsWith(this.URI_TYPES.DATASHARE) ||
        uri.startsWith(this.URI_TYPES.CONTENT)) {
      return uri;
    }

    // 如果是相对路径，尝试转换为file://格式
    if (!uri.includes('://')) {
      // 假设是绝对文件路径
      if (uri.startsWith('/')) {
        return `${this.URI_TYPES.FILE}${uri}`;
      }
      // 假设是媒体文件相对路径
      if (uri.includes('Photo/') || uri.includes('Camera/') || uri.includes('Pictures/')) {
        return `${this.URI_TYPES.MEDIA}${uri}`;
      }
    }

    return uri;
  }

  /**
   * 获取URI类型
   * @param uri 标准化的URI
   * @returns URI类型
   */
  private static getUriType(uri: string): string {
    if (uri.startsWith(this.URI_TYPES.MEDIA)) return 'media';
    if (uri.startsWith(this.URI_TYPES.DATASHARE)) return 'datashare';
    if (uri.startsWith(this.URI_TYPES.FILE)) return 'file';
    if (uri.startsWith(this.URI_TYPES.INTERNAL)) return 'internal';
    if (uri.startsWith(this.URI_TYPES.EXTERNAL)) return 'external';
    if (uri.startsWith(this.URI_TYPES.CONTENT)) return 'content';
    return 'unknown';
  }

  /**
   * 处理media:// URI
   * @param uri media:// URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  private static async handleMediaUri(uri: string, context?: common.UIAbilityContext): Promise<ArrayBuffer> {
    if (!context) {
      throw new Error('处理media:// URI需要应用上下文');
    }

    try {
      // 使用PhotoAccessHelper读取媒体文件
      const photoAccessHelper = picker.PhotoAccessHelper;
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;

      // 从URI获取文件
      const photoSelectResult = await photoAccessHelper.select(context, photoSelectOptions);
      if (photoSelectResult.photoUris.length === 0) {
        throw new Error('未选择任何图片');
      }

      const photoUri = photoSelectResult.photoUris[0];
      console.log(`[UnifiedFileHandler] 获取到图片URI: ${photoUri}`);

      // 使用文件系统读取
      return await this.readWithFileSystem(photoUri);

    } catch (error) {
      console.warn(`[UnifiedFileHandler] PhotoAccessHelper失败，尝试直接读取: ${error.message}`);
      // 回退到直接读取
      return await this.readWithFileSystem(uri);
    }
  }

  /**
   * 处理datashare:// URI
   * @param uri datashare:// URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  private static async handleDatashareUri(uri: string, context?: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      // 对于datashare://，尝试使用ContentResolver
      console.log(`[UnifiedFileHandler] 处理datashare URI: ${uri}`);

      // 暂时使用回退方案，实际应该使用ContentResolver
      return await this.fallbackToCommonPaths(uri);

    } catch (error) {
      throw new Error(`datashare:// URI处理失败: ${error.message}`);
    }
  }

  /**
   * 处理file:// URI
   * @param uri file:// URI
   * @returns ArrayBuffer
   */
  private static async handleFileUri(uri: string): Promise<ArrayBuffer> {
    const filePath = uri.substring(this.URI_TYPES.FILE.length);
    return await this.readWithFileSystem(filePath);
  }

  /**
   * 处理internal:// URI
   * @param uri internal:// URI
   * @returns ArrayBuffer
   */
  private static async handleInternalUri(uri: string): Promise<ArrayBuffer> {
    const filePath = uri.replace(this.URI_TYPES.INTERNAL, '/data/storage/el2/base/');
    return await this.readWithFileSystem(filePath);
  }

  /**
   * 处理external:// URI
   * @param uri external:// URI
   * @returns ArrayBuffer
   */
  private static async handleExternalUri(uri: string): Promise<ArrayBuffer> {
    const filePath = uri.replace(this.URI_TYPES.EXTERNAL, '/storage/');
    return await this.readWithFileSystem(filePath);
  }

  /**
   * 处理默认URI（未知类型）
   * @param uri 未知类型的URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  private static async handleDefaultUri(uri: string, context?: common.UIAbilityContext): Promise<ArrayBuffer> {
    // 尝试多种回退方案
    try {
      // 1. 尝试直接读取
      return await this.readWithFileSystem(uri);
    } catch (error1) {
      console.warn(`[UnifiedFileHandler] 直接读取失败，尝试回退路径: ${error1.message}`);

      // 2. 尝试常见路径转换
      try {
        return await this.fallbackToCommonPaths(uri);
      } catch (error2) {
        console.warn(`[UnifiedFileHandler] 回退路径失败，尝试媒体读取: ${error2.message}`);

        // 3. 如果有context，尝试使用媒体读取
        if (context) {
          try {
            return await this.handleMediaUri(uri, context);
          } catch (error3) {
            console.warn(`[UnifiedFileHandler] 媒体读取也失败: ${error3.message}`);
          }
        }

        throw new Error(`所有读取方案都失败: ${uri}`);
      }
    }
  }

  /**
   * 使用文件系统API读取文件
   * @param filePath 文件路径
   * @returns ArrayBuffer
   */
  private static async readWithFileSystem(filePath: string): Promise<ArrayBuffer> {
    try {
      console.log(`[UnifiedFileHandler] 使用文件系统读取: ${filePath}`);

      // 验证文件是否存在
      try {
        const stat = fs.statSync(filePath);
        console.log(`[UnifiedFileHandler] 文件信息: 大小=${stat.size} bytes`);

        if (stat.size <= 0) {
          throw new Error(`文件大小为0或无效: ${filePath}`);
        }

        if (stat.size > this.MAX_FILE_SIZE) {
          throw new Error(`文件过大: ${stat.size} bytes, 最大允许: ${this.MAX_FILE_SIZE} bytes`);
        }
      } catch (statError) {
        throw new Error(`无法访问文件或文件不存在: ${filePath}`);
      }

      // 打开文件
      const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);

      try {
        // 创建缓冲区
        const buffer = new ArrayBuffer(stat.size);

        // 读取文件
        const readLen = fs.readSync(file.fd, buffer);
        console.log(`[UnifiedFileHandler] 文件读取成功: ${readLen} bytes`);

        if (readLen !== stat.size) {
          console.warn(`[UnifiedFileHandler] 读取字节数与文件大小不匹配: ${readLen}/${stat.size}`);
        }

        return buffer;
      } finally {
        // 确保文件被关闭
        fs.closeSync(file);
      }

    } catch (error) {
      throw new Error(`文件系统读取失败: ${error.message}`);
    }
  }

  /**
   * 回退到常见路径
   * @param originalUri 原始URI
   * @returns ArrayBuffer
   */
  private static async fallbackToCommonPaths(originalUri: string): Promise<ArrayBuffer> {
    console.log(`[UnifiedFileHandler] 尝试常见路径回退: ${originalUri}`);

    // 生成可能的文件路径
    const possiblePaths = this.generatePossiblePaths(originalUri);

    for (const path of possiblePaths) {
      try {
        console.log(`[UnifiedFileHandler] 尝试路径: ${path}`);
        return await this.readWithFileSystem(path);
      } catch (error) {
        console.log(`[UnifiedFileHandler] 路径失败: ${path} - ${error.message}`);
        continue;
      }
    }

    throw new Error(`所有回退路径都失败: ${originalUri}`);
  }

  /**
   * 生成可能的文件路径
   * @param uri 原始URI
   * @returns 可能的路径数组
   */
  private static generatePossiblePaths(uri: string): string[] {
    const paths: string[] = [];

    // 提取文件名部分
    const fileName = uri.includes('/') ? uri.substring(uri.lastIndexOf('/') + 1) : uri;
    const photoName = uri.includes('Photo/') ? uri.substring(uri.indexOf('Photo/') + 6) : fileName;

    // 常见存储路径
    const commonPaths = [
      `/storage/media/100/local/files/${uri}`,
      `/storage/media/100/local/files/Pictures/${photoName}`,
      `/storage/media/100/local/files/Camera/${photoName}`,
      `/storage/Users/currentUser/Pictures/${photoName}`,
      `/storage/Users/currentUser/Documents/${photoName}`,
      `/storage/emulated/0/Pictures/${photoName}`,
      `/storage/emulated/0/DCIM/${photoName}`,
      `/storage/emulated/0/Camera/${photoName}`,
      `/data/storage/el2/base/haps/entry/files/${photoName}`,
      `/data/storage/el2/base/haps/entry/cache/${photoName}`,
      uri, // 原始路径
      fileName // 仅文件名
    ];

    return commonPaths;
  }

  /**
   * 验证图片格式
   * @param filePath 文件路径
   * @returns 是否为有效格式
   */
  private static isValidImageFormat(filePath: string): boolean {
    const extension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
    return this.SUPPORTED_FORMATS.includes(extension as any);
  }

  /**
   * 创建详细的错误信息
   * @param error 原始错误
   * @param filePath 文件路径
   * @returns 详细错误
   */
  private static createDetailedError(error: any, filePath: string): Error {
    const errorMessage = error?.message || error || '未知错误';
    const uriType = this.getUriType(filePath);

    let detailedMessage = `文件读取失败: ${errorMessage}`;
    detailedMessage += `\n文件路径: ${filePath}`;
    detailedMessage += `\nURI类型: ${uriType}`;

    // 根据错误类型提供解决建议
    if (errorMessage.includes('permission') || errorMessage.includes('权限')) {
      detailedMessage += `\n\n解决方案:\n1. 检查应用是否有读取权限\n2. 在系统设置中授予媒体访问权限\n3. 重新安装应用`;
    } else if (errorMessage.includes('not found') || errorMessage.includes('不存在')) {
      detailedMessage += `\n\n解决方案:\n1. 确认文件仍然存在\n2. 重新选择文件\n3. 检查文件路径是否正确`;
    } else if (errorMessage.includes('size') || errorMessage.includes('大小')) {
      detailedMessage += `\n\n解决方案:\n1. 选择小于10MB的图片\n2. 压缩图片后再上传`;
    } else if (uriType === 'media' || uriType === 'datashare') {
      detailedMessage += `\n\n解决方案:\n1. 重新选择图片\n2. 使用相机拍照\n3. 选择其他图片`;
    }

    return new Error(detailedMessage);
  }

  /**
   * 验证文件（外部调用）
   * @param filePath 文件路径
   * @param context 应用上下文
   * @returns 验证结果
   */
  static async validateFile(filePath: string, context?: common.UIAbilityContext): Promise<{
    isValid: boolean;
    error?: string;
    fileSize?: number;
    imageInfo?: { width: number; height: number };
  }> {
    try {
      // 1. 格式验证
      if (!this.isValidImageFormat(filePath)) {
        return {
          isValid: false,
          error: `不支持的图片格式。支持的格式: ${this.SUPPORTED_FORMATS.join(', ')}`
        };
      }

      // 2. 尝试读取获取文件信息
      const buffer = await this.readFileAsArrayBuffer(filePath, context);
      const fileSize = buffer.byteLength;

      // 3. 大小验证
      if (fileSize > this.MAX_FILE_SIZE) {
        return {
          isValid: false,
          error: `文件过大。当前大小: ${Math.round(fileSize / 1024 / 1024)}MB, 最大允许: ${Math.round(this.MAX_FILE_SIZE / 1024 / 1024)}MB`
        };
      }

      // 4. 图片验证（如果可能）
      try {
        // 这里可以添加图片格式验证逻辑
        // 暂时跳过，因为需要有效的文件路径
      } catch (error) {
        console.warn(`图片验证跳过: ${error.message}`);
      }

      return {
        isValid: true,
        fileSize,
        imageInfo: { width: 0, height: 0 } // 暂时返回默认值
      };

    } catch (error) {
      return {
        isValid: false,
        error: error.message
      };
    }
  }
}