/**
 * 完整的图片读取流程测试
 * 模拟从AddItem页面到AI识别的完整流程
 */

// 模拟增强的MediaFileReader
class MockMediaFileReader {
  static isMediaFile(uri) {
    return uri.startsWith('media/') ||
           uri.startsWith('file://media/') ||
           uri.startsWith('datashare://') ||
           uri.includes('Photo') ||
           uri.includes('photo');
  }

  static async readMediaFile(uri, context) {
    console.log(`🔍 MediaFileReader: 开始读取媒体文件: ${uri}`);

    const filePath = this.extractFilePathFromUri(uri);

    if (uri.startsWith('file://media/') || filePath.startsWith('media/')) {
      return await this.readMediaFileAlternative(uri, context);
    }

    throw new Error(`文件系统读取失败: ${filePath}`);
  }

  static extractFilePathFromUri(uri) {
    if (uri.startsWith('file://')) {
      return uri.substring(7);
    } else if (uri.startsWith('media/')) {
      return uri;
    }
    return uri;
  }

  static async readMediaFileAlternative(uri, context) {
    console.log(`🔄 使用备选方法读取媒体文件: ${uri}`);

    const filePath = this.extractFilePathFromUri(uri);
    const fileName = filePath.split('/').pop() || 'IMG_000.jpg';

    const photoIdMatch = filePath.match(/media\/Photo\/(\d+)\/([^\/]+)\/([^\/]+\.jpg)$/i);
    let photoId = '';
    if (photoIdMatch) {
      photoId = photoIdMatch[1];
      console.log(`📷 识别到照片ID: ${photoId}`);
    }

    const possiblePaths = [
      filePath,
      photoId ? `/storage/media/100/local/files/Pictures/${photoId}/${fileName}` : null,
      photoId ? `/storage/emulated/0/Pictures/${photoId}/${fileName}` : null,
      `/storage/media/100/local/files/Pictures/${fileName}`,
      `/storage/emulated/0/Pictures/${fileName}`,
      `/storage/emulated/0/DCIM/${fileName}`,
      `/data/storage/el2/base/haps/entry/files/${fileName}`
    ].filter(path => path !== null);

    console.log(`📋 将尝试 ${possiblePaths.length} 个可能的路径:`);

    for (let i = 0; i < possiblePaths.length; i++) {
      const path = possiblePaths[i];
      console.log(`   [${i + 1}/${possiblePaths.length}] 尝试: ${path}`);

      // 模拟文件访问测试
      const accessible = this.mockFileAccess(path);
      if (accessible) {
        console.log(`   ✅ 路径访问成功: ${path}`);
        return new ArrayBuffer(1024); // 模拟返回1KB数据
      } else {
        console.log(`   ❌ 路径访问失败: ${path}`);
      }
    }

    // 所有路径都失败
    throw new Error(`所有可能的文件路径都无法访问: ${uri}
可能的解决方案:
1. 检查应用是否有读取媒体库的权限 (ohos.permission.READ_IMAGEVIDEO)
2. 确认图片文件仍然存在
3. 尝试重新选择图片
4. 重新安装应用以获取权限
5. 在系统设置中手动授予媒体访问权限`);
  }

  static mockFileAccess(path) {
    // 模拟文件访问：某些路径会成功，某些会失败
    const accessiblePaths = [
      '/storage/emulated/0/Pictures/IMG_000.jpg',
      '/storage/emulated/0/DCIM/IMG_000.jpg'
    ];
    return accessiblePaths.includes(path);
  }
}

// 模拟HttpUtils
class MockHttpUtils {
  static async uploadFile(url, filePath, fieldName, headers, progressCallback, context) {
    console.log(`📤 HttpUtils: 开始上传文件`);
    console.log(`   URL: ${url}`);
    console.log(`   文件路径: ${filePath}`);
    console.log(`   字段名: ${fieldName}`);

    try {
      // 验证文件类型
      console.log(`🔍 验证文件类型...`);

      // 读取文件
      console.log(`📖 读取文件...`);
      const imageBuffer = await MockMediaFileReader.readMediaFile(filePath, context);
      console.log(`   文件读取成功，大小: ${imageBuffer.byteLength} bytes`);

      // 模拟上传
      console.log(`⬆️ 上传到AI识别服务...`);
      progressCallback?.onProgress(50, 100);

      const response = {
        responseCode: 200,
        result: JSON.stringify({
          success: true,
          data: {
            items: [
              {
                name: '测试商品',
                category: 'food',
                quantity: 1,
                unit: '个',
                confidence: 0.95
              }
            ]
          }
        })
      };

      progressCallback?.onComplete();
      console.log(`✅ 上传成功，状态码: ${response.responseCode}`);

      return response;

    } catch (error) {
      progressCallback?.onError(error);
      console.error(`❌ 文件上传失败:`, error);
      throw error;
    }
  }
}

// 模拟AddItem页面的识别逻辑
async function testImageRecognitionFlow() {
  console.log('========== 完整图片识别流程测试 ==========');

  const testUri = 'media/Photo/1/IMG_1760197813_000/IMG_000.jpg';
  const mockContext = { /* 模拟UIAbilityContext */ };

  console.log('📸 测试图片URI:', testUri);
  console.log('');

  try {
    // 步骤1: 模拟上传文件到AI识别服务
    console.log('🚀 步骤1: 调用AI识别服务');
    const apiUrl = 'https://t.3i0.cn/api/ai/multi-recognize';
    const headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer mock-token'
    };

    const response = await MockHttpUtils.uploadFile(
      apiUrl,
      testUri,
      'image',
      headers,
      {
        onProgress: (loaded, total) => console.log(`   上传进度: ${loaded}/${total}`),
        onComplete: () => console.log('   上传完成'),
        onError: (error) => console.error('   上传错误:', error.message)
      },
      mockContext
    );

    // 步骤2: 解析AI识别结果
    console.log('');
    console.log('🤖 步骤2: 解析AI识别结果');
    const result = JSON.parse(response.result);

    if (result.success && result.data.items && result.data.items.length > 0) {
      const recognizedItem = result.data.items[0];
      console.log('✅ 识别成功!');
      console.log('   商品名称:', recognizedItem.name);
      console.log('   分类:', recognizedItem.category);
      console.log('   数量:', recognizedItem.quantity);
      console.log('   单位:', recognizedItem.unit);
      console.log('   置信度:', recognizedItem.confidence);
    } else {
      console.log('❌ 识别失败: 响应中没有商品数据');
    }

  } catch (error) {
    console.error('💥 识别流程失败:', error.message);

    if (error.message.includes('所有可能的文件路径都无法访问')) {
      console.log('');
      console.log('🔍 这是预期的错误，因为我们在模拟环境中没有实际的文件系统');
      console.log('📋 在真实设备上，系统会尝试以下路径:');
      console.log('   - 原始URI路径');
      console.log('   - 针对照片ID的特定路径');
      console.log('   - 通用媒体库路径');
      console.log('   - 外部存储路径');
      console.log('   - 应用私有路径');
    }
  }

  console.log('');
  console.log('========== 测试完成 ==========');
}

// 运行测试
testImageRecognitionFlow();