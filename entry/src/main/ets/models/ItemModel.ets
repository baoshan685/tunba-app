// 物品状态枚举 - 对应服务器端枚举
export enum ItemStatus {
  NORMAL = 'normal',
  EXPIRING = 'expiring',
  EXPIRED = 'expired',
  USED = 'used',
  // 兼容性别名 - 支持旧代码
  EXPIRING_SOON = 'expiring',
  USED_UP = 'used'
}

// AI识别信息接口
export interface AIRecognitionInfo {
  confidence: number;
  originalData: Object;
  recognizedAt: string;
}

// 物品接口
export interface Item {
  id: string;
  name: string;
  category: string;
  quantity: number | string;
  unit: string;
  location: string;
  subLocation?: string;
  brand?: string;
  price?: number | string;
  purchaseDate: string;
  expiryDate?: string;
  productionDate?: string; // 生产日期
  shelfLife?: number | string; // 保质期数值
  shelfLifeUnit?: string; // 保质期单位
  notes?: string;
  image?: string;
  images?: string[];
  status: ItemStatus | string;
  createdAt: string;
  updatedAt: string;
  userId: string;
  barcode?: string;
  tags?: string[];
  consumptionRate?: ConsumptionRate;
  autoConsumption?: AutoConsumption;
  usageHistory?: UsageRecord[];
  aiRecognition?: AIRecognitionInfo;
  isRestocked?: boolean;
  isProcessed?: boolean;
}

// 用户接口
export interface User {
  id: number | string;
  username: string;
  email: string;
  avatar?: string;
  isActive?: boolean;
  lastLoginAt?: string;
  role?: 'user' | 'admin';
  createdAt?: string;
  updatedAt?: string;
  phone?: string;
  nickname?: string;
}

// 物品过滤器接口
export interface ItemFilter {
  category?: string;
  status?: ItemStatus;
  location?: string;
  searchTerm?: string;
  sortBy?: 'name' | 'expiryDate' | 'purchaseDate' | 'quantity';
  sortOrder?: 'asc' | 'desc';
}

// 使用记录接口
export interface UsageRecord {
  id: string;
  itemId: string;
  quantity: number;
  notes?: string;
  usedAt: string;
}

// 消耗率接口
export interface ConsumptionRate {
  unit: string;
  period: number;
  quantity: number;
}

// 自动消耗接口
export interface AutoConsumption {
  enabled: boolean;
  lastProcessedAt?: string;
}

// 分页接口
export interface Pagination {
  current: number;
  total: number;
  count: number;
  totalItems: number;
}

// API响应接口
export interface ApiResponse<T> {
  success: boolean;
  data: T;
  message?: string;
}

// 物品列表响应接口
export interface ItemsResponse {
  items: Item[];
  pagination: Pagination;
}

// 登录请求接口
export interface LoginRequest {
  email: string;
  password: string;
}

// 登录响应接口
export interface LoginResponse {
  user: User;
  token: string;
  refreshToken: string;
}

// 注册请求接口
export interface RegisterRequest {
  username: string;
  email: string;
  password: string;
}