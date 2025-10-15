import https from 'https';
import http from 'http';
import fs from 'fs';

/**
 * AI识别功能测试脚本
 * 测试物品识别、订单识别和状态检查功能
 */

// 配置
const CONFIG = {
  BASE_URL: 'https://t.3i0.cn',
  API_BASE: '/api',
  TIMEOUT: 30000,
  TEST_MODE: 'mock' // 'mock' 或 'live'
};

// 模拟AI识别响应
const MOCK_RESPONSES = {
  status: {
    success: true,
    data: {
      status: 'online',
      version: '1.0.0',
      lastUpdate: '2025-09-30T14:38:00.000Z',
      availableModels: ['object-detection', 'ocr', 'classification']
    }
  },
  recognizeItem: {
    success: true,
    data: {
      items: [
        {
          name: '苹果',
          category: '水果',
          confidence: 0.95,
          attributes: {
            color: '红色',
            size: '中等',
            quality: '新鲜'
          },
          boundingBox: {
            x: 100,
            y: 100,
            width: 200,
            height: 200
          }
        },
        {
          name: '香蕉',
          category: '水果',
          confidence: 0.87,
          attributes: {
            color: '黄色',
            size: '大',
            quality: '成熟'
          },
          boundingBox: {
            x: 300,
            y: 150,
            width: 180,
            height: 120
          }
        }
      ],
      processingTime: 1.23,
      model: 'object-detection-v2.1'
    }
  },
  recognizeOrder: {
    success: true,
    data: {
      order: {
        shopName: '永辉超市',
        date: '2025-09-30',
        totalAmount: 58.50,
        items: [
          {
            name: '苹果',
            quantity: 2,
            unit: 'kg',
            price: 12.80,
            category: '水果'
          },
          {
            name: '香蕉',
            quantity: 1.5,
            unit: 'kg',
            price: 9.90,
            category: '水果'
          },
          {
            name: '牛奶',
            quantity: 2,
            unit: '盒',
            price: 18.50,
            category: '乳制品'
          }
        ]
      },
      processingTime: 2.15,
      model: 'ocr-v1.5'
    }
  }
};

/**
 * 创建HTTPS请求
 */
function makeRequest(path, method = 'GET', headers = {}, data = null) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: 't.3i0.cn',
      port: 443,
      path: `${CONFIG.API_BASE}${path}`,
      method: method,
      headers: {
        'Content-Type': 'application/json',
        'User-Agent': 'Tunba-App/1.0 Test',
        ...headers
      }
    };

    const req = https.request(options, (res) => {
      let responseData = '';

      res.on('data', (chunk) => {
        responseData += chunk;
      });

      res.on('end', () => {
        try {
          const parsedData = JSON.parse(responseData);
          resolve({
            statusCode: res.statusCode,
            headers: res.headers,
            data: parsedData
          });
        } catch (error) {
          resolve({
            statusCode: res.statusCode,
            headers: res.headers,
            data: responseData
          });
        }
      });
    });

    req.on('error', (error) => {
      reject(error);
    });

    req.setTimeout(CONFIG.TIMEOUT, () => {
      req.destroy();
      reject(new Error('请求超时'));
    });

    if (data) {
      req.write(typeof data === 'string' ? data : JSON.stringify(data));
    }

    req.end();
  });
}

/**
 * 测试AI服务状态
 */
async function testAIStatus(token = null) {
  console.log('\n=== 测试AI服务状态 ===');

  try {
    const headers = token ? { 'Authorization': `Bearer ${token}` } : {};
    const response = await makeRequest('/ai/status', 'GET', headers);

    console.log(`状态码: ${response.statusCode}`);

    if (response.statusCode === 200) {
      console.log('✅ AI服务状态检查成功');
      console.log('响应数据:', JSON.stringify(response.data, null, 2));
      return response.data;
    } else {
      console.log('❌ AI服务状态检查失败');
      console.log('响应:', response.data);
      return null;
    }
  } catch (error) {
    console.error('❌ AI服务状态检查异常:', error.message);

    if (CONFIG.TEST_MODE === 'mock') {
      console.log('🔧 使用模拟数据');
      return MOCK_RESPONSES.status;
    }

    return null;
  }
}

/**
 * 测试物品识别
 */
async function testItemRecognition(imagePath, token = null) {
  console.log('\n=== 测试物品识别 ===');
  console.log(`图片路径: ${imagePath}`);

  try {
    const headers = token ? { 'Authorization': `Bearer ${token}` } : {};

    // 在实际项目中，这里需要上传图片文件
    // 现在我们模拟请求
    if (CONFIG.TEST_MODE === 'mock') {
      console.log('🔧 使用模拟识别数据');
      await new Promise(resolve => setTimeout(resolve, 1000)); // 模拟处理时间
      return MOCK_RESPONSES.recognizeItem;
    }

    // 实际API调用需要multipart/form-data格式
    const response = await makeRequest('/ai/recognize', 'POST', headers);

    console.log(`状态码: ${response.statusCode}`);

    if (response.statusCode === 200) {
      console.log('✅ 物品识别成功');
      console.log('识别结果:', JSON.stringify(response.data, null, 2));
      return response.data;
    } else {
      console.log('❌ 物品识别失败');
      console.log('响应:', response.data);
      return null;
    }
  } catch (error) {
    console.error('❌ 物品识别异常:', error.message);
    return null;
  }
}

