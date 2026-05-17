import { Item, ItemStatus, ItemFilter, UsageRecord, AIRecognitionInfo } from '../models/ItemModel';
import { itemsAPI, usageRecordAPI, UsageRecordCreateRequest } from '../services/ApiService';
import { TimeConstants, ReminderDefaults } from '../utils/Constants';
import { formatDate, getDaysRemaining } from '../utils/DateUtils';
import { Log } from '../utils/Logger';
import { eventBus, AppEvents, EventData } from '../utils/EventBus';

export interface GetItemsParams {
  limit: number;
}

// 辅助函数：将Item转换为Record<string, Object>
const itemToRecord = (item: Item | Object): Record<string, Object> => {
  return item as Record<string, Object>;
};

// 物品状态计算
const calculateItemStatus = (item: Record<string, Object>): ItemStatus => {
  // 优先使用API返回的状态
  if (item.status) {
    const status = String(item.status);
    // 将API状态映射到应用状态
    switch (status) {
      case 'expired':
        return ItemStatus.EXPIRED;
      case 'expiring':
      case 'expiring_soon':
        return ItemStatus.EXPIRING;
      case 'normal':
        return ItemStatus.NORMAL;
      case 'used':
      case 'used_up':
        return ItemStatus.USED;
      default:
        console.warn('ItemStore: 未知的状态值:', status);
        break;
    }
  }

  // 如果API状态无效，使用计算逻辑
  const quantityValue = item.quantity;
  const quantity = typeof quantityValue === 'string' ? parseFloat(quantityValue) : typeof quantityValue === 'number' ? quantityValue : 1;
  if (quantity <= 0) return ItemStatus.USED;

  if (item.expiryDate) {
    const expiryDate = String(item.expiryDate);
    const daysUntilExpiry = getDaysRemaining(expiryDate);

    if (daysUntilExpiry < 0) return ItemStatus.EXPIRED;
    if (daysUntilExpiry <= ReminderDefaults.EXPIRY_WARNING_DAYS) return ItemStatus.EXPIRING;
  }

  return ItemStatus.NORMAL;
};

// 物品过滤逻辑
const filterItemsLogic = (items: Item[], filter: ItemFilter): Item[] => {
  let filtered = [...items];

  if (filter.category) {
    filtered = filtered.filter(item => item.category === filter.category);
  }

  if (filter.status) {
    filtered = filtered.filter(item => item.status === filter.status);
  }

  if (filter.location) {
    filtered = filtered.filter(item => 
      item.location.toLowerCase().includes(filter.location!.toLowerCase())
    );
  }

  if (filter.searchTerm) {
    const term = filter.searchTerm.toLowerCase();
    filtered = filtered.filter(item => 
      item.name.toLowerCase().includes(term) ||
      item.brand?.toLowerCase().includes(term) ||
      item.location.toLowerCase().includes(term)
    );
  }

  // 排序
  if (filter.sortBy) {
    filtered.sort((a, b) => {
      let aValue: string | number | Date, bValue: string | number | Date;
      
      switch (filter.sortBy) {
        case 'name':
          aValue = a.name.toLowerCase();
          bValue = b.name.toLowerCase();
          break;
        case 'expiryDate':
          aValue = a.expiryDate ? new Date(a.expiryDate) : new Date('9999-12-31');
          bValue = b.expiryDate ? new Date(b.expiryDate) : new Date('9999-12-31');
          break;
        case 'purchaseDate':
          aValue = new Date(a.purchaseDate);
          bValue = new Date(b.purchaseDate);
          break;
        case 'quantity':
          aValue = a.quantity;
          bValue = b.quantity;
          break;
        default:
          return 0;
      }
      
      if (aValue < bValue) return filter.sortOrder === 'desc' ? 1 : -1;
      if (aValue > bValue) return filter.sortOrder === 'desc' ? -1 : 1;
      return 0;
    });
  }

  return filtered;
};

// 物品状态管理
export class ItemStore {
  private items: Item[] = [];
  private filteredItems: Item[] = [];
  private usageRecords: UsageRecord[] = [];
  private currentFilter: ItemFilter = {};
  private loading: boolean = false;
  private error: string | null = null;
  private authToken: string | null = null;

  // 获取状态
  getItems(): Item[] {
    return this.items;
  }

  getFilteredItems(): Item[] {
    return this.filteredItems;
  }

  getLoading(): boolean {
    return this.loading;
  }

  getError(): string | null {
    return this.error;
  }

  getCurrentFilter(): ItemFilter {
    return this.currentFilter;
  }

