import { ItemStatus, Item, ItemFilter, ItemsResponse, ApiResponse, LoginRequest, LoginResponse, RegisterRequest, UsageRecord } from '../models/ItemModel';
import http from '@ohos.net.http';
import { RequestOptions } from '../models/RequestOptions';
import { HeaderOptions } from '../models/HeaderOptions';
import { APIConfig } from './APIConfig';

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
const API_BASE_URL = APIConfig.getAPIBaseURL();
const TIMEOUT = APIConfig.TIMEOUT.REQUEST;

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
  updateUser: (userData: Object, token: string) => Promise<ApiResponse<Object>>;
}

export interface RefreshTokenRequest {
  refreshToken: string;
}

export interface SearchParams {
  search: string;
}

// 分页参数接口
export interface PaginationParams {
  page: number;
  limit: number;
}

// 位置相关接口
export interface SubLocation {
  id: string | number;
  locationId: string | number;
  name: string;
  description?: string;
  icon?: string;
  color?: string;
  sortOrder?: number;
}

export interface Location {
  id?: string | number;
  name: string;
  description?: string;
  icon?: string;
  color?: string;
  isDefault?: boolean;
  sortOrder?: number;
  itemCount?: number;
  subLocations?: SubLocation[];
  createdAt?: string;
}

export interface LocationCreateRequest {
  name: string;
  description?: string;
  icon?: string;
  color?: string;
  isDefault?: boolean;
}

export interface LocationUpdateRequest {
  name?: string;
  description?: string;
  icon?: string;
  color?: string;
  isDefault?: boolean;
}

export interface SubLocationCreateRequest {
  name: string;
  description?: string;
  icon?: string;
  color?: string;
  sortOrder?: number;
}

export interface SubLocationUpdateRequest {
  name?: string;
  description?: string;
  icon?: string;
  color?: string;
  sortOrder?: number;
}

export interface LocationAPI {
  getLocations: (token?: string) => Promise<ApiResponse<Location[]>>;
  createLocation: (location: LocationCreateRequest, token?: string) => Promise<ApiResponse<Location>>;
  updateLocation: (id: string | number, location: LocationUpdateRequest, token?: string) => Promise<ApiResponse<Location>>;
  deleteLocation: (id: string | number, token?: string) => Promise<ApiResponse<void>>;
  // 子位置相关
  getSubLocations: (locationId: string | number, token?: string) => Promise<ApiResponse<SubLocation[]>>;
  createSubLocation: (locationId: string | number, subLocation: SubLocationCreateRequest, token?: string) => Promise<ApiResponse<SubLocation>>;
  updateSubLocation: (id: string | number, subLocation: SubLocationUpdateRequest, token?: string) => Promise<ApiResponse<SubLocation>>;
  deleteSubLocation: (id: string | number, token?: string) => Promise<ApiResponse<void>>;
}

// 使用记录相关接口
export interface UsageRecordCreateRequest {
  quantity: number;
  notes?: string;
  usedAt?: string;
}

export interface UsageRecordAPI {
  getItemUsageRecords: (itemId: string, page?: number, limit?: number, token?: string) => Promise<ApiResponse<UsageRecord[]>>;
  createUsageRecord: (itemId: string, record: UsageRecordCreateRequest, token?: string) => Promise<ApiResponse<UsageRecord>>;
  getAllUsageRecords: (page?: number, limit?: number, token?: string) => Promise<ApiResponse<UsageRecord[]>>;
}

// 创建HTTP客户端
const createHttpClient = () => {
  return http.createHttp();
};

// 将参数对象转换为查询字符串
function buildQueryString(params?: Object): string {
  if (!params) return '';
  const entries = Object.entries(params as Record<string, Object>);
  const queryParts: string[] = [];
  for (let i = 0; i < entries.length; i++) {
    const entry = entries[i];
    const key = entry[0];
    const value = entry[1];
    if (value !== undefined && value !== null) {
      queryParts.push(`${encodeURIComponent(key)}=${encodeURIComponent(String(value))}`);
    }
  }
  return queryParts.length > 0 ? `?${queryParts.join('&')}` : '';
}

