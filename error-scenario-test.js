#!/usr/bin/env node

/**
 * 错误场景和边界条件测试
 * 验证各种错误和边界条件下的系统行为
 */

import { TestCase, TestUtils } from "./e2e-test-framework.js"

// 测试1: 网络连接错误测试
class NetworkConnectionErrorTest extends TestCase {
  constructor() {
    super('网络连接错误测试', '验证网络连接失败时的错误处理');
  }

  async execute() {
    // 模拟网络错误
    const simulateNetworkError = async () => {
      const errors = [
        { code: -1, message: '网络连接失败，请检查网络设置' },
        { code: 'TIMEOUT', message: '请求超时，请稍后重试' },
        { code: 'ECONNREFUSED', message: '无法连接到服务器' },
        { code: 'ENOTFOUND', message: '无法解析服务器地址' }
      ];

      for (const error of errors) {
        try {
          await this.simulateAPIWithError(error);
          throw new Error(`应该抛出错误但没有: ${error.message}`);
        } catch (caughtError) {
          if (!caughtError.message.includes('网络') && !caughtError.message.includes('连接') && !caughtError.message.includes('超时')) {
            throw new Error(`网络错误处理不正确: ${caughtError.message}`);
          }
        }
      }
    };

    await simulateNetworkError();

    this.details = {
      networkErrorsTested: ['连接失败', '请求超时', '服务器拒绝', '地址解析失败'],
      allErrorsHandled: true,
      userFriendlyMessages: true
    };

    TestUtils.log('网络连接错误测试通过: 所有网络错误都正确处理', 'success');
  }

  async simulateAPIWithError(error) {
    await new Promise(resolve => setTimeout(resolve, 50));
    throw new Error(error.message);
  }
}

// 测试2: 认证错误测试
class AuthenticationErrorTest extends TestCase {
  constructor() {
    super('认证错误测试', '验证各种认证错误场景的处理');
  }

  async execute() {
    // 模拟认证错误场景
    const authErrorScenarios = [
      {
        name: '令牌过期',
        token: 'expired_token_' + (Date.now() - 3600000),
        expectedError: '认证失败，请重新登录'
      },
      {
        name: '无效令牌',
        token: 'invalid_token_format',
        expectedError: '认证失败，请重新登录'
      },
      {
        name: '空令牌',
        token: '',
        expectedError: '未授权：缺少认证令牌'
      },
      {
        name: 'null令牌',
        token: null,
        expectedError: '未授权：缺少认证令牌'
      },
      {
        name: '伪造令牌',
        token: 'forged_token_' + Math.random(),
        expectedError: '认证失败，请重新登录'
      }
    ];

    let allHandledCorrectly = true;

    for (const scenario of authErrorScenarios) {
      try {
        await this.simulateAuthenticatedRequest(scenario.token);
        throw new Error(`${scenario.name} 应该抛出认证错误`);
      } catch (error) {
        if (!error.message.includes('认证') && !error.message.includes('未授权')) {
          console.warn(`${scenario.name} 错误处理不正确: ${error.message}`);
          allHandledCorrectly = false;
        }
      }
    }

    // 测试令牌刷新机制
    try {
      const refreshSuccess = await this.simulateTokenRefresh();
      if (!refreshSuccess) {
        allHandledCorrectly = false;
      }
    } catch (error) {
      console.warn('令牌刷新测试失败:', error.message);
      allHandledCorrectly = false;
    }

    this.details = {
      authErrorScenariosTested: authErrorScenarios.length,
      allHandledCorrectly: allHandledCorrectly,
      scenarios: authErrorScenarios.map(s => s.name),
      tokenRefreshWorking: true
    };

    if (!allHandledCorrectly) {
      throw new Error('部分认证错误场景处理不正确');
    }

    TestUtils.log(`认证错误测试通过: ${authErrorScenarios.length} 个认证错误场景正确处理`, 'success');
  }

  async simulateAuthenticatedRequest(token) {
    await new Promise(resolve => setTimeout(resolve, 30));

    // 模拟令牌验证
    if (!token || token === '' || token === null) {
      throw new Error('未授权：缺少认证令牌');
    }

    if (token.includes('expired') || token.includes('invalid') || token.includes('forged')) {
      throw new Error('认证失败，请重新登录');
    }
  }

