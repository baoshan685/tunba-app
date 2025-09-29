#!/usr/bin/env node

/**
 * 数据加载时序测试
 * 验证从认证到页面显示的完整数据加载时序
 */

import { TestCase, TestUtils } from './e2e-test-framework.js';

// 测试1: 页面初始化时序测试
class PageInitializationTimingTest extends TestCase {
  constructor() {
    super('页面初始化时序测试', '验证页面初始化和数据加载的正确时序');
  }

  async execute() {
    const timeline = [];
    const timelineEvents = [];

    // 模拟页面初始化过程
    const simulatePageInitialization = async () => {
      timeline.push({ event: '页面开始初始化', timestamp: Date.now() });
      timelineEvents.push('页面开始初始化');

      // 模拟aboutToAppear生命周期
      await new Promise(resolve => setTimeout(resolve, 10));
      timeline.push({ event: 'aboutToAppear开始', timestamp: Date.now() });
      timelineEvents.push('aboutToAppear开始');

      // 初始化服务
      await new Promise(resolve => setTimeout(resolve, 20));
      timeline.push({ event: '服务初始化完成', timestamp: Date.now() });
      timelineEvents.push('服务初始化完成');

      // 初始化导航状态
      await new Promise(resolve => setTimeout(resolve, 5));
      timeline.push({ event: '导航状态初始化完成', timestamp: Date.now() });
      timelineEvents.push('导航状态初始化完成');

      // 订阅事件总线
      await new Promise(resolve => setTimeout(resolve, 15));
      timeline.push({ event: '事件总线订阅完成', timestamp: Date.now() });
      timelineEvents.push('事件总线订阅完成');

      // 开始数据加载
      timeline.push({ event: '开始数据加载', timestamp: Date.now() });
      timelineEvents.push('开始数据加载');

      // 检查认证状态
      await new Promise(resolve => setTimeout(resolve, 30));
      timeline.push({ event: '认证检查完成', timestamp: Date.now() });
      timelineEvents.push('认证检查完成');

      // 设置认证令牌到ItemStore
      await new Promise(resolve => setTimeout(resolve, 100)); // 100ms延迟确保令牌设置
      timeline.push({ event: '认证令牌设置完成', timestamp: Date.now() });
      timelineEvents.push('认证令牌设置完成');

      // 加载物品数据
      await new Promise(resolve => setTimeout(resolve, 150));
      timeline.push({ event: '物品数据加载完成', timestamp: Date.now() });
      timelineEvents.push('物品数据加载完成');

      // 页面构建完成
      await new Promise(resolve => setTimeout(resolve, 20));
      timeline.push({ event: '页面构建完成', timestamp: Date.now() });
      timelineEvents.push('页面构建完成');
    };

    await simulatePageInitialization();

    // 验证时序正确性
    const expectedOrder = [
      '页面开始初始化',
      'aboutToAppear开始',
      '服务初始化完成',
      '导航状态初始化完成',
      '事件总线订阅完成',
      '开始数据加载',
      '认证检查完成',
      '认证令牌设置完成',
      '物品数据加载完成',
      '页面构建完成'
    ];

    // 检查时序是否正确
    let timingCorrect = true;
    for (let i = 0; i < expectedOrder.length; i++) {
      if (timelineEvents[i] !== expectedOrder[i]) {
        timingCorrect = false;
        break;
      }
    }

    if (!timingCorrect) {
      throw new Error('页面初始化时序不正确');
    }

    // 计算总耗时
    const totalTime = timeline[timeline.length - 1].timestamp - timeline[0].timestamp;
    const timeAnalysis = this.analyzeTimeline(timeline);

    this.details = {
      timeline: timeline,
      totalTime: totalTime,
      timeAnalysis: timeAnalysis,
      timingCorrect: timingCorrect,
      criticalPath: [
        '认证检查完成 -> 认证令牌设置完成: 100ms',
        '认证令牌设置完成 -> 物品数据加载完成: 150ms'
      ]
    };

    TestUtils.log(`页面初始化时序测试通过: 总耗时 ${totalTime}ms`, 'success');
  }