// 通用请求函数
async function request<T>(method: string, endpoint: string, data?: Object, token?: string): Promise<ApiResponse<T>> {
  const httpClient = createHttpClient();

  // 对于GET请求，将参数作为查询字符串附加到URL
  const httpMethod = getHttpMethod(method);
  let url = `${API_BASE_URL}${endpoint}`;
  if (data && httpMethod === http.RequestMethod.GET) {
    url += buildQueryString(data);
  }

  const header: HeaderOptions = {
    'Content-Type': 'application/json'
  };

  if (token) {
    header.Authorization = `Bearer ${token}`;
  }

  const options: RequestOptions = {
    method: httpMethod,
    header: header,
    connectTimeout: APIConfig.TIMEOUT.CONNECT,
    readTimeout: APIConfig.TIMEOUT.REQUEST
  };

  // 只有POST/PUT请求才使用extraData
  if (data && (httpMethod === http.RequestMethod.POST || httpMethod === http.RequestMethod.PUT)) {
    options.extraData = JSON.stringify(data);
  }

  try {
    console.log(`🚀 API请求: ${method} ${url}`);
    console.log('📋 请求头:', JSON.stringify(header));
    if (token) {
      console.log(`🔑 认证令牌: ${token.substring(0, 20)}... (长度: ${token.length})`);
    }
    if (data) {
      console.log('📦 请求数据:', JSON.stringify(data));
    }

    const response = await httpClient.request(url, options);
    console.log(`📡 响应状态码: ${response.responseCode}`);
    console.log('📄 响应内容:', response.result);

    // 处理HTTP响应（200 OK 或 201 Created 都是成功）
    if (response.responseCode === 200 || response.responseCode === 201) {
      const resultText = response.result as string;
      console.log(`✅ API响应成功 (${response.responseCode}):`, resultText);

      let responseData: Object;
      try {
        responseData = JSON.parse(resultText);
        console.log('🔍 API响应解析后数据:', responseData);
      } catch (parseError) {
        console.error('❌ 解析API响应失败:', parseError);
        console.error('❌ 响应内容:', resultText);
        throw new Error('API响应格式错误');
      }

      // 兼容多种响应格式
      // 格式1: {success: true, data: {...}, message: "..."}
      const responseObj = responseData as Record<string, Object>;
      if (responseObj.success !== undefined && responseObj.data !== undefined) {
        console.log(`📊 API响应格式1: success=${responseObj.success}, data类型=${typeof responseObj.data}`);
        if (responseObj.success) {
          return responseData as ApiResponse<T>;
        } else {
          throw new Error(String(responseObj.message) || 'API返回业务错误');
        }
      }
      // 格式2: 直接返回数据数组或对象 {items: [...]} 或 {...}
      else if (responseObj.items !== undefined || Array.isArray(responseData)) {
        console.log(`📊 API响应格式2: 直接数据或包含items字段`);
        // 包装成统一格式
        return {
          success: true,
          data: responseData,
          message: '操作成功'
        } as ApiResponse<T>;
      }
      // 格式3: 其他情况
      else {
        console.warn('⚠️ API响应格式不标准，尝试适配:', responseData);
        return {
          success: true,
          data: responseData,
          message: '操作成功'
        } as ApiResponse<T>;
      }
    } else if (response.responseCode === 401) {
      console.error('🔒 认证失败 (401): 需要重新登录');
      throw new Error('认证失败，请重新登录');
    } else if (response.responseCode === 403) {
      console.error('🚫 权限不足 (403): 用户无权访问此资源');
      throw new Error('权限不足');
    } else if (response.responseCode === 404) {
      console.error('🔍 资源不存在 (404): 请求的API端点不存在');
      throw new Error('资源不存在');
    } else if (response.responseCode === 422) {
      console.error('📝 请求参数错误 (422): 请求数据格式或内容有误');
      throw new Error('请求参数错误');
    } else if (response.responseCode === 500) {
      console.error('💥 服务器内部错误 (500): 后端服务出现问题');
      throw new Error('服务器内部错误');
    } else if (response.responseCode === -1) {
      console.error('🌐 网络连接失败 (-1): 无法连接到服务器');
      throw new Error('网络连接失败，请检查网络设置');
    } else {
      console.error(`❓ 未处理的HTTP状态码: ${response.responseCode}`);
      throw new Error(`HTTP ${response.responseCode}: 请求失败`);
    }
  } catch (error) {
    console.error('💥 API请求失败:', error);
    throw new Error(error instanceof Error ? error.message : 'API请求失败');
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
    // 移除 id 字段，因为后端不允许在请求体中包含 id（已在 URL 中）
    const updatesObj = updates as Record<string, Object>;
    const updatesWithoutId: Record<string, Object> = {};
    Object.keys(updatesObj).forEach((key: string) => {
      if (key !== 'id') {
        updatesWithoutId[key] = updatesObj[key];
      }
    });
    return request<Object>('PUT', endpoint, updatesWithoutId, token);
  }

  deleteItem(id: string, token?: string): Promise<ApiResponse<void>> {
    const endpoint = `/items/${id}`;
    return request<void>('DELETE', endpoint, undefined, token);
  }

  searchItems(query: string, token?: string): Promise<ApiResponse<Object>> {
    const endpoint = '/items';
    const params: SearchParams = { search: query };
    return request<Object>('GET', endpoint, params, token);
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
    console.log('AuthServiceImpl: 请求当前用户信息，endpoint:', endpoint);
    console.log('AuthServiceImpl: 使用的token:', token ? token.substring(0, 20) + '...' : 'null');
    return request<Object>('GET', endpoint, undefined, token);
  }

  refreshToken(refreshToken: string): Promise<ApiResponse<Object>> {
    const endpoint = '/auth/refresh';
    const requestData: RefreshTokenRequest = { refreshToken };
    return request<Object>('POST', endpoint, requestData);
  }

  updateUser(userData: Object, token: string): Promise<ApiResponse<Object>> {
    const endpoint = APIConfig.ENDPOINTS.USER_UPDATE;
    console.log('AuthServiceImpl: 更新用户信息，endpoint:', endpoint);
    console.log('AuthServiceImpl: 更新数据:', userData);
    return request<Object>('PUT', endpoint, userData, token);
  }
}

