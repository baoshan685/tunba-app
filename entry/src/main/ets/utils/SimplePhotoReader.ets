import fs from '@ohos.file.fs';
import image from '@ohos.multimedia.image';
import common from '@ohos.app.ability.common';

const TAG = 'SimplePhotoReader';

/**
 * 简化的照片读取器
 * 专门处理 PhotoViewPicker 返回的 URI
 */
export class SimplePhotoReader {

  /**
   * 读取照片为 ArrayBuffer
   * @param uri 照片 URI
   * @param context 应用上下文
   * @returns ArrayBuffer
   */
  static async readPhoto(uri: string, context: common.UIAbilityContext): Promise<ArrayBuffer> {
    console.log(`[${TAG}] 读取照片: ${uri}`);

    // 确保 URI 具有完整的 file://media/ 前缀
    let fullUri = uri;
    if (uri.startsWith('media/')) {
      fullUri = `file://${uri}`;
    }
    console.log(`[${TAG}] 完整URI: ${fullUri}`);

    // 方法1：直接通过 ImageSource 使用完整 URI 读取（最可靠的方式）
    try {
      return await SimplePhotoReader.readViaImageSourceDirect(fullUri);
    } catch (e) {
      console.warn(`[${TAG}] ImageSource(完整URI) 失败: ${(e as Error).message}`);
    }

    // 方法2：尝试使用 fs.open 打开 URI 并通过 fd 创建 ImageSource
    try {
      return await SimplePhotoReader.readViaFileDescriptor(fullUri);
    } catch (e) {
      console.warn(`[${TAG}] FileDescriptor 失败: ${(e as Error).message}`);
    }

    // 方法3：尝试文件系统路径（去掉 file:// 前缀的路径）
    const strippedPath = fullUri.startsWith('file://') ? fullUri.substring(7) : fullUri;
    try {
      return await SimplePhotoReader.readViaFileSystem(strippedPath);
    } catch (e) {
      console.warn(`[${TAG}] 文件系统失败: ${(e as Error).message}`);
    }

    throw new Error(`无法读取照片: ${uri}`);
  }

  /**
   * 直接通过 ImageSource 读取
   * @param uri 原始 URI
   * @returns ArrayBuffer
   */
  private static async readViaImageSourceDirect(uri: string): Promise<ArrayBuffer> {
    console.log(`[${TAG}] 尝试 ImageSource: ${uri}`);

    let source: image.ImageSource | null = null;
    let map: image.PixelMap | null = null;
    let packer: image.ImagePacker | null = null;

    try {
      // 创建 ImageSource
      source = image.createImageSource(uri);
      if (!source) {
        throw new Error('ImageSource 创建失败');
      }

      // 获取图片信息
      const info = await source.getImageInfo();
      console.log(`[${TAG}] 图片信息: ${info.size.width}x${info.size.height}`);

      // 创建 PixelMap
      map = await source.createPixelMap();
      if (!map) {
        throw new Error('PixelMap 创建失败');
      }

      // 创建 ImagePacker
      packer = image.createImagePacker();
      if (!packer) {
        throw new Error('ImagePacker 创建失败');
      }

      // 打包为 JPEG
      const options: image.PackingOption = {
        format: 'image/jpeg',
        quality: 85
      };

      const buffer = await packer.packing(map, options);
      console.log(`[${TAG}] 读取成功: ${buffer.byteLength} bytes`);

      return buffer;

    } finally {
      // 释放资源
      if (map) {
        try {
          await map.release();
        } catch (e) {
          console.warn(`[${TAG}] PixelMap 释放失败`);
        }
      }
      if (source) {
        try {
          await source.release();
        } catch (e) {
          console.warn(`[${TAG}] ImageSource 释放失败`);
        }
      }
      if (packer) {
        try {
          await packer.release();
        } catch (e) {
          console.warn(`[${TAG}] ImagePacker 释放失败`);
        }
      }
    }
  }

  /**
   * 通过文件描述符读取（使用 fs.open 打开 URI）
   * HarmonyOS 中 fs.open 可以直接打开 file://media/ URI
   * @param uri 完整的 file://media/ URI
   * @returns ArrayBuffer
   */
  private static async readViaFileDescriptor(uri: string): Promise<ArrayBuffer> {
    console.log(`[${TAG}] 尝试 FileDescriptor: ${uri}`);

    let file: fs.File | null = null;
    let source: image.ImageSource | null = null;
    let map: image.PixelMap | null = null;
    let packer: image.ImagePacker | null = null;

    try {
      // 使用 fs.open 打开 URI 获取文件描述符
      file = fs.openSync(uri, fs.OpenMode.READ_ONLY);
      console.log(`[${TAG}] fs.open 成功, fd: ${file.fd}`);

      // 通过 fd 创建 ImageSource
      source = image.createImageSource(file.fd);
      if (!source) {
        throw new Error('ImageSource 创建失败');
      }

      const info = await source.getImageInfo();
      console.log(`[${TAG}] 图片信息(fd): ${info.size.width}x${info.size.height}`);

      // 创建 PixelMap
      map = await source.createPixelMap();
      if (!map) {
        throw new Error('PixelMap 创建失败');
      }

      // 打包为 JPEG
      packer = image.createImagePacker();
      if (!packer) {
        throw new Error('ImagePacker 创建失败');
      }

      const options: image.PackingOption = {
        format: 'image/jpeg',
        quality: 85
      };

      const buffer = await packer.packing(map, options);
      console.log(`[${TAG}] FileDescriptor 读取成功: ${buffer.byteLength} bytes`);

      return buffer;

    } finally {
      if (map) {
        try { await map.release(); } catch (e) { /* ignore */ }
      }
      if (source) {
        try { await source.release(); } catch (e) { /* ignore */ }
      }
      if (packer) {
        try { await packer.release(); } catch (e) { /* ignore */ }
      }
      if (file) {
        try { fs.closeSync(file); } catch (e) { /* ignore */ }
      }
    }
  }

  /**
   * 通过文件系统读取
   * @param path 文件路径
   * @returns ArrayBuffer
   */
  private static async readViaFileSystem(path: string): Promise<ArrayBuffer> {
    console.log(`[${TAG}] 尝试文件系统: ${path}`);

    const paths = [
      path,
      `/storage/emulated/0/${path}`,
      `/storage/media/100/local/files/${path}`,
    ];

    for (const p of paths) {
      try {
        const stat = fs.statSync(p);
        if (stat.size > 0) {
          const file = fs.openSync(p, fs.OpenMode.READ_ONLY);
          const buffer = new ArrayBuffer(stat.size);
          const len = fs.readSync(file.fd, buffer);
          fs.closeSync(file);

          if (len > 0) {
            console.log(`[${TAG}] 文件系统成功: ${p}, ${len} bytes`);
            return buffer;
          }
        }
      } catch (e) {
        // 继续尝试下一个路径
      }
    }

    throw new Error('文件系统路径都失败');
  }
}
