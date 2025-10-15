/**
 * 媒体文件读取服务
 * 统一的媒体文件读取入口
 */

import { OpenHarmonyMediaReader } from '../utils/OpenHarmonyMediaReader';
import { FileUtils } from '../utils/FileUtils';
import { ErrorHandler } from '../utils/ErrorHandler';
import common from '@ohos.app.ability.common';

/**
 * 媒体文件读取结果
 */
export interface MediaReadResult {
  success: boolean;
  data?: ArrayBuffer;
  error?: string;
  userMessage?: string;
}

/**
 * 文件验证结果
 */
export interface FileValidationResult {
  isValid: boolean;
  error?: string;
  userMessage?: string;
}

/**
 * 统一的媒体文件读取服务
 */
export class MediaService {

  /**
   * 读取媒体文件（统一入口）
   * @param uri 文件URI
   * @param context 应用上下文
   * @returns 读取结果
   */
  static async readFile(uri: string, context?: common.UIAbilityContext): Promise<MediaReadResult> {
    try {
      console.log(`[MediaService] 开始读取媒体文件: ${uri}`);

      // 1. 验证输入参数
      if (!uri || uri.trim() === '') {
        const errorInfo = ErrorHandler.logError('URI不能为空', 'MediaService', 'readFile');
        const result: MediaReadResult = {
          success: false,
          error: errorInfo.message,
          userMessage: errorInfo.userMessage
        };
        return result;
      }

      // 2. 判断是否为OpenHarmony媒体URI
      if (uri.startsWith('file://media/') || uri.startsWith('media/')) {
        if (!context) {
          const errorInfo = ErrorHandler.logError('读取媒体文件需要应用上下文', 'MediaService', 'readFile');
          const result: MediaReadResult = {
            success: false,
            error: errorInfo.message,
            userMessage: errorInfo.userMessage
          };
          return result;
        }

        try {
          const buffer = await OpenHarmonyMediaReader.readMediaFile(uri, context);
          console.log(`[MediaService] OpenHarmony媒体文件读取成功: ${buffer.byteLength} bytes`);
          const result: MediaReadResult = {
            success: true,
            data: buffer
          };
          return result;
        } catch (error) {
          const errorInfo = ErrorHandler.logError(error, 'MediaService', 'OpenHarmonyMediaReader');
          const result: MediaReadResult = {
            success: false,
            error: errorInfo.message,
            userMessage: errorInfo.userMessage
          };
          return result;
        }
      }

      // 3. 使用FileUtils处理其他类型的文件
      try {
        const buffer = await FileUtils.readFileAsArrayBuffer(uri, context);
        console.log(`[MediaService] 文件读取成功: ${buffer.byteLength} bytes`);
        const result: MediaReadResult = {
          success: true,
          data: buffer
        };
        return result;
      } catch (error) {
        const errorInfo = ErrorHandler.logError(error, 'MediaService', 'FileUtils');
        const result: MediaReadResult = {
          success: false,
          error: errorInfo.message,
          userMessage: errorInfo.userMessage
        };
        return result;
      }

    } catch (error) {
      const errorInfo = ErrorHandler.logError(error, 'MediaService', 'readFile');
      const result: MediaReadResult = {
        success: false,
        error: errorInfo.message,
        userMessage: errorInfo.userMessage
      };
      return result;
    }
  }

  /**
   * 验证媒体文件
   * @param uri 文件URI
   * @param context 应用上下文
   * @returns 验证结果
   */
  static async validateFile(uri: string, context?: common.UIAbilityContext): Promise<FileValidationResult> {
    try {
      if (!uri || uri.trim() === '') {
        const result: FileValidationResult = {
          isValid: false,
          error: 'URI不能为空',
          userMessage: '文件路径不能为空'
        };
        return result;
      }

      // 对于OpenHarmony媒体URI，使用专门的验证
      if (uri.startsWith('file://media/') || uri.startsWith('media/')) {
        if (!context) {
          const result: FileValidationResult = {
            isValid: false,
            error: '缺少应用上下文',
            userMessage: '无法验证文件，请重试'
          };
          return result;
        }

        const validation = await OpenHarmonyMediaReader.validateMediaFile(uri, context);
        const result: FileValidationResult = {
          isValid: validation.isValid,
          error: validation.error,
          userMessage: validation.error || '文件验证失败'
        };
        return result;
      }

      // 对于其他文件，使用FileUtils验证
      const isValidType = await FileUtils.isValidImageType(uri);
      if (!isValidType) {
        const result: FileValidationResult = {
          isValid: false,
          error: '不支持的文件类型',
          userMessage: '不支持的图片格式，请选择JPEG、PNG、WebP等格式的图片'
        };
        return result;
      }

      // 检查文件大小
      const isTooLarge = FileUtils.isFileSizeExceeded(uri);
      if (isTooLarge) {
        const result: FileValidationResult = {
          isValid: false,
          error: '文件过大',
          userMessage: '图片文件过大，请选择小于10MB的图片'
        };
        return result;
      }

      const result: FileValidationResult = { isValid: true };
      return result;

    } catch (error) {
      const errorInfo = ErrorHandler.logError(error, 'MediaService', 'validateFile');
      const result: FileValidationResult = {
        isValid: false,
        error: errorInfo.message,
        userMessage: errorInfo.userMessage
      };
      return result;
    }
  }

  /**
   * 获取支持的文件格式
   * @returns 支持的格式列表
   */
  static getSupportedFormats(): string[] {
    return OpenHarmonyMediaReader.getSupportedFormats();
  }

  /**
   * 检查是否为支持的URI格式
   * @param uri 文件URI
   * @returns 是否支持
   */
  static isSupportedUri(uri: string): boolean {
    if (!uri || uri.trim() === '') {
      return false;
    }

    // 支持的URI格式
    const supportedPrefixes = [
      'file://',
      'media/',
      'datashare://',
      '/storage/',
      '/data/'
    ];

    return supportedPrefixes.some(prefix => uri.startsWith(prefix));
  }
}