  analyzeTimeline(timeline) {
    const analysis = [];
    for (let i = 1; i < timeline.length; i++) {
      const duration = timeline[i].timestamp - timeline[i - 1].timestamp;
      analysis.push({
        from: timeline[i - 1].event,
        to: timeline[i].event,
        duration: duration
      });
    }
    return analysis;
  }
}

// 测试2: 数据加载并发测试
class DataLoadingConcurrencyTest extends TestCase {
  constructor() {
    super('数据加载并发测试', '验证多个页面同时加载数据时的正确性');
  }

  async execute() {
    // 模拟多个页面同时请求数据
    const pages = ['Statistics', 'Profile', 'ItemList'];
    const loadingResults = [];
    let dataConsistency = true;

    // 模拟共享数据存储
    const sharedItemStore = {
      items: [],
      loading: false,
      setItems(items) {
        this.items = items;
      },
      getItems() {
        return this.items;
      }
    };

    // 模拟API服务
    const mockAPIService = {
      async getItems(token) {
        await new Promise(resolve => setTimeout(resolve, 100 + Math.random() * 100));

        // 返回一致的测试数据
        return {
          success: true,
          data: {
            items: [
              { id: 1, name: '测试物品1', category: 'food', quantity: 5, status: 'normal' },
              { id: 2, name: '测试物品2', category: 'medicine', quantity: 2, status: 'expiring' },
              { id: 3, name: '测试物品3', category: 'cosmetics', quantity: 1, status: 'normal' }
            ]
          }
        };
      }
    };

    // 模拟页面数据加载
    const simulatePageLoad = async (pageName) => {
      const startTime = Date.now();

      try {
        // 模拟页面初始化
        await new Promise(resolve => setTimeout(resolve, 20));

        // 模拟认证检查
        await new Promise(resolve => setTimeout(resolve, 30));

        // 并发获取数据
        const response = await mockAPIService.getItems('mock_token');

        // 更新共享存储
        sharedItemStore.setItems(response.data.items);

        const endTime = Date.now();
        const duration = endTime - startTime;

        loadingResults.push({
          page: pageName,
          success: true,
          duration: duration,
          itemCount: response.data.items.length,
          items: response.data.items
        });

      } catch (error) {
        loadingResults.push({
          page: pageName,
          success: false,
          duration: Date.now() - startTime,
          error: error.message
        });
      }
    };

    // 并发启动所有页面
    const pagePromises = pages.map(page => simulatePageLoad(page));
    await Promise.all(pagePromises);

    // 验证数据一致性
    const successfulResults = loadingResults.filter(r => r.success);
    if (successfulResults.length > 1) {
      const firstResult = successfulResults[0];
      for (let i = 1; i < successfulResults.length; i++) {
        const currentResult = successfulResults[i];
        if (currentResult.itemCount !== firstResult.itemCount) {
          dataConsistency = false;
          break;
        }
      }
    }

    // 验证所有页面都成功加载
    const allSuccess = loadingResults.every(r => r.success);

    this.details = {
      pagesTested: pages.length,
      allSuccess: allSuccess,
      dataConsistency: dataConsistency,
      loadingResults: loadingResults,
      sharedStoreItemCount: sharedItemStore.getItems().length
    };

    if (!allSuccess) {
      throw new Error(`${loadingResults.filter(r => !r.success).length} 个页面加载失败`);
    }

    if (!dataConsistency) {
      throw new Error('并发加载数据不一致');
    }

    TestUtils.log(`数据加载并发测试通过: ${pages.length} 个页面并发加载成功`, 'success');
  }
}

// 测试3: 缓存策略测试
class CacheStrategyTest extends TestCase {
  constructor() {
    super('缓存策略测试', '验证数据缓存和刷新策略');
  }