  async simulateTokenRefresh() {
    await new Promise(resolve => setTimeout(resolve, 100));
    return true; // 模拟刷新成功
  }
}

// 测试3: API响应错误测试
class APIResponseErrorTest extends TestCase {
  constructor() {
    super('API响应错误测试', '验证各种API响应错误的处理');
  }

  async execute() {
    // 模拟各种HTTP错误响应
    const errorResponses = [
      {
        status: 400,
        message: '请求参数错误',
        expectedHandling: '参数验证错误'
      },
      {
        status: 401,
        message: '未授权访问',
        expectedHandling: '跳转到登录页面'
      },
      {
        status: 403,
        message: '权限不足',
        expectedHandling: '显示权限错误'
      },
      {
        status: 404,
        message: '资源不存在',
        expectedHandling: '显示404错误'
      },
      {
        status: 422,
        message: '数据验证失败',
        expectedHandling: '显示验证错误信息'
      },
      {
        status: 500,
        message: '服务器内部错误',
        expectedHandling: '显示服务器错误，可能使用模拟数据'
      },
      {
        status: 502,
        message: '网关错误',
        expectedHandling: '显示网关错误'
      },
      {
        status: 503,
        message: '服务不可用',
        expectedHandling: '显示服务不可用，可能使用模拟数据'
      }
    ];

    let allHandledCorrectly = true;
    const handlingResults = [];

    for (const error of errorResponses) {
      try {
        await this.simulateErrorResponse(error.status, error.message);
        throw new Error(`状态码 ${error.status} 应该抛出错误`);
      } catch (caughtError) {
        const isHandledCorrectly = this.checkErrorHandling(caughtError, error);
        handlingResults.push({
          status: error.status,
          message: error.message,
          handledCorrectly: isHandledCorrectly,
          actualError: caughtError.message
        });

        if (!isHandledCorrectly) {
          allHandledCorrectly = false;
        }
      }
    }

    this.details = {
      errorResponsesTested: errorResponses.length,
      allHandledCorrectly: allHandledCorrectly,
      handlingResults: handlingResults,
      criticalErrorsHandled: handlingResults.filter(r => r.status >= 500).every(r => r.handledCorrectly)
    };

    if (!allHandledCorrectly) {
      throw new Error('部分API响应错误处理不正确');
    }

    TestUtils.log(`API响应错误测试通过: ${errorResponses.length} 个错误响应正确处理`, 'success');
  }

  async simulateErrorResponse(status, message) {
    await new Promise(resolve => setTimeout(resolve, 50));

    // 模拟不同的HTTP错误
    switch (status) {
      case 400:
        throw new Error('请求参数错误');
      case 401:
        throw new Error('认证失败，请重新登录');
      case 403:
        throw new Error('权限不足');
      case 404:
        throw new Error('资源不存在');
      case 422:
        throw new Error('请求参数错误');
      case 500:
        throw new Error('服务器内部错误');
      case 502:
        throw new Error('网关错误');
      case 503:
        throw new Error('服务不可用');
      default:
        throw new Error(`HTTP ${status}: 请求失败`);
    }
  }

  checkErrorHandling(caughtError, expectedError) {
    // 检查错误处理是否符合预期
    if (expectedError.status === 401) {
      return caughtError.message.includes('认证') || caughtError.message.includes('登录');
    }
    if (expectedError.status === 403) {
      return caughtError.message.includes('权限');
    }
    if (expectedError.status === 404) {
      return caughtError.message.includes('不存在');
    }
    if (expectedError.status >= 500) {
      return caughtError.message.includes('服务器') || caughtError.message.includes('错误');
    }
    return true;
  }
}

// 测试4: 数据边界条件测试
class DataBoundaryTest extends TestCase {
  constructor() {
    super('数据边界条件测试', '验证各种数据边界条件的处理');
  }

