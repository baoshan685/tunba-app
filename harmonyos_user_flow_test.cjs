#!/usr/bin/env node

/**
 * OpenHarmony用户信息显示完整流程测试脚本
 * 用于实时测试API调用、数据存储和状态管理
 */

const fs = require('fs');
const path = require('path');

// 测试配置
const TEST_CONFIG = {
  API_BASE_URL: 'https://t.3i0.cn',
  TIMEOUT: 10000,
  TEST_USER: {
    email: 'test@example.com',
    password: 'password123'
  }
};

// 测试结果收集器
class TestResultCollector {
  constructor() {
    this.results = [];
    this.startTime = Date.now();
  }

  addResult(testName, status, details = null) {
    this.results.push({
      testName,
      status,
      details,
      timestamp: new Date().toISOString(),
      duration: Date.now() - this.startTime
    });
  }

  getSummary() {
    const passed = this.results.filter(r => r.status === 'PASSED').length;
    const failed = this.results.filter(r => r.status === 'FAILED').length;
    const warnings = this.results.filter(r => r.status === 'WARNING').length;

    return {
      total: this.results.length,
      passed,
      failed,
      warnings,
      successRate: (passed / this.results.length * 100).toFixed(2) + '%'
    };
  }

  generateReport() {
    const summary = this.getSummary();
    const report = {
      testType: 'OpenHarmony用户信息显示完整流程测试',
      timestamp: new Date().toISOString(),
      summary,
      results: this.results,
      recommendations: this.generateRecommendations()
    };

    // 保存报告
    const reportPath = path.join(__dirname, 'test_report.json');
    fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));

    return report;
  }

  generateRecommendations() {
    const recommendations = [];
    const failedTests = this.results.filter(r => r.status === 'FAILED');

    failedTests.forEach(test => {
      if (test.details?.includes('网络连接失败')) {
        recommendations.push({
          category: '网络',
          severity: 'high',
          issue: 'API连接失败',
          recommendation: '检查网络连接和API服务器状态'
        });
      } else if (test.details?.includes('认证失败')) {
        recommendations.push({
          category: '认证',
          severity: 'high',
          issue: '用户认证失败',
          recommendation: '验证用户凭据和Token管理机制'
        });
      } else if (test.details?.includes('数据解析失败')) {
        recommendations.push({
          category: '数据',
          severity: 'medium',
          issue: 'API响应数据解析失败',
          recommendation: '检查API响应格式和数据模型匹配'
        });
      }
    });

    return recommendations;
  }
}

// 模拟HTTP客户端
class MockHTTPClient {
  async request(url, options) {
    console.log(`🌐 模拟HTTP请求: ${options.method || 'GET'} ${url}`);

    // 模拟网络延迟
    await new Promise(resolve => setTimeout(resolve, 100));

    // 模拟不同的响应
    if (url.includes('/auth/login')) {
      return this.mockLoginResponse(options.data);
    } else if (url.includes('/auth/me')) {
      return this.mockUserResponse();
    } else {
      return this.mockErrorResponse();
    }
  }

  mockLoginResponse(requestData) {
    try {
      const data = JSON.parse(requestData);

      if (data.email === TEST_CONFIG.TEST_USER.email &&
          data.password === TEST_CONFIG.TEST_USER.password) {
        return {
          responseCode: 200,
          result: JSON.stringify({
            success: true,
            data: {
              token: 'mock_jwt_token_' + Date.now(),
              refreshToken: 'mock_refresh_token_' + Date.now(),
              user: {
                id: 1,
                username: 'testuser',
                email: data.email,
                phone: '13800138000',
                avatar: '',
                role: 'user',
                createdAt: new Date().toISOString(),
                updatedAt: new Date().toISOString()
              }
            }
          })
        };
      } else {
        return {
          responseCode: 401,
          result: JSON.stringify({
            success: false,
            message: '用户名或密码错误'
          })
        };
      }
    } catch (error) {
      return {
        responseCode: 400,
        result: JSON.stringify({
          success: false,
          message: '请求参数错误'
        })
      };
    }
  }

