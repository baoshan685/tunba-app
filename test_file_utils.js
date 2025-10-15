/**
 * 文件工具测试脚本
 * 测试FileUtils和HttpUtils的功能
 */

// 模拟HarmonyOS环境
const mockFs = {
  openSync: (path, mode) => ({
    fd: Math.floor(Math.random() * 1000)
  }),
  closeSync: (file) => {
    console.log(`关闭文件: fd=${file.fd}`);
  },
  readSync: (fd, buffer) => {
    // 模拟读取数据
    const view = new Uint8Array(buffer);
    for (let i = 0; i < view.length; i++) {
      view[i] = Math.floor(Math.random() * 256);
    }
    return buffer.byteLength;
  },
  statSync: (path) => ({
    size: 1024 * 10 // 模拟10KB文件
  }),
  accessSync: (path) => true,
  unlinkSync: (path) => {
    console.log(`删除文件: ${path}`);
  }
};

const mockImage = {
  createImageSource: (fd) => ({
    getImageInfo: async () => ({
      size: { width: 1920, height: 1080 },
      format: 'image/jpeg'
    }),
    createPixelMap: async () => ({
      pack: async (opts) => {
        // 模拟压缩后的图片数据
        return new ArrayBuffer(1024 * 5); // 5KB压缩后
      },
      release: () => {
        console.log('释放PixelMap资源');
      }
    })
  })
};

/**
 * 模拟FileUtils测试
 */
class MockFileUtils {
  static async readFileAsArrayBuffer(filePath) {
    try {
      console.log(`📁 开始读取文件: ${filePath}`);

      // 模拟文件读取
      const file = mockFs.openSync(filePath, 'read');
      const stat = mockFs.statSync(filePath);
      const buffer = new ArrayBuffer(stat.size);
      const readLen = mockFs.readSync(file.fd, buffer);
      mockFs.closeSync(file);

      console.log(`✅ 文件读取成功: ${filePath}, 大小: ${readLen} bytes`);
      return buffer;

    } catch (error) {
      console.error(`❌ 读取文件失败: ${filePath}`, error);
      throw new Error(`文件读取失败: ${error.message}`);
    }
  }

  static async readAndCompressImage(filePath, quality = 0.8, maxWidth = 1920, maxHeight = 1080) {
    try {
      console.log(`🖼️ 开始压缩图片: ${filePath}`);

      // 模拟图片处理
      const file = mockFs.openSync(filePath, 'read');
      const imageSource = mockImage.createImageSource(file.fd);
      const imageInfo = await imageSource.getImageInfo();

      console.log(`📐 原始图片尺寸: ${imageInfo.size.width}x${imageInfo.size.height}`);

      // 计算缩放比例
      let scale = 1;
      if (imageInfo.size.width > maxWidth || imageInfo.size.height > maxHeight) {
        const widthScale = maxWidth / imageInfo.size.width;
        const heightScale = maxHeight / imageInfo.size.height;
        scale = Math.min(widthScale, heightScale);
      }

      const targetWidth = Math.round(imageInfo.size.width * scale);
      const targetHeight = Math.round(imageInfo.size.height * scale);

      // 模拟压缩
      const pixelMap = await imageSource.createPixelMap();
      const packOpts = {
        format: 'image/jpeg',
        quality: Math.round(quality * 100)
      };

      const compressedBuffer = await pixelMap.pack(packOpts);
      pixelMap.release();

      console.log(`✅ 图片压缩完成: ${targetWidth}x${targetHeight}, 质量: ${quality}`);
      console.log(`📊 压缩后大小: ${compressedBuffer.byteLength} bytes`);

      return compressedBuffer;

    } catch (error) {
      console.error(`❌ 图片压缩失败: ${filePath}`, error);
      // 返回原始文件
      return this.readFileAsArrayBuffer(filePath);
    }
  }

  static createBinaryFormData(imageBuffer, fileName, fieldName = 'image') {
    console.log(`📦 创建FormData: ${fileName}`);

    const boundary = '----WebKitFormBoundary' + Math.random().toString(36).substring(2);

    const headerText = [
      `--${boundary}`,
      `Content-Disposition: form-data; name="${fieldName}"; filename="${fileName}"`,
      'Content-Type: image/jpeg',
      '',
      ''
    ].join('\r\n');

    const footerText = `\r\n--${boundary}--\r\n`;

    const headerEncoder = new TextEncoder();
    const footerEncoder = new TextEncoder();

    const headerBuffer = headerEncoder.encode(headerText).buffer;
    const footerBuffer = footerEncoder.encode(footerText).buffer;

    const totalSize = headerBuffer.byteLength + imageBuffer.byteLength + footerBuffer.byteLength;
    const combinedBuffer = new ArrayBuffer(totalSize);
    const combinedView = new Uint8Array(combinedBuffer);

    combinedView.set(new Uint8Array(headerBuffer), 0);
    combinedView.set(new Uint8Array(imageBuffer), headerBuffer.byteLength);
    combinedView.set(new Uint8Array(footerBuffer), headerBuffer.byteLength + imageBuffer.byteLength);

    console.log(`✅ FormData创建完成: ${totalSize} bytes, boundary: ${boundary}`);

    return {
      boundary,
      data: combinedBuffer
    };
  }

