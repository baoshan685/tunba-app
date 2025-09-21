import { Item, ItemStatus, ItemFilter, UsageRecord } from '../models/ItemModel';
import { itemsAPI } from '../services/ApiService';
import { TimeConstants, ReminderDefaults } from '../utils/Constants';
import { formatDate, getDaysRemaining } from '../utils/DateUtils';

export interface GetItemsParams {
  limit: number;
}

// 物品状态计算
const calculateItemStatus = (item: Item): ItemStatus => {
  if (item.quantity <= 0) return ItemStatus.USED_UP;
  
  if (item.expiryDate) {
    const daysUntilExpiry = getDaysRemaining(item.expiryDate);
    
    if (daysUntilExpiry < 0) return ItemStatus.EXPIRED;
    if (daysUntilExpiry <= ReminderDefaults.EXPIRY_WARNING_DAYS) return ItemStatus.EXPIRING_SOON;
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
    this.authToken = token;
  }

  // 获取物品数据
  async fetchItems(): Promise<void> {
    this.loading = true;
    this.error = null;
    
    try {
      const params: GetItemsParams = { limit: 1000 };
      const response = await itemsAPI.getItems(params, this.authToken || undefined);
      const items = response.data.items;
      
      // 计算每个物品的状态
      const itemsWithStatus: Item[] = [];
      for (let i = 0; i < items.length; i++) {
        const item = items[i];
        const newItem: Item = {
          id: item.id,
          name: item.name,
          category: item.category,
          quantity: item.quantity,
          unit: item.unit,
          location: item.location,
          brand: item.brand,
          purchaseDate: item.purchaseDate,
          expiryDate: item.expiryDate,
          notes: item.notes,
          image: item.image,
          status: calculateItemStatus(item),
          createdAt: item.createdAt,
          updatedAt: item.updatedAt,
          userId: item.userId
        };
        itemsWithStatus.push(newItem);
      }
      
      this.items = itemsWithStatus;
      this.filteredItems = filterItemsLogic(itemsWithStatus, this.currentFilter);
      this.loading = false;
    } catch (error) {
      this.error = '获取物品数据失败';
      this.loading = false;
      throw new Error('获取物品数据失败');
    }
  }

  // 添加物品
  async addItem(itemData: Object): Promise<void> {
    this.loading = true;
    this.error = null;
    
    try {
      const response = await itemsAPI.createItem(itemData, this.authToken || undefined);
      const newItem: Item = (response.data as Object) as Item;

      // 计算状态
      newItem.status = calculateItemStatus(newItem);

      const newItems: Item[] = [...this.items, newItem];
      this.items = newItems;
      this.filteredItems = filterItemsLogic(newItems, this.currentFilter);
      this.loading = false;
    } catch (error) {
      this.error = '添加物品失败';
      this.loading = false;
      throw new Error('添加物品失败');
    }
  }

  // 更新物品
  async updateItem(id: string, updates: Object): Promise<void> {
    this.loading = true;
    this.error = null;
    
    try {
      const response = await itemsAPI.updateItem(id, updates, this.authToken || undefined);
      const updatedItem: Item = (response.data as Object) as Item;

      // 计算状态
      updatedItem.status = calculateItemStatus(updatedItem);

      const newItems: Item[] = this.items.map(item =>
        item.id === id ? updatedItem : item
      );
      
      this.items = newItems;
      this.filteredItems = filterItemsLogic(newItems, this.currentFilter);
      this.loading = false;
    } catch (error) {
      this.error = '更新物品失败';
      this.loading = false;
      throw new Error('更新物品失败');
    }
  }

  // 删除物品
  async deleteItem(id: string): Promise<void> {
    this.loading = true;
    this.error = null;
    
    try {
      await itemsAPI.deleteItem(id, this.authToken || undefined);
      
      const newItems = this.items.filter(item => item.id !== id);
      this.items = newItems;
      this.filteredItems = filterItemsLogic(newItems, this.currentFilter);
      this.loading = false;
    } catch (error) {
      this.error = '删除物品失败';
      this.loading = false;
      throw new Error('删除物品失败');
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
        brand: item.brand,
        purchaseDate: item.purchaseDate,
        expiryDate: item.expiryDate,
        notes: item.notes,
        image: item.image,
        status: calculateItemStatus(item),
        createdAt: item.createdAt,
        updatedAt: item.updatedAt,
        userId: item.userId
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
}

// 导出单例实例
export const itemStore = new ItemStore();