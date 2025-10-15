import fs from '@ohos.file.fs';
import image from '@ohos.multimedia.image';
import photoAccessHelper from '@ohos.file.photoAccessHelper';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';
import { ErrorHandler, ErrorType } from './ErrorHandler';

/**
 * 媒体文件验证结果
 */
export interface MediaFileValidation {
  isValid: boolean;
  error?: string;
  fileSize?: number;
  mimeType?: string;
}

/**
 * 媒体文件信息
 */
export interface MediaFileInfo {
  size: number;
  mimeType?: string;
  displayName?: string;
  dateAdded?: number;
}

/**
 * 读取方法接口
 */
interface ReadingMethod {
  name: string;
  fn: () => Promise<ArrayBuffer>;
}

/**
 * OpenHarmony媒体文件读取器
 * 专门处理PhotoViewPicker返回的媒体URI
 *
 * 主要特点：
 * 1. 支持读取file://media/格式的URI
 * 2. 使用image.createImageSource作为主要读取方法
 * 3. 提供多重回退机制确保兼容性
 * 4. 完整的错误处理和日志记录
 */
export class OpenHarmonyMediaReader {

  /**
   * 读取媒体文件为ArrayBuffer
   * @param uri 媒体文件URI (例如: file://media/Photo/1/xxx.jpg)
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  static async readMediaFile(uri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    console.log(`[OpenHarmonyMediaReader] 开始读取媒体文件: ${uri}`);

    try {
      // 1. 验证输入参数
      if (!uri || uri.trim() === '') {
        throw new Error('URI为空');
      }

      if (!context) {
        throw new Error('应用上下文为空');
      }

      // 2. 标准化URI
      let normalizedUri = uri;
      if (uri.startsWith('file://')) {
        normalizedUri = uri.substring(7);
      }

      console.log(`[OpenHarmonyMediaReader] 标准化URI: ${normalizedUri}`);

      // 3. 尝试不同的读取方法
      return await OpenHarmonyMediaReader.tryMultipleReadingMethods(normalizedUri, context);

    } catch (error) {
      const errorInfo = ErrorHandler.logError(error, 'OpenHarmonyMediaReader', 'readMediaFile');
      throw new Error(errorInfo.userMessage);
    }
  }

  /**
   * 尝试多种读取方法
   * @param uri 标准化后的URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  private static async tryMultipleReadingMethods(
    uri: string,
    context: common.UIAbilityContext
  ): Promise<ArrayBuffer> {
    const method1: ReadingMethod = {
      name: 'ImageSource直接读取',
      fn: () => OpenHarmonyMediaReader.readViaImageSource(uri)
    };
    const method2: ReadingMethod = {
      name: '文件系统直接读取',
      fn: () => OpenHarmonyMediaReader.readViaFileSystem(uri)
    };

    // 暂时禁用PhotoAccessHelper方法，专注于其他方法
    const methods: ReadingMethod[] = [method1, method2];

    for (const method of methods) {
      try {
        console.log(`[OpenHarmonyMediaReader] 尝试${method.name}`);
        const result = await method.fn();
        console.log(`[OpenHarmonyMediaReader] ${method.name}成功: ${result.byteLength} bytes`);
        return result;
      } catch (error) {
        console.warn(`[OpenHarmonyMediaReader] ${method.name}失败:`, error);
        continue;
      }
    }

    throw new Error('所有读取方法都失败了');
  }

  /**
   * 通过ImageSource读取（主要方法）
   * @param uri 媒体URI（已标准化的URI）
   * @returns ArrayBuffer
   */
  private static async readViaImageSource(uri: string): Promise<ArrayBuffer> {
    let imageSource: image.ImageSource | null = null;
    let pixelMap: image.PixelMap | null = null;
    let imagePacker: image.ImagePacker | null = null;

    try {
      console.log(`[OpenHarmonyMediaReader] 通过ImageSource读取: ${uri}`);

      // 尝试多种URI格式，因为OpenHarmony的ImageSource对URI格式很敏感
      const uriFormats = [
        uri,                                    // 原始标准化URI
        `file://${uri}`,                       // 完整file:// URI
        `file:///media/${uri.replace('file://media/', '')}`, // 三斜杠格式
        uri.startsWith('/') ? uri : `/${uri}`, // 确保以斜杠开头
      ];

      let successfulImageSource = false;
      let imageInfo: image.ImageInfo | null = null;

      // 尝试不同的URI格式创建ImageSource
      for (const uriFormat of uriFormats) {
        try {
          console.log(`[OpenHarmonyMediaReader] 尝试URI格式: ${uriFormat}`);

          // 创建ImageSource
          imageSource = image.createImageSource(uriFormat);

          if (!imageSource) {
            console.log(`[OpenHarmonyMediaReader] ImageSource创建失败: ${uriFormat}`);
            continue;
          }

          // 尝试获取图片信息来验证ImageSource是否有效
          imageInfo = await imageSource.getImageInfo();
          console.log(`[OpenHarmonyMediaReader] 图片信息获取成功: ${imageInfo.size.width}x${imageInfo.size.height} (URI: ${uriFormat})`);

          successfulImageSource = true;
          break;

        } catch (formatError) {
          console.log(`[OpenHarmonyMediaReader] URI格式失败: ${uriFormat}`, formatError);

          // 释放失败的ImageSource
          if (imageSource) {
            try {
              await imageSource.release();
            } catch (releaseError) {
              console.warn(`[OpenHarmonyMediaReader] 释放ImageSource失败:`, releaseError);
            }
            imageSource = null;
          }
          continue;
        }
      }

      if (!successfulImageSource || !imageSource || !imageInfo) {
        throw new Error('所有URI格式都无法创建有效的ImageSource');
      }

      // 创建PixelMap
      pixelMap = await imageSource.createPixelMap();

      if (!pixelMap) {
        throw new Error('PixelMap创建失败');
      }

      // 创建ImagePacker
      imagePacker = image.createImagePacker();

      if (!imagePacker) {
        throw new Error('ImagePacker创建失败');
      }

      // 设置打包选项（JPEG格式，质量80%）
      const packOptions: image.PackingOption = {
        format: 'image/jpeg',
        quality: 80
      };

      // 打包为ArrayBuffer
      const buffer = await imagePacker.packing(pixelMap, packOptions);
      console.log(`[OpenHarmonyMediaReader] ImageSource读取成功: ${buffer.byteLength} bytes`);
      return buffer;

    } catch (error) {
      const errorInfo = ErrorHandler.logError(error, 'OpenHarmonyMediaReader', 'readViaImageSource');
      throw new Error(errorInfo.userMessage);
    } finally {
      // 确保资源释放
      try {
        if (pixelMap) {
          await pixelMap.release();
          console.log(`[OpenHarmonyMediaReader] PixelMap资源已释放`);
        }
        if (imageSource) {
          await imageSource.release();
          console.log(`[OpenHarmonyMediaReader] ImageSource资源已释放`);
        }
        if (imagePacker) {
          await imagePacker.release();
          console.log(`[OpenHarmonyMediaReader] ImagePacker资源已释放`);
        }
      } catch (releaseError) {
        console.error(`[OpenHarmonyMediaReader] 资源释放失败:`, releaseError);
      }
    }
  }

  
  /**
   * 通过文件系统读取（回退方法）
   * @param uri 文件URI
   * @returns ArrayBuffer
   */
  private static async readViaFileSystem(uri: string): Promise<ArrayBuffer> {
    try {
      console.log(`[OpenHarmonyMediaReader] 通过文件系统读取: ${uri}`);

      // 尝试常见的文件系统路径
      const possiblePaths = [
        uri,
        `/storage/emulated/0/${uri}`,
        `/storage/media/100/local/files/${uri}`,
        `/data/storage/el2/base/haps/entry/files/${uri}`
      ];

      for (const path of possiblePaths) {
        try {
          console.log(`[OpenHarmonyMediaReader] 尝试路径: ${path}`);

          // 检查文件是否存在
          const stat = fs.statSync(path);
          if (stat.size <= 0) {
            console.warn(`[OpenHarmonyMediaReader] 文件大小为0: ${path}`);
            continue;
          }

          // 读取文件
          const file = fs.openSync(path, fs.OpenMode.READ_ONLY);
          const buffer = new ArrayBuffer(stat.size);
          const readLen = fs.readSync(file.fd, buffer);
          fs.closeSync(file);

          if (readLen > 0) {
            console.log(`[OpenHarmonyMediaReader] 文件系统读取成功: ${path}, ${readLen} bytes`);
            return buffer;
          }

        } catch (error) {
          console.log(`[OpenHarmonyMediaReader] 路径失败: ${path}`);
          continue;
        }
      }

      throw new Error(`所有文件系统路径都无法访问: ${uri}`);

    } catch (error) {
      const errorInfo = ErrorHandler.logError(error, 'OpenHarmonyMediaReader', 'readViaFileSystem');
      throw new Error(errorInfo.userMessage);
    }
  }

  
  /**
   * 将PixelMap转换为RGBA格式的ArrayBuffer（回退方法）
   * @param pixelMap 像素图
   * @param imageInfo 图片信息
   * @returns ArrayBuffer
   */
  private static async pixelMapToRGBABuffer(
    pixelMap: image.PixelMap,
    imageInfo: image.ImageInfo
  ): Promise<ArrayBuffer> {
    try {
      console.log(`[OpenHarmonyMediaReader] 转换PixelMap为RGBA buffer`);

      const width = imageInfo.size.width;
      const height = imageInfo.size.height;

      // 计算缓冲区大小（RGBA格式，每像素4字节）
      const bufferSize = width * height * 4;
      const buffer = new ArrayBuffer(bufferSize);

      // 创建Uint8Array视图
      const uint8Array = new Uint8Array(buffer);

      // 读取像素数据
      await pixelMap.readPixelsToBuffer(uint8Array);

      console.log(`[OpenHarmonyMediaReader] RGBA转换成功: ${bufferSize} bytes`);
      return buffer;

    } catch (error) {
      console.error(`[OpenHarmonyMediaReader] RGBA转换失败:`, error);
      const errorMsg = error instanceof Error ? error.message : String(error);
      throw new Error(`RGBA转换失败: ${errorMsg}`);
    }
  }