  // 设置认证令牌
  setAuthToken(token: string): void {
    console.log('ItemStore: 设置认证令牌，令牌长度:', token ? token.length : 0);
    this.authToken = token;
  }

  // 获取认证令牌
  getAuthToken(): string | null {
    return this.authToken;
  }

  // 检查是否已认证
  isAuthenticated(): boolean {
    return this.authToken !== null && this.authToken.length > 0;
  }

  // 数据验证和清理
  private validateAndCleanItem(itemObj: Object): Item | null {
    try {
      const item = itemObj as Record<string, Object>;

      // 验证必要字段
      if (!item.id || !item.name) {
        console.warn('ItemStore: 物品缺少必要字段，跳过:', item);
        return null;
      }

      // 清理和转换数据
      const cleanedItem: Item = {
        id: String(item.id),
        name: String(item.name || ''),
        category: String(item.category || 'other'),
        quantity: Number(item.quantity) || 1,
        unit: String(item.unit || '个'),
        location: String(item.location || '未知位置'),
        subLocation: item.subLocation ? String(item.subLocation) : undefined,
        brand: item.brand ? String(item.brand) : undefined,
        price: item.price ? Number(item.price) : undefined,
        purchaseDate: String(item.purchaseDate || new Date().toISOString()),
        expiryDate: item.expiryDate ? String(item.expiryDate) : undefined,
        productionDate: item.productionDate ? String(item.productionDate) : undefined,
        shelfLife: item.shelfLife !== undefined ? (typeof item.shelfLife === 'string' ? parseFloat(item.shelfLife) : Number(item.shelfLife)) : undefined,
        shelfLifeUnit: item.shelfLifeUnit ? String(item.shelfLifeUnit) : undefined,
        notes: item.notes ? String(item.notes) : undefined,
        image: item.image ? String(item.image) : undefined,
        images: Array.isArray(item.images) ? item.images as string[] : [],
        status: calculateItemStatus(item),
        createdAt: String(item.createdAt || new Date().toISOString()),
        updatedAt: String(item.updatedAt || new Date().toISOString()),
        userId: String(item.userId || ''),
        barcode: item.barcode ? String(item.barcode) : undefined,
        tags: Array.isArray(item.tags) ? item.tags as string[] : [],
        consumptionRate: item.consumptionRate ? {
          unit: String((item.consumptionRate as Record<string, Object>).unit || '个'),
          period: Number((item.consumptionRate as Record<string, Object>).period) || 1,
          quantity: Number((item.consumptionRate as Record<string, Object>).quantity) || 1
        } : undefined,
        autoConsumption: item.autoConsumption ? {
          enabled: Boolean((item.autoConsumption as Record<string, Object>).enabled),
          lastProcessedAt: String((item.autoConsumption as Record<string, Object>).lastProcessedAt || '')
        } : undefined,
        usageHistory: Array.isArray(item.usageHistory) ? item.usageHistory as UsageRecord[] : [],
        aiRecognition: item.aiRecognition as AIRecognitionInfo || undefined,
        isRestocked: Boolean(item.isRestocked),
        isProcessed: Boolean(item.isProcessed)
      };

      return cleanedItem;
    } catch (error) {
      console.error('ItemStore: 清理物品数据失败:', itemObj, error);
      return null;
    }
  }

