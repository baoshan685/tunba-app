import fs from '@ohos.file.fs';
import image from '@ohos.multimedia.image';
import photoAccessHelper from '@ohos.file.photoAccessHelper';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';

/**
 * 能正常工作的媒体文件读取器
 * 解决OpenHarmony媒体文件访问的核心问题
 */
export class WorkingMediaReader {

  /**
   * 读取媒体文件为ArrayBuffer
   * @param uri 媒体文件URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  static async readMediaFile(uri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    console.log(`[WorkingMediaReader] 开始读取媒体文件: ${uri}`);

    try {
      // 1. 标准化URI
      const normalizedUri = this.normalizeUri(uri);
      console.log(`[WorkingMediaReader] 标准化URI: ${normalizedUri}`);

      // 2. 根据URI类型选择读取策略
      if (normalizedUri.startsWith('file://media/') || normalizedUri.startsWith('media/')) {
        return await this.readMediaAsset(normalizedUri, context);
      } else if (normalizedUri.startsWith('datashare://')) {
        return await this.readDatashareUri(normalizedUri, context);
      } else {
        return await this.readRegularFile(normalizedUri);
      }

    } catch (error) {
      console.error(`[WorkingMediaReader] 读取媒体文件失败:`, error);
      throw new Error(`媒体文件读取失败: ${error.message}`);
    }
  }

  /**
   * 标准化URI
   * @param uri 原始URI
   * @returns 标准化URI
   */
  private static normalizeUri(uri: string): string {
    if (uri.startsWith('file://media/')) {
      return uri.substring(7); // 移除file://前缀
    }
    return uri;
  }

  /**
   * 读取媒体资源（PhotoAccessHelper）
   * @param uri 媒体URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  private static async readMediaAsset(uri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    console.log(`[WorkingMediaReader] 使用PhotoAccessHelper读取: ${uri}`);

    try {
      // 方法1: 直接通过PhotoAccessHelper读取
      const photoUri = uri.startsWith('media/') ? `file://${uri}` : uri;
      console.log(`[WorkingMediaReader] 转换URI: ${photoUri}`);

      // 获取媒体资源
      const photoAsset = await this.getPhotoAsset(photoUri, context);
      if (photoAsset) {
        return await this.readPhotoAsset(photoAsset);
      }

      // 方法2: 通过文件系统读取（如果PhotoAccessHelper失败）
      console.log(`[WorkingMediaReader] PhotoAccessHelper失败，尝试文件系统读取`);
      return await this.readMediaFilesystem(uri);

    } catch (error) {
      console.error(`[WorkingMediaReader] 媒体资源读取失败:`, error);
      throw error;
    }
  }

  /**
   * 获取PhotoAsset
   * @param uri 媒体URI
   * @param context 应用上下文
   * @returns PhotoAsset
   */
  private static async getPhotoAsset(uri: string, context: common.UIAbilityContext): Promise<photoAccessHelper.PhotoAsset | null> {
    try {
      // 从URI中提取ID
      const id = this.extractPhotoId(uri);
      if (!id) {
        console.warn(`[WorkingMediaReader] 无法从URI提取ID: ${uri}`);
        return null;
      }

      console.log(`[WorkingMediaReader] 提取的ID: ${id}`);

      // 获取PhotoAsset
      const fetchOptions: photoAccessHelper.PhotoFetchOptions = {
        selectionKeys: [`id=${id}`],
        orderKeys: ['dateAdded DESC']
      };

      const photoFetchResult = await photoAccessHelper.getPhotoAssets(fetchOptions);
      const photoAsset = await photoFetchResult.getFirstObject();

      if (photoAsset) {
        console.log(`[WorkingMediaReader] 获取PhotoAsset成功: ${photoAsset.displayName}`);
        return photoAsset;
      }

      return null;

    } catch (error) {
      console.error(`[WorkingMediaReader] 获取PhotoAsset失败:`, error);
      return null;
    }
  }

