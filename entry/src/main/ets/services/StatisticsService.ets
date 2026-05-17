/**
 * 统计数据服务
 * 专门用于获取和处理统计数据
 */

import http from '@ohos.net.http';
import { APIConfig } from './APIConfig';
import { ItemStatus, Item } from '../models/ItemModel';
import { itemStore } from '../store/ItemStore';

// 统计概览响应接口（与后端API一致）
export interface OverviewStatsResponse {
  totalItems: number;
  normalItems: number;
  expiringItems: number;
  expiredItems: number;
  lowStockItems: number;
  usedUpItems: number;
}

// 统计数据接口
interface OverviewStats {
  totalItems: number;
  normalItems: number;
  expiringItems: number;
  expiredItems: number;
  usedUpItems: number;
}

interface CategoryStat {
  name: string;
  count: number;
  percentage: number;
}

interface LocationStat {
  name: string;
  count: number;
  percentage: number;
}

interface TimePeriodStats {
  added: number;
  expired: number;
}

interface TimeStats {
  week: TimePeriodStats;
  month: TimePeriodStats;
  year: TimePeriodStats;
}

export interface StatisticsData {
  overview: OverviewStats;
  categories: CategoryStat[];
  locations: LocationStat[];
  timeStats: TimeStats;
  updatedAt: string;
}

// 分类数据接口
export interface CategoryData {
  id: string;
  name: string;
  itemCount: number;
}

// 位置数据接口
export interface LocationData {
  id: string;
  name: string;
  itemCount: number;
}

export class StatisticsService {
  private httpClient: http.HttpRequest;

  constructor() {
    this.httpClient = http.createHttp();
  }

