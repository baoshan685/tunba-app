import fs from '@ohos.file.fs';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'SimpleMediaFileReader';

/**
 * 媒体文件信息接口
 */
export interface MediaFileInfo {
  size: number;
  fileName: string;
}

/**
 * 简化的媒体文件读取工具类
 * 专门处理OpenHarmony媒体库文件的读取，使用文件系统API
 */
export class SimpleMediaFileReader {

  /**
   * 检查是否为媒体文件URI
   * @param uri 文件URI
   * @returns 是否为媒体文件
   */
  static isMediaFile(uri: string): boolean {
    return uri.startsWith('media/') ||
           uri.startsWith('photo://') ||
           uri.startsWith('datashare://') ||
           uri.includes('Photo');
  }

  /**
   * 读取媒体文件
   * @param filePath 文件路径
   * @returns ArrayBuffer
   */
  static async readMediaFile(filePath: string): Promise<ArrayBuffer> {
    try {
      hilog.info(0x0000, TAG, `开始读取媒体文件: ${filePath}`);

      // 对于media/开头的路径，尝试多种可能的文件系统路径
      if (filePath.startsWith('media/')) {
        return await SimpleMediaFileReader.readMediaPathWithFileSystem(filePath);
      }

      // 对于其他类型的媒体URI，也尝试文件系统读取
      return await SimpleMediaFileReader.readWithFileSystem(filePath);

    } catch (error) {
      hilog.error(0x0000, TAG, `读取媒体文件失败: ${filePath}`, error);
      throw new Error(`媒体文件读取失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 使用文件系统API读取media/路径的文件
   * @param mediaPath media/开头的路径
   * @returns ArrayBuffer
   */
  private static async readMediaPathWithFileSystem(mediaPath: string): Promise<ArrayBuffer> {
    hilog.info(0x0000, TAG, `使用文件系统API读取媒体路径: ${mediaPath}`);

    // 提取文件名
    const fileName = mediaPath.split('/').pop() || mediaPath;

    // 常见的OpenHarmony媒体库路径格式
    const possiblePaths = [
      // 标准媒体库路径
      `/storage/media/100/local/files/${mediaPath}`,
      `/storage/media/100/local/files/Pictures/${fileName}`,
      `/storage/media/100/local/files/Camera/${fileName}`,
      `/storage/media/100/local/files/DCIM/${fileName}`,
      // 用户数据路径
      `/storage/Users/currentUser/${mediaPath}`,
      `/storage/Users/currentUser/Documents/${fileName}`,
      `/storage/Users/currentUser/Pictures/${fileName}`,
      `/storage/Users/currentUser/Camera/${fileName}`,
      // 应用私有路径
      `/data/storage/el2/base/haps/entry/files/${fileName}`,
      `/data/storage/el2/base/haps/entry/cache/${fileName}`,
      // 外部存储路径
      `/storage/emulated/0/${mediaPath}`,
      `/storage/emulated/0/Pictures/${fileName}`,
      `/storage/emulated/0/DCIM/${fileName}`,
      `/storage/emulated/0/Camera/${fileName}`,
      `/storage/emulated/0/Download/${fileName}`,
      `/storage/emulated/0/Android/data/com.example.tunba/files/Pictures/${fileName}`,
      // 直接使用原始路径
      mediaPath
    ];

    for (const path of possiblePaths) {
      try {
        hilog.info(0x0000, TAG, `尝试路径: ${path}`);
        const buffer = await SimpleMediaFileReader.readWithFileSystem(path);
        hilog.info(0x0000, TAG, `文件读取成功: ${path}, 大小: ${buffer.byteLength} bytes`);
        return buffer;
      } catch (e) {
        hilog.debug(0x0000, TAG, `路径 ${path} 读取失败: ${(e as Error).message}`);
        continue;
      }
    }

    throw new Error(`所有可能的媒体文件路径都无法访问: ${mediaPath}`);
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

      hilog.info(0x0000, TAG, `文件读取成功: ${filePath}, 大小: ${readLen} bytes`);
      return buffer;

    } catch (error) {
      throw new Error(`文件系统读取失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 获取媒体文件信息
   * @param filePath 文件路径
   * @returns 文件信息
   */
  static async getMediaFileInfo(filePath: string): Promise<MediaFileInfo> {
    try {
      const fileName = filePath.split('/').pop() || 'unknown';

      // 尝试获取文件大小
      for (const path of [
        filePath,
        `/storage/emulated/0/Pictures/${fileName}`,
        `/storage/media/100/local/files/${filePath}`
      ]) {
        try {
          const stat = fs.statSync(path);
          if (stat.size > 0) {
            const fileInfo: MediaFileInfo = {
              size: stat.size,
              fileName: fileName
            };
            return fileInfo;
          }
        } catch (e) {
          continue;
        }
      }

      const defaultInfo: MediaFileInfo = {
        size: 0,
        fileName: fileName
      };
      return defaultInfo;

    } catch (error) {
      hilog.error(0x0000, TAG, `获取媒体文件信息失败: ${filePath}`, error);
      const errorInfo: MediaFileInfo = {
        size: 0,
        fileName: 'unknown'
      };
      return errorInfo;
    }
  }
}