#!/usr/bin/env node

/**
 * API响应模拟测试用例
 * 验证前端在不同API响应格式下的数据处理逻辑
 */

import { TestCase, TestUtils, MockAPIService } from './e2e-test-framework.js';

// 测试1: 标准API响应格式
class StandardAPIResponseTest extends TestCase {
  constructor() {
    super('标准API响应格式测试', '验证前端能正确处理标准API响应格式 {success: true, data: {items: [...]}}');
  }

  async execute() {
    const mockAPI = new MockAPIService();

    // 设置标准格式响应
    const mockResponse = TestUtils.createMockAPIResponse('standard');
    mockAPI.setMockResponse('/items', mockResponse);

    // 模拟API调用
    const response = await mockAPI.request('/items', 'mock_token');

    // 验证响应格式
    if (!response.success) {
      throw new Error('API响应success字段应为true');
    }

    if (!response.data) {
      throw new Error('API响应缺少data字段');
    }

    if (!response.data.items) {
      throw new Error('API响应data中缺少items字段');
    }

    if (!Array.isArray(response.data.items)) {
      throw new Error('API响应items应为数组格式');
    }

    // 验证数据完整性
    const items = response.data.items;
    if (items.length === 0) {
      throw new Error('模拟数据不应为空');
    }

    // 验证物品数据结构
    const firstItem = items[0];
    const requiredFields = ['id', 'name', 'category', 'quantity', 'unit', 'location', 'status'];
    for (const field of requiredFields) {
      if (!(field in firstItem)) {
        throw new Error(`物品缺少必要字段: ${field}`);
      }
    }

    // 验证统计数据计算
    const stats = TestUtils.calculateStats(items);
    if (stats.totalItems !== items.length) {
      throw new Error(`总物品数计算错误: 期望 ${items.length}, 实际 ${stats.totalItems}`);
    }

    if (stats.categories < 1) {
      throw new Error('分类数量计算错误');
    }

    this.details = {
      responseFormat: 'standard',
      itemsCount: items.length,
      categoriesCount: stats.categories,
      expiringCount: stats.expiringSoon,
      stats: stats
    };

    TestUtils.log(`标准API响应测试通过: ${items.length}个物品, ${stats.categories}个分类`, 'success');
  }
}

// 测试2: 数组格式API响应
class ArrayAPIResponseTest extends TestCase {
  constructor() {
    super('数组格式API响应测试', '验证前端能正确处理直接返回数组的API响应格式');
  }

  async execute() {
    const mockAPI = new MockAPIService();

    // 设置数组格式响应
    const mockResponse = TestUtils.createMockAPIResponse('array');
    mockAPI.setMockResponse('/items', mockResponse);

    // 模拟API调用
    const response = await mockAPI.request('/items', 'mock_token');

    // 验证响应格式
    if (!response.success) {
      throw new Error('API响应success字段应为true');
    }

    if (!Array.isArray(response.data)) {
      throw new Error('API响应data应为数组格式');
    }

    // 验证数据完整性
    const items = response.data;
    if (items.length === 0) {
      throw new Error('模拟数据不应为空');
    }

    // 验证物品状态计算
    let invalidStatusCount = 0;
    items.forEach(item => {
      const calculatedStatus = TestUtils.calculateItemStatus(item);
      if (calculatedStatus !== item.status) {
        invalidStatusCount++;
        TestUtils.log(`物品状态不一致: ${item.name} - 期望: ${item.status}, 实际: ${calculatedStatus}`, 'warn');
      }
    });

    this.details = {
      responseFormat: 'array',
      itemsCount: items.length,
      invalidStatusCount,
      statusConsistency: invalidStatusCount === 0,
      items: items.map(item => ({
        name: item.name,
        category: item.category,
        status: item.status,
        calculatedStatus: TestUtils.calculateItemStatus(item)
      }))
    };

    if (invalidStatusCount > 0) {
      throw new Error(`${invalidStatusCount} 个物品状态计算不一致`);
    }

    TestUtils.log(`数组API响应测试通过: ${items.length}个物品`, 'success');
  }
}

// 测试3: 直接数组格式API响应
class DirectArrayAPIResponseTest extends TestCase {
  constructor() {
    super('直接数组格式API响应测试', '验证前端能正确处理直接返回物品数组的API响应');
  }

