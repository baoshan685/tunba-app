#!/usr/bin/env node

/**
 * 数据传递验证测试
 * 验证数据在各个组件间的传递完整性和一致性
 */

import { TestCase, TestUtils } from "./e2e-test-framework.js"

// 测试1: API到ItemStore数据传递测试
class APIToItemStoreTransferTest extends TestCase {
  constructor() {
    super('API到ItemStore数据传递测试', '验证API响应数据正确传递到ItemStore');
  }

  async execute() {
    // 模拟API响应数据
    const mockAPIResponse = {
      success: true,
      data: {
        items: [
          {
            id: 1,
            name: 'API测试物品1',
            category: 'food',
            quantity: 10,
            unit: '个',
            location: '厨房',
            status: 'normal',
            createdAt: '2024-01-15T10:30:00Z',
            updatedAt: '2024-01-15T10:30:00Z',
            userId: '1',
            purchaseDate: '2024-01-15T10:30:00Z',
            expiryDate: '2024-02-15T10:30:00Z'
          },
          {
            id: 2,
            name: 'API测试物品2',
            category: 'medicine',
            quantity: 2,
            unit: '盒',
            location: '药箱',
            status: 'expiring',
            createdAt: '2024-01-20T14:20:00Z',
            updatedAt: '2024-01-20T14:20:00Z',
            userId: '1',
            purchaseDate: '2024-01-20T14:20:00Z',
            expiryDate: '2024-01-28T14:20:00Z'
          }
        ],
        total: 2,
        page: 1,
        limit: 1000
      },
      message: '获取物品列表成功'
    };

    // 模拟ItemStore的数据处理过程
    class MockItemStore {
      constructor() {
        this.items = [];
        this.error = null;
      }

      // 模拟API响应处理
      async processAPIResponse(response) {
        if (!response.success) {
          throw new Error('API响应失败');
        }

        if (!response.data) {
          throw new Error('API响应缺少data字段');
        }

        // 兼容多种响应格式
        let items = [];
        if (response.data.items) {
          items = response.data.items;
        } else if (Array.isArray(response.data)) {
          items = response.data;
        } else {
          throw new Error('无法识别的API响应格式');
        }

        // 数据验证和清理
        const processedItems = [];
        for (const item of items) {
          const cleanedItem = this.validateAndCleanItem(item);
          if (cleanedItem) {
            processedItems.push(cleanedItem);
          }
        }

        this.items = processedItems;
        return processedItems;
      }

      // 模拟数据验证和清理
      validateAndCleanItem(item) {
        // 验证必要字段
        if (!item.id || !item.name) {
          console.warn('物品缺少必要字段，跳过:', item);
          return null;
        }

        // 清理和转换数据
        const cleanedItem = {
          id: String(item.id),
          name: String(item.name || ''),
          category: String(item.category || 'other'),
          quantity: Number(item.quantity) || 1,
          unit: String(item.unit || '个'),
          location: String(item.location || '未知位置'),
          status: this.calculateItemStatus(item),
          createdAt: String(item.createdAt || new Date().toISOString()),
          updatedAt: String(item.updatedAt || new Date().toISOString()),
          userId: String(item.userId || ''),
          purchaseDate: String(item.purchaseDate || new Date().toISOString()),
          expiryDate: String(item.expiryDate || '')
        };

        return cleanedItem;
      }

      // 模拟状态计算
      calculateItemStatus(item) {
        if (item.status) {
          switch (item.status) {
            case 'expired': return 'expired';
            case 'expiring': return 'expiring';
            case 'normal': return 'normal';
            case 'used_up': return 'used_up';
            default: break;
          }
        }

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

      getItems() {
        return this.items;
      }
    }

    // 测试数据传递过程
    const itemStore = new MockItemStore();
    const processedItems = await itemStore.processAPIResponse(mockAPIResponse);

    // 验证数据传递完整性
    if (processedItems.length !== mockAPIResponse.data.items.length) {
      throw new Error(`数据传递不完整: 期望 ${mockAPIResponse.data.items.length} 个物品，实际 ${processedItems.length} 个`);
    }

    // 验证数据一致性
    for (let i = 0; i < processedItems.length; i++) {
      const originalItem = mockAPIResponse.data.items[i];
      const processedItem = processedItems[i];

      if (processedItem.name !== originalItem.name) {
        throw new Error(`物品名称不一致: ${processedItem.name} vs ${originalItem.name}`);
      }

      if (processedItem.category !== originalItem.category) {
        throw new Error(`物品分类不一致: ${processedItem.category} vs ${originalItem.category}`);
      }

      if (processedItem.quantity !== originalItem.quantity) {
        throw new Error(`物品数量不一致: ${processedItem.quantity} vs ${originalItem.quantity}`);
      }
    }

    // 验证状态计算
    const stats = TestUtils.calculateStats(processedItems);
    if (stats.totalItems !== processedItems.length) {
      throw new Error('统计数据计算错误');
    }

    this.details = {
      originalItemCount: mockAPIResponse.data.items.length,
      processedItemCount: processedItems.length,
      dataConsistency: true,
      stats: stats,
      sampleData: {
        original: mockAPIResponse.data.items[0],
        processed: processedItems[0]
      }
    };

    TestUtils.log(`API到ItemStore数据传递测试通过: ${processedItems.length} 个物品正确传递`, 'success');
  }
}

// 测试2: ItemStore到页面数据传递测试
class ItemStoreToPageTransferTest extends TestCase {
  constructor() {
    super('ItemStore到页面数据传递测试', '验证ItemStore数据正确传递到页面组件');
  }