  /**
   * 验证媒体文件
   * @param uri 媒体URI
   * @param context 应用上下文
   * @returns 验证结果
   */
  static async validateMediaFile(
    uri: string,
    context: common.UIAbilityContext
  ): Promise<MediaFileValidation> {
    try {
      console.log(`[OpenHarmonyMediaReader] 验证媒体文件: ${uri}`);

      // 尝试读取文件头部来验证
      const buffer = await OpenHarmonyMediaReader.readMediaFile(uri, context);
      const fileSize = buffer.byteLength;

      if (fileSize < 100) {
        return {
          isValid: false,
          error: `文件过小: ${fileSize} bytes，可能不是有效的图片文件`,
          fileSize
        };
      }

      // 检查文件大小限制（10MB）
      const maxSize = 10 * 1024 * 1024;
      if (fileSize > maxSize) {
        return {
          isValid: false,
          error: `文件过大: ${Math.round(fileSize / 1024 / 1024)}MB，最大支持10MB`,
          fileSize
        };
      }

      // 检查文件头部来验证图片格式
      const uint8Array = new Uint8Array(buffer);
      let mimeType = 'unknown';

      // JPEG格式检查 (FF D8 FF)
      if (uint8Array[0] === 0xFF && uint8Array[1] === 0xD8 && uint8Array[2] === 0xFF) {
        mimeType = 'image/jpeg';
      }
      // PNG格式检查 (89 50 4E 47)
      else if (uint8Array[0] === 0x89 && uint8Array[1] === 0x50 &&
               uint8Array[2] === 0x4E && uint8Array[3] === 0x47) {
        mimeType = 'image/png';
      }
      // WebP格式检查 (RIFF....WEBP)
      else if (uint8Array[0] === 0x52 && uint8Array[1] === 0x49 &&
               uint8Array[2] === 0x46 && uint8Array[3] === 0x46 &&
               uint8Array[8] === 0x57 && uint8Array[9] === 0x45 &&
               uint8Array[10] === 0x42 && uint8Array[11] === 0x50) {
        mimeType = 'image/webp';
      }
      // GIF格式检查 (GIF87a或GIF89a)
      else if (uint8Array[0] === 0x47 && uint8Array[1] === 0x49 &&
               uint8Array[2] === 0x46 && uint8Array[3] === 0x38 &&
               (uint8Array[4] === 0x37 || uint8Array[4] === 0x38) &&
               uint8Array[5] === 0x61) {
        mimeType = 'image/gif';
      }
      // BMP格式检查 (BM)
      else if (uint8Array[0] === 0x42 && uint8Array[1] === 0x4D) {
        mimeType = 'image/bmp';
      }

      // 检查是否为支持的格式
      if (mimeType === 'unknown') {
        return {
          isValid: false,
          error: '不支持的图片格式，支持的格式：JPEG、PNG、WebP、GIF、BMP',
          fileSize
        };
      }

      console.log(`[OpenHarmonyMediaReader] 验证成功: ${mimeType}, ${fileSize} bytes`);
      return {
        isValid: true,
        fileSize,
        mimeType
      };

    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : String(error);
      console.error(`[OpenHarmonyMediaReader] 验证失败:`, errorMsg);
      return {
        isValid: false,
        error: errorMsg
      };
    }
  }

