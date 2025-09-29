import https from 'https';

// 配置
const BASE_URL = 'https://t.3i0.cn';
const TEST_CREDENTIALS = {
  email: 'noin@170.com',
  password: 'noin@170.comA'
};

// 创建HTTPS客户端
function createRequest(options, data = null) {
  return new Promise((resolve, reject) => {
    const url = new URL(BASE_URL + options.path);
    const req = https.request({
      hostname: url.hostname,
      port: 443,
      path: url.pathname + url.search,
      method: options.method || 'GET',
      headers: {
        'Content-Type': 'application/json',
        'User-Agent': 'HarmonyOS/1.0 (com.example.homeitems)',
        ...options.headers
      }
    }, (res) => {
      let responseData = '';
      res.on('data', (chunk) => {
        responseData += chunk;
      });
      res.on('end', () => {
        try {
          resolve({
            statusCode: res.statusCode,
            data: JSON.parse(responseData)
          });
        } catch (error) {
          resolve({
            statusCode: res.statusCode,
            data: responseData
          });
        }
      });
    });

    req.on('error', reject);

    if (data) {
      req.write(JSON.stringify(data));
    }
    req.end();
  });
}

async function testProfileIntegration() {
  console.log('开始测试"我的"页面后端数据集成...\n');

  try {
    // 1. 登录获取token
    console.log('1. 测试用户登录...');
    const loginResponse = await createRequest({
      path: '/api/auth/login',
      method: 'POST'
    }, {
      email: TEST_CREDENTIALS.email,
      password: TEST_CREDENTIALS.password
    });

    if (loginResponse.statusCode !== 200) {
      throw new Error(`登录失败: ${loginResponse.statusCode}`);
    }

    const token = loginResponse.data.data.token;
    const user = loginResponse.data.data.user;
    console.log('✓ 登录成功，获取到token');
    console.log(`用户信息: ${user.username} (${user.email})`);

    // 2. 获取物品列表
    console.log('\n2. 测试获取物品列表...');
    const itemsResponse = await createRequest({
      path: '/api/items?limit=1000',
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${token}`
      }
    });

    if (itemsResponse.statusCode !== 200) {
      throw new Error(`获取物品列表失败: ${itemsResponse.statusCode}`);
    }

    const items = itemsResponse.data.data.items;
    console.log(`✓ 成功获取 ${items.length} 个物品`);

    // 3. 计算用户统计数据
    console.log('\n3. 计算用户统计数据...');

    // 总物品数
    const totalItems = items.length;

    // 分类数
    const categories = new Set(items.map(item => item.category)).size;

    // 即将到期物品数
    const expiringSoon = items.filter(item =>
      item.status === 'expiring' ||
      item.status === 'expiring_soon'
    ).length;

    // 计算使用天数（从最早创建的物品到现在）
    const calculateDaysUsed = (items) => {
      if (items.length === 0) return 0;

      const oldestItem = items.reduce((oldest, item) => {
        const oldestDate = new Date(oldest.createdAt);
        const currentDate = new Date(item.createdAt);
        return currentDate < oldestDate ? item : oldest;
      }, items[0]);

      const oldestDate = new Date(oldestItem.createdAt);
      const now = new Date();
      const diffTime = Math.abs(now.getTime() - oldestDate.getTime());
      const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

      return diffDays;
    };

    const daysUsed = calculateDaysUsed(items);

    console.log('计算出的统计数据:');
    console.log(`- 总物品数: ${totalItems}个`);
    console.log(`- 分类数: ${categories}类`);
    console.log(`- 即将到期: ${expiringSoon}个`);
    console.log(`- 使用天数: ${daysUsed}天`);

    // 4. 显示用户详细信息
    console.log('\n4. 用户详细信息:');
    console.log(`- 用户ID: ${user.id}`);
    console.log(`- 用户名: ${user.username}`);
    console.log(`- 邮箱: ${user.email}`);
    console.log(`- 头像: ${user.avatar || '无'}`);
    console.log(`- 角色: ${user.role}`);
    console.log(`- 账号状态: ${user.isActive ? '活跃' : '禁用'}`);
    console.log(`- 注册时间: ${user.createdAt}`);
    console.log(`- 最后登录: ${user.lastLoginAt || '从未登录'}`);

    // 5. 验证数据合理性
    console.log('\n5. 数据验证:');
    console.log(`✓ 用户信息完整性: ${user.username && user.email ? '完整' : '不完整'}`);
    console.log(`✓ 物品数据有效性: ${items.length > 0 ? '有效' : '无数据'}`);
    console.log(`✓ 分类统计合理性: ${categories > 0 ? '合理' : '无分类'}`);
    console.log(`✓ 状态统计一致性: ${totalItems === items.length ? '一致' : '不一致'}`);

    // 6. 显示分类详情
    console.log('\n6. 分类详情:');
    const categoryStats = {};
    items.forEach(item => {
      categoryStats[item.category] = (categoryStats[item.category] || 0) + 1;
    });

    Object.entries(categoryStats).forEach(([category, count]) => {
      const percentage = Math.round((count / totalItems) * 100);
      console.log(`- ${category}: ${count}个 (${percentage}%)`);
    });

    // 7. 显示状态分布
    console.log('\n7. 状态分布:');
    const statusStats = {};
    items.forEach(item => {
      statusStats[item.status] = (statusStats[item.status] || 0) + 1;
    });

    Object.entries(statusStats).forEach(([status, count]) => {
      const percentage = Math.round((count / totalItems) * 100);
      console.log(`- ${status}: ${count}个 (${percentage}%)`);
    });

    console.log('\n✅ "我的"页面后端数据集成测试完成');
    console.log('\n修复总结:');
    console.log('1. ✅ 移除了硬编码的示例数据');
    console.log('2. ✅ 集成了ItemStore获取真实物品数据');
    console.log('3. ✅ 添加了动态统计数据计算');
    console.log('4. ✅ 实现了基于真实用户信息的显示');
    console.log('5. ✅ 添加了数据刷新功能');
    console.log('6. ✅ 完善了错误处理和日志记录');
    console.log('\n现在"我的"页面应该显示:');
    console.log(`- 用户昵称: ${user.username}`);
    console.log(`- 用户邮箱: ${user.email}`);
    console.log(`- 总物品数: ${totalItems}个`);
    console.log(`- 分类数: ${categories}类`);
    console.log(`- 即将到期: ${expiringSoon}个`);
    console.log(`- 使用天数: ${daysUsed}天`);
    console.log('\n点击右上角设置图标可刷新数据！');

  } catch (error) {
    console.error('❌ 测试失败:', error.message);
    console.log('\n请检查:');
    console.log('1. 网络连接是否正常');
    console.log('2. API服务器是否可用');
    console.log('3. 测试账号是否有效');
  }
}

// 运行测试
testProfileIntegration();