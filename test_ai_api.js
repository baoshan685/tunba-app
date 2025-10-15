/**
 * AI识别API测试脚本
 */

// 配置
const API_BASE_URL = 'https://t.3i0.cn/api';
const TOKEN = 'your-test-token-here'; // 需要替换为实际的token

async function testAIStatus() {
  try {
    console.log('测试AI服务状态...');

    const response = await fetch(`${API_BASE_URL}/ai/status`, {
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${TOKEN}`,
        'Content-Type': 'application/json'
      }
    });

    if (response.ok) {
      const data = await response.json();
      console.log('AI状态响应:', JSON.stringify(data, null, 2));
      return data;
    } else {
      console.error(`AI状态检查失败: ${response.status} ${response.statusText}`);
      return null;
    }
  } catch (error) {
    console.error('AI状态检查异常:', error);
    return null;
  }
}

async function testItemImageRecognition() {
  try {
    console.log('测试物品识别...');

    // 创建一个简单的测试图片（在实际使用中，这里应该是真实的图片数据）
    const formData = new FormData();
    // formData.append('image', blob, 'test.jpg');

    console.log('注意: 需要真实的图片文件才能测试物品识别功能');
    console.log('请在应用中上传图片并查看控制台日志');

  } catch (error) {
    console.error('物品识别测试异常:', error);
  }
}

async function testOrderRecognition() {
  try {
    console.log('测试订单识别...');

    console.log('注意: 需要真实的订单截图才能测试订单识别功能');
    console.log('请在应用中上传订单截图并查看控制台日志');

  } catch (error) {
    console.error('订单识别测试异常:', error);
  }
}

// 主测试函数
async function main() {
  console.log('=== AI识别API测试开始 ===');

  // 测试AI服务状态
  await testAIStatus();

  // 提示用户测试实际识别功能
  console.log('\n=== 实际识别功能测试 ===');
  console.log('请在应用中进行以下测试:');
  console.log('1. 登录应用');
  console.log('2. 进入添加物品页面');
  console.log('3. 点击"上传截图"按钮');
  console.log('4. 选择一张物品图片或订单截图');
  console.log('5. 查看控制台输出的详细日志');

  console.log('\n=== 预期的API响应格式 ===');
  console.log('物品识别响应:');
  console.log(JSON.stringify({
    success: true,
    data: {
      items: [
        {
          name: "苹果",
          category: "水果",
          brand: null,
          price: 5.99,
          quantity: 1,
          unit: "个",
          confidence: 0.95
        }
      ],
      processingTime: 1234
    }
  }, null, 2));

  console.log('\n订单识别响应:');
  console.log(JSON.stringify({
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
        }
      ],
      processingTime: 2345,
      totalItems: 3
    }
  }, null, 2));

  console.log('\n=== 测试完成 ===');
}

// 运行测试
main().catch(console.error);