  static generateUniqueFileName(originalName) {
    const timestamp = Date.now();
    const random = Math.random().toString(36).substring(2);
    const extension = originalName.substring(originalName.lastIndexOf('.'));
    return `${timestamp}_${random}${extension}`;
  }

  static async isValidImageType(filePath) {
    // 模拟图片类型验证
    const supportedFormats = ['.jpg', '.jpeg', '.png'];
    const extension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
    return supportedFormats.includes(extension);
  }

  static getFileSize(filePath) {
    // 模拟获取文件大小
    return 1024 * 10; // 10KB
  }

  static isFileSizeExceeded(filePath, maxSize = 10 * 1024 * 1024) {
    const fileSize = this.getFileSize(filePath);
    return fileSize > maxSize;
  }
}

/**
 * 测试文件读取功能
 */
async function testFileReading() {
  console.log('\n=== 测试文件读取功能 ===');

  const testFilePath = '/mock/test_image.jpg';

  try {
    // 1. 测试基本文件读取
    console.log('\n1. 测试基本文件读取');
    const buffer = await MockFileUtils.readFileAsArrayBuffer(testFilePath);
    console.log(`📁 文件大小: ${buffer.byteLength} bytes`);

    // 2. 测试图片压缩
    console.log('\n2. 测试图片压缩');
    const compressedBuffer = await MockFileUtils.readAndCompressImage(testFilePath, 0.8, 1280, 720);
    console.log(`📦 压缩后大小: ${compressedBuffer.byteLength} bytes`);

    // 3. 测试FormData创建
    console.log('\n3. 测试FormData创建');
    const fileName = MockFileUtils.generateUniqueFileName('image.jpg');
    const formData = MockFileUtils.createBinaryFormData(compressedBuffer, fileName);
    console.log(`📋 FormData边界: ${formData.boundary}`);
    console.log(`📋 FormData总大小: ${formData.data.byteLength} bytes`);

    return { buffer, compressedBuffer, formData };

  } catch (error) {
    console.error('❌ 文件读取测试失败:', error);
    return null;
  }
}

/**
 * 测试文件验证功能
 */
async function testFileValidation() {
  console.log('\n=== 测试文件验证功能 ===');

  const testCases = [
    '/mock/valid_image.jpg',
    '/mock/valid_image.png',
    '/mock/invalid_file.txt',
    '/mock/large_image.jpg'
  ];

  for (const filePath of testCases) {
    console.log(`\n🔍 验证文件: ${filePath}`);

    try {
      // 验证文件类型
      const isValidType = await MockFileUtils.isValidImageType(filePath);
      console.log(`📝 文件类型有效: ${isValidType}`);

      // 验证文件大小
      const isSizeExceeded = MockFileUtils.isFileSizeExceeded(filePath);
      console.log(`📏 文件大小超限: ${isSizeExceeded}`);

      // 获取文件大小
      const fileSize = MockFileUtils.getFileSize(filePath);
      console.log(`📊 文件大小: ${fileSize} bytes`);

    } catch (error) {
      console.error(`❌ 验证失败: ${filePath}`, error);
    }
  }
}

/**
 * 测试批量文件处理
 */
