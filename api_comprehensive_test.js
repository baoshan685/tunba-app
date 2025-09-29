#!/usr/bin/env node

/**
 * 综合API测试脚本
 * 验证统计数据显示为0问题的解决方案
 */

import https from 'https';
import http from 'http';

// 配置
const CONFIG = {
  baseURL: 'https://t.3i0.cn',
  timeout: 15000
};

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
        'User-Agent': 'Tunba-API-Test/1.0',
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
 * 测试登录流程并获取有效令牌
 */
async function testLoginAndGetToken() {
  console.log('🔐 测试登录流程...');

  try {
    // 1. 获取验证码
    console.log('1. 获取验证码...');
    const captchaResponse = await makeRequest(CONFIG.baseURL + '/api/auth/captcha');

    if (captchaResponse.statusCode !== 200) {
      throw new Error(`验证码获取失败: ${captchaResponse.statusCode}`);
    }

    const captchaData = JSON.parse(captchaResponse.data);
    const captchaId = captchaData.data.captchaId;

    console.log('   ✅ 验证码获取成功');

    // 2. 尝试登录（使用测试凭据）
    console.log('2. 尝试登录...');
    const loginData = {
      username: 'test_user',
      password: 'test_password',
      captcha: 'TEST',
      captchaId: captchaId
    };

    const loginResponse = await makeRequest(CONFIG.baseURL + '/api/auth/login', {
      method: 'POST',
      body: JSON.stringify(loginData)
    });

    console.log(`   登录响应状态: ${loginResponse.statusCode}`);

    if (loginResponse.statusCode === 200) {
      const loginResult = JSON.parse(loginResponse.data);
      console.log('   ✅ 登录成功');
      return loginResult.data.token;
    } else {
      console.log('   ⚠️  登录失败（预期，使用测试凭据）');
      return null;
    }

  } catch (error) {
    console.error('登录流程测试失败:', error.message);
    return null;
  }
}

/**
 * 测试带认证的物品列表API
 */
async function testAuthenticatedItemsAPI(token) {
  console.log('\n📦 测试带认证的物品列表API...');

  if (!token) {
    console.log('   ❌ 没有有效的认证令牌，跳过测试');
    return null;
  }

  try {
    const response = await makeRequest(CONFIG.baseURL + '/api/items', {
      headers: {
        'Authorization': `Bearer ${token}`
      }
    });

    console.log(`   响应状态码: ${response.statusCode}`);

    if (response.statusCode === 200) {
      const data = JSON.parse(response.data);
      console.log('   ✅ 认证成功，获取到数据');

      // 分析数据结构
      if (data.data && data.data.items) {
        console.log(`   📊 物品数量: ${data.data.items.length}`);
        if (data.data.items.length > 0) {
          console.log('   📋 第一个物品示例:', JSON.stringify(data.data.items[0], null, 2));
        }
        return data.data.items;
      } else if (data.items) {
        console.log(`   📊 物品数量: ${data.items.length}`);
        if (data.items.length > 0) {
          console.log('   📋 第一个物品示例:', JSON.stringify(data.items[0], null, 2));
        }
        return data.items;
      } else {
        console.log('   ⚠️  响应格式异常:', Object.keys(data));
        return null;
      }
    } else {
      console.log(`   ❌ 认证失败或API错误: ${response.statusCode}`);
      return null;
    }

  } catch (error) {
    console.error('   ❌ API请求失败:', error.message);
    return null;
  }
}

/**
 * 测试统计相关API端点
 */
async function testStatisticsAPIs(token) {
  console.log('\n📊 测试统计相关API端点...');

  const endpoints = [
    { name: '综合统计', path: '/api/statistics', description: '获取综合统计数据' },
    { name: '分类统计', path: '/api/categories', description: '获取分类统计数据' },
    { name: '位置统计', path: '/api/locations', description: '获取位置统计数据' }
  ];

  const results = [];

  for (const endpoint of endpoints) {
    console.log(`\n🔍 测试: ${endpoint.name}`);
    console.log(`   路径: ${endpoint.path}`);
    console.log(`   描述: ${endpoint.description}`);

    try {
      const response = await makeRequest(CONFIG.baseURL + endpoint.path, {
        headers: token ? { 'Authorization': `Bearer ${token}` } : {}
      });

      console.log(`   状态码: ${response.statusCode}`);

      if (response.statusCode === 200) {
        console.log('   ✅ 请求成功');

        try {
          const data = JSON.parse(response.data);
          console.log(`   📄 响应结构:`, Object.keys(data));

          if (data.success !== undefined) {
            console.log(`   📄 success: ${data.success}`);
          }
          if (data.data !== undefined) {
            console.log(`   📄 data类型: ${typeof data.data}`);
            if (Array.isArray(data.data)) {
              console.log(`   📄 数组长度: ${data.data.length}`);
            }
          }

          results.push({
            name: endpoint.name,
            success: true,
            status: response.statusCode,
            hasData: data.data !== undefined,
            data: data
          });

        } catch (parseError) {
          console.log(`   ⚠️  响应解析失败: ${parseError.message}`);
          results.push({
            name: endpoint.name,
            success: false,
            status: response.statusCode,
            error: '响应解析失败'
          });
        }

      } else if (response.statusCode === 401) {
        console.log('   🔒 需要认证');
        results.push({
          name: endpoint.name,
          success: false,
          status: response.statusCode,
          error: '需要认证'
        });
      } else if (response.statusCode === 404) {
        console.log('   ❌ 端点不存在');
        results.push({
          name: endpoint.name,
          success: false,
          status: response.statusCode,
          error: '端点不存在'
        });
      } else if (response.statusCode === 500) {
        console.log('   💥 服务器内部错误');
        console.log(`   📄 错误响应: ${response.data.substring(0, 200)}...`);
        results.push({
          name: endpoint.name,
          success: false,
          status: response.statusCode,
          error: '服务器内部错误'
        });
      } else {
        console.log(`   ❌ 其他错误: ${response.statusCode}`);
        results.push({
          name: endpoint.name,
          success: false,
          status: response.statusCode,
          error: '未知错误'
        });
      }

    } catch (error) {
      console.log(`   ❌ 请求失败: ${error.message}`);
      results.push({
        name: endpoint.name,
        success: false,
        error: error.message
      });
    }
  }

  return results;
}

