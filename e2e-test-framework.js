#!/usr/bin/env node

/**
 * 端到端测试框架 - 验证统计数据显示问题
 * 模拟真实场景下的完整数据流程测试
 */

import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

// ES模块中的__dirname替代方案
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// 测试工具类
class TestUtils {
  // 模拟API响应
  static createMockAPIResponse(type = 'standard', items = []) {
    const mockItems = items.length > 0 ? items : [
      { id: 1, name: '苹果', category: 'food', quantity: 10, unit: '个', location: '厨房', status: 'normal', createdAt: '2024-01-15T10:30:00Z', expiryDate: '2024-02-15T10:30:00Z' },
      { id: 2, name: '牛奶', category: 'food', quantity: 2, unit: '盒', location: '冰箱', status: 'expiring', createdAt: '2024-01-20T14:20:00Z', expiryDate: '2024-01-28T14:20:00Z' },
      { id: 3, name: '面包', category: 'food', quantity: 1, unit: '袋', location: '厨房', status: 'normal', createdAt: '2024-01-25T09:15:00Z', expiryDate: '2024-02-05T09:15:00Z' },
      { id: 4, name: '感冒药', category: 'medicine', quantity: 1, unit: '盒', location: '药箱', status: 'normal', createdAt: '2024-01-12T08:00:00Z', expiryDate: '2025-01-12T08:00:00Z' },
      { id: 5, name: '洗面奶', category: 'cosmetics', quantity: 1, unit: '瓶', location: '浴室', status: 'expiring', createdAt: '2023-11-15T11:30:00Z', expiryDate: '2024-02-15T11:30:00Z' },
    ];

    switch (type) {
      case 'standard':
        return {
          success: true,
          data: {
            items: mockItems,
            total: mockItems.length,
            page: 1,
            limit: 1000
          },
          message: '获取物品列表成功'
        };
      case 'array':
        return {
          success: true,
          data: mockItems,
          message: '获取物品列表成功'
        };
      case 'direct':
        return mockItems;
      case 'empty':
        return {
          success: true,
          data: {
            items: [],
            total: 0,
            page: 1,
            limit: 1000
          },
          message: '暂无物品数据'
        };
      case 'error':
        return {
          success: false,
          error: '服务器内部错误',
          message: '获取物品列表失败'
        };
      default:
        return this.createMockAPIResponse('standard', items);
    }
  }

  // 模拟认证令牌
  static createMockToken() {
    return 'mock_jwt_token_' + Date.now();
  }

  // 模拟用户数据
  static createMockUser() {
    return {
      id: 1,
      username: 'test_user',
      email: 'test@example.com',
      role: 'user',
      createdAt: '2024-01-01T00:00:00Z',
      updatedAt: '2024-01-01T00:00:00Z'
    };
  }

  // 验证物品状态计算
  static calculateItemStatus(item) {
    if (item.status) {
      switch (item.status) {
        case 'expired': return 'expired';
        case 'expiring': return 'expiring';
        case 'normal': return 'normal';
        case 'used_up': return 'used_up';
        default: break;
      }
    }

    // 基于数量和有效期计算
    const quantity = typeof item.quantity === 'string' ? parseFloat(item.quantity) : item.quantity || 1;
    if (quantity <= 0) return 'used_up';

    if (item.expiryDate) {
      const now = new Date();
      const expiry = new Date(item.expiryDate);
      const diffTime = expiry.getTime() - now.getTime();
      const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

      if (diffDays < 0) return 'expired';
      if (diffDays <= 7) return 'expiring';
    }

    return 'normal';
  }

  // 验证统计数据计算
  static calculateStats(items) {
    const totalItems = items.length;
    const categories = new Set(items.map(item => item.category)).size;
    const expiringSoon = items.filter(item =>
      item.status === 'expiring' || item.status === 'expiring_soon'
    ).length;
    const expired = items.filter(item => item.status === 'expired').length;
    const normal = items.filter(item => item.status === 'normal').length;
    const usedUp = items.filter(item => item.status === 'used_up').length;

    // 计算使用天数
    let daysUsed = 0;
    if (items.length > 0) {
      const oldestItem = items.reduce((oldest, item) => {
        const oldestDate = new Date(oldest.createdAt);
        const currentDate = new Date(item.createdAt);
        return currentDate < oldestDate ? item : oldest;
      }, items[0]);

      const oldestDate = new Date(oldestItem.createdAt);
      const now = new Date();
      const diffTime = Math.abs(now.getTime() - oldestDate.getTime());
      daysUsed = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    }

    return {
      totalItems,
      categories,
      expiringSoon,
      expired,
      normal,
      usedUp,
      daysUsed
    };
  }

