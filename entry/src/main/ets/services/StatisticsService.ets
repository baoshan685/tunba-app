/**
 * 统计数据服务
 * 专门用于获取和处理统计数据
 */

import http from '@ohos.net.http';
import { APIConfig } from './APIConfig';
import { ItemStatus, Item } from '../models/ItemModel';
import { itemStore } from '../store/ItemStore';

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
   * 获取综合统计数据
   */
  async getStatistics(token: string): Promise<StatisticsData> {
    const url = `${APIConfig.getAPIBaseURL()}/statistics`;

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

        if (result.success as boolean && result.data) {
          console.log('StatisticsService: 统计数据获取成功');
          return result.data as StatisticsData;
        } else {
          throw new Error(String(result.message) || '统计数据格式错误');
        }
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
      throw error instanceof Error ? error : new Error(String(error));
    }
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
    const overview: OverviewStats = {
      totalItems: items.length,
      normalItems: items.filter(item =>
        item.status === ItemStatus.NORMAL || item.status === 'normal'
      ).length,
      expiringItems: items.filter(item =>
        item.status === ItemStatus.EXPIRING_SOON ||
        item.status === 'expiring_soon' ||
        item.status === ItemStatus.EXPIRING ||
        item.status === 'expiring'
      ).length,
      expiredItems: items.filter(item =>
        item.status === ItemStatus.EXPIRED || item.status === 'expired'
      ).length,
      usedUpItems: items.filter(item =>
        item.status === ItemStatus.USED_UP || item.status === 'used_up'
      ).length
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
   * 获取分类显示名称
   */
  private getCategoryName(categoryValue: string): string {
    const categoryNames: Record<string, string> = {
      'food': '食品',
      'medicine': '药品',
      'cosmetics': '化妆品',
      'cleaning': '清洁用品',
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