#!/usr/bin/env node

/**
 * 物品列表API深度测试脚本
 * 测试物品列表端点的详细响应，用于诊断统计数据显示为0的问题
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
 * 测试物品列表API的不同参数组合
 */
async function testItemsAPI() {
  console.log('🔍 开始深度测试物品列表API...');
  console.log(`📡 后端地址: ${CONFIG.baseURL}`);
  console.log('============================================================');

  // 测试不同的参数组合
  const testCases = [
    {
      name: '基础物品列表',
      endpoint: '/api/items',
      method: 'GET',
      description: '不带任何参数的基础请求'
    },
    {
      name: '带分页参数',
      endpoint: '/api/items?limit=100&page=1',
      method: 'GET',
      description: '带分页参数的请求'
    },
    {
      name: '带排序参数',
      endpoint: '/api/items?sort=createdAt&order=desc',
      method: 'GET',
      description: '按创建时间排序的请求'
    },
    {
      name: '带过滤参数',
      endpoint: '/api/items?category=food&status=normal',
      method: 'GET',
      description: '按分类和状态过滤的请求'
    },
    {
      name: '统计端点',
      endpoint: '/api/statistics',
      method: 'GET',
      description: '专门的统计数据端点'
    },
    {
      name: '分类统计端点',
      endpoint: '/api/categories',
      method: 'GET',
      description: '分类列表端点'
    },
    {
      name: '位置统计端点',
      endpoint: '/api/locations',
      method: 'GET',
      description: '位置列表端点'
    }
  ];

  const results = [];

  for (const testCase of testCases) {
    console.log(`\n🧪 测试: ${testCase.name}`);
    console.log(`   描述: ${testCase.description}`);

    try {
      const response = await makeRequest(CONFIG.baseURL + testCase.endpoint, {
        method: testCase.method
      });

      console.log(`   状态码: ${response.statusCode} ${response.statusMessage}`);

      if (response.statusCode === 200) {
        console.log(`   ✅ 请求成功`);

        // 详细分析响应数据
        try {
          const data = JSON.parse(response.data);
          console.log(`   📄 响应类型: ${typeof data}`);
          console.log(`   📄 响应结构:`);

          if (data.success !== undefined) {
            console.log(`     - success: ${data.success}`);
          }
          if (data.message !== undefined) {
            console.log(`     - message: ${data.message}`);
          }
          if (data.data !== undefined) {
            console.log(`     - data类型: ${typeof data.data}`);
            if (Array.isArray(data.data)) {
              console.log(`     - data长度: ${data.data.length}`);
              if (data.data.length > 0) {
                console.log(`     - 第一个项目: ${JSON.stringify(data.data[0], null, 2)}`);
              }
            } else if (typeof data.data === 'object') {
              console.log(`     - data键: ${Object.keys(data.data).join(', ')}`);
            }
          }
          if (data.items !== undefined) {
            console.log(`     - items类型: ${typeof data.items}`);
            if (Array.isArray(data.items)) {
              console.log(`     - items长度: ${data.items.length}`);
              if (data.items.length > 0) {
                console.log(`     - 第一个物品: ${JSON.stringify(data.items[0], null, 2)}`);
              }
            }
          }
          if (data.pagination !== undefined) {
            console.log(`     - 分页信息: ${JSON.stringify(data.pagination)}`);
          }
          if (data.total !== undefined) {
            console.log(`     - 总数: ${data.total}`);
          }

          results.push({
            name: testCase.name,
            success: true,
            status: response.statusCode,
            hasData: data.data !== undefined || data.items !== undefined,
            itemCount: (data.data && Array.isArray(data.data)) ? data.data.length :
                     (data.items && Array.isArray(data.items)) ? data.items.length : 0
          });

        } catch (parseError) {
          console.log(`   ⚠️  响应解析失败: ${parseError.message}`);
          console.log(`   📄 原始响应: ${response.data.substring(0, 200)}...`);

          results.push({
            name: testCase.name,
            success: false,
            status: response.statusCode,
            error: '响应解析失败'
          });
        }
      } else if (response.statusCode === 401) {
        console.log(`   🔒 需要认证`);
        results.push({
          name: testCase.name,
          success: false,
          status: response.statusCode,
          error: '需要认证'
        });
      } else if (response.statusCode === 404) {
        console.log(`   ❌ 端点不存在`);
        results.push({
          name: testCase.name,
          success: false,
          status: response.statusCode,
          error: '端点不存在'
        });
      } else if (response.statusCode === 500) {
        console.log(`   💥 服务器内部错误`);
        console.log(`   📄 错误响应: ${response.data.substring(0, 200)}...`);
        results.push({
          name: testCase.name,
          success: false,
          status: response.statusCode,
          error: '服务器内部错误'
        });
      } else {
        console.log(`   ❌ 其他错误: ${response.statusCode}`);
        results.push({
          name: testCase.name,
          success: false,
          status: response.statusCode,
          error: '未知错误'
        });
      }

    } catch (error) {
      console.log(`   ❌ 请求失败: ${error.message}`);
      results.push({
        name: testCase.name,
        success: false,
        error: error.message
      });
    }
  }

  // 汇总结果
  console.log('\n============================================================');
  console.log('📋 测试结果汇总:');
  console.log('');

  const successCount = results.filter(r => r.success).length;
  const totalCount = results.length;

  console.log(`✅ 成功: ${successCount}/${totalCount}`);
  console.log(`❌ 失败: ${totalCount - successCount}/${totalCount}`);
  console.log('');

  // 详细分析
  console.log('📊 详细分析:');
  results.forEach(result => {
    const status = result.success ? '✅' : '❌';
    const itemInfo = result.itemCount !== undefined ? ` (${result.itemCount}项)` : '';
    console.log(`${status} ${result.name}: ${result.status || 'ERROR'}${itemInfo}`);
    if (result.error) {
      console.log(`    错误: ${result.error}`);
    }
  });

  // 问题分析
  console.log('\n🔍 问题分析:');

  const successfulItemsAPI = results.find(r => r.name === '基础物品列表' && r.success);
  if (successfulItemsAPI) {
    if (successfulItemsAPI.hasData && successfulItemsAPI.itemCount === 0) {
      console.log('📋 物品列表API正常，但返回数据为空');
      console.log('   可能原因:');
      console.log('   1. 数据库中没有物品数据');
      console.log('   2. 用户没有权限访问物品数据');
      console.log('   3. 查询条件过滤了所有数据');
    } else if (!successfulItemsAPI.hasData) {
      console.log('📋 物品列表API响应格式异常');
      console.log('   期望格式: {success: true, data: {items: []}} 或 {success: true, items: []}');
      console.log('   实际格式: 缺少data或items字段');
    }
  } else {
    console.log('📋 物品列表API无法正常访问');
    console.log('   请检查:');
    console.log('   1. API端点是否正确');
    console.log('   2. 服务器是否正常运行');
    console.log('   3. 网络连接是否正常');
  }

  // 建议解决方案
  console.log('\n💡 建议解决方案:');

  if (!successfulItemsAPI) {
    console.log('1. 🔧 修复API端点问题');
    console.log('   - 确认 /api/items 端点存在并正常工作');
    console.log('   - 检查服务器日志，确认API端点配置正确');
  } else if (successfulItemsAPI.hasData && successfulItemsAPI.itemCount === 0) {
    console.log('1. 📝 添加测试数据');
    console.log('   - 在数据库中添加一些测试物品数据');
    console.log('   - 确保用户有权限访问这些数据');
    console.log('2. 🔧 检查认证逻辑');
    console.log('   - 确保前端正确传递认证令牌');
    console.log('   - 检查后端认证逻辑是否正确解析令牌');
  } else if (!successfulItemsAPI.hasData) {
    console.log('1. 🔄 调整API响应格式');
    console.log('   - 确保API返回的数据格式符合前端期望');
    console.log('   - 期望格式: {success: true, data: {items: []}}');
    console.log('2. 🔧 前端适配');
    console.log('   - 根据实际API响应格式调整前端数据处理逻辑');
  }

  console.log('\n🔗 下一步操作:');
  console.log('1. 检查后端API实现');
  console.log('2. 验证数据库中的物品数据');
  console.log('3. 测试用户认证流程');
  console.log('4. 确认前后端数据格式匹配');
}

// 运行测试
testItemsAPI().catch(console.error);