  /**
   * 获取统计概览数据（首页使用）
   */
  async getOverviewStats(token: string): Promise<OverviewStatsResponse> {
    const url = `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.STATS_OVERVIEW}`;

    try {
      console.log('StatisticsService: 获取统计概览，URL:', url);

      const response = await this.httpClient.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${token}`
        },
        connectTimeout: APIConfig.TIMEOUT.CONNECT,
        readTimeout: APIConfig.TIMEOUT.REQUEST
      });

      console.log('StatisticsService: 统计概览响应状态码:', response.responseCode);

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result as string) as Record<string, Object>;

        // 【调试】打印完整的原始响应数据
        console.log('StatisticsService: ========== 原始API响应开始 ==========');
        console.log('StatisticsService: 原始响应:', JSON.stringify(result));
        console.log('StatisticsService: ========== 原始API响应结束 ==========');

        // 兼容多种响应格式，使用辅助函数提取数据
        const statsData = this.parseOverviewStats(result);
        console.log('StatisticsService: 解析后的统计概览数据:', JSON.stringify(statsData));
        console.log('StatisticsService: normalItems字段值:', statsData.normalItems);
        return statsData;
      } else if (response.responseCode === 401) {
        throw new Error('认证失败，请重新登录');
      } else if (response.responseCode === 404) {
        console.warn('StatisticsService: 统计API端点不存在，使用基于物品数据的统计方案');
        return await this.getFallbackOverviewStats(token);
      } else if (response.responseCode === 500) {
        throw new Error('服务器内部错误');
      } else {
        throw new Error(`请求失败，状态码: ${response.responseCode}`);
      }
    } catch (error) {
      console.error('StatisticsService: 获取统计概览失败:', error);
      // 失败时使用备用方案
      return await this.getFallbackOverviewStats(token);
    }
  }

  /**
   * 解析统计概览数据，兼容多种响应格式
   */
  private parseOverviewStats(result: Record<string, Object>): OverviewStatsResponse {
    let dataSource: Record<string, Object>;

    // 格式1: {success: true, data: { overview: {...} }}
    if (result.success as boolean && result.data &&
      (result.data as Record<string, Object>).overview) {
      console.log('StatisticsService: 使用格式1（success + data.overview）');
      dataSource = (result.data as Record<string, Object>).overview as Record<string, Object>;
    }
    // 格式2: {success: true, data: {...}}
    else if (result.success as boolean && result.data) {
      console.log('StatisticsService: 使用格式2（success + data）');
      dataSource = result.data as Record<string, Object>;
    }
    // 格式3: {code: 200, data: { overview: {...} }}
    else if (result.code === 200 && result.data &&
      (result.data as Record<string, Object>).overview) {
      console.log('StatisticsService: 使用格式3（code + data.overview）');
      dataSource = (result.data as Record<string, Object>).overview as Record<string, Object>;
    }
    // 格式4: {code: 200, data: {...}}
    else if (result.code === 200 && result.data) {
      console.log('StatisticsService: 使用格式4（code + data）');
      dataSource = result.data as Record<string, Object>;
    }
    // 格式5: {overview: {...}}
    else if (result.overview) {
      console.log('StatisticsService: 使用格式5（overview）');
      dataSource = result.overview as Record<string, Object>;
    }
    // 格式6: {stats: {...}}
    else if (result.stats) {
      console.log('StatisticsService: 使用格式6（stats）');
      dataSource = result.stats as Record<string, Object>;
    }
    // 格式7: 直接是数据对象 {totalItems: ..., normalItems: ...}
    else if (result.totalItems !== undefined) {
      console.log('StatisticsService: 使用格式7（直接数据）');
      dataSource = result;
    }
    else {
      throw new Error('统计数据格式错误: ' + JSON.stringify(result));
    }

    // 安全地提取每个字段，提供默认值，支持多种字段名
    const getNumberField = (obj: Record<string, Object>, keys: string[], defaultValue: number): number => {
      // 尝试从多个可能的字段名中获取值
      for (const key of keys) {
        const value = obj[key];
        if (value !== undefined && value !== null) {
          console.log(`StatisticsService: 解析字段 ${key}, 值: ${value}, 类型: ${typeof value}`);
          if (typeof value === 'number') {
            return value;
          }
          if (typeof value === 'string') {
            const parsed = parseInt(value);
            if (!isNaN(parsed)) {
              return parsed;
            }
          }
        }
      }
      console.warn(`StatisticsService: 字段 ${keys.join('/')} 未找到或无效，使用默认值 ${defaultValue}`);
      return defaultValue;
    };

    // 打印所有可用的字段名
    console.log('StatisticsService: 数据源中的所有字段:', Object.keys(dataSource).join(', '));

    const statsResult: OverviewStatsResponse = {
      totalItems: getNumberField(dataSource, ['totalItems', 'total_items', 'total', 'count'], 0),
      normalItems: getNumberField(dataSource, ['normalItems', 'normal_items', 'normal', 'healthyItems'], 0),
      expiringItems: getNumberField(dataSource, ['expiringItems', 'expiring_items', 'expiring', 'expiringSoon'], 0),
      expiredItems: getNumberField(dataSource, ['expiredItems', 'expired_items', 'expired'], 0),
      lowStockItems: getNumberField(dataSource, ['lowStockItems', 'low_stock_items', 'lowStock', 'low_stock'], 0),
      usedUpItems: getNumberField(dataSource, ['usedUpItems', 'used_up_items', 'usedUp', 'outOfStock', 'used_up'], 0)
    };

    console.log('StatisticsService: 解析结果:', JSON.stringify(statsResult));

    const items = itemStore.getItems();
    if (items.length > 0) {
      const localOverview = this.calculateOverviewFromItems(items);

      // 后端返回 data.overview 缺失或字段名不匹配时，首页会错误显示全 0，这里回退到本地已加载数据
      if (statsResult.totalItems === 0 && localOverview.totalItems > 0) {
        console.warn('StatisticsService: 解析结果为空，回退到本地统计概览');
        return localOverview;
      }

      // 低库存通常不在概览接口里返回，使用本地统计补齐该字段
      if (statsResult.lowStockItems === 0 && localOverview.lowStockItems > 0) {
        statsResult.lowStockItems = localOverview.lowStockItems;
      }

      // 后端API可能不返回normalItems字段，使用本地计算值作为备用
      if (statsResult.normalItems === 0 && localOverview.normalItems > 0) {
        console.warn('StatisticsService: 后端未返回normalItems，使用本地计算值:', localOverview.normalItems);
        statsResult.normalItems = localOverview.normalItems;
      }

      // 同样处理usedUpItems字段
      if (statsResult.usedUpItems === 0 && localOverview.usedUpItems > 0) {
        statsResult.usedUpItems = localOverview.usedUpItems;
      }
    }

    return statsResult;
  }

  /**
   * 获取综合统计数据
   */
  async getStatistics(token: string): Promise<StatisticsData> {
    const url = `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.STATS_OVERVIEW}`;

    try {
      console.log('StatisticsService: 获取统计数据，URL:', url);

      const response = await this.httpClient.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${token}`
        },
        connectTimeout: APIConfig.TIMEOUT.CONNECT,
        readTimeout: APIConfig.TIMEOUT.REQUEST
      });

      console.log('StatisticsService: 统计数据响应状态码:', response.responseCode);

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result as string) as Record<string, Object>;

        // 使用 parseOverviewStats 解析概览数据
        const overviewData = this.parseOverviewStats(result);
        console.log('StatisticsService: 统计概览解析成功:', JSON.stringify(overviewData));

        // 获取物品数据来计算分类和位置统计
        itemStore.setAuthToken(token);
        const items = itemStore.getItems();

        // 构造完整的 StatisticsData
        const statisticsData: StatisticsData = {
          overview: {
            totalItems: overviewData.totalItems,
            normalItems: overviewData.normalItems,
            expiringItems: overviewData.expiringItems,
            expiredItems: overviewData.expiredItems,
            usedUpItems: overviewData.usedUpItems
          },
          categories: this.calculateCategoryStats(items, overviewData.totalItems),
          locations: this.calculateLocationStats(items, overviewData.totalItems),
          timeStats: {
            week: { added: this.getItemsCountInTimeRange(items, 7), expired: 0 },
            month: { added: this.getItemsCountInTimeRange(items, 30), expired: 0 },
            year: { added: this.getItemsCountInTimeRange(items, 365), expired: 0 }
          },
          updatedAt: new Date().toISOString()
        };

        console.log('StatisticsService: 统计数据构造完成');
        return statisticsData;
      } else if (response.responseCode === 401) {
        throw new Error('认证失败，请重新登录');
      } else if (response.responseCode === 404) {
        console.warn('StatisticsService: 统计API端点不存在，使用基于物品数据的统计方案');
        return await this.getFallbackStatistics(token);
      } else if (response.responseCode === 500) {
        throw new Error('服务器内部错误');
      } else {
        throw new Error(`请求失败，状态码: ${response.responseCode}`);
      }
    } catch (error) {
      console.error('StatisticsService: 获取统计数据失败:', error);
      // 失败时使用备用方案
      return await this.getFallbackStatistics(token);
    }
  }

  /**
   * 计算分类统计
   */
  private calculateCategoryStats(items: Item[], totalItems: number): CategoryStat[] {
    const categoryCountMap = new Map<string, number>();
    items.forEach(item => {
      const category = item.category || 'other';
      categoryCountMap.set(category, (categoryCountMap.get(category) || 0) + 1);
    });

    const categories: CategoryStat[] = [];
    const categoryEntries = categoryCountMap.entries();
    for (let i = 0; i < categoryCountMap.size; i++) {
      const entry = categoryEntries.next().value as [string, number] | undefined;
      if (entry) {
        const name = entry[0];
        const count = entry[1];
        categories.push({
          name: this.getCategoryName(name),
          count,
          percentage: totalItems > 0 ? Math.round((count / totalItems) * 100) : 0
        });
      }
    }
    return categories;
  }

  /**
   * 计算位置统计
   */
  private calculateLocationStats(items: Item[], totalItems: number): LocationStat[] {
    const locationCountMap = new Map<string, number>();
    items.forEach(item => {
      const location = item.location || '未知位置';
      locationCountMap.set(location, (locationCountMap.get(location) || 0) + 1);
    });

    const locations: LocationStat[] = [];
    const locationEntries = locationCountMap.entries();
    for (let i = 0; i < locationCountMap.size; i++) {
      const entry = locationEntries.next().value as [string, number] | undefined;
      if (entry) {
        const name = entry[0];
        const count = entry[1];
        locations.push({
          name,
          count,
          percentage: totalItems > 0 ? Math.round((count / totalItems) * 100) : 0
        });
      }
    }
    return locations;
  }

  /**
   * 获取分类统计数据（备用方案）
   */
  async getCategories(token: string): Promise<CategoryData[]> {
    const url = `${APIConfig.getAPIBaseURL()}/categories`;

    try {
      console.log('StatisticsService: 获取分类数据，URL:', url);

      const response = await this.httpClient.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${token}`
        },
        connectTimeout: APIConfig.TIMEOUT.CONNECT,
        readTimeout: APIConfig.TIMEOUT.REQUEST
      });

      console.log('StatisticsService: 分类数据响应状态码:', response.responseCode);

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result as string) as Record<string, Object>;

        if (result.success as boolean && result.data) {
          console.log('StatisticsService: 分类数据获取成功');
          return result.data as CategoryData[];
        } else {
          throw new Error(String(result.message) || '分类数据格式错误');
        }
      } else if (response.responseCode === 401) {
        throw new Error('认证失败，请重新登录');
      } else if (response.responseCode === 500) {
        throw new Error('获取分类数据失败');
      } else {
        throw new Error(`请求失败，状态码: ${response.responseCode}`);
      }
    } catch (error) {
      console.error('StatisticsService: 获取分类数据失败:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 获取位置统计数据（备用方案）
   */
  async getLocations(token: string): Promise<LocationData[]> {
    const url = `${APIConfig.getAPIBaseURL()}/locations`;

    try {
      console.log('StatisticsService: 获取位置数据，URL:', url);

      const response = await this.httpClient.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${token}`
        },
        connectTimeout: APIConfig.TIMEOUT.CONNECT,
        readTimeout: APIConfig.TIMEOUT.REQUEST
      });

      console.log('StatisticsService: 位置数据响应状态码:', response.responseCode);

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result as string) as Record<string, Object>;

        if (result.success as boolean && result.data) {
          console.log('StatisticsService: 位置数据获取成功');
          return result.data as LocationData[];
        } else {
          throw new Error(String(result.message) || '位置数据格式错误');
        }
      } else if (response.responseCode === 401) {
        throw new Error('认证失败，请重新登录');
      } else if (response.responseCode === 500) {
        throw new Error('获取位置数据失败');
      } else {
        throw new Error(`请求失败，状态码: ${response.responseCode}`);
      }
    } catch (error) {
      console.error('StatisticsService: 获取位置数据失败:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 备用统计概览方案：基于物品数据计算统计
   */
  private async getFallbackOverviewStats(token: string): Promise<OverviewStatsResponse> {
    console.log('StatisticsService: 使用备用统计概览方案');

    try {
      // 设置认证令牌到ItemStore
      itemStore.setAuthToken(token);

      // 获取所有物品数据
      const items = itemStore.getItems();
      console.log('StatisticsService: 基于本地', items.length, '个物品计算统计概览');
      return this.calculateOverviewFromItems(items);
    } catch (error) {
      console.error('StatisticsService: 备用统计概览方案失败:', error);
      // 返回空数据
      return {
        totalItems: 0,
        normalItems: 0,
        expiringItems: 0,
        expiredItems: 0,
        lowStockItems: 0,
        usedUpItems: 0
      };
    }
  }

  /**
   * 备用统计方案：基于物品数据计算统计
   */
  private async getFallbackStatistics(token: string): Promise<StatisticsData> {
    console.log('StatisticsService: 使用备用统计方案');

    try {
      // 设置认证令牌到ItemStore
      itemStore.setAuthToken(token);
      
      // 获取所有物品数据
      const items = itemStore.getItems();
      console.log('StatisticsService: 基于本地', items.length, '个物品计算统计');

      return this.calculateStatisticsFromItems(items);
    } catch (error) {
      console.error('StatisticsService: 备用统计方案失败:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 基于物品数据计算统计
   */
  private calculateStatisticsFromItems(items: Item[]): StatisticsData {
    console.log('StatisticsService: 开始计算统计数据...');

    // 计算概览统计
    const overviewStats = this.calculateOverviewFromItems(items);
    const overview: OverviewStats = {
      totalItems: overviewStats.totalItems,
      normalItems: overviewStats.normalItems,
      expiringItems: overviewStats.expiringItems,
      expiredItems: overviewStats.expiredItems,
      usedUpItems: overviewStats.usedUpItems
    };

    // 计算分类统计
    const categoryCountMap = new Map<string, number>();
    items.forEach(item => {
      const category = item.category || 'other';
      categoryCountMap.set(category, (categoryCountMap.get(category) || 0) + 1);
    });

    const categories: CategoryStat[] = [];
    const categoryEntries = categoryCountMap.entries();
    for (let i = 0; i < categoryCountMap.size; i++) {
      const entry = categoryEntries.next().value as [string, number] | undefined;
      if (entry) {
        const name = entry[0];
        const count = entry[1];
        categories.push({
          name: this.getCategoryName(name),
          count,
          percentage: overview.totalItems > 0 ? Math.round((count / overview.totalItems) * 100) : 0
        });
      }
    }

    // 计算位置统计
    const locationCountMap = new Map<string, number>();
    items.forEach(item => {
      const location = item.location || '未知位置';
      locationCountMap.set(location, (locationCountMap.get(location) || 0) + 1);
    });

    const locations: LocationStat[] = [];
    const locationEntries = locationCountMap.entries();
    for (let i = 0; i < locationCountMap.size; i++) {
      const entry = locationEntries.next().value as [string, number] | undefined;
      if (entry) {
        const name = entry[0];
        const count = entry[1];
        locations.push({
          name,
          count,
          percentage: overview.totalItems > 0 ? Math.round((count / overview.totalItems) * 100) : 0
        });
      }
    }

    // 计算时间统计（简化版）
    const now = new Date();
    const timeStats: TimeStats = {
      week: { added: this.getItemsCountInTimeRange(items, 7), expired: 0 },
      month: { added: this.getItemsCountInTimeRange(items, 30), expired: 0 },
      year: { added: this.getItemsCountInTimeRange(items, 365), expired: 0 }
    };

    const statisticsData: StatisticsData = {
      overview,
      categories,
      locations,
      timeStats,
      updatedAt: new Date().toISOString()
    };

    console.log('StatisticsService: 统计计算完成:', {
      totalItems: overview.totalItems,
      categoriesCount: categories.length,
      locationsCount: locations.length
    });

    return statisticsData;
  }

  /**
   * 基于物品列表计算概览统计，用于接口兜底和字段补齐
   */
  private calculateOverviewFromItems(items: Item[]): OverviewStatsResponse {
    const LOW_STOCK_THRESHOLD = 3;
    let normalItems = 0;
    let expiringItems = 0;
    let expiredItems = 0;
    let lowStockItems = 0;
    let usedUpItems = 0;
    const today = new Date();

    console.log('StatisticsService: ========== 本地统计计算开始 ==========');
    console.log('StatisticsService: 物品总数:', items.length);

    items.forEach(item => {
      const quantity = typeof item.quantity === 'string' ? parseInt(item.quantity) || 0 : item.quantity;

      if (quantity <= 0) {
        usedUpItems++;
        console.log(`StatisticsService: 物品 "${item.name}" 数量为0，计入usedUpItems`);
      } else if (quantity <= LOW_STOCK_THRESHOLD) {
        lowStockItems++;
        console.log(`StatisticsService: 物品 "${item.name}" 数量为${quantity}(≤${LOW_STOCK_THRESHOLD})，计入lowStockItems`);
      }

      if (item.expiryDate) {
        const expiryDate = new Date(item.expiryDate);
        const daysUntilExpiry = Math.ceil((expiryDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));

        console.log(`StatisticsService: 物品 "${item.name}" 过期日期: ${item.expiryDate}, 距离过期: ${daysUntilExpiry}天`);

        if (daysUntilExpiry < 0) {
          expiredItems++;
          console.log(`StatisticsService: -> 计入expiredItems`);
          return;
        }

        if (daysUntilExpiry <= 7) {
          expiringItems++;
          console.log(`StatisticsService: -> 计入expiringItems`);
          return;
        }
      } else {
        console.log(`StatisticsService: 物品 "${item.name}" 无过期日期`);
      }

      normalItems++;
      console.log(`StatisticsService: 物品 "${item.name}" 计入normalItems`);
    });

    const result: OverviewStatsResponse = {
      totalItems: items.length,
      normalItems,
      expiringItems,
      expiredItems,
      lowStockItems,
      usedUpItems
    };

    console.log('StatisticsService: ========== 本地统计计算完成 ==========');
    console.log('StatisticsService: 统计结果:', JSON.stringify(result));
    console.log('StatisticsService: ======================================');

    return result;
  }

  /**
   * 获取分类显示名称
   */
  private getCategoryName(categoryValue: string): string {
    const categoryNames: Record<string, string> = {
      'food': '食品',
      'medicine': '药品',
      'cosmetics': '化妆品',
      'skincare': '护肤品',
      'cleaning': '清洁用品',
      'daily': '日用品',
      'daily_use': '日用品',
      'other': '其他'
    };
    return categoryNames[categoryValue] || categoryValue;
  }

  /**
   * 获取指定时间范围内创建的物品数量
   */
  private getItemsCountInTimeRange(items: Item[], days: number): number {
    const cutoffDate = new Date(Date.now() - days * 24 * 60 * 60 * 1000);
    return items.filter(item => {
      if (!item.createdAt) return false;
      try {
        const itemDate = new Date(item.createdAt);
        return itemDate >= cutoffDate;
      } catch {
        return false;
      }
    }).length;
  }

  /**
   * 销毁HTTP客户端
   */
  destroy(): void {
    this.httpClient.destroy();
  }
}

// 导出单例实例
export const statisticsService = new StatisticsService();
