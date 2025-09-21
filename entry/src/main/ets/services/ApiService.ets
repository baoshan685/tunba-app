import { ItemStatus, Item, ItemFilter, ItemsResponse, ApiResponse, LoginRequest, LoginResponse, RegisterRequest } from '../models/ItemModel';
import http from '@ohos.net.http';
import { RequestOptions } from '../models/RequestOptions';
import { HeaderOptions } from '../models/HeaderOptions';

// 将HTTP方法字符串转换为枚举值
function getHttpMethod(method: string): http.RequestMethod {
  switch (method) {
    case 'GET':
      return http.RequestMethod.GET;
    case 'POST':
      return http.RequestMethod.POST;
    case 'PUT':
      return http.RequestMethod.PUT;
    case 'DELETE':
      return http.RequestMethod.DELETE;
    case 'PATCH':
      return http.RequestMethod.PUT;
    case 'OPTIONS':
      return http.RequestMethod.OPTIONS;
    case 'HEAD':
      return http.RequestMethod.HEAD;
    default:
      return http.RequestMethod.GET;
  }
}

// API基础配置
const API_BASE_URL = 'http://localhost:3000/api';
const TIMEOUT = 10000;

// API接口定义
export interface ItemsAPI {
  getItems: (params?: Object, token?: string) => Promise<ApiResponse<ItemsResponse>>;
  getItem: (id: string, token?: string) => Promise<ApiResponse<Object>>;
  createItem: (item: Object, token?: string) => Promise<ApiResponse<Object>>;
  updateItem: (id: string, updates: Object, token?: string) => Promise<ApiResponse<Object>>;
  deleteItem: (id: string, token?: string) => Promise<ApiResponse<void>>;
  searchItems: (query: string, token?: string) => Promise<ApiResponse<Object>>;
}

export interface AuthAPI {
  login: (credentials: LoginRequest) => Promise<ApiResponse<LoginResponse>>;
  register: (userData: RegisterRequest) => Promise<ApiResponse<Object>>;
  getCurrentUser: (token: string) => Promise<ApiResponse<Object>>;
  refreshToken: (refreshToken: string) => Promise<ApiResponse<Object>>;
}

export interface RefreshTokenRequest {
  refreshToken: string;
}

// 创建HTTP客户端
const createHttpClient = () => {
  return http.createHttp();
};

// 通用请求函数
async function request<T>(method: string, endpoint: string, data?: Object, token?: string): Promise<ApiResponse<T>> {
  const httpClient = createHttpClient();
  const url = `${API_BASE_URL}${endpoint}`;

  const httpMethod = getHttpMethod(method);

  const header: HeaderOptions = {
    'Content-Type': 'application/json'
  };

  if (token) {
    header.Authorization = `Bearer ${token}`;
  }

  const options: RequestOptions = {
    method: httpMethod,
    header: header,
    connectTimeout: TIMEOUT,
    readTimeout: TIMEOUT
  };

  if (data && (httpMethod === http.RequestMethod.POST || httpMethod === http.RequestMethod.PUT)) {
    options.extraData = JSON.stringify(data);
  }

  try {
    const response = await httpClient.request(url, options);
    const responseData: ApiResponse<T> = JSON.parse(response.result as string);

    if (response.responseCode === 200) {
      return responseData;
    } else {
      throw new Error(responseData.message || '请求失败');
    }
  } catch (error) {
    console.error('API请求失败:', error);
    throw new Error('API请求失败');
  }
}

// 物品相关API实现
export class ItemsServiceImpl implements ItemsAPI {
  getItems(params?: Object, token?: string): Promise<ApiResponse<ItemsResponse>> {
    const endpoint = '/items';
    return request<ItemsResponse>('GET', endpoint, params, token);
  }

  getItem(id: string, token?: string): Promise<ApiResponse<Object>> {
    const endpoint = `/items/${id}`;
    return request<Object>('GET', endpoint, undefined, token);
  }

  createItem(item: Object, token?: string): Promise<ApiResponse<Object>> {
    const endpoint = '/items';
    return request<Object>('POST', endpoint, item, token);
  }

  updateItem(id: string, updates: Object, token?: string): Promise<ApiResponse<Object>> {
    const endpoint = `/items/${id}`;
    return request<Object>('PUT', endpoint, updates, token);
  }

  deleteItem(id: string, token?: string): Promise<ApiResponse<void>> {
    const endpoint = `/items/${id}`;
    return request<void>('DELETE', endpoint, undefined, token);
  }

  searchItems(query: string, token?: string): Promise<ApiResponse<Object>> {
    const endpoint = `/items/search?q=${encodeURIComponent(query)}`;
    return request<Object>('GET', endpoint, undefined, token);
  }
}

// 用户相关API实现
export class AuthServiceImpl implements AuthAPI {
  login(credentials: LoginRequest): Promise<ApiResponse<LoginResponse>> {
    const endpoint = '/auth/login';
    return request<LoginResponse>('POST', endpoint, credentials);
  }

  register(userData: RegisterRequest): Promise<ApiResponse<Object>> {
    const endpoint = '/auth/register';
    return request<Object>('POST', endpoint, userData);
  }

  getCurrentUser(token: string): Promise<ApiResponse<Object>> {
    const endpoint = '/auth/me';
    return request<Object>('GET', endpoint, undefined, token);
  }

  refreshToken(refreshToken: string): Promise<ApiResponse<Object>> {
    const endpoint = '/auth/refresh';
    const requestData: RefreshTokenRequest = { refreshToken };
    return request<Object>('POST', endpoint, requestData);
  }
}

// 导出API实例
export const itemsAPI = new ItemsServiceImpl();
export const authAPI = new AuthServiceImpl();