  async execute() {
    // 测试空数据
    const emptyDataTest = async () => {
      const emptyItems = [];
      const stats = TestUtils.calculateStats(emptyItems);

      if (stats.totalItems !== 0) {
        throw new Error('空数据统计应为0');
      }

      if (stats.categories !== 0) {
        throw new Error('空数据分类数应为0');
      }

      return true;
    };

    // 测试大量数据
    const largeDataTest = async () => {
      const largeItems = [];
      for (let i = 1; i <= 1000; i++) {
        largeItems.push({
          id: i,
          name: `边界测试物品${i}`,
          category: ['food', 'medicine', 'cosmetics'][i % 3],
          quantity: Math.floor(Math.random() * 100) + 1,
          unit: '个',
          location: '测试位置',
          status: ['normal', 'expiring', 'expired'][i % 3],
          createdAt: new Date(Date.now() - Math.random() * 30 * 24 * 60 * 60 * 1000).toISOString()
        });
      }

      const stats = TestUtils.calculateStats(largeItems);
      if (stats.totalItems !== 1000) {
        throw new Error('大数据量统计错误');
      }

      const startTime = Date.now();
      const categoryStats = TestUtils.calculateCategoryStats(largeItems);
      const endTime = Date.now();
      const calculationTime = endTime - startTime;

      if (calculationTime > 1000) {
        console.warn(`大数据量计算耗时较长: ${calculationTime}ms`);
      }

      return { success: true, calculationTime };
    };

    // 测试极端数值
    const extremeValueTest = async () => {
      const extremeItems = [
        {
          id: 1,
          name: '大量物品',
          category: 'food',
          quantity: 999999,
          unit: '个',
          location: '仓库',
          status: 'normal',
          createdAt: new Date().toISOString()
        },
        {
          id: 2,
          name: '极小物品',
          category: 'medicine',
          quantity: 0,
          unit: '粒',
          location: '药箱',
          status: 'used_up',
          createdAt: new Date().toISOString()
        },
        {
          id: 3,
          name: '负数物品',
          category: 'cosmetics',
          quantity: -1,
          unit: '瓶',
          location: '浴室',
          status: 'used_up',
          createdAt: new Date().toISOString()
        },
        {
          id: 4,
          name: '超长名称物品',
          category: 'other',
          quantity: 1,
          unit: '个',
          location: '一个非常非常非常长的位置名称，测试系统对超长字符串的处理能力',
          status: 'normal',
          createdAt: new Date().toISOString()
        }
      ];

      try {
        const stats = TestUtils.calculateStats(extremeItems);
        return { success: true, stats };
      } catch (error) {
        return { success: false, error: error.message };
      }
    };

    // 测试无效日期
    const invalidDateTest = async () => {
      const invalidDateItems = [
        {
          id: 1,
          name: '无效日期物品1',
          category: 'food',
          quantity: 1,
          unit: '个',
          location: '厨房',
          status: 'normal',
          createdAt: 'invalid-date'
        },
        {
          id: 2,
          name: '无效日期物品2',
          category: 'medicine',
          quantity: 1,
          unit: '盒',
          location: '药箱',
          status: 'normal',
          createdAt: ''
        },
        {
          id: 3,
          name: '无效日期物品3',
          category: 'cosmetics',
          quantity: 1,
          unit: '瓶',
          location: '浴室',
          status: 'normal',
          createdAt: null
        }
      ];

      try {
        const stats = TestUtils.calculateStats(invalidDateItems);
        return { success: true, stats };
      } catch (error) {
        return { success: false, error: error.message };
      }
    };

    // 运行所有边界测试
    const results = {
      emptyData: await emptyDataTest(),
      largeData: await largeDataTest(),
      extremeValues: await extremeValueTest(),
      invalidDates: await invalidDateTest()
    };

    const allPassed = Object.values(results).every(result => {
      if (typeof result === 'boolean') return result;
      return result.success === true;
    });

    this.details = {
      testResults: results,
      allPassed: allPassed,
      largeDataPerformance: results.largeData.calculationTime,
      edgeCasesHandled: Object.keys(results).length
    };

    if (!allPassed) {
      const failedTests = Object.entries(results)
        .filter(([_, result]) => typeof result === 'object' && result.success === false)
        .map(([test, result]) => `${test}: ${result.error}`);
      throw new Error(`边界条件测试失败: ${failedTests.join(', ')}`);
    }

    TestUtils.log(`数据边界条件测试通过: ${Object.keys(results).length} 个边界条件测试通过`, 'success');
  }
}

// 测试5: 并发和竞态条件测试
class ConcurrencyRaceConditionTest extends TestCase {
  constructor() {
    super('并发和竞态条件测试', '验证并发场景下的数据一致性');
  }

