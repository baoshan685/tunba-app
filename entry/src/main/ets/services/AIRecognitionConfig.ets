/**
 * AI识别服务配置
 * 统一管理AI识别相关的配置和接口
 */

// 端点配置接口
interface EndpointsConfig {
  recognizeItem: string;
  recognizeOrder: string;
  recognizeMultiOrder: string;
  recognizePhysical: string;
  status: string;
}

// 超时配置接口
interface TimeoutConfig {
  connect: number;
  request: number;
  upload: number;
}

// 重试配置接口
interface RetryConfig {
  maxAttempts: number;
  delayBase: number;
}

// 文件上传配置接口
interface UploadConfig {
  maxFileSize: number;
  allowedTypes: string[];
  imageQuality: number;
}

export interface AIRecognitionConfig {
  // API配置
  apiBaseUrl: string;
  endpoints: EndpointsConfig;

  // 请求配置
  timeout: TimeoutConfig;

  // 重试配置
  retry: RetryConfig;

  // 文件上传配置
  upload: UploadConfig;
}

// 生产环境配置
const PRODUCTION_CONFIG: AIRecognitionConfig = {
  apiBaseUrl: 'https://www.bietun.cn/api/v1',
  endpoints: {
    recognizeItem: '/ai/recognize',        // 通用商品识别（多商品）
    recognizeOrder: '/ai/photo-recognize',  // 订单识别（购物小票、订单截图）
    recognizeMultiOrder: '/ai/multi-recognize', // 多商品订单识别
    recognizePhysical: '/ai/physical-recognize', // 实物商品识别
    status: '/ai/status'
  },
  timeout: {
    connect: 10000,
    request: 30000,
    upload: 60000
  },
  retry: {
    maxAttempts: 3,
    delayBase: 1000
  },
  upload: {
    maxFileSize: 10 * 1024 * 1024, // 10MB
    allowedTypes: ['image/jpeg', 'image/png', 'image/jpg', 'image/webp'],
    imageQuality: 0.8
  }
};

// 开发环境配置
const DEVELOPMENT_CONFIG: AIRecognitionConfig = {
  apiBaseUrl: 'https://www.bietun.cn/api/v1',
  endpoints: {
    recognizeItem: '/ai/recognize',        // 通用商品识别（多商品）
    recognizeOrder: '/ai/photo-recognize',  // 订单识别（购物小票、订单截图）
    recognizeMultiOrder: '/ai/multi-recognize', // 多商品订单识别
    recognizePhysical: '/ai/physical-recognize', // 实物商品识别
    status: '/ai/status'
  },
  timeout: {
    connect: 10000,
    request: 30000,
    upload: 60000
  },
  retry: {
    maxAttempts: 3,
    delayBase: 1000
  },
  upload: {
    maxFileSize: 10 * 1024 * 1024, // 10MB
    allowedTypes: ['image/jpeg', 'image/png', 'image/jpg', 'image/webp'],
    imageQuality: 0.8
  }
};

// 环境判断
const IS_PRODUCTION = true;

/**
 * 获取AI识别配置
 */
export function getAIRecognitionConfig(): AIRecognitionConfig {
  return IS_PRODUCTION ? PRODUCTION_CONFIG : DEVELOPMENT_CONFIG;
}

/**
 * 获取完整的API URL
 */
export function getAIRecognitionUrl(endpoint: string): string {
  const config = getAIRecognitionConfig();
  if (endpoint === 'recognizeItem') {
    return `${config.apiBaseUrl}${config.endpoints.recognizeItem}`;
  } else if (endpoint === 'recognizeOrder') {
    return `${config.apiBaseUrl}${config.endpoints.recognizeOrder}`;
  } else if (endpoint === 'recognizeMultiOrder') {
    return `${config.apiBaseUrl}${config.endpoints.recognizeMultiOrder}`;
  } else if (endpoint === 'recognizePhysical') {
    return `${config.apiBaseUrl}${config.endpoints.recognizePhysical}`;
  } else if (endpoint === 'status') {
    return `${config.apiBaseUrl}${config.endpoints.status}`;
  } else {
    throw new Error(`Unknown endpoint: ${endpoint}`);
  }
}

/**
 * 获取请求头配置
 */
export function getAIRecognitionHeaders(token: string, isUpload: boolean = false): Record<string, string> {
  const headers: Record<string, string> = {
    'Authorization': `Bearer ${token}`,
    'Accept': 'application/json'
  };
  
  if (!isUpload) {
    headers['Content-Type'] = 'application/json';
  }
  
  return headers;
}

/**
 * AI识别数据接口
 */
interface AIRecognitionData {
  items: AIItem[];
  confidence?: number;
  processingTime?: number;
}

/**
 * AI识别响应接口
 */
export interface AIRecognitionResponse {
  success: boolean;
  data: AIRecognitionData;
  message?: string;
}

/**
 * AI订单识别数据接口
 */
interface AIOrderRecognitionData {
  items: AIOrderItem[];
  orderNumber?: string;
  totalPrice?: number;
  merchant?: string;
  confidence?: number;
  processingTime?: number;
}

/**
 * AI订单识别响应接口
 */
export interface AIOrderRecognitionResponse {
  success: boolean;
  data: AIOrderRecognitionData;
  message?: string;
}

/**
 * AI服务状态数据接口
 */
interface AIServiceStatus {
  available: boolean;
  status?: string;
  message?: string;
  error?: string;
}

/**
 * AI模型状态接口
 */
interface AIModelsStatus {
  itemRecognition: boolean;
  orderRecognition: boolean;
  textRecognition: boolean;
}

/**
 * AI状态数据接口
 */
interface AIStatusData {
  aiService: AIServiceStatus;
  models?: AIModelsStatus;
  lastCheck?: string;
}

/**
 * AI服务状态响应接口
 */
export interface AIStatusResponse {
  success: boolean;
  data: AIStatusData;
  message?: string;
}

/**
 * AI物品接口
 * 对应 /api/v1/ai/physical-recognize 和 /ai/recognize 接口返回
 */
export interface AIItem {
  name: string;
  brand?: string;
  category?: string;
  subCategory?: string;
  quantity?: number;
  unit?: string;
  price?: number;
  suggestedPrice?: number;
  productionDate?: string;
  shelfLife?: number;
  shelfLifeUnit?: string;
  expiryDate?: string;
  location?: string;
  consumptionRate?: AIConsumptionRate;
  confidence: number;
  description?: string;
  attributes?: Record<string, Object>;
}

/**
 * 消耗速度接口
 */
export interface AIConsumptionRate {
  quantity: number;
  unit: string;
  period: string;
}

/**
 * AI订单物品接口
 * 对应 /api/v1/ai/photo-recognize 接口返回
 */
export interface AIOrderItem {
  name: string;
  brand?: string;
  category?: string;
  quantity: number;
  unit: string;
  price?: number;
  purchaseDate?: string;
  productionDate?: string;
  expiryDate?: string;
  shelfLife?: number;
  shelfLifeUnit?: string;
  confidence: number;
  description?: string;
  attributes?: Record<string, Object>;
}
