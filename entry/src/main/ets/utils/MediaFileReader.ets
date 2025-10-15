import { hilog } from '@kit.PerformanceAnalysisKit';
import fs from '@ohos.file.fs';
import common from '@ohos.app.ability.common';

const TAG = 'MediaFileReader';

/**
 * 媒体文件信息接口
 */
export interface MediaFileInfo {
  size: number;
  fileName: string;
}

/**
 * OpenHarmony媒体文件读取器
 * 专门处理通过图库选择的媒体文件
 */
export class MediaFileReader {

  /**
   * 检查是否为媒体文件URI
   * @param uri 文件URI
   * @returns 是否为媒体文件
   */
  static isMediaFile(uri: string): boolean {
    return uri.startsWith('media/') ||
           uri.startsWith('file://media/') ||
           uri.startsWith('datashare://') ||
           uri.includes('Photo') ||
           uri.includes('photo');
  }

  /**
   * 读取媒体文件
   * @param uri 文件URI
   * @param context 上下文
   * @returns ArrayBuffer
   */
  static async readMediaFile(uri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      hilog.info(0x0000, TAG, `开始读取媒体文件: ${uri}`);

      // 提取文件路径
      const filePath = MediaFileReader.extractFilePathFromUri(uri);
      hilog.info(0x0000, TAG, `提取的文件路径: ${filePath}`);

      // 对于file://media/格式的URI，使用专门的读取方法
      if (uri.startsWith('file://media/') || filePath.startsWith('media/')) {
        return await MediaFileReader.readMediaFileAlternative(uri, context);
      }

      // 对于其他格式的URI，尝试直接文件系统读取
      return await MediaFileReader.readWithFileSystem(filePath);

    } catch (error) {
      hilog.error(0x0000, TAG, `读取媒体文件失败: ${uri}`, error);
      throw new Error(`媒体文件读取失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 备选的媒体文件读取方法
   * @param uri 文件URI
   * @param context 上下文
   * @returns ArrayBuffer
   */
  private static async readMediaFileAlternative(uri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      hilog.info(0x0000, TAG, `使用备选方法读取媒体文件: ${uri}`);

      // 尝试转换URI并使用文件系统读取
      const filePath = MediaFileReader.extractFilePathFromUri(uri);

      // 提取文件名用于构建路径
      const fileName = filePath.split('/').pop() || 'IMG_000.jpg';
      const photoPath = filePath.replace('media/Photo/', '');

      // 针对media/Photo/1/IMG_xxx/IMG_xxx.jpg格式的专门处理
      const photoIdMatch = filePath.match(/media\/Photo\/(\d+)\/([^\/]+)\/([^\/]+\.jpg)$/i);
      let photoId = '';
      if (photoIdMatch) {
        photoId = photoIdMatch[1];
        hilog.info(0x0000, TAG, `识别到照片ID: ${photoId}`);
      }

      // 常见的路径转换尝试，按照优先级排序
      const possiblePaths = [
        // 原始URI
        filePath,

        // 针对media/Photo/ID/xxx/xxx.jpg格式的路径
        photoId ? `/storage/media/100/local/files/Pictures/${photoId}/${fileName}` : null,
        photoId ? `/storage/media/100/local/files/Photo/${photoId}/${fileName}` : null,
        photoId ? `/storage/emulated/0/Pictures/${photoId}/${fileName}` : null,
        photoId ? `/storage/emulated/0/DCIM/${photoId}/${fileName}` : null,

        // 通用媒体库路径
        `/storage/media/100/local/files/Pictures/${fileName}`,
        `/storage/media/100/local/files/Photo/${fileName}`,
        `/storage/media/100/local/files/Camera/${fileName}`,
        `/storage/media/100/local/files/${photoPath}`,

        // 外部存储路径
        `/storage/emulated/0/Pictures/${fileName}`,
        `/storage/emulated/0/DCIM/${fileName}`,
        `/storage/emulated/0/Camera/${fileName}`,
        `/storage/emulated/0/Download/${fileName}`,

        // 用户数据路径
        `/storage/Users/currentUser/Pictures/${fileName}`,
        `/storage/Users/currentUser/Documents/${fileName}`,

        // 应用私有路径
        `/data/storage/el2/base/haps/entry/files/${fileName}`,
        `/data/storage/el2/base/haps/entry/cache/${fileName}`,

        // 备用路径组合
        photoId ? `/storage/emulated/0/Android/data/com.example.tunba/files/Pictures/${photoId}/${fileName}` : null,
        `/storage/emulated/0/Android/data/com.example.tunba/files/Pictures/${fileName}`
      ].filter(path => path !== null) as string[]; // 过滤掉null值

      hilog.info(0x0000, TAG, `将尝试 ${possiblePaths.length} 个可能的路径`);

      for (let i = 0; i < possiblePaths.length; i++) {
        const path = possiblePaths[i];
        try {
          hilog.info(0x0000, TAG, `尝试路径 ${i + 1}/${possiblePaths.length}: ${path}`);
          const buffer = await MediaFileReader.readWithFileSystem(path);
          hilog.info(0x0000, TAG, `路径读取成功: ${path}, 大小: ${buffer.byteLength} bytes`);
          return buffer;
        } catch (e) {
          hilog.debug(0x0000, TAG, `路径失败: ${path}, ${(e as Error).message}`);
          continue;
        }
      }

      // 如果所有路径都失败，最后尝试使用PhotoAccessHelper API
      hilog.info(0x0000, TAG, `所有文件路径都失败，尝试使用PhotoAccessHelper API`);
      try {
        return await MediaFileReader.readWithPhotoAccessHelper(uri, context);
      } catch (photoError) {
        hilog.error(0x0000, TAG, `PhotoAccessHelper也失败: ${(photoError as Error).message}`);

        // 最后的备选方案：尝试通过鸿蒙系统的内容提供者读取
        hilog.info(0x0000, TAG, `尝试使用内容提供者读取`);
        try {
          return await MediaFileReader.readWithContentProvider(uri, context);
        } catch (contentError) {
          hilog.error(0x0000, TAG, `内容提供者也失败: ${(contentError as Error).message}`);

          // 如果所有方法都失败，抛出详细的错误信息
          const errorMessage = `所有可能的文件路径都无法访问: ${uri}
可能的解决方案:
1. 检查应用是否有读取媒体库的权限 (ohos.permission.READ_IMAGEVIDEO)
2. 确认图片文件仍然存在
3. 尝试重新选择图片
4. 重新安装应用以获取权限
5. 在系统设置中手动授予媒体访问权限`;

          hilog.error(0x0000, TAG, errorMessage);
          throw new Error(errorMessage);
        }
      }

    } catch (error) {
      hilog.error(0x0000, TAG, `备选读取方法失败: ${uri}`, error);
      throw new Error(`备选读取方法失败: ${(error as Error).message || error}`);
    }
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

      hilog.info(0x0000, TAG, `文件系统读取成功: ${filePath}, 大小: ${readLen} bytes`);
      return buffer;

    } catch (error) {
      throw new Error(`文件系统读取失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 从URI中提取文件路径
   * @param uri 文件URI
   * @returns 文件路径
   */
  private static extractFilePathFromUri(uri: string): string {
    hilog.info(0x0000, TAG, `提取文件路径: ${uri}`);

    if (uri.startsWith('file://')) {
      const path = uri.substring(7);
      hilog.info(0x0000, TAG, `file:// 协议，提取路径: ${path}`);
      return path;
    } else if (uri.startsWith('media/')) {
      hilog.info(0x0000, TAG, `media/ 路径，保持原始: ${uri}`);
      return uri;
    } else if (uri.startsWith('datashare://')) {
      hilog.info(0x0000, TAG, `datashare:// 协议，保持原始: ${uri}`);
      return uri;
    }

    hilog.info(0x0000, TAG, `未知URI格式，直接返回: ${uri}`);
    return uri;
  }

  /**
   * 获取媒体文件信息
   * @param uri 文件URI
   * @param context 上下文
   * @returns 文件信息
   */
  static async getMediaFileInfo(uri: string, context: common.UIAbilityContext): Promise<MediaFileInfo> {
    try {
      const fileName = uri.split('/').pop() || 'unknown';

      // 返回默认信息
      const defaultInfo: MediaFileInfo = {
        size: 0,
        fileName: fileName
      };
      return defaultInfo;

    } catch (error) {
      hilog.error(0x0000, TAG, `获取媒体文件信息失败: ${uri}`, error);
      const errorInfo: MediaFileInfo = {
        size: 0,
        fileName: 'unknown'
      };
      return errorInfo;
    }
  }

  /**
   * 使用PhotoAccessHelper API读取媒体文件
   * @param uri 文件URI
   * @param context 上下文
   * @returns ArrayBuffer
   */
  private static async readWithPhotoAccessHelper(uri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      hilog.info(0x0000, TAG, `使用PhotoAccessHelper读取媒体文件: ${uri}`);

      // 尝试使用photoAccessHelper API（如果可用）
      try {
        // 检查是否可以使用PhotoAccessHelper
        const applicationContext = context?.getApplicationContext();
        if (applicationContext) {
          hilog.info(0x0000, TAG, `ApplicationContext可用，尝试读取`);
          // 这里应该调用实际的PhotoAccessHelper API，但由于版本问题暂时跳过
        }
      } catch (helperError) {
        hilog.warn(0x0000, TAG, `PhotoAccessHelper不可用: ${(helperError as Error).message}`);
      }

      // 由于PhotoAccessHelper API在当前版本中不可用或接口不同，
      // 这里抛出一个有意义的错误，让调用者知道这个方法暂时不可用
      throw new Error(`PhotoAccessHelper API暂不可用，请使用文件系统方式读取: ${uri}`);

    } catch (error) {
      hilog.error(0x0000, TAG, `PhotoAccessHelper读取失败: ${uri}`, error);
      throw new Error(`PhotoAccessHelper读取失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 使用内容提供者读取媒体文件
   * @param uri 文件URI
   * @param context 上下文
   * @returns ArrayBuffer
   */
  private static async readWithContentProvider(uri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      hilog.info(0x0000, TAG, `使用内容提供者读取媒体文件: ${uri}`);

      // 尝试直接使用原始URI进行读取
      if (uri.startsWith('file://media/')) {
        const directPath = uri.substring(7); // 移除file://前缀
        hilog.info(0x0000, TAG, `尝试直接读取路径: ${directPath}`);

        try {
          return await MediaFileReader.readWithFileSystem(directPath);
        } catch (directError) {
          hilog.warn(0x0000, TAG, `直接读取失败: ${(directError as Error).message}`);
        }
      }

      // 尝试使用datashare协议转换
      if (uri.startsWith('media/')) {
        const datashareUri = `datashare://media/${uri}`;
        hilog.info(0x0000, TAG, `尝试datashare URI: ${datashareUri}`);

        // 这里应该使用ContentResolver，但由于API限制暂时跳过
        throw new Error(`ContentResolver API需要特殊权限: ${datashareUri}`);
      }

      throw new Error(`不支持的URI格式: ${uri}`);

    } catch (error) {
      hilog.error(0x0000, TAG, `内容提供者读取失败: ${uri}`, error);
      throw new Error(`内容提供者读取失败: ${(error as Error).message || error}`);
    }
  }

/**
   * 检查媒体文件是否可访问
   * @param uri 文件URI
   * @param context 上下文
   * @returns 是否可访问
   */
  static async isMediaFileAccessible(uri: string, context: common.UIAbilityContext): Promise<boolean> {
    try {
      await MediaFileReader.readMediaFileAlternative(uri, context);
      return true;
    } catch (error) {
      hilog.debug(0x0000, TAG, `媒体文件不可访问: ${uri}, ${(error as Error).message}`);
      return false;
    }
  }
}