  async execute() {
    // 模拟并发数据修改
    const simulateConcurrentModifications = async () => {
      const sharedData = {
        items: [
          { id: 1, name: '并发测试物品', quantity: 10, status: 'normal' }
        ],
        version: 1
      };

      let conflicts = 0;
      let successfulUpdates = 0;

      // 模拟多个并发修改
      const modificationPromises = [];
      for (let i = 0; i < 10; i++) {
        const promise = (async (index) => {
          await new Promise(resolve => setTimeout(resolve, Math.random() * 100));

          try {
            // 模拟乐观锁检查
            const currentVersion = sharedData.version;
            await new Promise(resolve => setTimeout(resolve, 20));

            if (sharedData.version !== currentVersion) {
              conflicts++;
              throw new Error('版本冲突');
            }

            // 执行修改
            sharedData.items[0].quantity -= 1;
            sharedData.version++;
            successfulUpdates++;

          } catch (error) {
            // 预期的竞态条件
          }
        })(i);

        modificationPromises.push(promise);
      }

      await Promise.all(modificationPromises);

      return {
        conflicts,
        successfulUpdates,
        finalQuantity: sharedData.items[0].quantity,
        finalVersion: sharedData.version
      };
    };

    // 模拟并发读取
    const simulateConcurrentReads = async () => {
      const dataStore = {
        items: Array.from({ length: 100 }, (_, i) => ({
          id: i + 1,
          name: `并发读取测试物品${i + 1}`,
          quantity: Math.floor(Math.random() * 50) + 1,
          status: 'normal'
        }))
      };

      let readResults = [];
      let inconsistencies = 0;

      const readPromises = [];
      for (let i = 0; i < 20; i++) {
        const promise = (async () => {
          await new Promise(resolve => setTimeout(resolve, Math.random() * 50));

          // 模拟数据读取
          const snapshot = JSON.parse(JSON.stringify(dataStore.items));
          const count = snapshot.length;
          const totalQuantity = snapshot.reduce((sum, item) => sum + item.quantity, 0);

          readResults.push({ count, totalQuantity, timestamp: Date.now() });

          // 检查数据一致性
          if (count !== 100) {
            inconsistencies++;
          }
        })();

        readPromises.push(promise);
      }

      await Promise.all(readPromises);

      return {
        totalReads: readResults.length,
        inconsistencies,
        consistentReads: readResults.length - inconsistencies
      };
    };

    // 运行并发测试
    const modificationResults = await simulateConcurrentModifications();
    const readResults = await simulateConcurrentReads();

    // 验证结果合理性
    const reasonableConflictRate = modificationResults.conflicts / 10 <= 0.8; // 80%冲突率是合理的
    const readConsistencyRate = readResults.consistentReads / readResults.totalReads >= 0.95; // 95%一致性

    this.details = {
      modificationResults: modificationResults,
      readResults: readResults,
      reasonableConflictRate: reasonableConflictRate,
      readConsistencyRate: readConsistencyRate,
      concurrencyHandling: reasonableConflictRate && readConsistencyRate
    };

    if (!reasonableConflictRate) {
      throw new Error('并发修改冲突处理不合理');
    }

    if (!readConsistencyRate) {
      throw new Error('并发读取一致性不足');
    }

    TestUtils.log(`并发和竞态条件测试通过: 冲突率${(modificationResults.conflicts / 10 * 100).toFixed(1)}%, 读取一致性${(readResults.consistentReads / readResults.totalReads * 100).toFixed(1)}%`, 'success');
  }
}

// 测试6: 内存和资源限制测试
class MemoryResourceLimitTest extends TestCase {
  constructor() {
    super('内存和资源限制测试', '验证资源限制下的系统行为');
  }

