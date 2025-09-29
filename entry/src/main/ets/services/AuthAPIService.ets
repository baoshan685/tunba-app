import http from '@ohos.net.http';
import BusinessError from '@ohos.base';
import {
  LoginRequest,
  LoginResponse,
  LoginData,
  RegisterRequest,
  RegisterResponse,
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

      const result = this.handleResponse<RegisterResponse>(response);

      // 注册成功后自动保存认证数据
      if (result.success) {
        const authData: AuthData = {
          token: result.data.token,
          user: result.data.user
        };
        await this.saveAuthData(authData);
      }

      return result;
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

      const response = await this.http.request(
        `${APIConfig.getAPIBaseURL()}${APIConfig.ENDPOINTS.USER_PROFILE}`,
        {
          method: http.RequestMethod.GET,
          header: APIConfig.getAuthHeaders(token),
          connectTimeout: APIConfig.TIMEOUT.CONNECT,
          readTimeout: APIConfig.TIMEOUT.REQUEST,
        }
      );

      return this.handleResponse<UserInfo>(response);
    } catch (error) {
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
        return false;
      }

      // 验证token是否有效
      await this.getCurrentUser();
      return true;
    } catch (error) {
      console.error('认证检查失败:', error);
      // 如果是401错误，说明token无效
      if (error.message.includes('401') || error.message.includes('未授权')) {
        await this.clearAuthData();
      }
      return false;
    }
  }

  /**
   * 获取Token
   */
  async getToken(): Promise<string | null> {
    return await this.storageService.get('auth_token');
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
    if (response.responseCode === 200) {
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