  // 获取物品数据
  async fetchItems(): Promise<void> {
    this.loading = true;
    this.error = null;

    try {
      // 检查认证令牌
      if (!this.authToken) {
        console.warn('ItemStore: 缺少认证令牌，尝试使用空令牌');
        // 如果没有认证令牌，尝试使用空令牌，看看是否能获取到数据
      }

      const params: GetItemsParams = { limit: 1000 };
      console.log('ItemStore: 开始获取物品数据，参数:', params);

      const response = await itemsAPI.getItems(params, this.authToken || undefined);
      console.log('ItemStore: API响应数据:', response);

      if (!response.data) {
        throw new Error('API 返回数据为空');
      }

      // 兼容多种响应格式
      let items: Object[];
      if (response.data.items) {
        // 标准格式: {data: {items: [...]}}
        items = response.data.items;
        console.log('ItemStore: 使用标准格式，items数量:', items.length);
      } else if (Array.isArray(response.data)) {
        // 直接返回数组格式: {data: [...]}
        items = response.data;
        console.log('ItemStore: 使用数组格式，items数量:', items.length);
      } else {
        console.warn('ItemStore: 未知的API响应格式，尝试查找items字段:', Object.keys(response.data));
        // 尝试从响应中查找数组字段
        const entries = Object.entries(itemToRecord(response.data));
        const arrayFields: string[] = [];

        for (let i = 0; i < entries.length; i++) {
          const entry = entries[i];
          const key = entry[0] as string;
          const value = entry[1] as Object;
          if (Array.isArray(value)) {
            arrayFields.push(key);
          }
        }

        if (arrayFields.length > 0) {
          console.log('ItemStore: 找到数组字段:', arrayFields);
          const dataObject = itemToRecord(response.data);
          items = dataObject[arrayFields[0]] as Object[];
        } else {
          const keys = Object.keys(response.data);
          throw new Error(`API 返回数据格式错误，找不到物品数组。可用字段: ${keys.join(', ')}`);
        }
      }

      if (!Array.isArray(items)) {
        throw new Error('API 返回的items不是数组格式');
      }

      console.log('ItemStore: 成功解析物品数组，数量:', items.length);

      // 验证和清理每个物品的数据
      const itemsWithStatus: Item[] = [];
      let skippedCount = 0;

      for (let i = 0; i < items.length; i++) {
        const item = items[i];
        const cleanedItem = this.validateAndCleanItem(item);

        if (cleanedItem) {
          itemsWithStatus.push(cleanedItem);
        } else {
          skippedCount++;
        }
      }

      if (skippedCount > 0) {
        console.warn(`ItemStore: 跳过了 ${skippedCount} 个无效物品`);
      }

      this.items = itemsWithStatus;
      this.filteredItems = filterItemsLogic(itemsWithStatus, this.currentFilter);
      this.loading = false;

      Log.info('ItemStore', `成功加载 ${itemsWithStatus.length} 个物品`);

        // 发布数据加载事件
      const dataLoadEvent: EventData = {
        count: itemsWithStatus.length,
        timestamp: new Date().toISOString()
      };
      eventBus.emit(AppEvents.ITEMS_LOADED, dataLoadEvent);
    } catch (error) {
      console.error('ItemStore: 获取物品数据失败:', error);
      console.error('ItemStore: 错误消息:', error.message);

      // 对于所有错误，都尝试使用模拟数据
      console.warn('ItemStore: API请求失败，使用模拟数据用于演示');
      this.error = '无法连接到服务器，正在使用演示数据';
      try {
        await this.loadMockData();
        return;
      } catch (mockError) {
        console.error('ItemStore: 加载模拟数据也失败:', mockError);
        this.items = [];
        this.filteredItems = [];
        this.loading = false;
        throw new Error('数据加载失败');
      }
    }
  }

  // 加载模拟数据（用于服务器不可用时的演示）
  private async loadMockData(): Promise<void> {
    console.log('========== ItemStore: 开始加载模拟数据 ==========');

    // 获取当前时间，确保模拟数据的时间戳是近期的
    const now = new Date();
    const oneDayAgo = new Date(now.getTime() - 24 * 60 * 60 * 1000);
    const twoDaysAgo = new Date(now.getTime() - 2 * 24 * 60 * 60 * 1000);
    const oneWeekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);
    const twoWeeksAgo = new Date(now.getTime() - 14 * 24 * 60 * 60 * 1000);

    // 辅助函数：获取前一个月的时间
    const oneMonthAgo = (): Date => {
      const date = new Date(now);
      date.setMonth(date.getMonth() - 1);
      return date;
    };

    const twoMonthsAgo = (): Date => {
      const date = new Date(now);
      date.setMonth(date.getMonth() - 2);
      return date;
    };

    const threeMonthsAgo = (): Date => {
      const date = new Date(now);
      date.setMonth(date.getMonth() - 3);
      return date;
    };

