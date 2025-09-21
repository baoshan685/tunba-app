import { User, LoginRequest, LoginResponse, RegisterRequest } from '../models/ItemModel';
import { authAPI } from '../services/ApiService';
import { StorageService } from '../services/StorageService';

interface TokenResponse {
  token: string;
}

export class AuthStore {
  private user: User | null = null;
  private token: string | null = null;
  private refreshToken: string | null = null;
  private loading: boolean = false;
  private error: string | null = null;
  private storageService: StorageService;

  constructor(storageService: StorageService) {
    this.storageService = storageService;
  }

  // 获取状态
  getUser(): User | null {
    return this.user;
  }

  getToken(): string | null {
    return this.token;
  }

  getLoading(): boolean {
    return this.loading;
  }

  getError(): string | null {
    return this.error;
  }

  isAuthenticated(): boolean {
    return this.token !== null && this.user !== null;
  }

  // 用户登录
  async login(credentials: LoginRequest): Promise<void> {
    this.loading = true;
    this.error = null;
    
    try {
      const response = await authAPI.login(credentials);
      const responseData = response.data as Object;
      const user = (responseData as LoginResponse).user;
      const token = (responseData as LoginResponse).token;
      const refreshToken = (responseData as LoginResponse).refreshToken;
      
      this.user = user;
      this.token = token;
      this.refreshToken = refreshToken;
      
      // 保存到本地存储
      await this.storageService.putObject('user', user);
      await this.storageService.put('token', token);
      await this.storageService.put('refreshToken', refreshToken);
      
      this.loading = false;
    } catch (error) {
      this.error = '登录失败';
      this.loading = false;
      throw new Error('登录失败');
    }
  }

  // 用户注册
  async register(userData: Object): Promise<void> {
    this.loading = true;
    this.error = null;

    try {
      const response = await authAPI.register(userData as RegisterRequest);
      // 注册成功后自动登录
      const registerData = userData as RegisterRequest;
      await this.login({
        username: registerData.username,
        password: registerData.password
      });
    } catch (error) {
      this.error = '注册失败';
      this.loading = false;
      throw new Error('注册失败');
    }
  }

  // 用户登出
  async logout(): Promise<void> {
    this.user = null;
    this.token = null;
    this.refreshToken = null;
    
    // 清除本地存储
    await this.storageService.delete('user');
    await this.storageService.delete('token');
    await this.storageService.delete('refreshToken');
  }

  // 从本地存储恢复会话
  async restoreSession(): Promise<void> {
    try {
      const user = await this.storageService.getObject<User>('user');
      const token = await this.storageService.get('token');
      const refreshToken = await this.storageService.get('refreshToken');
      
      if (user && token) {
        this.user = user;
        this.token = token;
        this.refreshToken = refreshToken;
        
        // 验证token是否有效
        await this.getCurrentUser();
      }
    } catch (error) {
      console.error('恢复会话失败:', error);
      await this.logout();
    }
  }

  // 获取当前用户信息
  async getCurrentUser(): Promise<void> {
    if (!this.token) return;

    try {
      const response = await authAPI.getCurrentUser(this.token);
      this.user = (response.data as Object) as User;

      // 更新本地存储
      await this.storageService.putObject('user', this.user);
    } catch (error) {
      console.error('获取用户信息失败:', error);
      // token可能已过期，尝试刷新
      await this.refreshTokenSession();
    }
  }

  // 刷新token
  async refreshTokenSession(): Promise<void> {
    if (!this.refreshToken) return;

    try {
      const response = await authAPI.refreshToken(this.refreshToken);
      const responseData = response.data as Object;
      const tokenData = responseData as TokenResponse;
      this.token = tokenData.token;

      // 更新本地存储
      if (this.token) {
        await this.storageService.put('token', this.token);
      }
    } catch (error) {
      console.error('刷新token失败:', error);
      // 刷新失败，清除登录状态
      await this.logout();
    }
  }

  // 更新用户信息
  updateUser(userData: Object): void {
    if (this.user) {
      const newUser: User = {
        id: this.user.id,
        username: (userData as User).username || this.user.username,
        email: (userData as User).email || this.user.email,
        role: (userData as User).role || this.user.role,
        createdAt: this.user.createdAt,
        updatedAt: this.user.updatedAt
      };
      this.user = newUser;
      this.storageService.putObject('user', this.user);
    }
  }

  // 清除错误
  clearError(): void {
    this.error = null;
  }
}

// 导出工厂函数
export function createAuthStore(storageService: StorageService): AuthStore {
  return new AuthStore(storageService);
}