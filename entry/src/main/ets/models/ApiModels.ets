/**
 * AI识别相关数据模型
 */

// AI物品识别响应
export interface RecognitionResponse {
  success: boolean;
  data: RecognitionData;
}

export interface RecognitionData {
  items: AIItem[];
  processingTime: number;
}

export interface AIItem {
  name: string;
  category: string;
  brand?: string;
  price?: number;
  quantity: number;
  unit: string;
  location?: string;
  confidence: number;
  expiryDays?: number;
  purchaseDate?: string;
  expiryDate?: string;
  consumptionRate?: ConsumptionRate;
}

export interface ConsumptionRate {
  quantity: number;
  period: number;
  unit: string;
}

// AI订单识别响应
export interface OrderRecognitionResponse {
  success: boolean;
  data: OrderRecognitionData;
}

export interface OrderRecognitionData {
  items: AIOrderItem[];
  processingTime: number;
  totalItems: number;
}

export interface AIOrderItem {
  name: string;
  category: string;
  brand?: string;
  price?: number;
  quantity: number;
  unit: string;
  confidence: number;
  productionDate?: string;
  expiryDate?: string;
  shelfLife?: number;
  shelfLifeUnit?: string;
}

// AI服务状态响应
export interface AIStatusResponse {
  success: boolean;
  data: AIStatusData;
}

export interface AIStatusData {
  aiService: AIServiceInfo;
  lastCheck: string;
}

export interface AIServiceInfo {
  available: boolean;
  model: string;
  provider: string;
  features: string[];
}

// 用户认证相关数据模型
export interface LoginRequest {
  email: string;
  password: string;
}

export interface LoginResponse {
  success: boolean;
  data: LoginData;
}

export interface LoginData {
  token: string;
  user: UserInfo;
}

export interface UserInfo {
  id: number;
  username: string;
  email: string;
  phone?: string;
  avatar?: string;
  role?: string;
  createdAt?: string;
  updatedAt?: string;
}


// 用户注册请求
export interface RegisterRequest {
  username: string;
  email: string;
  password: string;
}

export interface RegisterResponse {
  success: boolean;
  data: RegisterData;
}

export interface RegisterData {
  user: UserInfo;
  token: string;
}

// API错误响应
export interface APIErrorResponse {
  success: boolean;
  message: string;
  code: number;
}

// 通用API响应
export interface APIResponse<T> {
  success: boolean;
  data: T;
  message?: string;
}