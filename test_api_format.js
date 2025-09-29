#!/usr/bin/env node

/**
 * 测试物品API响应格式的脚本
 * 用于验证后端返回的数据结构
 */

import https from 'https';
import http from 'http';

// 配置
const CONFIG = {
  baseURL: 'https://t.3i0.cn',
  timeout: 15000
};

// 测试认证令牌（这里需要使用真实的令牌）
// 注意：这只是一个测试令牌，实际使用时需要替换为真实的认证令牌
const TEST_TOKEN = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.test.token';

/**
 * 发送HTTP请求
 */
function makeRequest(url, options = {}) {
  return new Promise((resolve, reject) => {
    const urlObj = new URL(url);
    const isHttps = urlObj.protocol === 'https:';
    const client = isHttps ? https : http;

    const requestOptions = {
      hostname: urlObj.hostname,
      port: urlObj.port || (isHttps ? 443 : 80),
      path: urlObj.pathname + urlObj.search,
      method: options.method || 'GET',
      headers: {
        'User-Agent': 'HarmonyOS-App/1.0',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        ...options.headers
      },
      timeout: CONFIG.timeout
    };

    const req = client.request(requestOptions, (res) => {
      let data = '';

      res.on('data', (chunk) => {
        data += chunk;
      });

      res.on('end', () => {
        resolve({
          statusCode: res.statusCode,
          statusMessage: res.statusMessage,
          headers: res.headers,
          data: data
        });
      });
    });

    req.on('error', (error) => {
      reject(error);
    });

    req.on('timeout', () => {
      req.destroy();
      reject(new Error('Request timeout'));
    });

    if (options.body) {
      req.write(options.body);
    }

    req.end();
  });
}

/**
 * 测试物品API响应格式
 */
async function testItemsAPIFormat() {
  console.log('🔍 测试物品API响应格式...');

  try {
    // 1. 测试不带认证的请求（应该返回401）
    console.log('\n1️⃣ 测试无认证请求...');
    const noAuthResponse = await makeRequest(CONFIG.baseURL + '/api/items');
    console.log(`状态码: ${noAuthResponse.statusCode}`);

    if (noAuthResponse.statusCode === 401) {
      console.log('✅ 无认证请求正确返回401');
    } else {
      console.log('⚠️  无认证请求返回:', noAuthResponse.statusCode);
    }

    // 2. 测试带认证的请求（使用测试令牌）
    console.log('\n2️⃣ 测试带认证请求...');
    const authResponse = await makeRequest(CONFIG.baseURL + '/api/items', {
      headers: {
        'Authorization': `Bearer ${TEST_TOKEN}`
      }
    });

    console.log(`状态码: ${authResponse.statusCode}`);

    if (authResponse.statusCode === 200) {
      console.log('✅ 认证请求成功');

      // 分析响应格式
      try {
        const responseData = JSON.parse(authResponse.data);
        console.log('\n📊 响应数据结构分析:');
        console.log('数据类型:', typeof responseData);
        console.log('是否为数组:', Array.isArray(responseData));
        console.log('对象键:', Object.keys(responseData));

        if (responseData.data !== undefined) {
          console.log('包含data字段');
          console.log('data类型:', typeof responseData.data);
          console.log('data是否为数组:', Array.isArray(responseData.data));

          if (responseData.data.items !== undefined) {
            console.log('包含data.items字段');
            console.log('items类型:', typeof responseData.data.items);
            console.log('items是否为数组:', Array.isArray(responseData.data.items));
            console.log('items长度:', responseData.data.items.length);

            if (responseData.data.items.length > 0) {
              console.log('\n第一个物品示例:');
              console.log(JSON.stringify(responseData.data.items[0], null, 2));
            }
          } else if (Array.isArray(responseData.data)) {
            console.log('data是数组格式');
            console.log('数组长度:', responseData.data.length);

            if (responseData.data.length > 0) {
              console.log('\n第一个物品示例:');
              console.log(JSON.stringify(responseData.data[0], null, 2));
            }
          }
        } else if (Array.isArray(responseData)) {
          console.log('直接返回数组格式');
          console.log('数组长度:', responseData.length);

          if (responseData.length > 0) {
            console.log('\n第一个物品示例:');
            console.log(JSON.stringify(responseData[0], null, 2));
          }
        } else {
          console.log('其他格式');
        }

        // 检查success字段
        if (responseData.success !== undefined) {
          console.log(`success字段: ${responseData.success}`);
        }

        // 检查message字段
        if (responseData.message !== undefined) {
          console.log(`message字段: ${responseData.message}`);
        }

      } catch (parseError) {
        console.error('解析响应失败:', parseError);
        console.log('原始响应:', authResponse.data);
      }
    } else {
      console.log('❌ 认证请求失败');
      console.log('响应内容:', authResponse.data);
    }

  } catch (error) {
    console.error('测试失败:', error.message);
  }
}

/**
 * 测试统计API（如果存在）
 */
async function testStatisticsAPI() {
  console.log('\n\n🔍 测试统计API...');

  try {
    const response = await makeRequest(CONFIG.baseURL + '/api/statistics', {
      headers: {
        'Authorization': `Bearer ${TEST_TOKEN}`
      }
    });

    console.log(`状态码: ${response.statusCode}`);

    if (response.statusCode === 200) {
      console.log('✅ 统计API请求成功');
      try {
        const data = JSON.parse(response.data);
        console.log('统计数据结构:', Object.keys(data));
        console.log('统计数据:', JSON.stringify(data, null, 2));
      } catch (parseError) {
        console.error('解析统计响应失败:', parseError);
      }
    } else {
      console.log('⚠️  统计API响应:', response.statusCode);
      console.log('响应内容:', response.data);
    }
  } catch (error) {
    console.error('统计API测试失败:', error.message);
  }
}

// 主测试函数
async function runTests() {
  console.log('🧪 开始测试API响应格式...');
  console.log(`📡 后端地址: \`${CONFIG.baseURL}\``);
  console.log('============================================================');

  await testItemsAPIFormat();
  await testStatisticsAPI();

  console.log('\n============================================================');
  console.log('📋 测试总结:');
  console.log('✅ API响应格式测试完成');
  console.log('💡 请根据上述分析调整前端代码中的数据解析逻辑');
}

// 运行测试
runTests().catch(console.error);