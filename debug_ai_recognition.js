/**
 * AI识别功能调试脚本
 * 用于测试AI识别流程和响应格式
 */

// 模拟的API响应数据
const MOCK_RESPONSES = {
  // 物品识别响应
  itemRecognition: {
    success: true,
    data: {
      items: [
        {
          name: "苹果",
          category: "水果",
          brand: null,
          price: 5.99,
          quantity: 3,
          unit: "个",
          location: null,
          confidence: 0.95,
          expiryDays: 7,
          purchaseDate: null,
          expiryDate: null,
          consumptionRate: null
        }
      ],
      processingTime: 1234
    }
  },

  // 订单识别响应
  orderRecognition: {
    success: true,
    data: {
      items: [
        {
          name: "苹果",
          category: "水果",
          brand: null,
          price: 5.99,
          quantity: 3,
          unit: "个",
          confidence: 0.92
        },
        {
          name: "香蕉",
          category: "水果",
          brand: null,
          price: 3.99,
          quantity: 5,
          unit: "根",
          confidence: 0.88
        }
      ],
      processingTime: 2345,
      totalItems: 2
    }
  },

  // 错误响应
  error: {
    success: false,
    message: "无法识别图片内容",
    code: 4001
  }
};

// 测试响应处理逻辑
function testResponseHandling() {
  console.log('=== 测试响应处理逻辑 ===');

  // 测试物品识别响应处理
  console.log('\n1. 测试物品识别响应:');
  const itemResponse = MOCK_RESPONSES.itemRecognition;
  console.log('原始响应:', JSON.stringify(itemResponse, null, 2));

  if (itemResponse.success) {
    const items = itemResponse.data.items;
    if (items && items.length > 0) {
      const firstItem = items[0];
      console.log('识别到的第一个物品:', JSON.stringify(firstItem, null, 2));

      // 模拟UI填充逻辑
      const recognitionResult = {
        name: firstItem.name,
        brand: firstItem.brand,
        category: firstItem.category,
        quantity: firstItem.quantity,
        unit: firstItem.unit
      };
      console.log('UI识别结果:', recognitionResult);
    } else {
      console.log('响应中没有物品数据');
    }
  } else {
    console.log('识别失败:', itemResponse.message);
  }

  // 测试订单识别响应处理
  console.log('\n2. 测试订单识别响应:');
  const orderResponse = MOCK_RESPONSES.orderRecognition;
  console.log('原始响应:', JSON.stringify(orderResponse, null, 2));

  if (orderResponse.success) {
    const items = orderResponse.data.items;
    if (items && items.length > 0) {
      const firstItem = items[0];
      console.log('识别到的第一个物品:', JSON.stringify(firstItem, null, 2));

      // 模拟UI填充逻辑
      const recognitionResult = {
        name: firstItem.name,
        brand: firstItem.brand,
        category: firstItem.category,
        quantity: firstItem.quantity,
        unit: firstItem.unit
      };
      console.log('UI识别结果:', recognitionResult);
    } else {
      console.log('响应中没有物品数据');
    }
  } else {
    console.log('识别失败:', orderResponse.message);
  }

  // 测试错误响应处理
  console.log('\n3. 测试错误响应:');
  const errorResponse = MOCK_RESPONSES.error;
  console.log('错误响应:', JSON.stringify(errorResponse, null, 2));

  if (!errorResponse.success) {
    console.log('处理错误:', errorResponse.message);
  }
}

// 测试文件路径处理
function testFilePathHandling() {
  console.log('\n=== 测试文件路径处理 ===');

  const testPaths = [
    'file:///data/storage/el2/base/haps/entry/files/temp_image.jpg',
    'internal://app/temp_image.png',
    'external://storage/DCIM/Camera/image_123.jpg',
    '/data/storage/el2/base/haps/entry/files/temp_image.jpg'
  ];

  testPaths.forEach((path, index) => {
    console.log(`\n${index + 1}. 测试路径: ${path}`);

    let extractedPath = path;

    if (path.startsWith('file://')) {
      extractedPath = path.substring(7);
      console.log(`   提取的文件路径: ${extractedPath}`);
    } else if (path.startsWith('internal://')) {
      extractedPath = path.replace('internal://', '/data/storage/el2/base/');
      console.log(`   转换后的文件路径: ${extractedPath}`);
    } else if (path.startsWith('external://')) {
      extractedPath = path.replace('external://', '/storage/');
      console.log(`   转换后的文件路径: ${extractedPath}`);
    } else {
      console.log(`   直接使用路径: ${extractedPath}`);
    }

    // 模拟文件类型检查
    const supportedExtensions = ['.jpg', '.jpeg', '.png'];
    const fileExtension = extractedPath.toLowerCase().substring(extractedPath.lastIndexOf('.'));
    const isValidType = supportedExtensions.includes(fileExtension);
    console.log(`   文件类型检查: ${fileExtension} - ${isValidType ? '有效' : '无效'}`);
  });
}

// 模拟HttpUtils上传
function simulateHttpUtilsUpload() {
  console.log('\n=== 模拟HttpUtils上传流程 ===');

  const testFile = {
    path: '/data/storage/el2/base/haps/entry/files/test_image.jpg',
    size: 1024 * 1024, // 1MB
    type: 'image/jpeg'
  };

  console.log('1. 文件验证:');
  console.log(`   文件路径: ${testFile.path}`);
  console.log(`   文件大小: ${testFile.size} bytes (${(testFile.size / 1024 / 1024).toFixed(2)} MB)`);
  console.log(`   文件类型: ${testFile.type}`);
  console.log(`   大小检查: ${testFile.size <= 10 * 1024 * 1024 ? '通过' : '超过限制'}`);
  console.log(`   类型检查: ${testFile.type.startsWith('image/') ? '通过' : '不支持'}`);

  console.log('\n2. 模拟FormData创建:');
  const formData = {
    boundary: '----WebKitFormBoundary' + Math.random().toString(36).substring(2),
    fields: [
      `--${formData.boundary}`,
      'Content-Disposition: form-data; name="image"; filename="test_image.jpg"',
      'Content-Type: image/jpeg',
      '',
      '[Binary image data]',
      `--${formData.boundary}--`
    ].join('\r\n')
  };

  console.log(`   边界: ${formData.boundary}`);
  console.log(`   FormData长度: ${formData.fields.length} 字符`);

  console.log('\n3. 模拟HTTP请求:');
  const requestConfig = {
    url: 'https://t.3i0.cn/api/ai/recognize',
    method: 'POST',
    headers: {
      'Authorization': 'Bearer mock-token',
      'Content-Type': `multipart/form-data; boundary=${formData.boundary}`
    },
    timeout: {
      connect: 10000,
      read: 30000
    }
  };

  console.log('   请求配置:', JSON.stringify(requestConfig, null, 2));
}

// 主测试函数
function main() {
  console.log('AI识别功能调试测试');
  console.log('====================');

  testResponseHandling();
  testFilePathHandling();
  simulateHttpUtilsUpload();

  console.log('\n=== 调试建议 ===');
  console.log('1. 在应用中上传图片时，查看控制台输出的详细日志');
  console.log('2. 检查网络请求是否成功发送到API端点');
  console.log('3. 验证API响应格式是否与预期一致');
  console.log('4. 确认图片文件路径和权限设置正确');
  console.log('5. 检查token是否有效且正确传递');
}

// 运行测试
main();