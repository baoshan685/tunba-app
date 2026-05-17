/**
 * AI识别相关数据模型
 * 参考文档：实物识别和订单识别API调用说明
 */

// AI物品识别响应（通用格式）
export interface RecognitionResponse {
  success: boolean;
  data?: RecognitionData;
  message?: string;
}

export interface RecognitionData {
  items: AIItem[];
  processingTime?: number;
  message?: string;
  totalItems?: number;
}

/**
 * 实物识别物品模型
 * 对应 /api/v1/ai/physical-recognize 接口返回
 */
export interface AIItem {
  name: string;                    // 商品名称
  category: string;                 // 一级分类：food, daily, skincare, medicine
  subCategory?: string;             // 二级分类：如 beverage
  brand?: string;                   // 品牌
  suggestedPrice?: number;          // 建议价格
  quantity: number;                 // 数量
  unit: string;                     // 单位
  productionDate?: string;          // 生产日期 YYYY-MM-DD
  shelfLife?: number;               // 保质期数值
  shelfLifeUnit?: string;           // 保质期单位：月、天、年
  expiryDate?: string;              // 到期日期 YYYY-MM-DD
  location?: string;                // 推荐存放位置
  subLocation?: string;             // 推荐子位置
  consumptionRate?: ConsumptionRate; // 建议消耗速度
  confidence: number;               // 置信度 0-1
  price?: number;                   // 兼容字段：实际价格
  purchaseDate?: string;            // 兼容字段：购买日期
}

/**
 * 消耗速度模型
 * 格式：{quantity: 1, unit: "瓶", period: "每月"}
 */
export interface ConsumptionRate {
  quantity: number;                 // 数量
  unit: string;                     // 单位
  period: string;                   // 周期：每天、每周、每月
}

// AI订单识别响应
export interface OrderRecognitionResponse {
  success: boolean;
  data?: OrderRecognitionData;
  message?: string;
}

export interface OrderRecognitionData {
  items: AIOrderItem[];
  processingTime?: number;
  totalItems?: number;
  message?: string;
  // 扩展字段，支持更多订单信息
  orderNumber?: string;
  totalPrice?: number;
  merchant?: string;
  confidence?: number;
}

/**
 * 订单识别物品模型
 * 对应 /api/v1/ai/photo-recognize 接口返回
 */
export interface AIOrderItem {
  name: string;                     // 商品名称
  category: string;                 // 一级分类
  brand?: string;                   // 品牌
  price?: number;                   // 价格
  quantity: number;                 // 数量
  unit: string;                     // 单位
  purchaseDate?: string;            // 购买日期 YYYY-MM-DD
  confidence: number;               // 置信度 0-1
  productionDate?: string;          // 生产日期（扩展字段）
  expiryDate?: string;              // 到期日期（扩展字段）
  shelfLife?: number;               // 保质期（扩展字段）
  shelfLifeUnit?: string;           // 保质期单位（扩展字段）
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