  /**
   * 从URI提取Photo ID
   * @param uri 媒体URI
   * @returns ID字符串
   */
  private static extractPhotoId(uri: string): string | null {
    try {
      // 从file://media/Photo/1/IMG_xxx/IMG_xxx.jpg格式中提取ID
      const match = uri.match(/media\/Photo\/(\d+)\/([^\/]+)/);
      if (match) {
        return match[1]; // 返回第一个数字ID
      }

      // 从其他格式中提取ID
      const pathMatch = uri.match(/\/(\d+)\//);
      if (pathMatch) {
        return pathMatch[1];
      }

      return null;
    } catch (error) {
      console.error(`[WorkingMediaReader] 提取ID失败:`, error);
      return null;
    }
  }

  /**
   * 读取PhotoAsset数据
   * @param photoAsset PhotoAsset对象
   * @returns ArrayBuffer
   */
  private static async readPhotoAsset(photoAsset: photoAccessHelper.PhotoAsset): Promise<ArrayBuffer> {
    try {
      console.log(`[WorkingMediaReader] 读取PhotoAsset: ${photoAsset.displayName}`);

      // 打开PhotoAsset获取文件FD
      const fileFd = await photoAsset.open('r');
      console.log(`[WorkingMediaReader] 获取文件FD: ${fileFd}`);

      // 获取文件大小
      const fileSize = await photoAsset.getPhotoSize();
      console.log(`[WorkingMediaReader] 文件大小: ${fileSize} bytes`);

      if (fileSize <= 0) {
        throw new Error(`无效的文件大小: ${fileSize}`);
      }

      // 读取文件数据
      const buffer = new ArrayBuffer(fileSize);
      const readLen = fs.readSync(fileFd, buffer);

      // 关闭文件
      fs.closeSync(fileFd);

      console.log(`[WorkingMediaReader] 读取成功: ${readLen} bytes`);
      return buffer;

    } catch (error) {
      console.error(`[WorkingMediaReader] 读取PhotoAsset失败:`, error);
      throw error;
    }
  }

  /**
   * 通过文件系统读取媒体文件
   * @param uri 媒体URI
   * @returns ArrayBuffer
   */
  private static async readMediaFilesystem(uri: string): Promise<ArrayBuffer> {
    console.log(`[WorkingMediaReader] 尝试文件系统读取: ${uri}`);

    // 尝试可能的文件路径
    const possiblePaths = this.generatePossiblePaths(uri);

    for (const path of possiblePaths) {
      try {
        console.log(`[WorkingMediaReader] 尝试路径: ${path}`);

        // 检查文件是否存在
        const stat = fs.statSync(path);
        if (stat.size <= 0) {
          console.warn(`[WorkingMediaReader] 文件大小为0: ${path}`);
          continue;
        }

        // 读取文件
        const file = fs.openSync(path, fs.OpenMode.READ_ONLY);
        const buffer = new ArrayBuffer(stat.size);
        const readLen = fs.readSync(file.fd, buffer);
        fs.closeSync(file);

        if (readLen > 0) {
          console.log(`[WorkingMediaReader] 文件系统读取成功: ${readLen} bytes`);
          return buffer;
        }

      } catch (error) {
        console.log(`[WorkingMediaReader] 路径失败: ${path} - ${error.message}`);
        continue;
      }
    }

    throw new Error(`所有文件系统路径都无法访问: ${uri}`);
  }

  /**
   * 生成可能的文件路径
   * @param uri 媒体URI
   * @returns 可能的路径数组
   */
  private static generatePossiblePaths(uri: string): string[] {
    const paths: string[] = [];

    // 提取文件名
    const fileName = uri.includes('/') ? uri.substring(uri.lastIndexOf('/') + 1) : uri;
    const dirPath = uri.includes('/') ? uri.substring(0, uri.lastIndexOf('/')) : '';

    // 常见的媒体存储路径
    const basePaths = [
      `/storage/media/100/local/files`,
      `/storage/emulated/0`,
      `/storage/emulated/0/Pictures`,
      `/storage/emulated/0/DCIM`,
      `/storage/emulated/0/Camera`,
      `/data/storage/el2/base/haps/entry/files`,
      `/storage/Users/currentUser/Pictures`
    ];

    for (const basePath of basePaths) {
      if (dirPath) {
        paths.push(`${basePath}/${dirPath}/${fileName}`);
        paths.push(`${basePath}/${dirPath}`);
      }
      paths.push(`${basePath}/${fileName}`);
    }

    // 添加原始路径
    paths.push(uri);
    if (uri.startsWith('media/')) {
      paths.push(`/storage/media/100/local/files/${uri}`);
    }

    return paths;
  }

  /**
   * 读取datashare:// URI
   * @param uri datashare URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  private static async readDatashareUri(uri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    console.log(`[WorkingMediaReader] 读取datashare URI: ${uri}`);

    try {
      // datashare协议需要特殊处理
      // 这里可以尝试使用ContentResolver或其他API
      // 暂时回退到文件系统读取
      return await this.readMediaFilesystem(uri);

    } catch (error) {
      console.error(`[WorkingMediaReader] datashare读取失败:`, error);
      throw error;
    }
  }

  /**
   * 读取常规文件
   * @param uri 文件URI
   * @returns ArrayBuffer
   */
  private static async readRegularFile(uri: string): Promise<ArrayBuffer> {
    console.log(`[WorkingMediaReader] 读取常规文件: ${uri}`);

    const filePath = uri.startsWith('file://') ? uri.substring(7) : uri;

    const stat = fs.statSync(filePath);
    if (stat.size <= 0) {
      throw new Error(`文件大小为0: ${filePath}`);
    }

    const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
    const buffer = new ArrayBuffer(stat.size);
    const readLen = fs.readSync(file.fd, buffer);
    fs.closeSync(file);

    console.log(`[WorkingMediaReader] 常规文件读取成功: ${readLen} bytes`);
    return buffer;
  }

  /**
   * 验证媒体文件
   * @param uri 媒体URI
   * @param context 应用上下文
   * @returns 验证结果
   */
  static async validateMediaFile(uri: string, context: common.UIAbilityContext): Promise<{
    isValid: boolean;
    error?: string;
    fileSize?: number;
    mimeType?: string;
  }> {
    try {
      console.log(`[WorkingMediaReader] 验证媒体文件: ${uri}`);

      // 尝试读取文件头部来验证
      const buffer = await this.readMediaFile(uri, context);
      const fileSize = buffer.byteLength;

      if (fileSize < 100) {
        return {
          isValid: false,
          error: `文件过小: ${fileSize} bytes`,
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
      else if (uint8Array[0] === 0x89 && uint8Array[1] === 0x50 && uint8Array[2] === 0x4E && uint8Array[3] === 0x47) {
        mimeType = 'image/png';
      }
      // WebP格式检查
      else if (uint8Array[8] === 0x57 && uint8Array[9] === 0x45 && uint8Array[10] === 0x42 && uint8Array[11] === 0x50) {
        mimeType = 'image/webp';
      }

      return {
        isValid: true,
        fileSize,
        mimeType
      };

    } catch (error) {
      return {
        isValid: false,
        error: error.message
      };
    }
  }

  /**
   * 获取媒体文件信息
   * @param uri 媒体URI
   * @param context 应用上下文
   * @returns 文件信息
   */
  static async getMediaFileInfo(uri: string, context: common.UIAbilityContext): Promise<{
    size: number;
    mimeType?: string;
    displayName?: string;
    dateAdded?: number;
  }> {
    try {
      console.log(`[WorkingMediaReader] 获取媒体文件信息: ${uri}`);

      // 基本验证
      const validation = await this.validateMediaFile(uri, context);
      if (!validation.isValid) {
        throw new Error(validation.error);
      }

      const info = {
        size: validation.fileSize!,
        mimeType: validation.mimeType,
        displayName: uri.includes('/') ? uri.substring(uri.lastIndexOf('/') + 1) : uri,
        dateAdded: Date.now()
      };

      // 尝试从PhotoAsset获取更详细信息
      try {
        const normalizedUri = this.normalizeUri(uri);
        const photoAsset = await this.getPhotoAsset(normalizedUri.startsWith('file://') ? normalizedUri : `file://${normalizedUri}`, context);

        if (photoAsset) {
          info.displayName = photoAsset.displayName;
          info.dateAdded = photoAsset.dateAdded;
          info.mimeType = photoAsset.mimeType;
        }
      } catch (error) {
        console.warn(`[WorkingMediaReader] 获取PhotoAsset详细信息失败:`, error);
      }

      return info;

    } catch (error) {
      console.error(`[WorkingMediaReader] 获取文件信息失败:`, error);
      throw error;
    }
  }
}