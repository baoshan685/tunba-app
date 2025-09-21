#!/usr/bin/env node

/**
 * 鸿蒙应用API连接测试脚本
 * 测试与后端API的连接状态
 */

const https = require('https');
const http = require('http');

// 配置
const CONFIG = {
  baseURL: 'https://t.3i0.cn',
  timeout: 10000
};

// 测试端点配置
const TEST_ENDPOINTS = [
  {
    name: '健康检查',
    path: '/health',
    method: 'GET',
    needAuth: false,
    description: '检查服务器状态'
  },
  {
    name: '获取验证码',
    path: '/api/auth/captcha',
    method: 'GET',
    needAuth: false,
    description: '获取登录验证码'
  },
  {
    name: '用户认证检查',
    path: '/api/auth/me',
    method: 'GET',
    needAuth: true,
    description: '检查认证端点（预期401）'
  },
  {
    name: '物品列表',
    path: '/api/items',
    method: 'GET',
    needAuth: true,
    description: '获取物品列表（预期401）'
  },
  {
    name: '位置列表',
    path: '/api/locations',
    method: 'GET',
    needAuth: true,
    description: '获取位置列表（预期401）'
  },
  {
    name: '分类列表',
    path: '/api/categories',
    method: 'GET',
    needAuth: true,
    description: '获取分类列表（预期401）'
  }
];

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
 * 测试单个端点
 */
async function testEndpoint(endpoint) {
  const url = CONFIG.baseURL + endpoint.path;
  
  try {
    console.log(`🧪 测试端点: ${endpoint.path}`);
    console.log(`   描述: ${endpoint.description}`);
    
    const response = await makeRequest(url, {
      method: endpoint.method
    });
    
    const statusCode = response.statusCode;
    const isSuccess = statusCode >= 200 && statusCode < 300;
    const isExpectedAuth = endpoint.needAuth && statusCode === 401;
    
    if (isSuccess) {
      console.log(`   ✅ ${endpoint.path} - 状态: ${statusCode} ${response.statusMessage}`);
      
      // 尝试解析JSON响应
      try {
        const jsonData = JSON.parse(response.data);
        if (jsonData.success !== undefined) {
          console.log(`   📄 响应: success=${jsonData.success}`);
        }
        if (endpoint.path === '/health' && jsonData.status) {
          console.log(`   💚 服务状态: ${jsonData.status}`);
          console.log(`   ⏱️  运行时间: ${jsonData.uptime}秒`);
        }
      } catch (e) {
        console.log(`   📄 响应长度: ${response.data.length} 字符`);
      }
      
      return { success: true, endpoint: endpoint.name, status: statusCode };
    } else if (isExpectedAuth) {
      console.log(`   ⚠️  ${endpoint.path} - 状态: ${statusCode} ${response.statusMessage} (预期结果)`);
      return { success: true, endpoint: endpoint.name, status: statusCode, note: '需要认证' };
    } else {
      console.log(`   ❌ ${endpoint.path} - 状态: ${statusCode} ${response.statusMessage}`);
      return { success: false, endpoint: endpoint.name, status: statusCode, error: response.statusMessage };
    }
    
  } catch (error) {
    console.log(`   ❌ ${endpoint.path} - 错误: ${error.message}`);
    return { success: false, endpoint: endpoint.name, error: error.message };
  }
}

/**
 * 完整登录测试
 */
async function testLoginFlow() {
  console.log('\n🔐 测试完整登录流程...');
  
  try {
    // 1. 获取验证码
    console.log('1️⃣ 获取验证码...');
    const captchaResponse = await makeRequest(CONFIG.baseURL + '/api/auth/captcha');
    
    if (captchaResponse.statusCode === 200) {
      const captchaData = JSON.parse(captchaResponse.data);
      console.log('   ✅ 验证码获取成功');
      console.log(`   🆔 验证码ID: ${captchaData.data.captchaId.substring(0, 8)}...`);
      
      // 2. 尝试登录（使用错误凭据，仅测试端点）
      console.log('2️⃣ 测试登录端点...');
      const loginResponse = await makeRequest(CONFIG.baseURL + '/api/auth/login', {
        method: 'POST',
        body: JSON.stringify({
          username: 'test_user',
          password: 'test_password',
          captcha: 'TEST',
          captchaId: captchaData.data.captchaId
        })
      });
      
      if (loginResponse.statusCode === 400 || loginResponse.statusCode === 422) {
        console.log('   ✅ 登录端点响应正常（预期验证失败）');
        const loginData = JSON.parse(loginResponse.data);
        console.log(`   📄 响应消息: ${loginData.message}`);
        return true;
      } else {
        console.log(`   ⚠️  登录端点状态异常: ${loginResponse.statusCode}`);
        return false;
      }
    } else {
      console.log('   ❌ 验证码获取失败');
      return false;
    }
    
  } catch (error) {
    console.log(`   ❌ 登录流程测试失败: ${error.message}`);
    return false;
  }
}

/**
 * 主测试函数
 */
async function runTests() {
  console.log('🔍 开始测试鸿蒙应用与后端API的连接状态...');
  console.log(`📡 后端地址: \`${CONFIG.baseURL}\``);
  console.log('============================================================');
  
  const results = [];
  
  // 测试各个端点
  for (const endpoint of TEST_ENDPOINTS) {
    const result = await testEndpoint(endpoint);
    results.push(result);
    console.log(''); // 空行分隔
  }
  
  // 测试登录流程
  const loginFlowResult = await testLoginFlow();
  
  // 统计结果
  console.log('\n============================================================');
  console.log('📋 连接测试总结:');
  
  const successCount = results.filter(r => r.success).length;
  const totalCount = results.length;
  
  console.log(`✅ 成功: ${successCount}/${totalCount}`);
  console.log(`❌ 失败: ${totalCount - successCount}/${totalCount}`);
  
  if (loginFlowResult) {
    console.log('🔐 登录流程: ✅ 正常');
  } else {
    console.log('🔐 登录流程: ❌ 异常');
  }
  
  // 详细结果
  console.log('\n📊 详细结果:');
  results.forEach(result => {
    const status = result.success ? '✅' : '❌';
    const note = result.note ? ` (${result.note})` : '';
    console.log(`${status} ${result.endpoint}: ${result.status || 'ERROR'}${note}`);
  });
  
  // 建议
  console.log('\n💡 建议:');
  if (successCount === totalCount || (successCount >= totalCount - 2 && loginFlowResult)) {
    console.log('🎉 API连接状态良好，可以开始鸿蒙应用开发！');
    console.log('📱 下一步：实现用户认证和基础功能');
  } else {
    console.log('⚠️  部分API端点存在问题，建议检查：');
    console.log('   1. 网络连接状态');
    console.log('   2. 服务器运行状态');
    console.log('   3. API端点路径是否正确');
  }
  
  console.log('\n🔗 API文档参考: /www/wwwroot/tun/API详细调用说明文档.md');
}

// 运行测试
if (require.main === module) {
  runTests().catch(console.error);
}

module.exports = { runTests, testEndpoint, CONFIG };