  async execute() {
    const mockAPI = new MockAPIService();

    // 设置直接数组格式响应
    const mockResponse = TestUtils.createMockAPIResponse('direct');
    mockAPI.setMockResponse('/items', mockResponse);

    // 模拟API调用
    const response = await mockAPI.request('/items', 'mock_token');

    // 验证响应格式
    if (!Array.isArray(response)) {
      throw new Error('API响应应为直接数组格式');
    }

    // 验证数据完整性
    const items = response;
    if (items.length === 0) {
      throw new Error('模拟数据不应为空');
    }

    // 验证统计数据计算
    const stats = TestUtils.calculateStats(items);
    const categoryStats = TestUtils.calculateCategoryStats(items);

    this.details = {
      responseFormat: 'direct',
      itemsCount: items.length,
      stats: stats,
      categoryStats: categoryStats,
      itemsSample: items.slice(0, 3)
    };

    TestUtils.log(`直接数组API响应测试通过: ${items.length}个物品, ${stats.categories}个分类`, 'success');
  }
}

// 测试4: 空数据API响应
class EmptyDataAPIResponseTest extends TestCase {
  constructor() {
    super('空数据API响应测试', '验证前端能正确处理空数据的API响应');
  }

  async execute() {
    const mockAPI = new MockAPIService();

    // 设置空数据响应
    const mockResponse = TestUtils.createMockAPIResponse('empty');
    mockAPI.setMockResponse('/items', mockResponse);

    // 模拟API调用
    const response = await mockAPI.request('/items', 'mock_token');

    // 验证响应格式
    if (!response.success) {
      throw new Error('API响应success字段应为true');
    }

    if (!response.data) {
      throw new Error('API响应缺少data字段');
    }

    if (!response.data.items) {
      throw new Error('API响应data中缺少items字段');
    }

    // 验证空数据处理
    const items = response.data.items;
    if (!Array.isArray(items)) {
      throw new Error('items应为数组格式');
    }

    if (items.length !== 0) {
      throw new Error('期望空数组，但返回了数据');
    }

    // 验证空数据统计计算
    const stats = TestUtils.calculateStats(items);
    if (stats.totalItems !== 0) {
      throw new Error('空数据统计计算错误');
    }

    if (stats.categories !== 0) {
      throw new Error('空数据分类统计应为0');
    }

    this.details = {
      responseFormat: 'empty',
      itemsCount: 0,
      stats: stats,
      handlesEmptyData: true
    };

    TestUtils.log('空数据API响应测试通过: 正确处理0个物品', 'success');
  }
}

// 测试5: 错误API响应
class ErrorAPIResponseTest extends TestCase {
  constructor() {
    super('错误API响应测试', '验证前端能正确处理API错误响应');
  }

  async execute() {
    const mockAPI = new MockAPIService();

    // 设置错误响应
    const mockResponse = TestUtils.createMockAPIResponse('error');
    mockAPI.setMockResponse('/items', mockResponse, { shouldFail: true });

    // 模拟API调用，应该抛出错误
    let errorCaught = false;
    let errorMessage = '';

    try {
      await mockAPI.request('/items', 'mock_token');
    } catch (error) {
      errorCaught = true;
      errorMessage = error.message;
    }

    if (!errorCaught) {
      throw new Error('API应该抛出错误，但没有');
    }

    this.details = {
      responseFormat: 'error',
      errorCaught: true,
      errorMessage: errorMessage,
      handlesError: true
    };

    TestUtils.log(`错误API响应测试通过: 正确捕获错误 - ${errorMessage}`, 'success');
  }
}

// 测试6: 混合状态物品数据测试
class MixedStatusItemsTest extends TestCase {
  constructor() {
    super('混合状态物品数据测试', '验证前端能正确处理各种状态的物品数据');
  }