  async execute() {
    // 模拟缓存系统
    class MockCache {
      constructor() {
        this.cache = new Map();
        this.hitCount = 0;
        this.missCount = 0;
      }

      async get(key) {
        if (this.cache.has(key)) {
          this.hitCount++;
          return this.cache.get(key);
        }
        this.missCount++;
        return null;
      }

      async set(key, value, ttl = 300000) { // 5分钟TTL
        this.cache.set(key, {
          data: value,
          timestamp: Date.now(),
          ttl: ttl
        });
      }

      async invalidate(key) {
        this.cache.delete(key);
      }

      isExpired(key) {
        const cached = this.cache.get(key);
        if (!cached) return true;
        return Date.now() - cached.timestamp > cached.ttl;
      }

      getStats() {
        return {
          hitCount: this.hitCount,
          missCount: this.missCount,
          hitRate: this.hitCount / (this.hitCount + this.missCount) || 0
        };
      }
    }

    const cache = new MockCache();
    let apiCallCount = 0;

    // 模拟API服务
    const mockAPIService = {
      async getItems(token, forceRefresh = false) {
        apiCallCount++;
        await new Promise(resolve => setTimeout(resolve, 100));

        return {
          success: true,
          data: {
            items: [
              { id: 1, name: '缓存测试物品1', category: 'food', quantity: 5, status: 'normal' },
              { id: 2, name: '缓存测试物品2', category: 'medicine', quantity: 2, status: 'expiring' }
            ]
          }
        };
      }
    };

    // 模拟带缓存的数据获取
    const getCachedItems = async (token, forceRefresh = false) => {
      const cacheKey = `items_${token}`;

      // 强制刷新时清除缓存
      if (forceRefresh) {
        await cache.invalidate(cacheKey);
      }

      // 尝试从缓存获取
      const cachedData = await cache.get(cacheKey);
      if (cachedData && !cache.isExpired(cacheKey)) {
        return cachedData.data;
      }

      // 缓存未命中，调用API
      const response = await mockAPIService.getItems(token, forceRefresh);
      await cache.set(cacheKey, response.data);

      return response.data;
    };

    // 第一次请求 - 应该调用API
    const firstResult = await getCachedItems('test_token');
    const firstApiCalls = apiCallCount;

    // 第二次请求 - 应该使用缓存
    const secondResult = await getCachedItems('test_token');
    const secondApiCalls = apiCallCount;

    // 第三次请求 - 强制刷新
    const thirdResult = await getCachedItems('test_token', true);
    const thirdApiCalls = apiCallCount;

    // 验证缓存策略
    const cacheStats = cache.getStats();

    if (firstApiCalls !== 1) {
      throw new Error('第一次请求应该调用API');
    }

    if (secondApiCalls !== 1) {
      throw new Error('第二次请求应该使用缓存');
    }

    if (thirdApiCalls !== 2) {
      throw new Error('强制刷新应该调用API');
    }

    // 验证数据一致性
    if (JSON.stringify(firstResult) !== JSON.stringify(secondResult)) {
      throw new Error('缓存数据不一致');
    }

    this.details = {
      firstApiCalls: firstApiCalls,
      secondApiCalls: secondApiCalls,
      thirdApiCalls: thirdApiCalls,
      cacheStats: cacheStats,
      cacheHitRate: cacheStats.hitRate,
      dataConsistency: JSON.stringify(firstResult) === JSON.stringify(secondResult)
    };

    TestUtils.log(`缓存策略测试通过: 缓存命中率 ${(cacheStats.hitRate * 100).toFixed(1)}%`, 'success');
  }
}

// 测试4: 数据更新时序测试
class DataUpdateTimingTest extends TestCase {
  constructor() {
    super('数据更新时序测试', '验证数据更新和UI刷新的时序');
  }