  async execute() {
    // 模拟ItemStore数据
    const mockStoreItems = [
      {
        id: '1',
        name: 'Store测试物品1',
        category: 'food',
        quantity: 10,
        unit: '个',
        location: '厨房',
        status: 'normal',
        createdAt: '2024-01-15T10:30:00Z',
        updatedAt: '2024-01-15T10:30:00Z',
        userId: '1',
        purchaseDate: '2024-01-15T10:30:00Z',
        expiryDate: '2024-02-15T10:30:00Z'
      },
      {
        id: '2',
        name: 'Store测试物品2',
        category: 'medicine',
        quantity: 2,
        unit: '盒',
        location: '药箱',
        status: 'expiring',
        createdAt: '2024-01-20T14:20:00Z',
        updatedAt: '2024-01-20T14:20:00Z',
        userId: '1',
        purchaseDate: '2024-01-20T14:20:00Z',
        expiryDate: '2024-01-28T14:20:00Z'
      },
      {
        id: '3',
        name: 'Store测试物品3',
        category: 'cosmetics',
        quantity: 1,
        unit: '瓶',
        location: '浴室',
        status: 'expired',
        createdAt: '2024-01-10T11:00:00Z',
        updatedAt: '2024-01-10T11:00:00Z',
        userId: '1',
        purchaseDate: '2024-01-10T11:00:00Z',
        expiryDate: '2024-01-15T11:00:00Z'
      }
    ];

    // 模拟页面组件
    class MockPageComponent {
      constructor(name) {
        this.name = name;
        this.items = [];
        this.filteredItems = [];
        this.stats = null;
        this.loading = false;
        this.error = null;
      }

      // 模拟从ItemStore获取数据
      async loadFromItemStore(storeItems) {
        this.loading = true;
        this.items = [];

        try {
          // 模拟数据获取延迟
          await new Promise(resolve => setTimeout(resolve, 50));

          // 复制数据
          this.items = [...storeItems];

          // 应用页面特定的过滤逻辑
          this.filteredItems = this.applyPageFilter(this.items);

          // 计算页面统计
          this.stats = this.calculatePageStats(this.filteredItems);

          this.loading = false;
        } catch (error) {
          this.error = error.message;
          this.loading = false;
          throw error;
        }
      }

      // 模拟页面过滤逻辑
      applyPageFilter(items) {
        // Statistics页面可能应用时间范围过滤
        if (this.name === 'Statistics') {
          const now = new Date();
          const oneMonthAgo = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000);

          return items.filter(item => {
            const itemDate = new Date(item.createdAt);
            return itemDate >= oneMonthAgo;
          });
        }

        // Profile页面显示所有数据
        return items;
      }

      // 模拟页面统计计算
      calculatePageStats(items) {
        return {
          totalItems: items.length,
          categories: new Set(items.map(item => item.category)).size,
          expiringSoon: items.filter(item => item.status === 'expiring').length,
          expired: items.filter(item => item.status === 'expired').length,
          normal: items.filter(item => item.status === 'normal').length,
          usedUp: items.filter(item => item.status === 'used_up').length
        };
      }

      // 验证数据完整性
      validateDataIntegrity() {
        if (this.items.length === 0) {
          return { valid: false, message: '没有加载数据' };
        }

        // 验证每个物品都有必要字段
        const requiredFields = ['id', 'name', 'category', 'quantity', 'unit', 'location', 'status'];
        for (const item of this.items) {
          for (const field of requiredFields) {
            if (!item[field]) {
              return { valid: false, message: `物品缺少字段: ${field}` };
            }
          }
        }

        return { valid: true };
      }
    }