  async execute() {
    const mockAPI = new MockAPIService();

    // 创建包含各种状态的混合数据
    const mixedItems = [
      { id: 1, name: '新鲜苹果', category: 'food', quantity: 10, unit: '个', location: '厨房', status: 'normal', createdAt: '2024-01-15T10:30:00Z', expiryDate: '2024-02-15T10:30:00Z' },
      { id: 2, name: '过期牛奶', category: 'food', quantity: 0, unit: '盒', location: '冰箱', status: 'used_up', createdAt: '2024-01-20T14:20:00Z', expiryDate: '2024-01-25T14:20:00Z' },
      { id: 3, name: '即将过期面包', category: 'food', quantity: 1, unit: '袋', location: '厨房', status: 'expiring', createdAt: '2024-01-25T09:15:00Z', expiryDate: '2024-01-30T09:15:00Z' },
      { id: 4, name: '已过期药品', category: 'medicine', quantity: 1, unit: '盒', location: '药箱', status: 'expired', createdAt: '2024-01-12T08:00:00Z', expiryDate: '2024-01-20T08:00:00Z' },
      { id: 5, name: '正常洗面奶', category: 'cosmetics', quantity: 1, unit: '瓶', location: '浴室', status: 'normal', createdAt: '2023-11-15T11:30:00Z', expiryDate: '2024-12-15T11:30:00Z' },
    ];

    const mockResponse = TestUtils.createMockAPIResponse('standard', mixedItems);
    mockAPI.setMockResponse('/items', mockResponse);

    // 模拟API调用
    const response = await mockAPI.request('/items', 'mock_token');

    // 验证数据
    const items = response.data.items;
    const stats = TestUtils.calculateStats(items);

    // 验证各种状态都存在
    const statusCounts = {
      normal: items.filter(item => item.status === 'normal').length,
      expiring: items.filter(item => item.status === 'expiring').length,
      expired: items.filter(item => item.status === 'expired').length,
      used_up: items.filter(item => item.status === 'used_up').length
    };

    this.details = {
      responseFormat: 'mixed',
      itemsCount: items.length,
      statusCounts: statusCounts,
      stats: stats,
      items: items.map(item => ({
        name: item.name,
        category: item.category,
        status: item.status,
        calculatedStatus: TestUtils.calculateItemStatus(item)
      }))
    };

    // 验证统计准确性
    if (stats.totalItems !== items.length) {
      throw new Error(`总物品数统计错误: 期望 ${items.length}, 实际 ${stats.totalItems}`);
    }

    if (stats.expiringSoon !== statusCounts.expiring) {
      throw new Error(`即将到期物品统计错误: 期望 ${statusCounts.expiring}, 实际 ${stats.expiringSoon}`);
    }

    if (stats.expired !== statusCounts.expired) {
      throw new Error(`已过期物品统计错误: 期望 ${statusCounts.expired}, 实际 ${stats.expired}`);
    }

    TestUtils.log(`混合状态物品数据测试通过: ${items.length}个物品, 状态分布正常:${statusCounts.normal}, 即将过期:${statusCounts.expiring}, 已过期:${statusCounts.expired}, 已用完:${statusCounts.used_up}`, 'success');
  }
}

// 测试7: 大数据量API响应测试
class LargeDataVolumeTest extends TestCase {
  constructor() {
    super('大数据量API响应测试', '验证前端能正确处理大量物品数据');
  }

  async execute() {
    const mockAPI = new MockAPIService();

    // 创建大量测试数据
    const largeItems = [];
    const categories = ['food', 'medicine', 'cosmetics', 'cleaning', 'other'];
    const statuses = ['normal', 'expiring', 'expired', 'used_up'];
    const locations = ['厨房', '冰箱', '药箱', '浴室', '梳妆台', '客厅', '卧室'];

    for (let i = 1; i <= 100; i++) {
      const category = categories[Math.floor(Math.random() * categories.length)];
      const status = statuses[Math.floor(Math.random() * statuses.length)];
      const location = locations[Math.floor(Math.random() * locations.length)];

      largeItems.push({
        id: i,
        name: `物品${i}`,
        category: category,
        quantity: Math.floor(Math.random() * 20) + 1,
        unit: '个',
        location: location,
        status: status,
        createdAt: new Date(Date.now() - Math.random() * 30 * 24 * 60 * 60 * 1000).toISOString(),
        expiryDate: new Date(Date.now() + Math.random() * 365 * 24 * 60 * 60 * 1000).toISOString()
      });
    }

    const mockResponse = TestUtils.createMockAPIResponse('standard', largeItems);
    mockAPI.setMockResponse('/items', mockResponse);

    // 模拟API调用
    const response = await mockAPI.request('/items', 'mock_token');

    // 验证数据
    const items = response.data.items;
    const stats = TestUtils.calculateStats(items);

    if (items.length !== 100) {
      throw new Error(`期望100个物品，实际返回${items.length}个`);
    }

    // 验证大数据量下的统计性能
    const startTime = Date.now();
    const categoryStats = TestUtils.calculateCategoryStats(items);
    const endTime = Date.now();
    const calculationTime = endTime - startTime;

    this.details = {
      responseFormat: 'large',
      itemsCount: items.length,
      stats: stats,
      categoryStats: categoryStats,
      calculationTime: calculationTime,
      performance: calculationTime < 1000 ? 'good' : 'slow'
    };

    if (calculationTime > 1000) {
      TestUtils.log(`大数据量计算性能警告: ${calculationTime}ms`, 'warn');
    }

    TestUtils.log(`大数据量API响应测试通过: ${items.length}个物品, 统计计算耗时${calculationTime}ms`, 'success');
  }
}

// 导出所有测试用例
export {
  StandardAPIResponseTest,
  ArrayAPIResponseTest,
  DirectArrayAPIResponseTest,
  EmptyDataAPIResponseTest,
  ErrorAPIResponseTest,
  MixedStatusItemsTest,
  LargeDataVolumeTest
};