    // 模拟物品数据 - 确保创建时间在合理范围内
    const mockItemsData: Item[] = [
      // 食品分类 (6个)
      { id: '1', name: '苹果', category: 'food', quantity: 10, unit: '个', location: '厨房', status: 'normal', createdAt: oneWeekAgo.toISOString(), updatedAt: oneDayAgo.toISOString(), userId: '1', purchaseDate: oneWeekAgo.toISOString(), expiryDate: new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '2', name: '牛奶', category: 'food', quantity: 2, unit: '盒', location: '冰箱', status: 'expiring', createdAt: twoWeeksAgo.toISOString(), updatedAt: twoDaysAgo.toISOString(), userId: '1', purchaseDate: twoWeeksAgo.toISOString(), expiryDate: new Date(now.getTime() + 3 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '3', name: '面包', category: 'food', quantity: 1, unit: '袋', location: '厨房', status: 'normal', createdAt: oneDayAgo.toISOString(), updatedAt: oneDayAgo.toISOString(), userId: '1', purchaseDate: oneDayAgo.toISOString(), expiryDate: new Date(now.getTime() + 10 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '4', name: '鸡蛋', category: 'food', quantity: 12, unit: '个', location: '冰箱', status: 'normal', createdAt: twoWeeksAgo.toISOString(), updatedAt: oneWeekAgo.toISOString(), userId: '1', purchaseDate: twoWeeksAgo.toISOString(), expiryDate: new Date(now.getTime() + 60 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '5', name: '香蕉', category: 'food', quantity: 6, unit: '根', location: '厨房', status: 'expired', createdAt: twoWeeksAgo.toISOString(), updatedAt: twoWeeksAgo.toISOString(), userId: '1', purchaseDate: twoWeeksAgo.toISOString(), expiryDate: new Date(now.getTime() - 5 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '6', name: '米饭', category: 'food', quantity: 1, unit: '碗', location: '厨房', status: 'used_up', createdAt: oneWeekAgo.toISOString(), updatedAt: oneDayAgo.toISOString(), userId: '1', purchaseDate: oneWeekAgo.toISOString(), expiryDate: new Date(now.getTime() + 1 * 24 * 60 * 60 * 1000).toISOString() },

      // 药品分类 (6个)
      { id: '7', name: '感冒药', category: 'medicine', quantity: 1, unit: '盒', location: '药箱', status: 'normal', createdAt: oneMonthAgo().toISOString(), updatedAt: oneWeekAgo.toISOString(), userId: '1', purchaseDate: oneMonthAgo().toISOString(), expiryDate: new Date(now.getTime() + 365 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '8', name: '创可贴', category: 'medicine', quantity: 20, unit: '片', location: '药箱', status: 'normal', createdAt: oneMonthAgo().toISOString(), updatedAt: oneDayAgo.toISOString(), userId: '1', purchaseDate: oneMonthAgo().toISOString(), expiryDate: new Date(now.getTime() + 365 * 2 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '9', name: '维生素C', category: 'medicine', quantity: 1, unit: '瓶', location: '药箱', status: 'expiring', createdAt: twoMonthsAgo().toISOString(), updatedAt: twoWeeksAgo.toISOString(), userId: '1', purchaseDate: twoMonthsAgo().toISOString(), expiryDate: new Date(now.getTime() + 7 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '10', name: '体温计', category: 'medicine', quantity: 1, unit: '个', location: '药箱', status: 'normal', createdAt: twoMonthsAgo().toISOString(), updatedAt: oneMonthAgo().toISOString(), userId: '1', purchaseDate: twoMonthsAgo().toISOString(), expiryDate: new Date(now.getTime() + 365 * 10 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '11', name: '消毒液', category: 'medicine', quantity: 1, unit: '瓶', location: '药箱', status: 'normal', createdAt: oneWeekAgo.toISOString(), updatedAt: oneDayAgo.toISOString(), userId: '1', purchaseDate: oneWeekAgo.toISOString(), expiryDate: new Date(now.getTime() + 365 * 3 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '12', name: '止痛药', category: 'medicine', quantity: 1, unit: '盒', location: '药箱', status: 'normal', createdAt: oneMonthAgo().toISOString(), updatedAt: twoWeeksAgo.toISOString(), userId: '1', purchaseDate: oneMonthAgo().toISOString(), expiryDate: new Date(now.getTime() + 365 * 1.5 * 24 * 60 * 60 * 1000).toISOString() },

      // 化妆品分类 (6个)
      { id: '13', name: '洗面奶', category: 'cosmetics', quantity: 1, unit: '瓶', location: '浴室', status: 'normal', createdAt: twoWeeksAgo.toISOString(), updatedAt: oneWeekAgo.toISOString(), userId: '1', purchaseDate: twoWeeksAgo.toISOString(), expiryDate: new Date(now.getTime() + 365 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '14', name: '面霜', category: 'cosmetics', quantity: 1, unit: '罐', location: '浴室', status: 'expiring', createdAt: twoMonthsAgo().toISOString(), updatedAt: oneMonthAgo().toISOString(), userId: '1', purchaseDate: twoMonthsAgo().toISOString(), expiryDate: new Date(now.getTime() + 21 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '15', name: '口红', category: 'cosmetics', quantity: 3, unit: '支', location: '梳妆台', status: 'normal', createdAt: oneDayAgo.toISOString(), updatedAt: oneDayAgo.toISOString(), userId: '1', purchaseDate: oneDayAgo.toISOString(), expiryDate: new Date(now.getTime() + 365 * 2 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '16', name: '眼霜', category: 'cosmetics', quantity: 1, unit: '瓶', location: '梳妆台', status: 'normal', createdAt: oneWeekAgo.toISOString(), updatedAt: oneDayAgo.toISOString(), userId: '1', purchaseDate: oneWeekAgo.toISOString(), expiryDate: new Date(now.getTime() + 330 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '17', name: '香水', category: 'cosmetics', quantity: 1, unit: '瓶', location: '梳妆台', status: 'used_up', createdAt: threeMonthsAgo().toISOString(), updatedAt: oneMonthAgo().toISOString(), userId: '1', purchaseDate: threeMonthsAgo().toISOString(), expiryDate: new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000).toISOString() },
      { id: '18', name: '洗发水', category: 'cosmetics', quantity: 1, unit: '瓶', location: '浴室', status: 'normal', createdAt: oneWeekAgo.toISOString(), updatedAt: oneDayAgo.toISOString(), userId: '1', purchaseDate: oneWeekAgo.toISOString(), expiryDate: new Date(now.getTime() + 270 * 24 * 60 * 60 * 1000).toISOString() }
    ];

    try {
      // 验证和清理模拟数据
      const itemsWithStatus: Item[] = [];
      let skippedCount = 0;

      console.log('ItemStore: 开始验证和清理模拟数据，总数:', mockItemsData.length);
      for (let i = 0; i < mockItemsData.length; i++) {
        const item = mockItemsData[i];
        const cleanedItem = this.validateAndCleanItem(item);

        if (cleanedItem) {
          itemsWithStatus.push(cleanedItem);
        } else {
          skippedCount++;
          console.warn('ItemStore: 模拟数据验证失败，跳过物品:', item);
        }
      }

      console.log('ItemStore: 模拟数据验证完成，成功:', itemsWithStatus.length, '跳过:', skippedCount);

      this.items = itemsWithStatus;
      this.filteredItems = filterItemsLogic(itemsWithStatus, this.currentFilter);
      this.loading = false;

      console.log(`========== ItemStore: 成功加载 ${itemsWithStatus.length} 个模拟物品 ==========`);

      // 输出模拟数据统计
      console.log('ItemStore: 模拟数据统计:');
      const categoryStats: Record<string, number> = {};
      const statusStats: Record<string, number> = {};

      itemsWithStatus.forEach(item => {
        categoryStats[item.category] = (categoryStats[item.category] || 0) + 1;
        statusStats[item.status] = (statusStats[item.status] || 0) + 1;
      });

      console.log('分类统计:', categoryStats);
      console.log('状态统计:', statusStats);

      // 发布模拟数据加载事件
      const loadDataEvent: EventData = {
        count: itemsWithStatus.length,
        isMockData: true,
        timestamp: new Date().toISOString()
      };
      eventBus.emit(AppEvents.ITEMS_LOADED, loadDataEvent);

    } catch (error) {
      console.error('ItemStore: 加载模拟数据失败:', error);
      this.loading = false;
      throw new Error('加载模拟数据失败');
    }
  }

  // 清理物品数据，移除后端不支持的字段
  private cleanItemDataForAPI(itemData: Object): Object {
    const item = itemData as Record<string, Object>;
    const cleaned: Record<string, Object> = {};

    // 创建/更新物品时不应该发送的字段（后端会自动生成或只读）
    const excludedFields = [
      'id',           // ID在URL中
      'createdAt',    // 后端自动生成
      'updatedAt',    // 后端自动生成
      'userId',       // 后端从token获取
      'status',       // 后端自动计算
      'usageHistory', // 后端管理
      'isRestocked',  // 内部标志
      'isProcessed'   // 内部标志
    ];

    const keys = Object.keys(item);
    for (let i = 0; i < keys.length; i++) {
      const key = keys[i];

      // 跳过排除的字段
      if (excludedFields.includes(key)) {
        continue;
      }

      // 跳过空字符串和undefined值
      const value = item[key];
      if (value === '' || value === undefined || value === null) {
        continue;
      }

      if (key === 'aiRecognition') {
        const aiRec = item[key] as Record<string, Object>;
        if (aiRec) {
          const aiRecCleaned: Record<string, Object> = {};
          aiRecCleaned['confidence'] = aiRec.confidence;
          aiRecCleaned['originalData'] = aiRec.originalData;
          cleaned[key] = aiRecCleaned;
        }
      } else {
        cleaned[key] = item[key];
      }
    }

    return cleaned;
  }

  // 添加物品
  async addItem(itemData: Object): Promise<void> {
    this.loading = true;
    this.error = null;

    try {
      // 检查认证令牌
      if (!this.authToken) {
        throw new Error('未授权：缺少认证令牌');
      }

      const cleanedData = this.cleanItemDataForAPI(itemData);
      console.log('发送物品数据到API:', JSON.stringify(cleanedData));

      const response = await itemsAPI.createItem(cleanedData, this.authToken || undefined);
      console.log('API响应:', response);

      if (!response.data) {
        throw new Error('API返回数据为空');
      }

      const newItem: Item = (response.data as Object) as Item;

      // 计算状态
      newItem.status = calculateItemStatus(itemToRecord(newItem));

      const newItems: Item[] = [...this.items, newItem];
      this.items = newItems;
      this.filteredItems = filterItemsLogic(newItems, this.currentFilter);
      this.loading = false;

      Log.info('ItemStore', `物品添加成功: ${newItem.name}`);

      // 发布物品创建事件
      const createEvent: EventData = {
        item: newItem,
        timestamp: new Date().toISOString()
      };
      eventBus.emit(AppEvents.ITEM_CREATED, createEvent);
    } catch (error) {
      console.error('添加物品失败:', error);

      // 根据错误类型设置更详细的错误信息
      if (error.message.includes('认证失败') || error.message.includes('401') || error.message.includes('未授权')) {
        this.error = '认证失败，请重新登录';
      } else if (error.message.includes('网络连接失败') || error.message.includes('网络')) {
        this.error = '网络连接失败，请检查网络设置';
      } else if (error.message.includes('超时')) {
        this.error = '请求超时，请稍后重试';
      } else if (error.message.includes('服务器内部错误') || error.message.includes('500')) {
        this.error = '服务器错误，请稍后重试';
      } else {
        this.error = error.message || '添加物品失败';
      }

      this.loading = false;
      throw new Error(this.error || '未知错误');
    }
  }

  // 更新物品
  async updateItem(id: string, updates: Object): Promise<void> {
    this.loading = true;
    this.error = null;

    try {
      // 检查认证令牌
      if (!this.authToken) {
        throw new Error('未授权：缺少认证令牌');
      }

      console.log('更新物品数据:', JSON.stringify(updates));

      // 清理数据，移除后端不支持的字段
      const cleanedData = this.cleanItemDataForAPI(updates);
      console.log('清理后的更新数据:', JSON.stringify(cleanedData));
      const existingItem = this.getItem(id);

      const response = await itemsAPI.updateItem(id, cleanedData, this.authToken || undefined);
      console.log('更新API响应:', response);

      if (!response.data) {
        throw new Error('API返回数据为空');
      }

      let updatedItem: Item | null = this.validateAndCleanItem(response.data as Object);

      // 部分后端会把实际物品对象包在 item 字段中
      if (!updatedItem) {
        const responseData = response.data as Record<string, Object>;
        if (responseData.item) {
          updatedItem = this.validateAndCleanItem(responseData.item);
        }
      }

      // 如果更新接口只返回成功标记，则主动再拉一次单个物品详情
      if (!updatedItem) {
        try {
          const latestItemResponse = await itemsAPI.getItem(id, this.authToken || undefined);
          if (latestItemResponse.data) {
            updatedItem = this.validateAndCleanItem(latestItemResponse.data as Object);
          }
        } catch (refreshError) {
          console.warn('ItemStore: 更新后重新获取物品详情失败，改用本地合并结果', refreshError);
        }
      }

      // 最后兜底：基于原物品与本次更新内容合并，保证本地状态至少与用户提交一致
      if (!updatedItem && existingItem) {
        // 使用 JSON 方法深拷贝并合并对象
        const existingCopy = JSON.parse(JSON.stringify(existingItem)) as Record<string, Object>;
        const cleanedRecord = cleanedData as Record<string, Object>;

        // 更新需要修改的字段
        const keys = Object.keys(cleanedRecord);
        for (let i = 0; i < keys.length; i++) {
          const key = keys[i];
          existingCopy[key] = cleanedRecord[key];
        }

        // 更新时间戳
        existingCopy.updatedAt = new Date().toISOString();

        updatedItem = this.validateAndCleanItem(existingCopy as Object);
      }

      if (!updatedItem) {
        throw new Error('无法解析更新后的物品数据');
      }

      const newItems: Item[] = [];
      for (let i = 0; i < this.items.length; i++) {
        const item = this.items[i];
        if (item && item.id === id && updatedItem) {
          newItems.push(updatedItem);
        } else if (item) {
          newItems.push(item);
        }
      }

      this.items = newItems;
      this.filteredItems = filterItemsLogic(newItems, this.currentFilter);
      this.loading = false;

      Log.info('ItemStore', `物品更新成功: ${updatedItem.name}`);

      // 发布物品更新事件
      const updateEvent: EventData = {
        item: updatedItem,
        timestamp: new Date().toISOString()
      };
      eventBus.emit(AppEvents.ITEM_UPDATED, updateEvent);
    } catch (error) {
      console.error('更新物品失败:', error);

      // 根据错误类型设置更详细的错误信息
      if (error.message.includes('认证失败') || error.message.includes('401') || error.message.includes('未授权')) {
        this.error = '认证失败，请重新登录';
      } else if (error.message.includes('网络连接失败') || error.message.includes('网络')) {
        this.error = '网络连接失败，请检查网络设置';
      } else if (error.message.includes('超时')) {
        this.error = '请求超时，请稍后重试';
      } else if (error.message.includes('服务器内部错误') || error.message.includes('500')) {
        this.error = '服务器错误，请稍后重试';
      } else {
        this.error = error.message || '更新物品失败';
      }

      this.loading = false;
      throw new Error(this.error || '未知错误');
    }
  }

  // 删除物品
  async deleteItem(id: string): Promise<void> {
    this.loading = true;
    this.error = null;

    try {
      // 检查认证令牌
      if (!this.authToken) {
        throw new Error('未授权：缺少认证令牌');
      }

      console.log('删除物品:', id);

      await itemsAPI.deleteItem(id, this.authToken || undefined);

      const newItems = this.items.filter(item => item.id !== id);
      this.items = newItems;
      this.filteredItems = filterItemsLogic(newItems, this.currentFilter);
      this.loading = false;

      Log.info('ItemStore', `物品删除成功: ${id}`);

      // 发布物品删除事件
      const deleteEvent: EventData = {
        itemId: id,
        timestamp: new Date().toISOString()
      };
      eventBus.emit(AppEvents.ITEM_DELETED, deleteEvent);
    } catch (error) {
      console.error('删除物品失败:', error);

      // 根据错误类型设置更详细的错误信息
      if (error.message.includes('认证失败') || error.message.includes('401') || error.message.includes('未授权')) {
        this.error = '认证失败，请重新登录';
      } else if (error.message.includes('网络连接失败') || error.message.includes('网络')) {
        this.error = '网络连接失败，请检查网络设置';
      } else if (error.message.includes('超时')) {
        this.error = '请求超时，请稍后重试';
      } else if (error.message.includes('服务器内部错误') || error.message.includes('500')) {
        this.error = '服务器错误，请稍后重试';
      } else {
        this.error = error.message || '删除物品失败';
      }

      this.loading = false;
      throw new Error(this.error || '未知错误');
    }
  }

  // 获取单个物品
  getItem(id: string): Item | undefined {
    return this.items.find(item => item.id === id || item.id === String(id) || String(item.id) === String(id));
  }

  // 过滤物品
  filterItems(filter: ItemFilter): void {
    this.currentFilter = filter;
    this.filteredItems = filterItemsLogic(this.items, filter);
  }

  // 清除过滤
  clearFilter(): void {
    this.currentFilter = {};
    this.filteredItems = this.items;
  }

  // 获取即将到期的物品
  getExpiringItems(days: number = ReminderDefaults.EXPIRY_WARNING_DAYS): Item[] {
    const now = new Date();
    const targetDate = new Date();
    targetDate.setDate(targetDate.getDate() + days);
    
    return this.items.filter(item => {
      if (!item.expiryDate) return false;
      const expiryDate = new Date(item.expiryDate);
      return expiryDate > now && expiryDate <= targetDate;
    });
  }

  // 获取已过期的物品
  getExpiredItems(): Item[] {
    return this.items.filter(item => item.status === ItemStatus.EXPIRED);
  }

  // 更新所有物品状态
  updateItemStatus(): void {
    const newItems: Item[] = [];
    for (let i = 0; i < this.items.length; i++) {
      const item = this.items[i];
      const newItem: Item = {
        id: item.id,
        name: item.name,
        category: item.category,
        quantity: item.quantity,
        unit: item.unit,
        location: item.location,
        subLocation: item.subLocation,
        brand: item.brand,
        price: item.price,
        purchaseDate: item.purchaseDate,
        expiryDate: item.expiryDate,
        productionDate: item.productionDate,
        shelfLife: item.shelfLife,
        shelfLifeUnit: item.shelfLifeUnit,
        notes: item.notes,
        image: item.image,
        images: item.images,
        status: calculateItemStatus(itemToRecord(item)),
        createdAt: item.createdAt,
        updatedAt: item.updatedAt,
        userId: item.userId,
        barcode: item.barcode,
        tags: item.tags,
        consumptionRate: item.consumptionRate,
        autoConsumption: item.autoConsumption,
        usageHistory: item.usageHistory,
        aiRecognition: item.aiRecognition,
        isRestocked: item.isRestocked,
        isProcessed: item.isProcessed
      };
      newItems.push(newItem);
    }

    this.items = newItems;
    this.filteredItems = filterItemsLogic(newItems, this.currentFilter);
  }

  // 搜索物品
  searchItems(searchTerm: string): void {
    const filter: ItemFilter = { searchTerm: searchTerm };
    this.filterItems(filter);
  }

  // 添加使用记录
  async addUsageRecord(itemId: string, quantity: number, notes?: string): Promise<UsageRecord> {
    this.loading = true;
    this.error = null;

    try {
      if (!this.authToken) {
        throw new Error('未授权：缺少认证令牌');
      }

      const recordData: UsageRecordCreateRequest = {
        quantity: quantity,
        notes: notes,
        usedAt: new Date().toISOString()
      };

      console.log('添加使用记录:', JSON.stringify(recordData));

      const response = await usageRecordAPI.createUsageRecord(itemId, recordData, this.authToken);

      if (!response.data) {
        throw new Error('API返回数据为空');
      }

      const newRecord: UsageRecord = (response.data as Object) as UsageRecord;

      // 更新本地物品的使用历史
      const itemIndex = this.items.findIndex(item => item.id === itemId);
      if (itemIndex !== -1) {
        const originalItem = this.items[itemIndex];
        const updatedItem: Item = {
          id: originalItem.id,
          name: originalItem.name,
          category: originalItem.category,
          quantity: originalItem.quantity,
          unit: originalItem.unit,
          location: originalItem.location,
          subLocation: originalItem.subLocation,
          brand: originalItem.brand,
          price: originalItem.price,
          purchaseDate: originalItem.purchaseDate,
          expiryDate: originalItem.expiryDate,
          productionDate: originalItem.productionDate,
          shelfLife: originalItem.shelfLife,
          shelfLifeUnit: originalItem.shelfLifeUnit,
          notes: originalItem.notes,
          image: originalItem.image,
          images: originalItem.images,
          status: originalItem.status,
          createdAt: originalItem.createdAt,
          updatedAt: originalItem.updatedAt,
          userId: originalItem.userId,
          barcode: originalItem.barcode,
          tags: originalItem.tags,
          consumptionRate: originalItem.consumptionRate,
          autoConsumption: originalItem.autoConsumption,
          usageHistory: originalItem.usageHistory ? [...originalItem.usageHistory] : []
        };
        const existingHistory: UsageRecord[] = updatedItem.usageHistory ?? [];
        const newHistory: UsageRecord[] = [newRecord];
        for (let i = 0; i < existingHistory.length; i++) {
          newHistory.push(existingHistory[i]);
        }
        updatedItem.usageHistory = newHistory;

        // 更新物品数量
        const currentQuantity = typeof updatedItem.quantity === 'string'
          ? parseFloat(updatedItem.quantity)
          : updatedItem.quantity;
        updatedItem.quantity = Math.max(0, currentQuantity - quantity);

        // 更新状态
        updatedItem.status = calculateItemStatus(itemToRecord(updatedItem));
        updatedItem.updatedAt = new Date().toISOString();

        const newItems: Item[] = [];
        for (let i = 0; i < this.items.length; i++) {
          if (i === itemIndex) {
            newItems.push(updatedItem);
          } else {
            newItems.push(this.items[i]);
          }
        }
        this.items = newItems;
        this.filteredItems = filterItemsLogic(newItems, this.currentFilter);
      }

      this.loading = false;
      Log.info('ItemStore', `使用记录添加成功: ${newRecord.id}`);

      return newRecord;
    } catch (error) {
      console.error('添加使用记录失败:', error);

      if (error.message.includes('认证失败') || error.message.includes('401')) {
        this.error = '认证失败，请重新登录';
      } else if (error.message.includes('网络连接失败')) {
        this.error = '网络连接失败，请检查网络设置';
      } else {
        this.error = error.message || '添加使用记录失败';
      }

      this.loading = false;
      throw new Error(this.error || '未知错误');
    }
  }

  // 获取物品使用记录
  async getItemUsageRecords(itemId: string): Promise<UsageRecord[]> {
    try {
      if (!this.authToken) {
        throw new Error('未授权：缺少认证令牌');
      }

      const response = await usageRecordAPI.getItemUsageRecords(itemId, 1, 50, this.authToken);

      if (!response.data) {
        return [];
      }

      const records = response.data as UsageRecord[];
      this.usageRecords = records;

      return records;
    } catch (error) {
      console.error('获取使用记录失败:', error);
      throw new Error(error instanceof Error ? error.message : '获取使用记录失败');
    }
  }
}

// 导出单例实例
export const itemStore = new ItemStore();
