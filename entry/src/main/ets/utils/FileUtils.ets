import fs from '@ohos.file.fs';
import image from '@ohos.multimedia.image';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';
import { APIConfig } from '../services/APIConfig';
import { SimpleMediaFileReader } from './SimpleMediaFileReader';
import { MediaFileReader } from './MediaFileReader';
import { HarmonyMediaReader } from './HarmonyMediaReader';
import { OpenHarmonyMediaReader } from './OpenHarmonyMediaReader';
import { SimplePhotoReader } from './SimplePhotoReader';

/**
 * 图片信息接口
 */
export interface ImageInfo {
  width: number;
  height: number;
  size: number;
}

/**
 * 文件处理工具类
 * 提供图片文件读取、验证等功能
 */
export class FileUtils {

  /**
   * 读取图片文件为ArrayBuffer
   * @param filePath 文件路径
   * @param context 应用上下文（可选，用于读取媒体文件）
   * @returns ArrayBuffer
   */
  static async readFileAsArrayBuffer(filePath: string, context?: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      console.log(`尝试读取文件: ${filePath}`);

      // 优先使用 SimplePhotoReader 处理 OpenHarmony 媒体文件
      if ((filePath.startsWith('file://media/') || filePath.startsWith('media/')) && context) {
        console.log(`使用 SimplePhotoReader 读取 OpenHarmony 媒体文件: ${filePath}`);
        try {
          return await SimplePhotoReader.readPhoto(filePath, context);
        } catch (simpleError) {
          console.warn(`SimplePhotoReader 失败，回退到 OpenHarmonyMediaReader: ${(simpleError as Error).message || simpleError}`);

          // 回退到 OpenHarmonyMediaReader
          try {
            // 验证URI格式
            const isValidUri = OpenHarmonyMediaReader.isSupportedMediaUri(filePath);
            if (!isValidUri) {
              throw new Error(`无效的媒体URI格式: ${filePath}`);
            }

            return await OpenHarmonyMediaReader.readMediaFile(filePath, context);
          } catch (harmonyError) {
            console.warn(`OpenHarmonyMediaReader失败，回退到HarmonyMediaReader: ${(harmonyError as Error).message || harmonyError}`);
            try {
              return await HarmonyMediaReader.readImageAsArrayBuffer(filePath, context);
            } catch (harmonyMediaError) {
              console.warn(`HarmonyMediaReader也失败，回退到MediaFileReader: ${(harmonyMediaError as Error).message || harmonyMediaError}`);
              // 回退到MediaFileReader
              try {
                return await MediaFileReader.readMediaFile(filePath, context);
              } catch (mediaError) {
                console.warn(`MediaFileReader也失败，回退到SimpleMediaFileReader: ${(mediaError as Error).message || mediaError}`);
                // 回退到SimpleMediaFileReader
                try {
                  return await SimpleMediaFileReader.readMediaFile(filePath);
                } catch (simpleError) {
                  console.warn(`SimpleMediaFileReader也失败，回退到文件系统读取: ${(simpleError as Error).message || simpleError}`);
                  return await FileUtils.fallbackToFileSystem(filePath);
                }
              }
            }
          }
        }
      }

      // 检查是否为媒体文件
      if (MediaFileReader.isMediaFile(filePath)) {
        console.log(`使用MediaFileReader读取媒体文件: ${filePath}`);

        // 如果有context且是OpenHarmony媒体文件格式，优先使用MediaFileReader
        if (context && (filePath.startsWith('file://media/') || filePath.startsWith('media/'))) {
          try {
            console.log(`使用PhotoAccessHelper读取OpenHarmony媒体文件: ${filePath}`);
            return await MediaFileReader.readMediaFile(filePath, context);
          } catch (mediaError) {
            console.warn(`MediaFileReader失败，回退到SimpleMediaFileReader: ${(mediaError as Error).message || mediaError}`);

            // 回退到SimpleMediaFileReader
            try {
              return await SimpleMediaFileReader.readMediaFile(filePath);
            } catch (simpleError) {
              console.warn(`SimpleMediaFileReader也失败，回退到文件系统读取: ${(simpleError as Error).message || simpleError}`);
              return await FileUtils.fallbackToFileSystem(filePath);
            }
          }
        } else {
          // 没有context或其他格式，使用原有的SimpleMediaFileReader逻辑
          try {
            return await SimpleMediaFileReader.readMediaFile(filePath);
          } catch (mediaError) {
            console.warn(`SimpleMediaFileReader失败，回退到文件系统读取: ${(mediaError as Error).message || mediaError}`);
            return await FileUtils.fallbackToFileSystem(filePath);
          }
        }
      }

      // 对于datashare://协议，需要特殊处理
      if (filePath.startsWith('datashare://')) {
        try {
          console.log(`尝试使用SimpleMediaFileReader处理datashare://协议: ${filePath}`);
          return await SimpleMediaFileReader.readMediaFile(filePath);
        } catch (error) {
          throw new Error(`datashare:// 协议需要使用ContentResolver等高级API: ${filePath}`);
        }
      }

      // 常规文件路径处理
      return await FileUtils.readWithFileSystem(filePath);

    } catch (error) {
      console.error(`读取文件失败: ${filePath}`, error);

      // 提供更详细的错误信息和解决方案
      let errorMessage = `文件读取失败: ${error.message || error}`;

      if (filePath.startsWith('media/') || filePath.startsWith('datashare://')) {
        errorMessage += `\n\n可能的解决方案:\n1. 检查应用是否有读取媒体库的权限 (ohos.permission.READ_IMAGEVIDEO)\n2. 确认图片文件仍然存在\n3. 尝试重新选择图片\n4. 重新安装应用以获取权限\n5. 在系统设置中手动授予媒体访问权限`;
      }

      throw new Error(errorMessage);
    }
  }

  /**
   * 回退到文件系统读取
   * @param filePath 文件路径
   * @returns ArrayBuffer
   */
  private static async fallbackToFileSystem(filePath: string): Promise<ArrayBuffer> {
    console.log(`回退到文件系统读取: ${filePath}`);

    // 常见的OpenHarmony媒体库路径格式
    const possiblePaths = [
      // 标准媒体库路径
      `/storage/media/100/local/files/${filePath}`,
      `/storage/media/100/local/files/Pictures/${filePath.replace('media/Photo/', '')}`,
      `/storage/media/100/local/files/Camera/${filePath.replace('media/Photo/', '')}`,
      // 用户数据路径
      `/storage/Users/currentUser/${filePath}`,
      `/storage/Users/currentUser/Documents/${filePath.replace('media/Photo/', '')}`,
      `/storage/Users/currentUser/Pictures/${filePath.replace('media/Photo/', '')}`,
      // 应用私有路径
      `/data/storage/el2/base/haps/entry/files/${filePath}`,
      `/data/storage/el2/base/haps/entry/cache/${filePath.replace('media/Photo/', '')}`,
      // 外部存储路径
      `/storage/emulated/0/${filePath}`,
      `/storage/emulated/0/Pictures/${filePath.replace('media/Photo/', '')}`,
      `/storage/emulated/0/DCIM/${filePath.replace('media/Photo/', '')}`,
      `/storage/emulated/0/Camera/${filePath.replace('media/Photo/', '')}`,
      `/storage/emulated/0/Android/data/com.example.tunba/files/Pictures/${filePath.replace('media/Photo/', '')}`,
      // 直接使用原始路径
      filePath
    ];

    for (const path of possiblePaths) {
      try {
        console.log(`尝试路径: ${path}`);
        const buffer = await FileUtils.readWithFileSystem(path);
        console.log(`文件读取成功: ${path}, 大小: ${buffer.byteLength} bytes`);
        return buffer;
      } catch (e) {
        console.log(`路径 ${path} 读取失败: ${e.message || e}`);
        continue;
      }
    }

    throw new Error(`所有可能的文件路径都无法访问: ${filePath}`);
  }

  /**
   * 使用文件系统API读取文件
   * @param filePath 文件路径
   * @returns ArrayBuffer
   */
  private static async readWithFileSystem(filePath: string): Promise<ArrayBuffer> {
    try {
      const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
      const stat = fs.statSync(filePath);
      const fileSize = stat.size;

      if (fileSize <= 0) {
        fs.closeSync(file);
        throw new Error(`文件大小为0或无效: ${filePath}`);
      }

      const buffer = new ArrayBuffer(fileSize);
      const readLen = fs.readSync(file.fd, buffer);
      fs.closeSync(file);

      console.log(`文件读取成功: ${filePath}, 大小: ${readLen} bytes`);
      return buffer;

    } catch (error) {
      throw new Error(`文件系统读取失败: ${error.message || error}`);
    }
  }

  /**
   * 验证文件类型
   * @param filePath 文件路径
   * @returns 是否为支持的图片类型
   */
  static async isValidImageType(filePath: string): Promise<boolean> {
    try {
      console.log(`验证图片类型: ${filePath}`);
      
      // 首先通过文件扩展名进行快速验证
      const supportedExtensions = ['.jpg', '.jpeg', '.png', '.webp', '.gif'];
      const fileExtension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
      console.log(`文件扩展名: ${fileExtension}`);
      
      if (!supportedExtensions.includes(fileExtension)) {
        console.log(`不支持的文件扩展名: ${fileExtension}`);
        return false;
      }

      // 对于特殊协议的URI，跳过文件系统验证
      if (filePath.startsWith('datashare://') || filePath.startsWith('media/') || filePath.startsWith('file://media/')) {
        console.log('特殊URI格式，跳过文件系统验证，仅基于扩展名判断');
        return true;
      }

      // 尝试通过文件系统验证
      try {
        const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
        const imageSource = image.createImageSource(file.fd);
        const imageInfo = await imageSource.getImageInfo();
        fs.closeSync(file);
        
        console.log(`图片验证成功: ${imageInfo.size.width}x${imageInfo.size.height}`);
        return true;
        
      } catch (fileError) {
        console.warn(`文件系统验证失败，但扩展名有效: ${fileError.message}`);
        // 如果文件系统验证失败但扩展名有效，仍然认为是有效图片
        // 这种情况可能发生在某些特殊的URI格式中
        return true;
      }

    } catch (error) {
      console.error(`验证图片类型失败: ${filePath}`, error);
      return false;
    }
  }

  /**
   * 获取文件大小
   * @param filePath 文件路径
   * @returns 文件大小（字节）
   */
  static getFileSize(filePath: string): number {
    try {
      const stat = fs.statSync(filePath);
      return stat.size;
    } catch (error) {
      console.error(`获取文件大小失败: ${filePath}`, error);
      return 0;
    }
  }

  /**
   * 检查文件大小是否超过限制
   * @param filePath 文件路径
   * @param maxSize 最大大小（字节）
   * @returns 是否超过限制
   */
  static isFileSizeExceeded(filePath: string, maxSize: number = 10 * 1024 * 1024): boolean {
    // 对于特殊URI格式，跳过文件大小验证
    if (filePath.startsWith('datashare://') || filePath.startsWith('media/') || filePath.startsWith('file://media/')) {
      console.log('特殊URI格式，跳过文件大小验证');
      return false;
    }
    
    const fileSize = FileUtils.getFileSize(filePath);
    if (fileSize === 0) {
      // 如果无法获取文件大小，假设文件大小合理
      console.warn(`无法获取文件大小，跳过大小验证: ${filePath}`);
      return false;
    }
    
    return fileSize > maxSize;
  }

  /**
   * 从URI中提取文件路径
   * @param uri 文件URI
   * @returns 文件路径
   */
  static extractFilePathFromUri(uri: string): string {
    console.log(`提取文件路径: ${uri}`);

    if (uri.startsWith('file://media/')) {
      // HarmonyOS 媒体库 URI，保持完整 URI
      // image.createImageSource() 和 fs.open() 需要完整的 file://media/... 格式
      console.log(`file://media/ 媒体库URI，保持原始URI: ${uri}`);
      return uri;
    } else if (uri.startsWith('file://')) {
      const path = uri.substring(7);
      console.log(`file:// 协议，提取路径: ${path}`);
      return path;
    } else if (uri.startsWith('internal://')) {
      const path = uri.replace('internal://', '/data/storage/el2/base/');
      console.log(`internal:// 协议，转换路径: ${path}`);
      return path;
    } else if (uri.startsWith('external://')) {
      const path = uri.replace('external://', '/storage/');
      console.log(`external:// 协议，转换路径: ${path}`);
      return path;
    } else if (uri.startsWith('media/')) {
      // HarmonyOS相册选择器返回的媒体库路径（无 file:// 前缀）
      // 补全为完整的 file://media/ 格式
      const fullUri = `file://${uri}`;
      console.log(`media/ 路径，补全为完整URI: ${fullUri}`);
      return fullUri;
    } else if (uri.startsWith('datashare://')) {
      // HarmonyOS数据共享URI，直接返回原始URI用于后续处理
      console.log(`datashare:// 协议，保持原始URI: ${uri}`);
      return uri;
    }

    console.log(`未知URI格式，直接返回: ${uri}`);
    return uri;
  }

  /**
   * 生成唯一文件名
   * @param originalName 原始文件名
   * @returns 唯一文件名
   */
  static generateUniqueFileName(originalName: string): string {
    const timestamp = Date.now();
    const random = Math.random().toString(36).substring(2);
    const extension = originalName.substring(originalName.lastIndexOf('.'));
    return `${timestamp}_${random}${extension}`;
  }

  /**
   * 获取图片基本信息
   * @param filePath 文件路径
   * @returns 图片信息
   */
  static async getImageInfo(filePath: string): Promise<ImageInfo> {
    try {
      const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
      const imageSource = image.createImageSource(file.fd);
      const imageInfo = await imageSource.getImageInfo();
      const stat = fs.statSync(filePath);
      fs.closeSync(file);

      const result: ImageInfo = {
        width: imageInfo.size.width,
        height: imageInfo.size.height,
        size: stat.size
      };
      return result;

    } catch (error) {
      console.error(`获取图片信息失败: ${filePath}`, error);
      throw new Error(`获取图片信息失败: ${error.message || error}`);
    }
  }
}

/**
 * 文件上传进度回调
 */
export interface UploadProgressCallback {
  onProgress: (loaded: number, total: number) => void;
  onComplete: () => void;
  onError: (error: Error) => void;
}