  /**
   * 获取媒体文件信息
   * @param uri 媒体URI
   * @param context 应用上下文
   * @returns 文件信息
   */
  static async getMediaFileInfo(
    uri: string,
    context: common.UIAbilityContext
  ): Promise<MediaFileInfo> {
    try {
      console.log(`[OpenHarmonyMediaReader] 获取媒体文件信息: ${uri}`);

      // 标准化URI
      let normalizedUri = uri;
      if (uri.startsWith('file://')) {
        normalizedUri = uri.substring(7);
      }

      // 先尝试通过ImageSource获取基本信息
      try {
        // ImageSource需要完整的file:// URI
        const fullUri = normalizedUri.startsWith('file://') ? normalizedUri : `file://${normalizedUri}`;
        const imageSource = image.createImageSource(fullUri);
        const imageInfo = await imageSource.getImageInfo();
        await imageSource.release();

        const info: MediaFileInfo = {
          size: 0, // ImageSource无法提供文件大小
          displayName: OpenHarmonyMediaReader.extractFileName(uri),
          dateAdded: Date.now()
        };

        // 根据URI或文件名确定MIME类型
        const fileName = info.displayName?.toLowerCase() || uri.toLowerCase();
        if (fileName.includes('.jpg') || fileName.includes('.jpeg')) {
          info.mimeType = 'image/jpeg';
        } else if (fileName.includes('.png')) {
          info.mimeType = 'image/png';
        } else if (fileName.includes('.webp')) {
          info.mimeType = 'image/webp';
        } else if (fileName.includes('.gif')) {
          info.mimeType = 'image/gif';
        } else if (fileName.includes('.bmp')) {
          info.mimeType = 'image/bmp';
        }

        console.log(`[OpenHarmonyMediaReader] 文件信息获取成功:`, info);
        return info;

      } catch (imageError) {
        console.warn(`[OpenHarmonyMediaReader] ImageSource获取信息失败:`, imageError);
      }

      // 如果ImageSource失败，返回基本信息
      const info: MediaFileInfo = {
        size: 0,
        displayName: OpenHarmonyMediaReader.extractFileName(uri),
        dateAdded: Date.now()
      };

      console.log(`[OpenHarmonyMediaReader] 返回基本信息:`, info);
      return info;

    } catch (error) {
      console.error(`[OpenHarmonyMediaReader] 获取文件信息失败:`, error);
      const errorMsg = error instanceof Error ? error.message : String(error);
      throw new Error(`获取文件信息失败: ${errorMsg}`);
    }
  }

  /**
   * 从URI中提取文件名
   * @param uri 文件URI
   * @returns 文件名
   */
  private static extractFileName(uri: string): string {
    const lastSlashIndex = uri.lastIndexOf('/');
    if (lastSlashIndex !== -1) {
      return uri.substring(lastSlashIndex + 1);
    }
    return uri;
  }

  /**
   * 检查是否为支持的媒体URI格式
   * @param uri 文件URI
   * @returns 是否支持
   */
  static isSupportedMediaUri(uri: string): boolean {
    if (!uri || uri.trim() === '') {
      return false;
    }

    // 支持的URI格式
    const supportedPrefixes = [
      'file://media/',
      'media/',
      'datashare://'
    ];

    return supportedPrefixes.some(prefix => uri.startsWith(prefix));
  }

  /**
   * 获取支持的图片格式列表
   * @returns 支持的格式列表
   */
  static getSupportedFormats(): string[] {
    return [
      'image/jpeg',
      'image/jpg',
      'image/png',
      'image/webp',
      'image/gif',
      'image/bmp'
    ];
  }
}