// 位置相关API实现
export class LocationServiceImpl implements LocationAPI {
  getLocations(token?: string): Promise<ApiResponse<Location[]>> {
    const endpoint = APIConfig.ENDPOINTS.LOCATIONS;
    return request<Location[]>('GET', endpoint, undefined, token);
  }

  createLocation(location: LocationCreateRequest, token?: string): Promise<ApiResponse<Location>> {
    const endpoint = APIConfig.ENDPOINTS.LOCATIONS;
    return request<Location>('POST', endpoint, location, token);
  }

  updateLocation(id: string | number, location: LocationUpdateRequest, token?: string): Promise<ApiResponse<Location>> {
    const endpoint = `${APIConfig.ENDPOINTS.LOCATIONS}/${id}`;
    return request<Location>('PUT', endpoint, location, token);
  }

  deleteLocation(id: string | number, token?: string): Promise<ApiResponse<void>> {
    const endpoint = `${APIConfig.ENDPOINTS.LOCATIONS}/${id}`;
    return request<void>('DELETE', endpoint, undefined, token);
  }

  // 子位置相关实现
  getSubLocations(locationId: string | number, token?: string): Promise<ApiResponse<SubLocation[]>> {
    const endpoint = `${APIConfig.ENDPOINTS.LOCATIONS}/${locationId}/sublocations`;
    return request<SubLocation[]>('GET', endpoint, undefined, token);
  }

  createSubLocation(locationId: string | number, subLocation: SubLocationCreateRequest, token?: string): Promise<ApiResponse<SubLocation>> {
    const endpoint = `${APIConfig.ENDPOINTS.LOCATIONS}/${locationId}/sublocations`;
    return request<SubLocation>('POST', endpoint, subLocation, token);
  }

  updateSubLocation(id: string | number, subLocation: SubLocationUpdateRequest, token?: string): Promise<ApiResponse<SubLocation>> {
    const endpoint = `${APIConfig.ENDPOINTS.LOCATIONS}/sublocations/${id}`;
    return request<SubLocation>('PUT', endpoint, subLocation, token);
  }

  deleteSubLocation(id: string | number, token?: string): Promise<ApiResponse<void>> {
    const endpoint = `${APIConfig.ENDPOINTS.LOCATIONS}/sublocations/${id}`;
    return request<void>('DELETE', endpoint, undefined, token);
  }
}

// 使用记录相关API实现
export class UsageRecordServiceImpl implements UsageRecordAPI {
  getItemUsageRecords(itemId: string, page: number = 1, limit: number = 50, token?: string): Promise<ApiResponse<UsageRecord[]>> {
    const endpoint = `/items/${itemId}/usage`;
    const params: PaginationParams = { page: page, limit: limit };
    return request<UsageRecord[]>('GET', endpoint, params, token);
  }

  createUsageRecord(itemId: string, record: UsageRecordCreateRequest, token?: string): Promise<ApiResponse<UsageRecord>> {
    const endpoint = `/items/${itemId}/usage`;
    return request<UsageRecord>('POST', endpoint, record, token);
  }

  getAllUsageRecords(page: number = 1, limit: number = 50, token?: string): Promise<ApiResponse<UsageRecord[]>> {
    const endpoint = '/items/usage/all';
    const params: PaginationParams = { page: page, limit: limit };
    return request<UsageRecord[]>('GET', endpoint, params, token);
  }
}

// 导出API实例
export const itemsAPI = new ItemsServiceImpl();
export const authAPI = new AuthServiceImpl();
export const locationAPI = new LocationServiceImpl();
export const usageRecordAPI = new UsageRecordServiceImpl();