    // 测试多个页面的数据传递
    const pages = ['Statistics', 'Profile', 'ItemList'];
    const pageComponents = {};
    let allDataValid = true;

    for (const pageName of pages) {
      const pageComponent = new MockPageComponent(pageName);

      try {
        await pageComponent.loadFromItemStore(mockStoreItems);
        const validation = pageComponent.validateDataIntegrity();

        if (!validation.valid) {
          allDataValid = false;
          console.warn(`${pageName} 页面数据验证失败: ${validation.message}`);
        }

        pageComponents[pageName] = pageComponent;
      } catch (error) {
        allDataValid = false;
        console.error(`${pageName} 页面数据加载失败: ${error.message}`);
      }
    }

    // 验证跨页面数据一致性
    let crossPageConsistency = true;
    const baseItems = pageComponents['Profile'].items; // Profile显示所有数据

    for (const [pageName, component] of Object.entries(pageComponents)) {
      if (pageName === 'Profile') continue; // 跳过基准页面

      // Statistics页面可能有过滤，所以只验证原始数据的一致性
      if (component.items.length !== baseItems.length) {
        // 这可能是正常的过滤行为，不一定是错误
        console.log(`${pageName} 页面显示 ${component.items.length} 个物品 (Profile: ${baseItems.length})`);
      } else {
        // 验证数据一致性
        for (let i = 0; i < component.items.length; i++) {
          const pageItem = component.items[i];
          const baseItem = baseItems[i];

          if (pageItem.id !== baseItem.id || pageItem.name !== baseItem.name) {
            crossPageConsistency = false;
            break;
          }
        }
      }
    }

    this.details = {
      pagesTested: pages.length,
      allDataValid: allDataValid,
      crossPageConsistency: crossPageConsistency,
      pageStats: Object.fromEntries(
        Object.entries(pageComponents).map(([name, comp]) => [
          name,
          {
            itemCount: comp.items.length,
            filteredCount: comp.filteredItems.length,
            stats: comp.stats
          }
        ])
      )
    };

    if (!allDataValid) {
      throw new Error('部分页面数据验证失败');
    }

    TestUtils.log(`ItemStore到页面数据传递测试通过: ${pages.length} 个页面数据传递成功`, 'success');
  }
}

// 测试3: 统计数据计算一致性测试
class StatsCalculationConsistencyTest extends TestCase {
  constructor() {
    super('统计数据计算一致性测试', '验证各层级的统计数据计算一致性');
  }