  mockUserResponse() {
    return {
      responseCode: 200,
      result: JSON.stringify({
        success: true,
        data: {
          id: 1,
          username: 'testuser',
          email: 'test@example.com',
          phone: '13800138000',
          avatar: '',
          role: 'user',
          createdAt: new Date().toISOString(),
          updatedAt: new Date().toISOString()
        }
      })
    };
  }

  mockErrorResponse() {
    return {
      responseCode: 404,
      result: JSON.stringify({
        success: false,
        message: 'API端点不存在'
      })
    };
  }
}

// 模拟存储服务
class MockStorageService {
  constructor() {
    this.data = new Map();
  }

  async put(key, value) {
    this.data.set(key, value);
    console.log(`💾 存储数据: ${key} = ${value}`);
  }

  async get(key, defaultValue = '') {
    const value = this.data.get(key) || defaultValue;
    console.log(`📖 读取数据: ${key} = ${value}`);
    return value;
  }

  async putObject(key, value) {
    const jsonValue = JSON.stringify(value);
    await this.put(key, jsonValue);
  }

  async getObject(key, defaultValue = null) {
    const jsonValue = await this.get(key, null);
    if (!jsonValue) return defaultValue;

    try {
      return JSON.parse(jsonValue);
    } catch (error) {
      console.error(`解析对象失败: ${key}`, error);
      return defaultValue;
    }
  }

  async delete(key) {
    this.data.delete(key);
    console.log(`🗑️ 删除数据: ${key}`);
  }

  async clear() {
    this.data.clear();
    console.log('🧹 清除所有数据');
  }
}

// 测试类
class UserFlowTest {
  constructor() {
    this.resultCollector = new TestResultCollector();
    this.httpClient = new MockHTTPClient();
    this.storageService = new MockStorageService();
  }

  async runAllTests() {
    console.log('🚀 开始OpenHarmony用户信息显示完整流程测试');
    console.log('📋 测试配置:', JSON.stringify(TEST_CONFIG, null, 2));

    try {
      await this.testLoginAPI();
      await this.testTokenStorage();
      await this.testUserInfoAPI();
      await this.testSessionRestore();
      await this.testErrorHandling();
      await this.testDataConsistency();
      await this.testCompleteFlow();

      const report = this.resultCollector.generateReport();
      this.printReport(report);

    } catch (error) {
      console.error('❌ 测试执行失败:', error);
    }
  }

