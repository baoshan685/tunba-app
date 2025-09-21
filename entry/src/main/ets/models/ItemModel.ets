// 物品状态枚举
export enum ItemStatus {
  NORMAL = 'normal',
  EXPIRING_SOON = 'expiring_soon',
  EXPIRED = 'expired',
  USED_UP = 'used_up'
}

// 物品接口
export interface Item {
  id: string;
  name: string;
  category: string;
  quantity: number;
  unit: string;
  location: string;
  brand?: string;
  purchaseDate: string;
  expiryDate?: string;
  notes?: string;
  image?: string;
  status: ItemStatus;
  createdAt: string;
  updatedAt: string;
  userId: string;
}

// 用户接口
export interface User {
  id: string;
  username: string;
  email: string;
  role: 'user' | 'admin';
  createdAt: string;
  updatedAt: string;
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

// API响应接口
export interface ApiResponse<T> {
  success: boolean;
  data: T;
  message?: string;
}

// 物品列表响应接口
export interface ItemsResponse {
  items: Item[];
  total: number;
  page: number;
  limit: number;
}

// 登录请求接口
export interface LoginRequest {
  username: string;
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