/**
 * 主测试函数
 */
async function runComprehensiveTest() {
  console.log('🔍 开始综合API测试...');
  console.log(`📡 后端地址: ${CONFIG.baseURL}`);
  console.log('============================================================');

  // 1. 测试登录流程
  const token = await testLoginAndGetToken();

  // 2. 测试带认证的物品列表API
  const items = await testAuthenticatedItemsAPI(token);

  // 3. 测试统计相关API端点
  const statisticsResults = await testStatisticsAPIs(token);

  // 4. 汇总分析
  console.log('\n============================================================');
  console.log('📋 测试结果汇总:');
  console.log('');

  // 认证状态
  console.log('🔐 认证状态:');
  if (token) {
    console.log('   ✅ 获取到认证令牌');
  } else {
    console.log('   ❌ 未获取到认证令牌（测试环境正常）');
  }

  // 物品数据状态
  console.log('\n📦 物品数据状态:');
  if (items) {
    console.log(`   ✅ 成功获取 ${items.length} 个物品`);
    console.log('   📝 数据示例存在');
  } else {
    console.log('   ❌ 未获取到物品数据');
    console.log('   📝 可能原因:');
    console.log('      - 认证失败');
    console.log('      - 数据库中没有数据');
    console.log('      - API端点问题');
  }

  // 统计API状态
  console.log('\n📊 统计API状态:');
  const workingStats = statisticsResults.filter(r => r.success).length;
  const totalStats = statisticsResults.length;

  console.log(`   ✅ 正常工作: ${workingStats}/${totalStats}`);
  console.log(`   ❌ 存在问题: ${totalStats - workingStats}/${totalStats}`);

  statisticsResults.forEach(result => {
    const status = result.success ? '✅' : '❌';
    console.log(`   ${status} ${result.name}: ${result.status || 'ERROR'}`);
    if (result.error) {
      console.log(`      错误: ${result.error}`);
    }
  });

  // 问题诊断和建议
  console.log('\n🔍 问题诊断:');
  console.log('');

  if (!token) {
    console.log('1. 🔐 认证问题:');
    console.log('   - 当前使用测试凭据，无法完成真实登录');
    console.log('   - 建议: 使用真实用户凭据测试');
  }

  if (!items) {
    console.log('2. 📦 物品数据问题:');
    console.log('   - 物品列表API无法正常返回数据');
    console.log('   - 可能原因:');
    console.log('     * 认证令牌无效');
    console.log('     * 数据库中没有物品数据');
    console.log('     * API响应格式不符合预期');
  }

  if (workingStats === 0) {
    console.log('3. 📊 统计API问题:');
    console.log('   - 所有统计API端点都无法正常工作');
    console.log('   - 建议:');
    console.log('     * 实现 /api/statistics 端点');
    console.log('     * 修复 /api/categories 端点');
    console.log('     * 确保 /api/locations 端点正常工作');
  }

  // 解决方案建议
  console.log('\n💡 解决方案建议:');
  console.log('');

  console.log('🎯 短期解决方案（前端适配）:');
  console.log('1. 使用StatisticsOptimized页面');
  console.log('2. 启用兼容模式（基于物品数据计算统计）');
  console.log('3. 添加详细的错误处理和日志');

  console.log('\n🎯 长期解决方案（后端优化）:');
  console.log('1. 实现专门的 /api/statistics 端点');
  console.log('2. 修复 /api/categories 和 /api/locations 端点');
  console.log('3. 统一API响应格式');
  console.log('4. 优化认证机制');

  console.log('\n🔗 推荐的API响应格式:');
  console.log(`
// 统计数据API
GET /api/statistics
{
  "success": true,
  "data": {
    "overview": {
      "totalItems": 25,
      "normalItems": 18,
      "expiringItems": 5,
      "expiredItems": 2,
      "usedUpItems": 0
    },
    "categories": [
      {"name": "食品", "count": 12, "percentage": 48},
      {"name": "药品", "count": 8, "percentage": 32}
    ],
    "locations": [
      {"name": "厨房", "count": 15, "percentage": 60},
      {"name": "药品箱", "count": 8, "percentage": 32}
    ],
    "timeStats": {
      "week": {"added": 3, "expired": 1},
      "month": {"added": 12, "expired": 2},
      "year": {"added": 25, "expired": 5}
    }
  }
}
  `);

  console.log('\n📝 下一步操作:');
  console.log('1. 检查后端API实现状态');
  console.log('2. 使用StatisticsOptimized页面替换原Statistics页面');
  console.log('3. 测试用户认证和物品数据获取');
  console.log('4. 根据测试结果决定是否需要后端修复');
}

// 运行测试
runComprehensiveTest().catch(console.error);