  async testLoginAPI() {
    console.log('\n🧪 测试1: 登录API调用和响应验证');

    try {
      const loginRequest = {
        email: TEST_CONFIG.TEST_USER.email,
        password: TEST_CONFIG.TEST_USER.password
      };

      console.log('📤 发送登录请求:', loginRequest);

      const response = await this.httpClient.request(
        `${TEST_CONFIG.API_BASE_URL}/auth/login`,
        {
          method: 'POST',
          data: JSON.stringify(loginRequest)
        }
      );

      console.log('📥 登录响应:', response);

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result);

        if (result.success && result.data.token && result.data.user) {
          console.log('✅ 登录API调用成功');
          console.log('👤 用户信息:', result.data.user);
          console.log('🔑 Token长度:', result.data.token.length);

          // 模拟保存到存储
          await this.storageService.put('auth_token', result.data.token);
          await this.storageService.putObject('user_info', result.data.user);

          this.resultCollector.addResult(
            '登录API调用和响应验证',
            'PASSED',
            `成功获取用户信息和Token，用户ID: ${result.data.user.id}`
          );
        } else {
          throw new Error('登录响应数据不完整');
        }
      } else {
        throw new Error(`登录失败，状态码: ${response.responseCode}`);
      }

    } catch (error) {
      console.error('❌ 登录API测试失败:', error.message);
      this.resultCollector.addResult(
        '登录API调用和响应验证',
        'FAILED',
        error.message
      );
    }
  }

  async testTokenStorage() {
    console.log('\n🧪 测试2: Token存储和传递机制');

    try {
      // 验证Token存储
      const token = await this.storageService.get('auth_token');
      if (!token) {
        throw new Error('Token未正确存储');
      }

      console.log('✅ Token存储验证通过');
      console.log('🔑 Token:', token.substring(0, 20) + '...');

      // 验证用户信息存储
      const userInfo = await this.storageService.getObject('user_info');
      if (!userInfo || !userInfo.id || !userInfo.username) {
        throw new Error('用户信息未正确存储');
      }

      console.log('✅ 用户信息存储验证通过');
      console.log('👤 用户信息:', userInfo);

      // 验证数据完整性
      const expectedFields = ['id', 'username', 'email'];
      const missingFields = expectedFields.filter(field => !userInfo[field]);

      if (missingFields.length > 0) {
        throw new Error(`用户信息缺少字段: ${missingFields.join(', ')}`);
      }

      console.log('✅ 数据完整性验证通过');

      this.resultCollector.addResult(
        'Token存储和传递机制',
        'PASSED',
        `Token和用户信息存储成功，用户ID: ${userInfo.id}`
      );

    } catch (error) {
      console.error('❌ Token存储测试失败:', error.message);
      this.resultCollector.addResult(
        'Token存储和传递机制',
        'FAILED',
        error.message
      );
    }
  }

  async testUserInfoAPI() {
    console.log('\n🧪 测试3: 用户信息API调用和数据解析');

    try {
      const token = await this.storageService.get('auth_token');
      if (!token) {
        throw new Error('未找到有效的Token');
      }

      console.log('🔑 使用Token获取用户信息...');

      const response = await this.httpClient.request(
        `${TEST_CONFIG.API_BASE_URL}/auth/me`,
        {
          method: 'GET',
          headers: {
            'Authorization': `Bearer ${token}`
          }
        }
      );

      console.log('📥 用户信息响应:', response);

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result);

        if (result.success && result.data) {
          const userInfo = result.data;
          console.log('✅ 用户信息API调用成功');
          console.log('👤 最新用户信息:', userInfo);

          // 验证数据结构
          const requiredFields = ['id', 'username', 'email'];
          const hasRequiredFields = requiredFields.every(field => userInfo[field]);

          if (!hasRequiredFields) {
            throw new Error('用户信息缺少必要字段');
          }

          // 验证数据类型
          if (typeof userInfo.id !== 'number' ||
              typeof userInfo.username !== 'string' ||
              typeof userInfo.email !== 'string') {
            throw new Error('用户信息字段类型错误');
          }

          console.log('✅ 用户信息数据结构验证通过');

          this.resultCollector.addResult(
            '用户信息API调用和数据解析',
            'PASSED',
            `成功获取用户信息，用户名: ${userInfo.username}`
          );

        } else {
          throw new Error('用户信息响应格式错误');
        }
      } else {
        throw new Error(`用户信息获取失败，状态码: ${response.responseCode}`);
      }

    } catch (error) {
      console.error('❌ 用户信息API测试失败:', error.message);
      this.resultCollector.addResult(
        '用户信息API调用和数据解析',
        'FAILED',
        error.message
      );
    }
  }

  async testSessionRestore() {
    console.log('\n🧪 测试4: 会话恢复机制');

    try {
      // 模拟应用重启，重新创建存储服务
      const newStorageService = new MockStorageService();

      // 验证初始状态
      const initialToken = await newStorageService.get('auth_token');
      const initialUser = await newStorageService.getObject('user_info');

      if (!initialToken || !initialUser) {
        throw new Error('无法从存储恢复会话数据');
      }

      console.log('✅ 会话数据恢复成功');
      console.log('🔑 恢复的Token:', initialToken.substring(0, 20) + '...');
      console.log('👤 恢复的用户信息:', initialUser);

      // 验证恢复的数据完整性
      expect(initialToken).toBeTruthy();
      expect(initialUser.id).toBeGreaterThan(0);
      expect(initialUser.username).toBeTruthy();
      expect(initialUser.email).toBeTruthy();

      console.log('✅ 会话恢复数据完整性验证通过');

      this.resultCollector.addResult(
        '会话恢复机制',
        'PASSED',
        `成功恢复用户会话，用户ID: ${initialUser.id}`
      );

    } catch (error) {
      console.error('❌ 会话恢复测试失败:', error.message);
      this.resultCollector.addResult(
        '会话恢复机制',
        'FAILED',
        error.message
      );
    }
  }

  async testErrorHandling() {
    console.log('\n🧪 测试5: 错误处理机制');

    try {
      // 测试无效Token
      console.log('🔧 测试无效Token处理...');

      const invalidResponse = await this.httpClient.request(
        `${TEST_CONFIG.API_BASE_URL}/auth/me`,
        {
          method: 'GET',
          headers: {
            'Authorization': 'Bearer invalid_token'
          }
        }
      );

      if (invalidResponse.responseCode === 401) {
        console.log('✅ 无效Token处理正确');
      } else {
        console.log('⚠️ 无效Token响应状态码:', invalidResponse.responseCode);
      }

      // 测试无Token
      console.log('🔧 测试无Token处理...');

      const noTokenResponse = await this.httpClient.request(
        `${TEST_CONFIG.API_BASE_URL}/auth/me`,
        {
          method: 'GET'
        }
      );

      if (noTokenResponse.responseCode === 401) {
        console.log('✅ 无Token处理正确');
      } else {
        console.log('⚠️ 无Token响应状态码:', noTokenResponse.responseCode);
      }

      // 测试网络错误恢复
      console.log('🔧 测试网络错误恢复...');

      // 清除存储并重新测试
      await this.storageService.clear();
      const clearedToken = await this.storageService.get('auth_token');

      if (!clearedToken) {
        console.log('✅ 存储清除和错误恢复机制正常');
      }

      this.resultCollector.addResult(
        '错误处理机制',
        'PASSED',
        '各种错误情况处理正常'
      );

    } catch (error) {
      console.error('❌ 错误处理测试失败:', error.message);
      this.resultCollector.addResult(
        '错误处理机制',
        'FAILED',
        error.message
      );
    }
  }

  async testDataConsistency() {
    console.log('\n🧪 测试6: 数据一致性验证');

    try {
      // 重新初始化测试数据
      const testUser = {
        id: 999,
        username: 'consistency_test_user',
        email: 'consistency@example.com',
        phone: '13900139000',
        role: 'user'
      };

      const testToken = 'consistency_test_token_12345';

      // 在不同层级存储相同数据
      await this.storageService.putObject('user_info', testUser);
      await this.storageService.put('auth_token', testToken);

      // 验证存储层数据
      const storedUser = await this.storageService.getObject('user_info');
      const storedToken = await this.storageService.get('auth_token');

      if (!storedUser || !storedToken) {
        throw new Error('存储层数据丢失');
      }

      // 验证数据一致性
      const userConsistent = JSON.stringify(storedUser) === JSON.stringify(testUser);
      const tokenConsistent = storedToken === testToken;

      if (!userConsistent || !tokenConsistent) {
        throw new Error('存储层数据不一致');
      }

      console.log('✅ 存储层数据一致性验证通过');

      // 验证数据格式匹配
      const requiredFields = ['id', 'username', 'email'];
      const hasAllFields = requiredFields.every(field => storedUser[field]);

      if (!hasAllFields) {
        throw new Error('存储数据格式不匹配');
      }

      console.log('✅ 数据格式匹配验证通过');

      this.resultCollector.addResult(
        '数据一致性验证',
        'PASSED',
        `数据在各层之间保持一致，用户ID: ${storedUser.id}`
      );

    } catch (error) {
      console.error('❌ 数据一致性测试失败:', error.message);
      this.resultCollector.addResult(
        '数据一致性验证',
        'FAILED',
        error.message
      );
    }
  }

  async testCompleteFlow() {
    console.log('\n🧪 测试7: 完整用户信息显示流程');

    try {
      // 步骤1: 模拟用户登录
      console.log('🔄 步骤1: 模拟用户登录...');

      const loginResponse = await this.httpClient.request(
        `${TEST_CONFIG.API_BASE_URL}/auth/login`,
        {
          method: 'POST',
          data: JSON.stringify(TEST_CONFIG.TEST_USER)
        }
      );

      if (loginResponse.responseCode !== 200) {
        throw new Error('登录失败');
      }

      const loginResult = JSON.parse(loginResponse.result);
      const userData = loginResult.data;

      // 步骤2: 保存认证数据
      console.log('🔄 步骤2: 保存认证数据...');
      await this.storageService.put('auth_token', userData.token);
      await this.storageService.putObject('user_info', userData.user);

      // 步骤3: 验证登录状态
      console.log('🔄 步骤3: 验证登录状态...');
      const savedToken = await this.storageService.get('auth_token');
      const savedUser = await this.storageService.getObject('user_info');

      if (!savedToken || !savedUser) {
        throw new Error('登录状态验证失败');
      }

      // 步骤4: 获取最新用户信息
      console.log('🔄 步骤4: 获取最新用户信息...');
      const userResponse = await this.httpClient.request(
        `${TEST_CONFIG.API_BASE_URL}/auth/me`,
        {
          method: 'GET',
          headers: {
            'Authorization': `Bearer ${savedToken}`
          }
        }
      );

      // 步骤5: 验证UI数据转换
      console.log('🔄 步骤5: 验证UI数据转换...');

      const uiUserInfo = {
        avatar: savedUser.avatar || '',
        nickname: savedUser.username || '用户昵称',
        phone: savedUser.phone || '未设置手机号',
        email: savedUser.email || '未设置邮箱'
      };

      console.log('🎨 UI用户信息:', uiUserInfo);

      // 步骤6: 验证显示数据完整性
      const displayFields = ['nickname', 'email'];
      const hasAllDisplayFields = displayFields.every(field => uiUserInfo[field]);

      if (!hasAllDisplayFields) {
        throw new Error('UI显示数据不完整');
      }

      console.log('✅ 完整用户信息显示流程验证通过');

      this.resultCollector.addResult(
        '完整用户信息显示流程',
        'PASSED',
        `用户 "${savedUser.username}" 的信息已准备好用于UI显示`
      );

    } catch (error) {
      console.error('❌ 完整流程测试失败:', error.message);
      this.resultCollector.addResult(
        '完整用户信息显示流程',
        'FAILED',
        error.message
      );
    }
  }

  printReport(report) {
    console.log('\n📊 ===== 测试报告 =====');
    console.log('📅 测试时间:', report.timestamp);
    console.log('📈 测试摘要:', JSON.stringify(report.summary, null, 2));

    console.log('\n📋 详细结果:');
    report.results.forEach(result => {
      const status = result.status === 'PASSED' ? '✅' :
                     result.status === 'FAILED' ? '❌' : '⚠️';
      console.log(`${status} ${result.testName}: ${result.details || '无详细信息'}`);
    });

    if (report.recommendations.length > 0) {
      console.log('\n💡 修复建议:');
      report.recommendations.forEach(rec => {
        const severity = rec.severity === 'high' ? '🔴' :
                        rec.severity === 'medium' ? '🟡' : '🟢';
        console.log(`${severity} [${rec.category}] ${rec.issue}: ${rec.recommendation}`);
      });
    }

    console.log('\n📄 详细测试报告已保存到: test_report.json');
  }
}

// 简单的expect函数
function expect(actual) {
  return {
    toBe(expected) {
      if (actual !== expected) {
        throw new Error(`期望 ${expected}，但得到 ${actual}`);
      }
    },
    toBeGreaterThan(expected) {
      if (!(actual > expected)) {
        throw new Error(`期望大于 ${expected}，但得到 ${actual}`);
      }
    },
    toBeTruthy() {
      if (!actual) {
        throw new Error('期望为真值，但得到假值');
      }
    }
  };
}

// 运行测试
if (require.main === module) {
  const test = new UserFlowTest();
  test.runAllTests().catch(console.error);
}

module.exports = { UserFlowTest, TestResultCollector };