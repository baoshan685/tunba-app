#!/usr/bin/env node

/**
 * 创建模拟数据来测试前端逻辑
 * 模拟后端返回18个物品，3个分类的情况
 */

// 模拟物品数据
const mockItems = [
  // 食品分类 (6个)
  { id: 1, name: '苹果', category: 'food', quantity: 10, unit: '个', location: '厨房', status: 'normal', createdAt: '2024-01-15T10:30:00Z', expiryDate: '2024-02-15T10:30:00Z' },
  { id: 2, name: '牛奶', category: 'food', quantity: 2, unit: '盒', location: '冰箱', status: 'expiring', createdAt: '2024-01-20T14:20:00Z', expiryDate: '2024-01-28T14:20:00Z' },
  { id: 3, name: '面包', category: 'food', quantity: 1, unit: '袋', location: '厨房', status: 'normal', createdAt: '2024-01-25T09:15:00Z', expiryDate: '2024-02-05T09:15:00Z' },
  { id: 4, name: '鸡蛋', category: 'food', quantity: 12, unit: '个', location: '冰箱', status: 'normal', createdAt: '2024-01-18T16:45:00Z', expiryDate: '2024-02-18T16:45:00Z' },
  { id: 5, name: '香蕉', category: 'food', quantity: 6, unit: '根', location: '厨房', status: 'expired', createdAt: '2024-01-10T11:00:00Z', expiryDate: '2024-01-20T11:00:00Z' },
  { id: 6, name: '米饭', category: 'food', quantity: 1, unit: '碗', location: '厨房', status: 'used_up', createdAt: '2024-01-22T12:30:00Z', expiryDate: '2024-01-23T12:30:00Z' },

  // 药品分类 (6个)
  { id: 7, name: '感冒药', category: 'medicine', quantity: 1, unit: '盒', location: '药箱', status: 'normal', createdAt: '2024-01-12T08:00:00Z', expiryDate: '2025-01-12T08:00:00Z' },
  { id: 8, name: '创可贴', category: 'medicine', quantity: 20, unit: '片', location: '药箱', status: 'normal', createdAt: '2024-01-15T13:20:00Z', expiryDate: '2026-01-15T13:20:00Z' },
  { id: 9, name: '维生素C', category: 'medicine', quantity: 1, unit: '瓶', location: '药箱', status: 'expiring', createdAt: '2023-12-01T10:15:00Z', expiryDate: '2024-02-01T10:15:00Z' },
  { id: 10, name: '体温计', category: 'medicine', quantity: 1, unit: '个', location: '药箱', status: 'normal', createdAt: '2024-01-05T15:30:00Z', expiryDate: '2030-01-05T15:30:00Z' },
  { id: 11, name: '消毒液', category: 'medicine', quantity: 1, unit: '瓶', location: '药箱', status: 'normal', createdAt: '2024-01-20T09:45:00Z', expiryDate: '2027-01-20T09:45:00Z' },
  { id: 12, name: '止痛药', category: 'medicine', quantity: 1, unit: '盒', location: '药箱', status: 'normal', createdAt: '2024-01-18T14:10:00Z', expiryDate: '2025-07-18T14:10:00Z' },

  // 化妆品分类 (6个)
  { id: 13, name: '洗面奶', category: 'cosmetics', quantity: 1, unit: '瓶', location: '浴室', status: 'normal', createdAt: '2024-01-08T16:20:00Z', expiryDate: '2025-01-08T16:20:00Z' },
  { id: 14, name: '面霜', category: 'cosmetics', quantity: 1, unit: '罐', location: '浴室', status: 'expiring', createdAt: '2023-11-15T11:30:00Z', expiryDate: '2024-02-15T11:30:00Z' },
  { id: 15, name: '口红', category: 'cosmetics', quantity: 3, unit: '支', location: '梳妆台', status: 'normal', createdAt: '2024-01-25T10:00:00Z', expiryDate: '2026-01-25T10:00:00Z' },
  { id: 16, name: '眼霜', category: 'cosmetics', quantity: 1, unit: '瓶', location: '梳妆台', status: 'normal', createdAt: '2024-01-14T13:45:00Z', expiryDate: '2024-12-14T13:45:00Z' },
  { id: 17, name: '香水', category: 'cosmetics', quantity: 1, unit: '瓶', location: '梳妆台', status: 'used_up', createdAt: '2023-10-20T15:00:00Z', expiryDate: '2024-01-20T15:00:00Z' },
  { id: 18, name: '洗发水', category: 'cosmetics', quantity: 1, unit: '瓶', location: '浴室', status: 'normal', createdAt: '2024-01-16T09:30:00Z', expiryDate: '2024-10-16T09:30:00Z' }
];

// 模拟API响应格式
const mockAPIResponses = {
  // 标准格式
  standardFormat: {
    success: true,
    data: {
      items: mockItems,
      total: mockItems.length,
      page: 1,
      limit: 1000
    },
    message: '获取物品列表成功'
  },

  // 数组格式
  arrayFormat: {
    success: true,
    data: mockItems,
    message: '获取物品列表成功'
  },

  // 直接数组格式
  directArrayFormat: mockItems
};

console.log('📊 模拟数据统计:');
console.log('总物品数量:', mockItems.length);
console.log('分类统计:');

// 按分类统计
const categoryStats = {};
mockItems.forEach(item => {
  categoryStats[item.category] = (categoryStats[item.category] || 0) + 1;
});

console.log('分类分布:');
Object.entries(categoryStats).forEach(([category, count]) => {
  console.log(`  ${category}: ${count}个 (${Math.round(count/mockItems.length*100)}%)`);
});

// 按状态统计
const statusStats = {};
mockItems.forEach(item => {
  statusStats[item.status] = (statusStats[item.status] || 0) + 1;
});

console.log('\n状态分布:');
Object.entries(statusStats).forEach(([status, count]) => {
  console.log(`  ${status}: ${count}个 (${Math.round(count/mockItems.length*100)}%)`);
});

// 按位置统计
const locationStats = {};
mockItems.forEach(item => {
  locationStats[item.location] = (locationStats[item.location] || 0) + 1;
});

console.log('\n位置分布:');
Object.entries(locationStats).forEach(([location, count]) => {
  console.log(`  ${location}: ${count}个 (${Math.round(count/mockItems.length*100)}%)`);
});

console.log('\n🧪 前端应该显示的统计数据:');
console.log('总物品数:', mockItems.length);
console.log('分类数:', Object.keys(categoryStats).length);
console.log('正常物品:', statusStats.normal || 0);
console.log('即将到期:', statusStats.expiring || 0);
console.log('已过期:', statusStats.expired || 0);
console.log('已用完:', statusStats.used_up || 0);

console.log('\n💡 模拟数据已生成，可以用于测试前端逻辑');
console.log('如果后端API返回500错误，可以在前端暂时使用这些模拟数据进行测试');