  // 验证分类统计
  static calculateCategoryStats(items) {
    const categoryMap = new Map();

    items.forEach(item => {
      const category = item.category || 'other';
      const count = categoryMap.get(category) || 0;
      categoryMap.set(category, count + 1);
    });

    const stats = [];
    const colors = ['#3B82F6', '#10B981', '#F59E0B', '#EF4444', '#6B7280'];
    let colorIndex = 0;

    categoryMap.forEach((count, category) => {
      const percentage = items.length > 0 ? Math.round((count / items.length) * 100) : 0;
      stats.push({
        name: this.getCategoryName(category),
        count,
        percentage,
        color: colors[colorIndex % colors.length]
      });
      colorIndex++;
    });

    return stats.sort((a, b) => b.count - a.count);
  }

  // 获取分类中文名称
  static getCategoryName(category) {
    const names = {
      'food': '食品',
      'medicine': '药品',
      'cosmetics': '化妆品',
      'cleaning': '清洁用品',
      'other': '其他'
    };
    return names[category] || category;
  }

  // 生成测试报告
  static generateReport(testResults) {
    const report = {
      timestamp: new Date().toISOString(),
      summary: {
        total: testResults.length,
        passed: testResults.filter(r => r.status === 'passed').length,
        failed: testResults.filter(r => r.status === 'failed').length,
        skipped: testResults.filter(r => r.status === 'skipped').length
      },
      results: testResults,
      recommendations: []
    };

    // 生成建议
    if (report.summary.failed > 0) {
      report.recommendations.push({
        type: 'critical',
        message: `${report.summary.failed} 个测试失败，需要立即修复`
      });
    }

    return report;
  }

  // 日志记录
  static log(message, level = 'info') {
    const timestamp = new Date().toISOString();
    const logMessage = `[${timestamp}] [${level.toUpperCase()}] ${message}`;
    console.log(logMessage);

    // 写入日志文件
    const logFile = path.join(__dirname, 'test-results', 'test.log');
    fs.mkdirSync(path.dirname(logFile), { recursive: true });
    fs.appendFileSync(logFile, logMessage + '\n');
  }
}

// 测试用例基类
class TestCase {
  constructor(name, description) {
    this.name = name;
    this.description = description;
    this.status = 'pending';
    this.startTime = null;
    this.endTime = null;
    this.duration = 0;
    this.error = null;
    this.details = {};
  }

  async run() {
    this.startTime = Date.now();
    try {
      TestUtils.log(`开始测试: ${this.name}`, 'info');
      await this.execute();
      this.status = 'passed';
      TestUtils.log(`测试通过: ${this.name}`, 'success');
    } catch (error) {
      this.status = 'failed';
      this.error = error.message;
      TestUtils.log(`测试失败: ${this.name} - ${error.message}`, 'error');
    } finally {
      this.endTime = Date.now();
      this.duration = this.endTime - this.startTime;
    }
  }

  async execute() {
    throw new Error('子类必须实现execute方法');
  }

  getResult() {
    return {
      name: this.name,
      description: this.description,
      status: this.status,
      duration: this.duration,
      error: this.error,
      details: this.details
    };
  }
}

// 模拟API服务
class MockAPIService {
  constructor() {
    this.responses = new Map();
    this.requests = [];
    this.delay = 100; // 模拟网络延迟
  }

  // 设置模拟响应
  setMockResponse(endpoint, response, options = {}) {
    this.responses.set(endpoint, {
      response,
      delay: options.delay || this.delay,
      shouldFail: options.shouldFail || false,
      statusCode: options.statusCode || 200
    });
  }