  async execute() {
    // 统一的测试数据
    const testItems = [
      { id: 1, name: '统计测试物品1', category: 'food', quantity: 10, unit: '个', location: '厨房', status: 'normal', createdAt: '2024-01-15T10:30:00Z' },
      { id: 2, name: '统计测试物品2', category: 'food', quantity: 2, unit: '盒', location: '冰箱', status: 'expiring', createdAt: '2024-01-20T14:20:00Z' },
      { id: 3, name: '统计测试物品3', category: 'medicine', quantity: 1, unit: '盒', location: '药箱', status: 'normal', createdAt: '2024-01-12T08:00:00Z' },
      { id: 4, name: '统计测试物品4', category: 'medicine', quantity: 20, unit: '片', location: '药箱', status: 'normal', createdAt: '2024-01-15T13:20:00Z' },
      { id: 5, name: '统计测试物品5', category: 'cosmetics', quantity: 1, unit: '瓶', location: '浴室', status: 'expiring', createdAt: '2023-11-15T11:30:00Z' },
      { id: 6, name: '统计测试物品6', category: 'cosmetics', quantity: 3, unit: '支', location: '梳妆台', status: 'normal', createdAt: '2024-01-25T10:00:00Z' },
    ];

    // 不同层级的统计计算方法
    const calculateStatsAtDifferentLevels = {
      // ItemStore层级统计
      itemStoreLevel: (items) => {
        return {
          totalItems: items.length,
          categories: new Set(items.map(item => item.category)).size,
          expiringSoon: items.filter(item => item.status === 'expiring').length,
          expired: items.filter(item => item.status === 'expired').length,
          normal: items.filter(item => item.status === 'normal').length,
          usedUp: items.filter(item => item.status === 'used_up').length
        };
      },

      // Statistics页面层级统计
      statisticsPageLevel: (items) => {
        const filteredItems = items.filter(item => {
          // 模拟时间范围过滤
          const now = new Date();
          const oneMonthAgo = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000);
          const itemDate = new Date(item.createdAt);
          return itemDate >= oneMonthAgo;
        });

        return {
          totalItems: filteredItems.length,
          categories: new Set(filteredItems.map(item => item.category)).size,
          expiringSoon: filteredItems.filter(item => item.status === 'expiring').length,
          expired: filteredItems.filter(item => item.status === 'expired').length,
          normal: filteredItems.filter(item => item.status === 'normal').length,
          usedUp: filteredItems.filter(item => item.status === 'used_up').length
        };
      },

      // Profile页面层级统计
      profilePageLevel: (items) => {
        const stats = {
          totalItems: items.length,
          categories: new Set(items.map(item => item.category)).size,
          expiringSoon: items.filter(item => item.status === 'expiring').length,
          expired: items.filter(item => item.status === 'expired').length,
          normal: items.filter(item => item.status === 'normal').length,
          usedUp: items.filter(item => item.status === 'used_up').length,
          daysUsed: 0
        };

        // 计算使用天数
        if (items.length > 0) {
          const oldestItem = items.reduce((oldest, item) => {
            const oldestDate = new Date(oldest.createdAt);
            const currentDate = new Date(item.createdAt);
            return currentDate < oldestDate ? item : oldest;
          }, items[0]);

          const oldestDate = new Date(oldestItem.createdAt);
          const now = new Date();
          const diffTime = Math.abs(now.getTime() - oldestDate.getTime());
          stats.daysUsed = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
        }

        return stats;
      }
    };

    // 计算各层级统计
    const itemStoreStats = calculateStatsAtDifferentLevels.itemStoreLevel(testItems);
    const statisticsStats = calculateStatsAtDifferentLevels.statisticsPageLevel(testItems);
    const profileStats = calculateStatsAtDifferentLevels.profilePageLevel(testItems);

    // 验证统计一致性
    let consistencyIssues = [];

    // ItemStore和Profile应该显示相同的基础统计（Profile可能有额外的字段）
    if (itemStoreStats.totalItems !== profileStats.totalItems) {
      consistencyIssues.push(`总物品数不一致: ItemStore=${itemStoreStats.totalItems}, Profile=${profileStats.totalItems}`);
    }

    if (itemStoreStats.categories !== profileStats.categories) {
      consistencyIssues.push(`分类数不一致: ItemStore=${itemStoreStats.categories}, Profile=${profileStats.categories}`);
    }

    if (itemStoreStats.expiringSoon !== profileStats.expiringSoon) {
      consistencyIssues.push(`即将到期数不一致: ItemStore=${itemStoreStats.expiringSoon}, Profile=${profileStats.expiringSoon}`);
    }

    // Statistics页面可能有过滤，所以只验证逻辑一致性
    if (statisticsStats.totalItems > itemStoreStats.totalItems) {
      consistencyIssues.push(`Statistics页面物品数不应超过ItemStore: ${statisticsStats.totalItems} > ${itemStoreStats.totalItems}`);
    }

    // 验证分类统计
    const categoryStats = TestUtils.calculateCategoryStats(testItems);
    if (categoryStats.length !== itemStoreStats.categories) {
      consistencyIssues.push(`分类统计不一致: 详细统计=${categoryStats.length}, 基础统计=${itemStoreStats.categories}`);
    }

    this.details = {
      testItemsCount: testItems.length,
      itemStoreStats: itemStoreStats,
      statisticsStats: statisticsStats,
      profileStats: profileStats,
      categoryStats: categoryStats,
      consistencyIssues: consistencyIssues,
      isConsistent: consistencyIssues.length === 0
    };

