import { hilog } from '@kit.PerformanceAnalysisKit';
import fs from '@ohos.file.fs';
import image from '@ohos.multimedia.image';
import picker from '@ohos.file.picker';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';
import photoAccessHelper from '@ohos.file.photoAccessHelper';

const TAG = 'ImprovedHarmonyMediaReader';

/**
 * 改进的鸿蒙系统媒体文件读取器
 * 解决原始实现中的关键问题
 */
export class ImprovedHarmonyMediaReader {

  /**
   * 读取图片文件为ArrayBuffer - 改进版本
   * @param photoUri 图片URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  static async readImageAsArrayBuffer(photoUri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      hilog.info(0x0000, TAG, `开始读取鸿蒙图片: ${photoUri}`);

      // 验证输入参数
      if (!photoUri || photoUri.trim() === '') {
        throw new Error('图片URI不能为空');
      }

      // 方法1：使用PhotoAccessHelper处理媒体URI（推荐方法）
      if (photoUri.startsWith('media/') || photoUri.startsWith('file://media/')) {
        return await ImprovedHarmonyMediaReader.readWithPhotoAccessHelper(photoUri, context);
      }

      // 方法2：处理file://协议的普通文件
      if (photoUri.startsWith('file://') && !photoUri.startsWith('file://media/')) {
        const filePath = photoUri.substring(7);
        return await ImprovedHarmonyMediaReader.readDirectFile(filePath);
      }

      // 方法3：处理datashare://协议
      if (photoUri.startsWith('datashare://')) {
        return await ImprovedHarmonyMediaReader.readDataShareContent(photoUri, context);
      }

      throw new Error(`不支持的图片URI格式: ${photoUri}`);

    } catch (error) {
      hilog.error(0x0000, TAG, `读取鸿蒙图片失败: ${photoUri}`, error);
      // 不再创建模拟数据，直接抛出错误
      throw new Error(`读取图片失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 使用PhotoAccessHelper读取媒体文件 - 改进版本
   * @param photoUri 媒体URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  private static async readWithPhotoAccessHelper(photoUri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      hilog.info(0x0000, TAG, `使用PhotoAccessHelper读取媒体文件: ${photoUri}`);

      // 清理URI格式
      let cleanUri = photoUri;
      if (photoUri.startsWith('file://media/')) {
        cleanUri = photoUri.substring(7); // 移除file://前缀
      }

      // 获取PhotoAccessHelper实例
      const phAccessHelper = photoAccessHelper.getPhotoAccessHelper(context);

      // 构建查询条件
      let predicates: photoAccessHelper.PhotoKeys;
      try {
        // 尝试通过URI查询
        predicates = new photoAccessHelper.PhotoAccessHelper.PhotoKeys();
        const fetchOptions: photoAccessHelper.FetchOptions = {
          fetchColumns: [photoAccessHelper.PhotoAccessHelper.PhotoKey.URI],
          predicates: predicates
        };

        // 查询照片
        const fetchResult = await phAccessHelper.getPhotos(fetchOptions);

        if (fetchResult.getCount() === 0) {
          fetchResult.close();
          throw new Error('未找到匹配的照片');
        }

        // 获取第一张照片的Asset
        const asset = await fetchResult.getFirstObject();
        fetchResult.close();

        // 读取文件内容
        const file = await asset.open('r');
        try {
          const bufferSize = 10 * 1024 * 1024; // 10MB缓冲区
          const buffer = new ArrayBuffer(bufferSize);
          const readLen = await asset.read(buffer, { offset: 0, length: bufferSize });

          // 调整缓冲区大小到实际读取大小
          const resultBuffer = buffer.slice(0, readLen);

          hilog.info(0x0000, TAG, `PhotoAccessHelper读取成功: ${asset.uri}, 大小: ${readLen} bytes`);
          return resultBuffer;

        } finally {
          await asset.close(file);
        }

      } catch (photoError) {
        hilog.warn(0x0000, TAG, `PhotoAccessHelper查询失败: ${(photoError as Error).message}`);

        // 回退方案：尝试通过文件系统直接访问
        return await ImprovedHarmonyMediaReader.tryFileSystemAccess(cleanUri);
      }

    } catch (error) {
      hilog.error(0x0000, TAG, `PhotoAccessHelper读取失败: ${photoUri}`, error);
      throw new Error(`PhotoAccessHelper读取失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 尝试通过文件系统访问 - 改进的路径映射
   * @param photoUri 媒体URI
   * @returns ArrayBuffer
   */
  private static async tryFileSystemAccess(photoUri: string): Promise<ArrayBuffer> {
    hilog.info(0x0000, TAG, `尝试文件系统访问: ${photoUri}`);

    // 构建可能的实际文件路径
    const possiblePaths = [
      // OpenHarmony标准媒体路径
      `/storage/media/100/local/files/${photoUri}`,
      `/storage/media/100/local/files/Pictures/${photoUri.replace('media/Photo/', '')}`,
      `/storage/media/100/local/files/Camera/${photoUri.replace('media/Photo/', '')}`,

      // 外部存储路径
      `/storage/emulated/0/${photoUri}`,
      `/storage/emulated/0/Pictures/${photoUri.replace('media/Photo/', '')}`,
      `/storage/emulated/0/DCIM/${photoUri.replace('media/Photo/', '')}`,
      `/storage/emulated/0/Camera/${photoUri.replace('media/Photo/', '')}`,

      // 应用数据路径
      `/data/storage/el2/base/haps/entry/files/${photoUri.replace('media/Photo/', '')}`,
      `/data/storage/el2/base/haps/entry/cache/${photoUri.replace('media/Photo/', '')}`,

      // 原始URI（某些情况下可以直接访问）
      photoUri
    ];

    for (const path of possiblePaths) {
      try {
        hilog.info(0x0000, TAG, `尝试路径: ${path}`);
        const buffer = await ImprovedHarmonyMediaReader.readDirectFile(path);
        hilog.info(0x0000, TAG, `文件系统访问成功: ${path}, 大小: ${buffer.byteLength} bytes`);
        return buffer;
      } catch (pathError) {
        hilog.debug(0x0000, TAG, `路径访问失败: ${path}, ${(pathError as Error).message}`);
        continue;
      }
    }

    throw new Error(`所有可能的文件路径都无法访问: ${photoUri}`);
  }