  // 模拟API请求
  async request(endpoint, token = null) {
    const requestInfo = {
      endpoint,
      token: token ? `${token.substring(0, 10)}...` : null,
      timestamp: new Date().toISOString()
    };
    this.requests.push(requestInfo);

    const mockConfig = this.responses.get(endpoint);
    if (!mockConfig) {
      throw new Error(`未找到模拟响应配置: ${endpoint}`);
    }

    // 模拟网络延迟
    if (mockConfig.delay > 0) {
      await new Promise(resolve => setTimeout(resolve, mockConfig.delay));
    }

    if (mockConfig.shouldFail) {
      throw new Error(mockConfig.response || 'API请求失败');
    }

    return mockConfig.response;
  }

  // 获取请求历史
  getRequests() {
    return this.requests;
  }

  // 清除历史
  clearHistory() {
    this.requests = [];
  }
}

// 模拟认证服务
class MockAuthService {
  constructor() {
    this.currentUser = null;
    this.currentToken = null;
    this.users = new Map();
  }

  // 模拟登录
  async login(credentials) {
    const user = {
      id: 1,
      username: credentials.email,
      email: credentials.email,
      role: 'user',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };

    const token = TestUtils.createMockToken();

    this.currentUser = user;
    this.currentToken = token;

    return { user, token };
  }

  // 模拟获取当前用户
  async getCurrentUser(token) {
    if (!this.currentToken || this.currentToken !== token) {
      throw new Error('认证失败');
    }
    return this.currentUser;
  }

  // 模拟验证令牌
  validateToken(token) {
    return this.currentToken === token;
  }

  // 清除认证状态
  logout() {
    this.currentUser = null;
    this.currentToken = null;
  }
}

// 模拟存储服务
class MockStorageService {
  constructor() {
    this.data = new Map();
  }

  async get(key) {
    return this.data.get(key);
  }

  async set(key, value) {
    this.data.set(key, value);
  }

  async delete(key) {
    this.data.delete(key);
  }

  async clear() {
    this.data.clear();
  }

  // 模拟持久化存储
  async saveToFile(filename) {
    const data = Object.fromEntries(this.data);
    const filePath = path.join(__dirname, 'test-results', filename);
    fs.mkdirSync(path.dirname(filePath), { recursive: true });
    fs.writeFileSync(filePath, JSON.stringify(data, null, 2));
  }

  async loadFromFile(filename) {
    const filePath = path.join(__dirname, 'test-results', filename);
    if (fs.existsSync(filePath)) {
      const data = JSON.parse(fs.readFileSync(filePath, 'utf8'));
      this.data = new Map(Object.entries(data));
    }
  }
}

// 测试运行器
class TestRunner {
  constructor() {
    this.testCases = [];
    this.results = [];
    this.apiService = new MockAPIService();
    this.authService = new MockAuthService();
    this.storageService = new MockStorageService();
  }

  // 添加测试用例
  addTest(testCase) {
    this.testCases.push(testCase);
  }

  // 运行所有测试
  async runAll() {
    TestUtils.log('开始运行端到端测试套件', 'info');
    TestUtils.log(`总共 ${this.testCases.length} 个测试用例`, 'info');

    for (const testCase of this.testCases) {
      try {
        await testCase.run();
        this.results.push(testCase.getResult());
      } catch (error) {
        TestUtils.log(`测试执行异常: ${testCase.name} - ${error.message}`, 'error');
        this.results.push({
          name: testCase.name,
          description: testCase.description,
          status: 'failed',
          duration: 0,
          error: error.message,
          details: {}
        });
      }
    }

    const report = TestUtils.generateReport(this.results);
    await this.saveResults(report);

    return report;
  }

  // 保存测试结果
  async saveResults(report) {
    const resultsDir = path.join(__dirname, 'test-results');
    fs.mkdirSync(resultsDir, { recursive: true });

    const reportPath = path.join(resultsDir, 'e2e-test-report.json');
    fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));

    TestUtils.log(`测试报告已保存到: ${reportPath}`, 'info');
    TestUtils.log(`测试结果: ${report.summary.passed} 通过, ${report.summary.failed} 失败, ${report.summary.skipped} 跳过`, 'info');
  }

  // 获取测试服务
  getServices() {
    return {
      apiService: this.apiService,
      authService: this.authService,
      storageService: this.storageService
    };
  }
}

// 导出测试框架
export {
  TestUtils,
  TestCase,
  MockAPIService,
  MockAuthService,
  MockStorageService,
  TestRunner
};