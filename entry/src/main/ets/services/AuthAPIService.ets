import http from '@ohos.net.http';
import BusinessError from '@ohos.base';
import {
  LoginRequest,
  LoginResponse,
  LoginData,
  RegisterRequest,
  RegisterResponse,
  RegisterData,
  UserInfo
} from '../models/ApiModels';
import { APIConfig } from './APIConfig';
import { StorageService } from './StorageService';

// 内部接口定义
interface AuthData {
  token: string;
  user: UserInfo;
}

interface TokenResponse {
  token: string;
}

interface APIResponse<T> {
  success: boolean;
  data: T;
  message?: string;
}

/**
 * 用户认证API服务类
 * 提供登录、注册等功能
 */
export class AuthAPIService {
  private static instance: AuthAPIService;
  private http: http.HttpRequest;
  private storageService: StorageService;

  private constructor(storageService: StorageService) {
    this.http = http.createHttp();
    this.storageService = storageService;
  }

  static getInstance(storageService: StorageService): AuthAPIService {
    if (!AuthAPIService.instance) {
      AuthAPIService.instance = new AuthAPIService(storageService);
    }
    return AuthAPIService.instance;
  }

  
  /**
   * 用户登录
   * @param credentials 登录凭证
   */
  async login(credentials: LoginRequest): Promise<LoginResponse> {
    try {
      const response = await this.http.request(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AUTH_LOGIN}`,
        {
          method: http.RequestMethod.POST,
          header: APIConfig.getCommonHeaders(),
          extraData: JSON.stringify(credentials),
          connectTimeout: APIConfig.TIMEOUT.CONNECT,
          readTimeout: APIConfig.TIMEOUT.REQUEST,
        }
      );

      const loginData = this.handleResponse<LoginData>(response);

      // 保存token和用户信息
      const authData: AuthData = {
        token: loginData.token,
        user: loginData.user
      };
      await this.saveAuthData(authData);

      // 返回完整的登录响应
      const loginResponse: LoginResponse = {
        success: true,
        data: loginData
      };
      return loginResponse;
    } catch (error) {
      throw this.handleError(error);
    }
  }

  /**
   * 用户注册
   * @param userData 注册数据
   */
  async register(userData: RegisterRequest): Promise<RegisterResponse> {
    try {
      const response = await this.http.request(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AUTH_REGISTER}`,
        {
          method: http.RequestMethod.POST,
          header: APIConfig.getCommonHeaders(),
          extraData: JSON.stringify(userData),
          connectTimeout: APIConfig.TIMEOUT.CONNECT,
          readTimeout: APIConfig.TIMEOUT.REQUEST,
        }
      );

      // 解析完整响应
      const result = JSON.parse(response.result.toString()) as APIResponse<RegisterData>;
      const apiResponse: RegisterResponse = {
        success: result.success,
        data: result.data
      };

      // 注册成功后自动保存认证数据
      if (result.success && result.data) {
        const authData: AuthData = {
          token: result.data.token,
          user: result.data.user
        };
        await this.saveAuthData(authData);
      }

      return apiResponse;
    } catch (error) {
      throw this.handleError(error);
    }
  }

  /**
   * 用户登出
   */
  async logout(): Promise<void> {
    try {
      const token = await this.getToken();
      if (token) {
        await this.http.request(
          `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AUTH_LOGOUT}`,
          {
            method: http.RequestMethod.POST,
            header: APIConfig.getAuthHeaders(token),
            connectTimeout: APIConfig.TIMEOUT.CONNECT,
            readTimeout: APIConfig.TIMEOUT.REQUEST,
          }
        );
      }
    } catch (error) {
      console.error('登出请求失败:', error);
      // 即使登出请求失败，也要清除本地数据
    } finally {
      // 清除本地存储的认证数据
      await this.clearAuthData();
    }
  }

  /**
   * 刷新Token
   */
  async refreshToken(): Promise<string> {
    try {
      const response = await this.http.request(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.AUTH_REFRESH_TOKEN}`,
        {
          method: http.RequestMethod.POST,
          header: APIConfig.getCommonHeaders(),
          connectTimeout: APIConfig.TIMEOUT.CONNECT,
          readTimeout: APIConfig.TIMEOUT.REQUEST,
        }
      );

      const result = this.handleResponse<TokenResponse>(response);

      // 保存新token
      await this.storageService.put('auth_token', result.token);

      return result.token;
    } catch (error) {
      // 刷新失败，清除认证数据
      await this.clearAuthData();
      throw this.handleError(error);
    }
  }

  /**
   * 获取当前用户信息
   */
  async getCurrentUser(): Promise<UserInfo> {
    try {
      const token = await this.getToken();
      if (!token) {
        throw new Error('未登录');
      }

      const apiUrl = `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.USER_PROFILE}`;
      console.log('获取用户信息，API URL:', apiUrl);
      console.log('请求头 Authorization:', `Bearer ${token.substring(0, 10)}...`);

      const response = await this.http.request(
        apiUrl,
        {
          method: http.RequestMethod.GET,
          header: APIConfig.getAuthHeaders(token),
          connectTimeout: APIConfig.TIMEOUT.CONNECT,
          readTimeout: APIConfig.TIMEOUT.REQUEST,
        }
      );

      console.log('用户信息响应状态码:', response.responseCode);
      console.log('用户信息响应内容:', response.result.toString().substring(0, 500) + '...');

      return this.handleResponse<UserInfo>(response);
    } catch (error) {
      console.error('获取用户信息失败:', error);
      throw this.handleError(error);
    }
  }

  /**
   * 检查是否已登录
   */
  async isAuthenticated(): Promise<boolean> {
    try {
      const token = await this.getToken();
      if (!token) {
        console.log('Token不存在，用户未登录');
        return false;
      }

      console.log('Token存在，开始验证Token有效性...');
      console.log('Token前10位:', token.substring(0, 10) + '...');

      // 验证token是否有效
      const userInfo = await this.getCurrentUser();
      console.log('Token验证成功，用户信息:', userInfo);
      return true;
    } catch (error) {
      console.error('认证检查失败:', error);
      console.error('错误类型:', typeof error);
      console.error('错误消息:', error.message);

      // 如果是401错误，说明token无效
      if (error.message.includes('401') || error.message.includes('未授权') || error.message.includes('认证失败')) {
        console.log('Token无效，清除认证数据');
        await this.clearAuthData();
      } else if (error.message.includes('404') || error.message.includes('不存在')) {
        console.log('API端点不存在，可能是Token无效或API配置错误');
        // 对于404错误，也清除认证数据，因为可能是Token过期
        await this.clearAuthData();
      } else {
        console.log('其他错误，保持Token状态:', error.message);
      }
      return false;
    }
  }

  /**
   * 获取Token
   */
  async getToken(): Promise<string | null> {
    const token = await this.storageService.get('auth_token');
    if (token) {
      console.log('从本地存储获取到Token，长度:', token.length);
      console.log('Token前10位:', token.substring(0, 10) + '...');
    } else {
      console.log('本地存储中没有Token');
    }
    return token;
  }

  /**
   * 验证Token格式
   * @param token Token字符串
   */
  private validateTokenFormat(token: string): boolean {
    try {
      // 检查Token是否为空
      if (!token || token.trim() === '') {
        console.log('Token为空');
        return false;
      }

      // 检查Token长度（JWT通常较长）
      if (token.length < 50) {
        console.log('Token长度过短，可能无效:', token.length);
        return false;
      }

      // 检查Token格式（简单验证）
      if (token.includes('.') && token.split('.').length >= 2) {
        console.log('Token格式验证通过');
        return true;
      }

      console.log('Token格式可能不正确');
      return true; // 即使格式不标准，也尝试使用
    } catch (error) {
      console.error('Token格式验证出错:', error);
      return false;
    }
  }

  /**
   * 获取用户信息
   */
  async getUserInfo(): Promise<UserInfo | null> {
    return await this.storageService.getObject<UserInfo>('user_info');
  }

  /**
   * 保存认证数据
   * @param authData 认证数据
   */
  private async saveAuthData(authData: AuthData): Promise<void> {
    await this.storageService.put('auth_token', authData.token);
    await this.storageService.putObject('user_info', authData.user);
  }

  /**
   * 清除认证数据
   */
  private async clearAuthData(): Promise<void> {
    await this.storageService.delete('auth_token');
    await this.storageService.delete('user_info');
    await this.storageService.delete('refresh_token');
  }

  /**
   * 处理HTTP响应
   * @param response HTTP响应
   */
  private handleResponse<T>(response: http.HttpResponse): T {
    console.log('API响应状态码:', response.responseCode);
    console.log('API响应内容:', response.result);

    // 处理网络连接失败等特殊情况
    if (response.responseCode < 0) {
      switch (response.responseCode) {
        case -1:
          throw new Error('网络连接失败，请检查网络设置');
        case -2:
          throw new Error('DNS解析失败');
        case -3:
          throw new Error('SSL握手失败');
        case -4:
          throw new Error('连接超时');
        default:
          throw new Error(`网络连接失败 (错误代码: ${response.responseCode})`);
      }
    }

    // 处理HTTP状态码
    if (response.responseCode === 200 || response.responseCode === 201) {
      try {
        const result = JSON.parse(response.result.toString()) as APIResponse<T>;

        if (result.success) {
          return result.data;
        } else {
          throw new Error(result.message || 'API请求失败');
        }
      } catch (parseError) {
        console.error('解析响应失败:', parseError);
        throw new Error('API响应格式错误');
      }
    } else if (response.responseCode === 401) {
      throw new Error('认证失败，请重新登录');
    } else if (response.responseCode === 403) {
      throw new Error('权限不足');
    } else if (response.responseCode === 404) {
      throw new Error('请求的资源不存在');
    } else if (response.responseCode === 422) {
      throw new Error('请求参数错误');
    } else if (response.responseCode === 500) {
      throw new Error('服务器内部错误');
    } else {
      // 对于其他错误状态码，尝试解析服务器返回的错误信息
      try {
        const result = JSON.parse(response.result.toString()) as APIResponse<Object>;
        if (result.message) {
          throw new Error(result.message);
        }
      } catch (parseError) {
        // JSON解析失败，使用默认错误信息
      }
      throw new Error(`HTTP ${response.responseCode}: 请求失败`);
    }
  }

  /**
   * 处理错误
   * @param error 错误对象
   */
  private handleError(error: Error): Error {
    // 不再添加"网络错误:"前缀，保持原始错误信息
    return error;
  }

  /**
   * 销毁HTTP实例
   */
  destroy(): void {
    this.http.destroy();
  }
}

// 导出工厂函数
export function createAuthAPIService(storageService: StorageService): AuthAPIService {
  return AuthAPIService.getInstance(storageService);
}