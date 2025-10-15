/**
 * 多商品识别API测试脚本
 * 用于测试多商品识别端点的连通性和响应格式
 */

// 配置
const API_BASE_URL = 'https://t.3i0.cn/api';
const TEST_TOKEN = 'test-token'; // 需要替换为实际的token

/**
 * 测试多商品识别端点连通性
 */
async function testMultiOrderEndpoint() {
  try {
    console.log('=== 测试多商品识别端点连通性 ===');

    const response = await fetch(`${API_BASE_URL}/ai/multi-recognize`, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${TEST_TOKEN}`,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        test: true
      })
    });

    console.log(`HTTP状态码: ${response.status}`);
    console.log(`响应头:`, Object.fromEntries(response.headers.entries()));

    const responseText = await response.text();
    console.log(`响应内容: ${responseText.substring(0, 500)}...`);

    if (response.ok) {
      try {
        const data = JSON.parse(responseText);
        console.log('解析后的响应数据:', JSON.stringify(data, null, 2));
        return { success: true, data };
      } catch (parseError) {
        console.log('响应不是有效的JSON格式');
        return { success: false, error: 'Invalid JSON', rawResponse: responseText };
      }
    } else {
      console.error(`请求失败: ${response.status} ${response.statusText}`);
      return { success: false, error: response.statusText, status: response.status };
    }
  } catch (error) {
    console.error('请求异常:', error);
    return { success: false, error: error.message };
  }
}

/**
 * 测试不同的认证方式
 */
async function testAuthMethods() {
  console.log('\n=== 测试不同的认证方式 ===');

  const methods = [
    { name: 'Bearer Token', headers: { 'Authorization': `Bearer ${TEST_TOKEN}` } },
    { name: 'No Auth', headers: {} },
    { name: 'Custom Token', headers: { 'X-API-Token': TEST_TOKEN } },
    { name: 'Basic Auth', headers: { 'Authorization': `Basic ${Buffer.from(`test:${TEST_TOKEN}`).toString('base64')}` } }
  ];

  for (const method of methods) {
    console.log(`\n--- 测试 ${method.name} ---`);
    try {
      const response = await fetch(`${API_BASE_URL}/ai/multi-recognize`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          ...method.headers
        },
        body: JSON.stringify({ test: true })
      });

      console.log(`${method.name} - 状态码: ${response.status}`);
      if (response.status === 401) {
        console.log(`${method.name} - 认证失败`);
      } else if (response.status === 404) {
        console.log(`${method.name} - 端点不存在`);
      } else if (response.ok) {
        console.log(`${method.name} - 请求成功`);
      } else {
        console.log(`${method.name} - 其他错误: ${response.statusText}`);
      }
    } catch (error) {
      console.log(`${method.name} - 请求异常: ${error.message}`);
    }
  }
}

/**
 * 测试所有相关的AI端点
 */
async function testAllAIEndpoints() {
  console.log('\n=== 测试所有AI识别端点 ===');

  const endpoints = [
    '/ai/recognize',
    '/ai/photo-recognize',
    '/ai/multi-recognize',
    '/ai/status'
  ];

  for (const endpoint of endpoints) {
    console.log(`\n--- 测试端点: ${endpoint} ---`);
    try {
      const response = await fetch(`${API_BASE_URL}${endpoint}`, {
        method: 'GET',
        headers: {
          'Authorization': `Bearer ${TEST_TOKEN}`,
          'Content-Type': 'application/json'
        }
      });

      console.log(`${endpoint} - 状态码: ${response.status}`);

      if (response.status === 405) {
        console.log(`${endpoint} - 方法不允许（可能需要POST）`);
      } else if (response.status === 404) {
        console.log(`${endpoint} - 端点不存在`);
      } else if (response.ok) {
        console.log(`${endpoint} - 请求成功`);
        const data = await response.json();
        console.log(`${endpoint} 响应:`, JSON.stringify(data).substring(0, 200) + '...');
      } else {
        console.log(`${endpoint} - 错误: ${response.statusText}`);
      }
    } catch (error) {
      console.log(`${endpoint} - 请求异常: ${error.message}`);
    }
  }
}

/**
 * 主测试函数
 */
async function main() {
  console.log('多商品识别API测试开始');
  console.log('测试时间:', new Date().toISOString());
  console.log('API基础URL:', API_BASE_URL);

  // 测试所有AI端点
  await testAllAIEndpoints();

  // 测试多商品识别端点
  await testMultiOrderEndpoint();

  // 测试不同的认证方式
  await testAuthMethods();

  console.log('\n=== 测试总结 ===');
  console.log('1. 如果所有端点都返回404，可能是API基础URL不正确');
  console.log('2. 如果返回401，可能是认证Token不正确');
  console.log('3. 如果返回405，可能是HTTP方法不正确（需要用POST）');
  console.log('4. 如果网络连接失败，可能是网络或防火墙问题');
  console.log('5. 检查应用日志中的详细错误信息');

  console.log('\n请在鸿蒙应用中测试多商品识别功能，并查看控制台日志');
  console.log('测试步骤:');
  console.log('1. 登录应用');
  console.log('2. 进入添加物品页面');
  console.log('3. 点击"上传截图"');
  console.log('4. 选择"多商品订单识别"');
  console.log('5. 上传一张包含多个商品的订单截图');
  console.log('6. 查看控制台输出的详细日志');
}

// 运行测试
main().catch(console.error);