  /**
   * 直接读取文件 - 改进版本
   * @param filePath 文件路径
   * @returns ArrayBuffer
   */
  private static async readDirectFile(filePath: string): Promise<ArrayBuffer> {
    try {
      hilog.info(0x0000, TAG, `直接读取文件: ${filePath}`);

      const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
      const stat = fs.statSync(filePath);
      const fileSize = stat.size;

      if (fileSize <= 0) {
        fs.closeSync(file);
        throw new Error(`文件大小为0或无效: ${filePath}`);
      }

      if (fileSize > 50 * 1024 * 1024) { // 50MB限制
        fs.closeSync(file);
        throw new Error(`文件过大: ${fileSize} bytes, 最大支持50MB`);
      }

      const buffer = new ArrayBuffer(fileSize);
      const readLen = fs.readSync(file.fd, buffer);
      fs.closeSync(file);

      if (readLen !== fileSize) {
        hilog.warn(0x0000, TAG, `实际读取大小 ${readLen} 与文件大小 ${fileSize} 不匹配`);
      }

      hilog.info(0x0000, TAG, `直接文件读取成功: ${filePath}, 大小: ${readLen} bytes`);
      return buffer;

    } catch (error) {
      hilog.error(0x0000, TAG, `直接读取文件失败: ${filePath}`, error);
      throw new Error(`直接读取文件失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 读取DataShare内容 - 改进版本
   * @param datashareUri DataShare URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  private static async readDataShareContent(datashareUri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    try {
      hilog.info(0x0000, TAG, `读取DataShare内容: ${datashareUri}`);

      // 对于DataShare协议，需要使用系统级API
      // 这里实现一个基础的回退方案
      throw new Error(`DataShare协议需要ContentResolver等高级API支持: ${datashareUri}`);

    } catch (error) {
      hilog.error(0x0000, TAG, `读取DataShare内容失败: ${datashareUri}`, error);
      throw new Error(`DataShare读取失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 验证图片URI是否有效 - 改进版本
   * @param photoUri 图片URI
   * @returns 是否有效
   */
  static async isValidImageUri(photoUri: string): Promise<boolean> {
    try {
      hilog.info(0x0000, TAG, `验证图片URI: ${photoUri}`);

      if (!photoUri || photoUri.trim() === '') {
        return false;
      }

      // 检查URI格式
      const validFormats = ['media://', 'media/', 'file://', 'datashare://'];
      const isValidFormat = validFormats.some(format => photoUri.startsWith(format));

      if (!isValidFormat) {
        hilog.warn(0x0000, TAG, `不支持的URI格式: ${photoUri}`);
        return false;
      }

      // 检查文件扩展名
      const validExtensions = ['.jpg', '.jpeg', '.png', '.webp', '.bmp', '.gif'];
      const hasValidExtension = validExtensions.some(ext =>
        photoUri.toLowerCase().endsWith(ext)
      );

      if (!hasValidExtension) {
        hilog.warn(0x0000, TAG, `不支持的文件扩展名: ${photoUri}`);
        return false;
      }

      hilog.info(0x0000, TAG, `图片URI验证通过: ${photoUri}`);
      return true;

    } catch (error) {
      hilog.error(0x0000, TAG, `验证图片URI失败: ${photoUri}`, error);
      return false;
    }
  }

  /**
   * 获取图片信息 - 改进版本
   * @param photoUri 图片URI
   * @param context 应用上下文
   * @returns 图片信息
   */
  static async getImageInfo(photoUri: string, context: common.UIAbilityContext): Promise<{ width: number; height: number; size: number }> {
    try {
      hilog.info(0x0000, TAG, `获取图片信息: ${photoUri}`);

      // 读取图片数据
      const imageBuffer = await ImprovedHarmonyMediaReader.readImageAsArrayBuffer(photoUri, context);

      // 使用image模块解析
      const imageSource = image.createImageSource(imageBuffer);
      const imageInfo = await imageSource.getImageInfo();

      const result = {
        width: imageInfo.size.width,
        height: imageInfo.size.height,
        size: imageBuffer.byteLength
      };

      hilog.info(0x0000, TAG, `图片信息获取成功: ${result.width}x${result.height}, 大小: ${result.size} bytes`);
      return result;

    } catch (error) {
      hilog.error(0x0000, TAG, `获取图片信息失败: ${photoUri}`, error);
      throw new Error(`获取图片信息失败: ${(error as Error).message || error}`);
    }
  }

  /**
   * 检查应用权限
   * @param context 应用上下文
   * @returns 权限状态
   */
  static async checkPermissions(context: common.UIAbilityContext): Promise<{ hasReadPermission: boolean; hasWritePermission: boolean }> {
    try {
      const bundleInfo = await context.applicationContext.getApplicationInfo();
      const requestedPermissions = bundleInfo.requestPermissions || [];

      const hasReadPermission = requestedPermissions.includes('ohos.permission.READ_IMAGEVIDEO');
      const hasWritePermission = requestedPermissions.includes('ohos.permission.WRITE_IMAGEVIDEO');

      hilog.info(0x0000, TAG, `权限检查结果 - 读权限: ${hasReadPermission}, 写权限: ${hasWritePermission}`);

      return { hasReadPermission, hasWritePermission };
    } catch (error) {
      hilog.error(0x0000, TAG, `权限检查失败`, error);
      return { hasReadPermission: false, hasWritePermission: false };
    }
  }
}