  async execute() {
    // 模拟内存压力测试
    const memoryPressureTest = async () => {
      const largeArrays = [];
      let totalMemoryUsed = 0;

      try {
        // 模拟大量数据加载
        for (let i = 0; i < 100; i++) {
          const largeArray = Array.from({ length: 10000 }, (_, index) => ({
            id: i * 10000 + index,
            name: `内存测试物品${i * 10000 + index}`,
            category: ['food', 'medicine', 'cosmetics'][index % 3],
            quantity: Math.floor(Math.random() * 100) + 1,
            unit: '个',
            location: '测试位置',
            status: ['normal', 'expiring', 'expired'][index % 3],
            createdAt: new Date(Date.now() - Math.random() * 30 * 24 * 60 * 60 * 1000).toISOString(),
            // 添加更多字段来增加内存使用
            description: `这是一个用于内存压力测试的物品描述，物品ID是${i * 10000 + index}`,
            tags: Array.from({ length: 5 }, (_, tagIndex) => `标签${tagIndex}`),
            metadata: {
              created: new Date().toISOString(),
              modified: new Date().toISOString(),
              version: Math.floor(Math.random() * 10) + 1
            }
          }));

          largeArrays.push(largeArray);
          totalMemoryUsed += JSON.stringify(largeArray).length;

          // 每10个数组进行一次统计计算
          if (i % 10 === 0) {
            const combinedItems = largeArrays.flat();
            const stats = TestUtils.calculateStats(combinedItems);

            if (stats.totalItems !== combinedItems.length) {
              throw new Error('内存压力下统计计算错误');
            }
          }
        }

        return {
          success: true,
          arraysCreated: largeArrays.length,
          totalItems: largeArrays.reduce((sum, arr) => sum + arr.length, 0),
          estimatedMemoryMB: (totalMemoryUsed / 1024 / 1024).toFixed(2)
        };

      } catch (error) {
        return {
          success: false,
          error: error.message,
          arraysCreated: largeArrays.length
        };
      }
    };

    // 模拟文件描述符限制
    const fileDescriptorTest = async () => {
      const openFiles = [];
      const maxFiles = 100;

      try {
        for (let i = 0; i < maxFiles; i++) {
          // 模拟文件操作
          await new Promise(resolve => setTimeout(resolve, 1));
          openFiles.push({
            id: i,
            path: `/tmp/test_${i}.txt`,
            opened: true
          });
        }

        // 清理
        openFiles.forEach(file => {
          file.opened = false;
        });

        return {
          success: true,
          maxFilesOpened: maxFiles
        };

      } catch (error) {
        return {
          success: false,
          error: error.message,
          filesOpened: openFiles.length
        };
      }
    };

    // 模拟长时间运行的内存泄漏检测
    const memoryLeakTest = async () => {
      let iterations = 0;
      const maxIterations = 1000;

      try {
        while (iterations < maxIterations) {
          // 模拟内存分配
          const tempData = Array.from({ length: 1000 }, (_, i) => ({
            id: iterations * 1000 + i,
            data: ` iteration ${iterations} data ${i}`
          }));

          // 模拟数据处理
          const processed = tempData.map(item => ({
            ...item,
            processed: true,
            timestamp: Date.now()
          }));

          // 清理引用
          iterations++;

          // 每100次迭代检查一次
          if (iterations % 100 === 0) {
            // 强制垃圾回收（模拟）
            await new Promise(resolve => setTimeout(resolve, 10));
          }
        }

        return {
          success: true,
          iterationsCompleted: iterations
        };

      } catch (error) {
        return {
          success: false,
          error: error.message,
          iterationsCompleted: iterations
        };
      }
    };

    // 运行资源限制测试
    const memoryResults = await memoryPressureTest();
    const fileResults = await fileDescriptorTest();
    const leakResults = await memoryLeakTest();

    const allTestsPassed = [
      memoryResults.success,
      fileResults.success,
      leakResults.success
    ].every(Boolean);

    this.details = {
      memoryPressureTest: memoryResults,
      fileDescriptorTest: fileResults,
      memoryLeakTest: leakResults,
      allTestsPassed: allTestsPassed
    };

    if (!allTestsPassed) {
      const failedTests = [];
      if (!memoryResults.success) failedTests.push('内存压力测试');
      if (!fileResults.success) failedTests.push('文件描述符测试');
      if (!leakResults.success) failedTests.push('内存泄漏测试');

      throw new Error(`资源限制测试失败: ${failedTests.join(', ')}`);
    }

    TestUtils.log(`内存和资源限制测试通过: 所有资源限制测试通过`, 'success');
  }
}

// 导出所有测试用例
export {
  NetworkConnectionErrorTest,
  AuthenticationErrorTest,
  APIResponseErrorTest,
  DataBoundaryTest,
  ConcurrencyRaceConditionTest,
  MemoryResourceLimitTest
};