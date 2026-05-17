// 时间常量
export class TimeConstants {
  static readonly ONE_DAY: number = 24 * 60 * 60 * 1000;
  static readonly ONE_WEEK: number = 7 * 24 * 60 * 60 * 1000;
  static readonly ONE_MONTH: number = 30 * 24 * 60 * 60 * 1000;
}

// 提醒默认配置
export class ReminderDefaults {
  static readonly EXPIRY_WARNING_DAYS: number = 7;
  static readonly LOW_QUANTITY_THRESHOLD: number = 1;
}

// 应用配置
export class AppConfig {
  static readonly API_BASE_URL: string = 'http://localhost:3000/api';
  static readonly APP_NAME: string = '家庭物品管理系统';
  static readonly VERSION: string = '1.0.0';
}

// 物品分类选项接口
export interface CategoryOption {
  value: string;
  label: string;
}

// 物品分类 - 对应服务器端枚举
export const ITEM_CATEGORIES: CategoryOption[] = [
  { value: 'food', label: '食品' },
  { value: 'daily', label: '日用品' },
  { value: 'skincare', label: '护肤品' },
  { value: 'medicine', label: '药品' },
  { value: 'cleaning', label: '清洁用品' },
  { value: 'other', label: '其他' }
];

// 物品单位选项接口
export interface UnitOption {
  value: string;
  label: string;
}

// 物品单位 - 对应服务器端枚举
export const ITEM_UNITS: UnitOption[] = [
  { value: '个', label: '个' },
  { value: '包', label: '包' },
  { value: '瓶', label: '瓶' },
  { value: '盒', label: '盒' },
  { value: '袋', label: '袋' },
  { value: '罐', label: '罐' },
  { value: '支', label: '支' },
  { value: '条', label: '条' },
  { value: '块', label: '块' },
  { value: '片', label: '片' },
  { value: 'kg', label: 'kg' },
  { value: 'g', label: 'g' },
  { value: 'L', label: 'L' },
  { value: 'ml', label: 'ml' }
];

// 常见位置
export const COMMON_LOCATIONS: string[] = [
  '厨房',
  '冰箱',
  '卧室',
  '卫生间',
  '客厅',
  '储藏室',
  '阳台',
  '书房'
];

// 排序选项接口
export interface SortOption {
  value: string;
  label: string;
}

// 排序选项
export const SORT_OPTIONS: SortOption[] = [
  { value: 'name', label: '按名称' },
  { value: 'expiryDate', label: '按到期日期' },
  { value: 'purchaseDate', label: '按购买日期' },
  { value: 'quantity', label: '按数量' }
];

// 状态选项接口
export interface StatusOption {
  value: string;
  label: string;
  color: string;
}

// 状态选项 - 对应服务器端枚举
export const STATUS_OPTIONS: StatusOption[] = [
  { value: 'normal', label: '正常', color: '#10B981' },
  { value: 'expiring', label: '即将到期', color: '#F59E0B' },
  { value: 'expired', label: '已过期', color: '#EF4444' },
  { value: 'used', label: '已用完', color: '#6B7280' }
];

// 保质期单位选项接口
export interface ShelfLifeUnitOption {
  value: string;
  label: string;
}

// 保质期单位选项（后端 API 要求复数形式：days, weeks, months, years）
export const SHELF_LIFE_UNITS: ShelfLifeUnitOption[] = [
  { value: 'days', label: '天' },
  { value: 'weeks', label: '周' },
  { value: 'months', label: '月' },
  { value: 'years', label: '年' }
];