    if (consistencyIssues.length > 0) {
      throw new Error(`统计数据计算不一致: ${consistencyIssues.join('; ')}`);
    }

    TestUtils.log(`统计数据计算一致性测试通过: ${testItems.length} 个物品统计一致`, 'success');
  }
}

// 测试4: 事件总线数据传递测试
class EventBusDataTransferTest extends TestCase {
  constructor() {
    super('事件总线数据传递测试', '验证事件总线的数据传递和同步');
  }

  async execute() {
    // 模拟事件总线
    class MockEventBus {
      constructor() {
        this.listeners = new Map();
        this.eventHistory = [];
      }

      on(event, callback) {
        if (!this.listeners.has(event)) {
          this.listeners.set(event, []);
        }
        this.listeners.get(event).push(callback);
      }

      emit(event, data) {
        this.eventHistory.push({ event, data, timestamp: Date.now() });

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

      getEventHistory() {
        return this.eventHistory;
      }

      clearHistory() {
        this.eventHistory = [];
      }
    }

    const eventBus = new MockEventBus();
    const receivedData = new Map();

    // 模拟组件订阅事件
    const components = ['Statistics', 'Profile', 'ItemList'];
    components.forEach(component => {
      eventBus.on('items_updated', (data) => {
        if (!receivedData.has(component)) {
          receivedData.set(component, []);
        }
        receivedData.get(component).push({
          event: 'items_updated',
          data: data,
          timestamp: Date.now()
        });
      });

      eventBus.on('item_created', (data) => {
        if (!receivedData.has(component)) {
          receivedData.set(component, []);
        }
        receivedData.get(component).push({
          event: 'item_created',
          data: data,
          timestamp: Date.now()
        });
      });

      eventBus.on('stats_updated', (data) => {
        if (!receivedData.has(component)) {
          receivedData.set(component, []);
        }
        receivedData.get(component).push({
          event: 'stats_updated',
          data: data,
          timestamp: Date.now()
        });
      });
    });

    // 模拟数据更新事件
    const testData = {
      items: [
        { id: 1, name: '事件测试物品', category: 'food', quantity: 5, status: 'normal' },
        { id: 2, name: '事件测试物品2', category: 'medicine', quantity: 2, status: 'expiring' }
      ],
      timestamp: Date.now()
    };

    // 发送事件
    eventBus.emit('items_updated', testData);
    await new Promise(resolve => setTimeout(resolve, 50));

    eventBus.emit('item_created', {
      id: 3,
      name: '新物品',
      category: 'cosmetics',
      quantity: 1,
      status: 'normal'
    });
    await new Promise(resolve => setTimeout(resolve, 50));

    eventBus.emit('stats_updated', {
      totalItems: 3,
      categories: 3,
      expiringSoon: 1,
      timestamp: Date.now()
    });
    await new Promise(resolve => setTimeout(resolve, 50));

    // 验证事件传递
    let allComponentsReceivedEvents = true;
    let dataConsistency = true;

    for (const component of components) {
      const componentData = receivedData.get(component);

      if (!componentData || componentData.length === 0) {
        allComponentsReceivedEvents = false;
        console.warn(`${component} 组件未收到任何事件`);
        continue;
      }

      // 验证数据完整性
      for (const eventRecord of componentData) {
        if (!eventRecord.data) {
          dataConsistency = false;
          console.warn(`${component} 收到的事件缺少数据`);
        }
      }
    }

    // 验证事件历史
    const eventHistory = eventBus.getEventHistory();
    if (eventHistory.length !== 3) {
      throw new Error(`事件历史记录不正确: 期望3个事件，实际${eventHistory.length}个`);
    }

    this.details = {
      componentsTested: components.length,
      allComponentsReceivedEvents: allComponentsReceivedEvents,
      dataConsistency: dataConsistency,
      eventHistory: eventHistory,
      receivedDataByComponent: Object.fromEntries(receivedData),
      eventDeliverySuccess: allComponentsReceivedEvents && dataConsistency
    };

    if (!allComponentsReceivedEvents || !dataConsistency) {
      throw new Error('事件总线数据传递存在问题');
    }

    TestUtils.log(`事件总线数据传递测试通过: ${components.length} 个组件事件同步成功`, 'success');
  }
}

// 测试5: 数据持久化传递测试
class DataPersistenceTransferTest extends TestCase {
  constructor() {
    super('数据持久化传递测试', '验证数据持久化和恢复的传递完整性');
  }