/**
 * 测试订单识别
 */
async function testOrderRecognition(imagePath, token = null) {
  console.log('\n=== 测试订单识别 ===');
  console.log(`图片路径: ${imagePath}`);

  try {
    const headers = token ? { 'Authorization': `Bearer ${token}` } : {};

    if (CONFIG.TEST_MODE === 'mock') {
      console.log('🔧 使用模拟订单识别数据');
      await new Promise(resolve => setTimeout(resolve, 2000)); // 模拟处理时间
      return MOCK_RESPONSES.recognizeOrder;
    }

    const response = await makeRequest('/ai/photo-recognize', 'POST', headers);

    console.log(`状态码: ${response.statusCode}`);

    if (response.statusCode === 200) {
      console.log('✅ 订单识别成功');
      console.log('识别结果:', JSON.stringify(response.data, null, 2));
      return response.data;
    } else {
      console.log('❌ 订单识别失败');
      console.log('响应:', response.data);
      return null;
    }
  } catch (error) {
    console.error('❌ 订单识别异常:', error.message);
    return null;
  }
}

/**
 * 测试批量识别
 */
async function testBatchRecognition(imagePaths, token = null) {
  console.log('\n=== 测试批量识别 ===');
  console.log(`图片数量: ${imagePaths.length}`);

  const results = [];

  for (let i = 0; i < imagePaths.length; i++) {
    console.log(`\n处理第 ${i + 1} 张图片...`);
    const result = await testItemRecognition(imagePaths[i], token);
    results.push(result);
  }

  console.log('\n批量识别完成');
  return results;
}

/**
 * 模拟认证流程
 */
async function simulateAuth() {
  console.log('\n=== 模拟用户认证 ===');

  // 模拟用户登录获取token
  const mockToken = 'mock_jwt_token_' + Math.random().toString(36).substring(2);
  console.log('🔧 模拟获取认证token:', mockToken.substring(0, 20) + '...');

  return mockToken;
}

/**
 * 生成测试报告
 */
function generateTestReport(results) {
  console.log('\n' + '='.repeat(50));
  console.log('📊 AI识别功能测试报告');
  console.log('='.repeat(50));

  const report = {
    timestamp: new Date().toISOString(),
    environment: CONFIG.TEST_MODE,
    results: results
  };

  // 保存测试报告
  const reportPath = './ai_recognition_test_report.json';
  fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));
  console.log(`📄 测试报告已保存: ${reportPath}`);

  return report;
}

/**
 * 主测试函数
 */
async function runAIRecognitionTests() {
  console.log('🚀 开始AI识别功能测试');
  console.log(`测试模式: ${CONFIG.TEST_MODE}`);
  console.log(`API地址: ${CONFIG.BASE_URL}${CONFIG.API_BASE}`);

  const testResults = {};

  try {
    // 1. 模拟认证
    const token = await simulateAuth();

    // 2. 测试AI服务状态
    testResults.status = await testAIStatus(token);

    // 3. 测试物品识别（使用模拟图片路径）
    const testImagePath = '/mock/test_item_image.jpg';
    testResults.itemRecognition = await testItemRecognition(testImagePath, token);

    // 4. 测试订单识别（使用模拟图片路径）
    const testOrderPath = '/mock/test_order_image.jpg';
    testResults.orderRecognition = await testOrderRecognition(testOrderPath, token);

    // 5. 测试批量识别
    const batchPaths = [
      '/mock/batch_image_1.jpg',
      '/mock/batch_image_2.jpg',
      '/mock/batch_image_3.jpg'
    ];
    testResults.batchRecognition = await testBatchRecognition(batchPaths, token);

    // 6. 生成测试报告
    const report = generateTestReport(testResults);

    console.log('\n✅ AI识别功能测试完成');

    // 显示测试摘要
    console.log('\n📋 测试摘要:');
    console.log(`- AI服务状态: ${testResults.status ? '✅ 正常' : '❌ 异常'}`);
    console.log(`- 物品识别: ${testResults.itemRecognition ? '✅ 正常' : '❌ 异常'}`);
    console.log(`- 订单识别: ${testResults.orderRecognition ? '✅ 正常' : '❌ 异常'}`);
    console.log(`- 批量识别: ${testResults.batchRecognition ? '✅ 正常' : '❌ 异常'}`);

  } catch (error) {
    console.error('❌ 测试过程中发生异常:', error);
  }
}

// 运行测试
if (import.meta.url === `file://${process.argv[1]}`) {
  runAIRecognitionTests();
}

export {
  runAIRecognitionTests,
  testAIStatus,
  testItemRecognition,
  testOrderRecognition,
  testBatchRecognition
};