/**
 * AI识别服务配置
 * 统一管理AI识别相关的配置和接口
 */

// 导入 ApiModels 中的类型，用于内部接口定义
import {
  AIItem,
  AIOrderItem,
  ConsumptionRate,
  OrderRecognitionData,
  OrderRecognitionResponse
} from '../models/ApiModels';

// 重新导出这些类型，供外部使用
export {
  AIItem,
  AIOrderItem,
  ConsumptionRate as AIConsumptionRate,
  OrderRecognitionData,
  OrderRecognitionResponse as AIOrderRecognitionResponse
};

// 端点配置接口
interface EndpointsConfig {
  recognizeItem: string;
  recognizePhoto: string;      // 照片识别单个商品（photo-recognize）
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
  apiBaseUrl: 'https://www.bietun.cn/api',
  endpoints: {
    recognizeItem: '/v1/ai/recognize',        // 通用商品识别（多商品）
    recognizePhoto: '/ai/photo-recognize',    // 照片识别单个商品
    recognizeMultiOrder: '/v1/ai/multi-recognize', // 多商品订单识别
    recognizePhysical: '/v1/ai/physical-recognize', // 实物商品识别
    status: '/v1/ai/status'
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
  apiBaseUrl: 'https://www.bietun.cn/api',
  endpoints: {
    recognizeItem: '/v1/ai/recognize',        // 通用商品识别（多商品）
    recognizePhoto: '/ai/photo-recognize',    // 照片识别单个商品
    recognizeMultiOrder: '/v1/ai/multi-recognize', // 多商品订单识别
    recognizePhysical: '/v1/ai/physical-recognize', // 实物商品识别
    status: '/v1/ai/status'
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
  } else if (endpoint === 'recognizePhoto') {
    return `${config.apiBaseUrl}${config.endpoints.recognizePhoto}`;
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
 * AI识别数据接口（多商品）
 */
interface AIRecognitionData {
  items: AIItem[];
  confidence?: number;
  processingTime?: number;
}

/**
 * AI识别响应接口（多商品）
 */
export interface AIRecognitionResponse {
  success: boolean;
  data: AIRecognitionData;
  message?: string;
}

/**
 * 单商品识别数据接口
 * 用于photo-recognize和physical-recognize接口
 * 这些接口直接返回单个商品对象，而不是数组
 */
export interface SingleItemRecognitionData {
  name: string;
  category: string;
  subCategory?: string;
  icon?: string;
  brand?: string;
  suggestedPrice?: number | null;
  quantity: number;
  unit: string;
  purchaseDate?: string | null;
  shelfLife?: number;
  shelfLifeUnit?: string;
  expiryDate?: string | null;
  location?: string;
  consumptionRate?: ConsumptionRate;
  confidence: number;
}

/**
 * 单商品识别响应接口
 * 用于photo-recognize和physical-recognize接口
 */
export interface SingleItemRecognitionResponse {
  success: boolean;
  data: SingleItemRecognitionData;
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