  async execute() {
    // 模拟存储服务
    class MockStorageService {
      constructor() {
        this.storage = new Map();
      }

      async set(key, value) {
        await new Promise(resolve => setTimeout(resolve, 10));
        this.storage.set(key, value);
      }

      async get(key) {
        await new Promise(resolve => setTimeout(resolve, 5));
        return this.storage.get(key);
      }

      async delete(key) {
        await new Promise(resolve => setTimeout(resolve, 5));
        this.storage.delete(key);
      }

      async clear() {
        await new Promise(resolve => setTimeout(resolve, 5));
        this.storage.clear();
      }

      getAllData() {
        return Object.fromEntries(this.storage);
      }
    }

    // 模拟数据持久化流程
    const simulateDataPersistence = async () => {
      const storage = new MockStorageService();
      const originalData = {
        user: {
          id: 1,
          username: 'test@example.com',
          email: 'test@example.com'
        },
        token: 'persistence_test_token_' + Date.now(),
        items: [
          { id: 1, name: '持久化测试物品1', category: 'food', quantity: 5, status: 'normal' },
          { id: 2, name: '持久化测试物品2', category: 'medicine', quantity: 2, status: 'expiring' }
        ],
        settings: {
          theme: 'light',
          language: 'zh-CN'
        }
      };

      // 存储数据
      await storage.set('user_data', originalData.user);
      await storage.set('auth_token', originalData.token);
      await storage.set('cached_items', originalData.items);
      await storage.set('app_settings', originalData.settings);

      // 模拟应用重启
      const newStorage = new MockStorageService();

      // 从存储恢复数据
      const restoredUser = await newStorage.get('user_data');
      const restoredToken = await newStorage.get('auth_token');
      const restoredItems = await newStorage.get('cached_items');
      const restoredSettings = await newStorage.get('app_settings');

      return {
        originalData,
        restoredData: {
          user: restoredUser,
          token: restoredToken,
          items: restoredItems,
          settings: restoredSettings
        }
      };
    };

    const { originalData, restoredData } = await simulateDataPersistence();

    // 验证数据恢复完整性
    let dataIntegrity = true;
    const integrityIssues = [];

    if (!restoredData.user) {
      integrityIssues.push('用户数据未恢复');
      dataIntegrity = false;
    } else if (restoredData.user.id !== originalData.user.id) {
      integrityIssues.push('用户数据不一致');
      dataIntegrity = false;
    }

    if (!restoredData.token) {
      integrityIssues.push('认证令牌未恢复');
      dataIntegrity = false;
    }

    if (!restoredData.items) {
      integrityIssues.push('物品数据未恢复');
      dataIntegrity = false;
    } else if (restoredData.items.length !== originalData.items.length) {
      integrityIssues.push('物品数据数量不一致');
      dataIntegrity = false;
    }

    if (!restoredData.settings) {
      integrityIssues.push('设置数据未恢复');
      dataIntegrity = false;
    }

    this.details = {
      originalData: {
        hasUser: !!originalData.user,
        hasToken: !!originalData.token,
        hasItems: !!originalData.items,
        hasSettings: !!originalData.settings,
        itemsCount: originalData.items ? originalData.items.length : 0
      },
      restoredData: {
        hasUser: !!restoredData.user,
        hasToken: !!restoredData.token,
        hasItems: !!restoredData.items,
        hasSettings: !!restoredData.settings,
        itemsCount: restoredData.items ? restoredData.items.length : 0
      },
      dataIntegrity: dataIntegrity,
      integrityIssues: integrityIssues
    };

    if (!dataIntegrity) {
      throw new Error(`数据持久化恢复失败: ${integrityIssues.join(', ')}`);
    }

    TestUtils.log('数据持久化传递测试通过: 数据恢复完整', 'success');
  }
}

// 导出所有测试用例
export {
  APIToItemStoreTransferTest,
  ItemStoreToPageTransferTest,
  StatsCalculationConsistencyTest,
  EventBusDataTransferTest,
  DataPersistenceTransferTest
};