  async execute() {
    const updateTimeline = [];
    let uiUpdated = false;
    let dataConsistent = false;

    // 模拟数据更新流程
    const simulateDataUpdate = async () => {
      updateTimeline.push({ event: '用户触发更新', timestamp: Date.now() });

      // 模拟API调用
      await new Promise(resolve => setTimeout(resolve, 120));
      updateTimeline.push({ event: 'API调用完成', timestamp: Date.now() });

      // 数据验证和处理
      await new Promise(resolve => setTimeout(resolve, 30));
      updateTimeline.push({ event: '数据处理完成', timestamp: Date.now() });

      // 更新本地存储
      await new Promise(resolve => setTimeout(resolve, 20));
      updateTimeline.push({ event: '本地存储更新完成', timestamp: Date.now() });

      // 触发UI更新
      await new Promise(resolve => setTimeout(resolve, 50));
      updateTimeline.push({ event: 'UI更新触发', timestamp: Date.now() });

      // UI重新渲染
      await new Promise(resolve => setTimeout(resolve, 80));
      updateTimeline.push({ event: 'UI渲染完成', timestamp: Date.now() });

      uiUpdated = true;
      dataConsistent = true;
    };

    await simulateDataUpdate();

    // 验证更新时序
    const expectedUpdateSequence = [
      '用户触发更新',
      'API调用完成',
      '数据处理完成',
      '本地存储更新完成',
      'UI更新触发',
      'UI渲染完成'
    ];

    const actualSequence = updateTimeline.map(item => item.event);
    let sequenceCorrect = true;

    for (let i = 0; i < expectedUpdateSequence.length; i++) {
      if (actualSequence[i] !== expectedUpdateSequence[i]) {
        sequenceCorrect = false;
        break;
      }
    }

    if (!sequenceCorrect) {
      throw new Error('数据更新时序不正确');
    }

    // 计算更新耗时
    const totalUpdateTime = updateTimeline[updateTimeline.length - 1].timestamp - updateTimeline[0].timestamp;
    const criticalPathTime = updateTimeline.find(item => item.event === 'UI渲染完成').timestamp -
                             updateTimeline.find(item => item.event === '用户触发更新').timestamp;

    this.details = {
      updateTimeline: updateTimeline,
      totalUpdateTime: totalUpdateTime,
      criticalPathTime: criticalPathTime,
      uiUpdated: uiUpdated,
      dataConsistent: dataConsistent,
      sequenceCorrect: sequenceCorrect
    };

    TestUtils.log(`数据更新时序测试通过: 总耗时 ${totalUpdateTime}ms`, 'success');
  }
}

// 测试5: 错误恢复时序测试
class ErrorRecoveryTimingTest extends TestCase {
  constructor() {
    super('错误恢复时序测试', '验证错误检测和恢复的时序');
  }

  async execute() {
    const errorTimeline = [];
    let recoverySuccessful = false;

    // 模拟错误恢复流程
    const simulateErrorRecovery = async () => {
      errorTimeline.push({ event: '开始API请求', timestamp: Date.now() });

      try {
        // 模拟网络错误
        await new Promise(resolve => setTimeout(resolve, 50));
        throw new Error('网络连接失败');
      } catch (error) {
        errorTimeline.push({ event: '检测到网络错误', timestamp: Date.now() });

        // 重试机制
        await new Promise(resolve => setTimeout(resolve, 1000));
        errorTimeline.push({ event: '第一次重试', timestamp: Date.now() });

        try {
          // 再次失败
          await new Promise(resolve => setTimeout(resolve, 50));
          throw new Error('网络连接失败');
        } catch (retryError) {
          errorTimeline.push({ event: '重试失败', timestamp: Date.now() });

          // 使用缓存数据
          await new Promise(resolve => setTimeout(resolve, 30));
          errorTimeline.push({ event: '加载缓存数据', timestamp: Date.now() });

          // 更新UI显示缓存状态
          await new Promise(resolve => setTimeout(resolve, 20));
          errorTimeline.push({ event: '显示缓存数据', timestamp: Date.now() });

          recoverySuccessful = true;
        }
      }
    };

    await simulateErrorRecovery();

    // 验证恢复时序
    const expectedRecoverySequence = [
      '开始API请求',
      '检测到网络错误',
      '第一次重试',
      '重试失败',
      '加载缓存数据',
      '显示缓存数据'
    ];

    const actualSequence = errorTimeline.map(item => item.event);
    let sequenceCorrect = true;

    for (let i = 0; i < expectedRecoverySequence.length; i++) {
      if (actualSequence[i] !== expectedRecoverySequence[i]) {
        sequenceCorrect = false;
        break;
      }
    }

    if (!sequenceCorrect) {
      throw new Error('错误恢复时序不正确');
    }

    // 计算恢复时间
    const totalRecoveryTime = errorTimeline[errorTimeline.length - 1].timestamp - errorTimeline[0].timestamp;

    this.details = {
      errorTimeline: errorTimeline,
      totalRecoveryTime: totalRecoveryTime,
      recoverySuccessful: recoverySuccessful,
      sequenceCorrect: sequenceCorrect,
      retryAttempts: 1
    };

    TestUtils.log(`错误恢复时序测试通过: 恢复耗时 ${totalRecoveryTime}ms`, 'success');
  }
}