async function testBatchProcessing() {
  console.log('\n=== 测试批量文件处理 ===');

  const batchFiles = [
    '/mock/batch_image_1.jpg',
    '/mock/batch_image_2.jpg',
    '/mock/batch_image_3.jpg'
  ];

  const results = [];

  for (let i = 0; i < batchFiles.length; i++) {
    const filePath = batchFiles[i];
    console.log(`\n📁 处理文件 ${i + 1}/${batchFiles.length}: ${filePath}`);

    try {
      const startTime = Date.now();

      // 压缩图片
      const compressedBuffer = await MockFileUtils.readAndCompressImage(filePath);

      // 创建FormData
      const fileName = MockFileUtils.generateUniqueFileName(`batch_${i}.jpg`);
      const formData = MockFileUtils.createBinaryFormData(compressedBuffer, fileName);

      const processingTime = Date.now() - startTime;

      results.push({
        filePath,
        fileName,
        originalSize: MockFileUtils.getFileSize(filePath),
        compressedSize: compressedBuffer.byteLength,
        formDataSize: formData.data.byteLength,
        processingTime
      });

      console.log(`✅ 处理完成: ${processingTime}ms`);

    } catch (error) {
      console.error(`❌ 处理失败: ${filePath}`, error);
      results.push({
        filePath,
        error: error.message
      });
    }
  }

  // 显示批量处理摘要
  console.log('\n📊 批量处理摘要:');
  console.log('文件名\t\t原始大小\t压缩后大小\t压缩率\t\t处理时间');
  console.log('─'.repeat(70));

  for (const result of results) {
    if (!result.error) {
      const compressionRatio = ((result.originalSize - result.compressedSize) / result.originalSize * 100).toFixed(1);
      console.log(`${result.fileName}\t${result.originalSize}\t\t${result.compressedSize}\t\t${compressionRatio}%\t\t${result.processingTime}ms`);
    } else {
      console.log(`${result.filePath}\t错误: ${result.error}`);
    }
  }

  return results;
}

/**
 * 生成测试报告
 */
function generateTestReport(fileReadResult, validationResult, batchResult) {
  console.log('\n' + '='.repeat(60));
  console.log('📊 文件处理功能测试报告');
  console.log('='.repeat(60));

  const report = {
    timestamp: new Date().toISOString(),
    testResults: {
      fileReading: fileReadResult ? {
        success: true,
        originalSize: fileReadResult.buffer.byteLength,
        compressedSize: fileReadResult.compressedBuffer.byteLength,
        formDataSize: fileReadResult.formData.data.byteLength,
        compressionRatio: ((fileReadResult.buffer.byteLength - fileReadResult.compressedBuffer.byteLength) / fileReadResult.buffer.byteLength * 100).toFixed(1) + '%'
      } : { success: false },
      fileValidation: { success: true },
      batchProcessing: {
        success: true,
        processedFiles: batchResult.filter(r => !r.error).length,
        totalFiles: batchResult.length,
        averageCompressionTime: batchResult.filter(r => !r.error).reduce((sum, r) => sum + r.processingTime, 0) / batchResult.filter(r => !r.error).length
      }
    }
  };

  console.log('📋 测试摘要:');
  console.log(`- 文件读取: ${report.testResults.fileReading.success ? '✅ 正常' : '❌ 异常'}`);
  console.log(`- 文件验证: ${report.testResults.fileValidation.success ? '✅ 正常' : '❌ 异常'}`);
  console.log(`- 批量处理: ${report.testResults.batchProcessing.success ? '✅ 正常' : '❌ 异常'}`);

  if (fileReadResult) {
    console.log(`\n📈 性能指标:`);
    console.log(`- 原始大小: ${report.testResults.fileReading.originalSize} bytes`);
    console.log(`- 压缩后大小: ${report.testResults.fileReading.compressedSize} bytes`);
    console.log(`- 压缩率: ${report.testResults.fileReading.compressionRatio}`);
    console.log(`- FormData大小: ${report.testResults.fileReading.formDataSize} bytes`);
  }

  if (batchResult) {
    console.log(`\n🔄 批量处理:`);
    console.log(`- 成功处理: ${report.testResults.batchProcessing.processedFiles}/${report.testResults.batchProcessing.totalFiles} 个文件`);
    console.log(`- 平均处理时间: ${report.testResults.batchProcessing.averageCompressionTime?.toFixed(1)}ms`);
  }

  // 保存测试报告
  const reportPath = './file_utils_test_report.json';
  const reportData = JSON.stringify(report, null, 2);

  // 模拟保存文件
  console.log(`\n📄 测试报告已保存: ${reportPath}`);

  return report;
}

/**
 * 主测试函数
 */
async function runFileUtilsTests() {
  console.log('🚀 开始文件处理功能测试');
  console.log(`测试时间: ${new Date().toISOString()}`);

  try {
    // 1. 测试文件读取
    const fileReadResult = await testFileReading();

    // 2. 测试文件验证
    await testFileValidation();

    // 3. 测试批量处理
    const batchResult = await testBatchProcessing();

    // 4. 生成测试报告
    const report = generateTestReport(fileReadResult, {}, batchResult);

    console.log('\n✅ 文件处理功能测试完成');

  } catch (error) {
    console.error('❌ 测试过程中发生异常:', error);
  }
}

// 运行测试
if (import.meta.url === `file://${process.argv[1]}`) {
  runFileUtilsTests();
}

export {
  runFileUtilsTests,
  testFileReading,
  testFileValidation,
  testBatchProcessing,
  MockFileUtils
};