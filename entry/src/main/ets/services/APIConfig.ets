/**
 * API配置类
 * 统一管理API相关配置
 */

// 配置接口
interface Endpoints {
  AI_RECOGNIZE_ITEM: string;
  AI_RECOGNIZE_ORDER: string;
  AI_RECOGNIZE_MULTI_ORDER: string;
  AI_PHYSICAL_RECOGNIZE: string;
  AI_STATUS: string;
  AUTH_LOGIN: string;
  AUTH_REGISTER: string;
  AUTH_LOGOUT: string;
  AUTH_CAPTCHA: string;
  AUTH_REFRESH_TOKEN: string;
  AUTH_FORGOT: string;
  AUTH_RESET: string;
  USER_PROFILE: string;
  USER_UPDATE: string;
  ITEMS: string;
  CATEGORIES: string;
  LOCATIONS: string;
  STATS_OVERVIEW: string;
}

interface Timeout {
  CONNECT: number;
  REQUEST: number;
  UPLOAD: number;
}

interface Retry {
  MAX_ATTEMPTS: number;
  DELAY_BASE: number;
}

interface Upload {
  MAX_FILE_SIZE: number;
  ALLOWED_TYPES: string[];
  IMAGE_QUALITY: number;
}

export class APIConfig {
  // 生产环境配置
  private static readonly PRODUCTION_BASE_URL = 'https://www.bietun.cn';
  private static readonly PRODUCTION_API_BASE_URL = `${APIConfig.PRODUCTION_BASE_URL}/api/v1`;

  // 开发环境配置
  private static readonly DEVELOPMENT_BASE_URL = 'http://211.159.179.141:3001';
  private static readonly DEVELOPMENT_API_BASE_URL = `${APIConfig.DEVELOPMENT_BASE_URL}/api/v1`;

  // 环境配置
  private static readonly IS_PRODUCTION = true; // 设置为生产环境，因为开发环境无法连接

  // 获取基础URL
  static getBaseURL(): string {
    return APIConfig.IS_PRODUCTION ? APIConfig.PRODUCTION_BASE_URL : APIConfig.DEVELOPMENT_BASE_URL;
  }

  // 获取API基础URL
  static getAPIBaseURL(): string {
    return APIConfig.IS_PRODUCTION ? APIConfig.PRODUCTION_API_BASE_URL : APIConfig.DEVELOPMENT_API_BASE_URL;
  }

  // 获取环境名称
  static getEnvironment(): string {
    return APIConfig.IS_PRODUCTION ? 'production' : 'development';
  }

  // API端点配置
  static readonly ENDPOINTS: Endpoints = {
    // AI识别API
    AI_RECOGNIZE_ITEM: '/ai/recognize',
    AI_RECOGNIZE_ORDER: '/ai/photo-recognize',
    AI_RECOGNIZE_MULTI_ORDER: '/ai/multi-recognize',
    AI_PHYSICAL_RECOGNIZE: '/ai/physical-recognize',
    AI_STATUS: '/ai/status',

    // 用户认证API
    AUTH_LOGIN: '/auth/login',
    AUTH_REGISTER: '/auth/register',
    AUTH_LOGOUT: '/auth/logout',
    AUTH_CAPTCHA: '/auth/captcha',
    AUTH_REFRESH_TOKEN: '/auth/refresh',
    AUTH_FORGOT: '/auth/forgot',
    AUTH_RESET: '/auth/reset',

    // 用户管理API
    USER_PROFILE: '/auth/me',
    USER_UPDATE: '/users/profile',

    // 物品管理API
    ITEMS: '/items',

    // 分类管理API
    CATEGORIES: '/categories',

    // 位置管理API
    LOCATIONS: '/locations',

    // 统计API
    STATS_OVERVIEW: '/items/stats/overview',
  };

  // 请求头配置
  static getCommonHeaders(): Record<string, string> {
    const headers: Record<string, string> = {};
    headers['Content-Type'] = 'application/json';
    return headers;
  }

  // 获取带认证的请求头
  static getAuthHeaders(token: string): Record<string, string> {
    const headers: Record<string, string> = {};
    headers['Content-Type'] = 'application/json';
    headers['Accept'] = 'application/json';
    headers['Authorization'] = `Bearer ${token}`;
    return headers;
  }

  // 获取文件上传的请求头
  static getUploadHeaders(token: string): Record<string, string> {
    const headers: Record<string, string> = {};
    headers['Accept'] = 'application/json';
    headers['Authorization'] = `Bearer ${token}`;
    return headers;
  }

  // 超时配置（毫秒）
  static TIMEOUT: Timeout = {
    CONNECT: 10000,    // 连接超时
    REQUEST: 30000,    // 请求超时
    UPLOAD: 60000,     // 上传超时
  };

  // 重试配置
  static RETRY: Retry = {
    MAX_ATTEMPTS: 3,
    DELAY_BASE: 1000,
  };

  // 文件上传配置
  static UPLOAD: Upload = {
    MAX_FILE_SIZE: 10 * 1024 * 1024, // 10MB
    ALLOWED_TYPES: ['image/jpeg', 'image/png', 'image/jpg', 'image/gif', 'image/webp'],
    IMAGE_QUALITY: 0.8,
  };
}