#!/usr/bin/env node

/**
 * API连接测试脚本
 * 测试生产环境API的连接性
 */

const API_BASE_URL = 'https://t.3i0.cn/api';

// 测试API端点
const endpoints = [
  '/auth/captcha',
  '/ai/status',
  '/categories'
];

async function testAPIConnection() {
  console.log('🚀 开始测试生产环境API连接...');
  console.log(`📍 API基础URL: ${API_BASE_URL}\n`);

  for (const endpoint of endpoints) {
    const url = `${API_BASE_URL}${endpoint}`;
    console.log(`📡 测试端点: ${endpoint}`);

    try {
      const response = await fetch(url, {
        method: 'GET',
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'TunbaApp/1.0.0'
        },
        timeout: 10000
      });

      if (response.ok) {
        const data = await response.json();
        console.log(`✅ ${endpoint} - 连接成功 (${response.status})`);
        console.log(`   响应数据: ${JSON.stringify(data, null, 2).substring(0, 100)}...\n`);
      } else {
        console.log(`❌ ${endpoint} - 连接失败 (${response.status})`);
        console.log(`   错误信息: ${response.statusText}\n`);
      }
    } catch (error) {
      console.log(`❌ ${endpoint} - 连接失败`);
      console.log(`   错误信息: ${error.message}\n`);
    }
  }

  console.log('🏁 API连接测试完成');
  console.log('\n📝 测试结果说明:');
  console.log('- ✅ 表示API端点可正常访问');
  console.log('- ❌ 表示API端点无法访问或返回错误');
  console.log('- 验证码端点(/auth/captcha)应该总是可用的');
  console.log('- AI状态端点(/ai/status)可以检查AI服务状态');
  console.log('- 分类端点(/categories)可以测试基本数据获取');
}

// 运行测试
testAPIConnection().catch(console.error);