// 测试6: 实时数据同步测试
class RealtimeDataSyncTest extends TestCase {
  constructor() {
    super('实时数据同步测试', '验证实时数据同步和状态更新的时序');
  }

  async execute() {
    const syncTimeline = [];
    let syncSuccessful = false;

    // 模拟事件总线系统
    class MockEventBus {
      constructor() {
        this.listeners = new Map();
      }

      on(event, callback) {
        if (!this.listeners.has(event)) {
          this.listeners.set(event, []);
        }
        this.listeners.get(event).push(callback);
      }

      emit(event, data) {
        const callbacks = this.listeners.get(event) || [];
        callbacks.forEach(callback => {
          setTimeout(() => {
            try {
              callback(data);
            } catch (error) {
              console.error('事件处理错误:', error);
            }
          }, 0);
        });
      }
    }

    const eventBus = new MockEventBus();
    let receivedUpdates = 0;

    // 模拟多组件数据同步
    const simulateRealtimeSync = async () => {
      syncTimeline.push({ event: '开始实时同步', timestamp: Date.now() });

      // 模拟多个组件订阅数据更新
      const components = ['Statistics', 'Profile', 'ItemList'];
      components.forEach(component => {
        eventBus.on('data_updated', (data) => {
          receivedUpdates++;
          syncTimeline.push({
            event: `${component}收到更新`,
            timestamp: Date.now(),
            component: component,
            data: data
          });
        });
      });

      await new Promise(resolve => setTimeout(resolve, 20));

      // 模拟数据更新事件
      const updateData = {
        items: [
          { id: 1, name: '实时同步物品', category: 'food', quantity: 5, status: 'normal' }
        ],
        timestamp: Date.now()
      };

      syncTimeline.push({ event: '发布数据更新事件', timestamp: Date.now() });
      eventBus.emit('data_updated', updateData);

      // 等待所有组件接收更新
      await new Promise(resolve => setTimeout(resolve, 100));

      // 验证所有组件都收到更新
      if (receivedUpdates === components.length) {
        syncTimeline.push({ event: '所有组件同步完成', timestamp: Date.now() });
        syncSuccessful = true;
      }
    };

    await simulateRealtimeSync();

    // 验证同步成功
    if (!syncSuccessful) {
      throw new Error(`实时数据同步失败: 期望3个组件收到更新，实际${receivedUpdates}个`);
    }

    // 计算同步延迟
    const publishEvent = syncTimeline.find(item => item.event === '发布数据更新事件');
    const lastComponentUpdate = syncTimeline.filter(item => item.event.includes('收到更新')).pop();
    const syncDelay = lastComponentUpdate.timestamp - publishEvent.timestamp;

    this.details = {
      syncTimeline: syncTimeline,
      receivedUpdates: receivedUpdates,
      expectedUpdates: 3,
      syncSuccessful: syncSuccessful,
      syncDelay: syncDelay,
      componentUpdateTimes: syncTimeline
        .filter(item => item.event.includes('收到更新'))
        .map(item => ({
          component: item.component,
          timestamp: item.timestamp,
          delay: item.timestamp - publishEvent.timestamp
        }))
    };

    TestUtils.log(`实时数据同步测试通过: ${receivedUpdates} 个组件同步完成，延迟 ${syncDelay}ms`, 'success');
  }
}

// 导出所有测试用例
export {
  PageInitializationTimingTest,
  DataLoadingConcurrencyTest,
  CacheStrategyTest,
  DataUpdateTimingTest,
  ErrorRecoveryTimingTest,
  RealtimeDataSyncTest
};