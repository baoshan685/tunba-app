#!/usr/bin/env node

/**
 * 登录流程测试脚本
 * 验证修复后的登录功能是否正常工作
 */

import https from 'https';
import http from 'http';

// 测试配置
const API_BASE_URL = 'https://t.3i0.cn';
const API_ENDPOINTS = {
  LOGIN: '/api/auth/login',
  CAPTCHA: '/api/auth/captcha',
  ME: '/api/auth/me'
};

// 测试用例
const testCases = [
  {
    name: '获取验证码',
    method: 'GET',
    endpoint: API_ENDPOINTS.CAPTCHA,
    expectedStatus: 200
  },
  {
    name: '登录接口响应测试',
    method: 'POST',
    endpoint: API_ENDPOINTS.LOGIN,
    data: {
      email: 'test@example.com',
      password: 'wrongpassword',
      captcha_id: 'test_captcha_id',
      captcha_code: '1234'
    },
    expectedStatus: 200
  },
  {
    name: '用户认证测试',
    method: 'GET',
    endpoint: API_ENDPOINTS.ME,
    expectedStatus: 401
  }
];

// 测试工具函数
function makeRequest(url, options) {
  return new Promise((resolve, reject) => {
    const protocol = url.startsWith('https') ? https : http;

    const req = protocol.request(url, options, (res) => {
      let data = '';

      res.on('data', (chunk) => {
        data += chunk;
      });

      res.on('end', () => {
        resolve({
          status: res.statusCode,
          data: data,
          headers: res.headers
        });
      });
    });

    req.on('error', (error) => {
      reject(error);
    });

    if (options.data) {
      req.write(JSON.stringify(options.data));
    }

    req.end();
  });
}

// 执行测试
async function runTests() {
  console.log('🧪 开始登录流程测试...');
  console.log('📡 测试地址:', API_BASE_URL);
  console.log('='.repeat(60));

  let passedTests = 0;
  let totalTests = testCases.length;

  for (const testCase of testCases) {
    console.log(`🧪 测试: ${testCase.name}`);

    try {
      const url = API_BASE_URL + testCase.endpoint;
      const options = {
        method: testCase.method,
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'Tunba-App-Test/1.0'
        }
      };

      if (testCase.data) {
        options.data = testCase.data;
      }

      const response = await makeRequest(url, options);

      console.log(`   状态码: ${response.status}`);

      if (response.status === testCase.expectedStatus) {
        console.log(`   ✅ 测试通过`);
        passedTests++;
      } else {
        console.log(`   ❌ 测试失败，期望状态码: ${testCase.expectedStatus}`);
      }

      if (response.data) {
        try {
          const parsedData = JSON.parse(response.data);
          console.log(`   响应: ${JSON.stringify(parsedData, null, 2)}`);
        } catch (e) {
          console.log(`   响应: ${response.data.substring(0, 100)}...`);
        }
      }

    } catch (error) {
      console.log(`   ❌ 测试失败: ${error.message}`);
    }

    console.log('-'.repeat(40));
  }

  console.log('='.repeat(60));
  console.log(`📊 测试结果: ${passedTests}/${totalTests} 通过`);

  if (passedTests === totalTests) {
    console.log('🎉 所有测试通过！登录流程修复成功！');
  } else {
    console.log('⚠️ 部分测试失败，需要进一步检查');
  }
}

// 运行测试
runTests().catch(console.error);