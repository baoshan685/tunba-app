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
      console.log('AuthStore: 开始登录，凭据:', { email: credentials.email, password: '***' });

      const response = await authAPI.login(credentials);
      console.log('AuthStore: API响应状态:', response.success);
      console.log('AuthStore: API响应数据类型:', typeof response.data);
      console.log('AuthStore: API响应原始数据:', JSON.stringify(response.data));

      if (!response.success || !response.data) {
        throw new Error('登录响应格式错误');
      }

      const loginData = response.data;
      const token = loginData.token;
      const refreshToken = loginData.refreshToken;
      const userInfo = loginData.user;

      console.log('AuthStore: 提取的用户数据:', userInfo);
      console.log('AuthStore: Token长度:', token ? token.length : 0);

      // 验证token
      if (!token || token.length < 10) {
        console.error('AuthStore: Token无效:', token);
        throw new Error('认证令牌无效');
      }

      // 标准化用户数据
      const user = userInfo ? this.normalizeUserDataFromLogin(userInfo) : null;

      if (!user) {
        console.error('AuthStore: 无法解析用户数据');
        throw new Error('用户数据格式错误');
      }

      // 验证用户数据完整性（放宽验证条件）
      if (!user.email) {
        console.error('AuthStore: 用户数据缺少email:', user);
        throw new Error('用户数据不完整，缺少email');
      }

      this.user = user;
      this.token = token;
      this.refreshToken = refreshToken ?? null;

      console.log('AuthStore: 用户信息已设置到内存状态:', {
        id: user.id,
        username: user.username,
        email: user.email
      });

      // 保存到本地存储
      await this.storageService.putObject('user_info', user);
      await this.storageService.put('auth_token', token);
      if (refreshToken) {
        await this.storageService.put('refresh_token', refreshToken);
      }

      console.log('AuthStore: 用户信息已保存到本地存储');
      console.log('AuthStore: 登录流程完成，当前认证状态:', this.isAuthenticated());

      this.loading = false;
    } catch (error) {
      this.error = '登录失败';
      this.loading = false;
      console.error('AuthStore: 登录失败:', error);
      throw new Error(error instanceof Error ? error.message : '登录失败');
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
        email: registerData.email,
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
    
    // 清除本地存储（使用与AuthAPIService一致的键名）
    await this.storageService.delete('user_info');
    await this.storageService.delete('auth_token');
    await this.storageService.delete('refresh_token');
  }

  // 从本地存储恢复会话
  async restoreSession(): Promise<void> {
    try {
      const user = await this.storageService.getObject<User>('user_info');
      const token = await this.storageService.get('auth_token');
      const refreshToken = await this.storageService.get('refresh_token');

      console.log('AuthStore: 尝试恢复会话');
      console.log('AuthStore: 本地用户信息存在:', !!user);
      console.log('AuthStore: 本地Token存在:', !!token);
      console.log('AuthStore: 本地用户信息:', user ? JSON.stringify(user) : 'null');

      if (user && token) {
        // 验证用户数据完整性
        const isValidUser = user && (user.email || user.username);
        if (!isValidUser) {
          console.warn('AuthStore: 本地用户数据不完整，清除状态');
          await this.logout();
          throw new Error('本地用户数据不完整');
        }

        // 先设置基本状态
        this.user = user;
        this.token = token;
        this.refreshToken = refreshToken;

        console.log('AuthStore: 会话恢复成功，验证token有效性...');

        try {
          // 验证token是否有效，并获取最新用户信息
          await this.getCurrentUser();
          console.log('AuthStore: Token验证成功，用户信息已更新');
        } catch (error) {
          console.warn('AuthStore: Token验证失败，尝试刷新Token...');

          // 如果当前token失效，尝试刷新
          if (refreshToken) {
            try {
              await this.refreshTokenSession();
              console.log('AuthStore: Token刷新成功');
            } catch (refreshError) {
              console.error('AuthStore: Token刷新失败:', refreshError);
              // 如果刷新也失败，清除登录状态
              await this.logout();
              throw new Error('会话已过期，请重新登录');
            }
          } else {
            // 没有refresh token，直接清除登录状态
            await this.logout();
            throw new Error('会话已过期，请重新登录');
          }
        }
      } else {
        console.log('AuthStore: 本地未找到有效的用户信息或令牌');
        // 清除可能的不完整数据
        await this.logout();
      }
    } catch (error) {
      console.error('AuthStore: 恢复会话失败:', error);
      await this.logout();
      throw new Error(error instanceof Error ? error.message : String(error));
    }
  }

  // 获取当前用户信息
  async getCurrentUser(): Promise<void> {
    if (!this.token) {
      console.error('AuthStore: Token不存在，无法获取用户信息');
      return;
    }

    try {
      console.log('AuthStore: 开始获取当前用户信息，token长度:', this.token.length);
      const response = await authAPI.getCurrentUser(this.token);

      console.log('AuthStore: API响应状态:', response.success);
      console.log('AuthStore: API响应数据类型:', typeof response.data);
      console.log('AuthStore: API响应原始数据:', JSON.stringify(response.data));

      // 处理不同的响应格式
      let userData: User | null = null;

      if (response.success && response.data) {
        const responseData = response.data as Record<string, Object>;

        // 检查数据是否直接包含用户信息
        if (responseData.id || responseData.username || responseData.email) {
          userData = this.normalizeUserData(responseData);
        }
        // 检查是否包含 user 字段
        else if (responseData.user) {
          userData = this.normalizeUserData(responseData.user as Record<string, Object>);
        }
      }

      if (userData) {
        this.user = userData;
        console.log('AuthStore: 用户信息已更新:', {
          id: userData.id,
          username: userData.username,
          email: userData.email
        });

        // 更新本地存储
        await this.storageService.putObject('user_info', this.user);
        console.log('AuthStore: 用户信息已更新到本地存储');
      } else {
        console.error('AuthStore: 无法解析用户数据，响应格式:', response.data);
        throw new Error('用户数据格式错误');
      }
    } catch (error) {
      console.error('AuthStore: 获取用户信息失败:', error);
      // token可能已过期，尝试刷新
      await this.refreshTokenSession();
      throw error instanceof Error ? error : new Error('获取用户信息失败');
    }
  }

  // 标准化用户数据，确保字段类型正确
  private normalizeUserData(data: Record<string, Object>): User {
    console.log('AuthStore: 标准化用户数据，原始数据:', data);

    // 辅助函数：安全地将值转换为字符串
    const asString = (value: Object | undefined): string => {
      if (value === undefined || value === null) return '';
      if (typeof value === 'string') return value;
      if (typeof value === 'number') return String(value);
      return '';
    };

    // 辅助函数：安全地将值转换为数字
    const asNumber = (value: Object | undefined): number => {
      if (value === undefined || value === null) return 0;
      if (typeof value === 'number') return value;
      if (typeof value === 'string') {
        const num = parseInt(value, 10);
        return isNaN(num) ? 0 : num;
      }
      return 0;
    };

    return {
      id: asNumber(data.id || data._id),
      username: String(data.username || data.nickname || data.email || '未知用户'),
      email: String(data.email || ''),
      avatar: data.avatar as string | undefined,
      isActive: data.isActive !== undefined ? Boolean(data.isActive) : true,
      lastLoginAt: data.lastLoginAt as string | undefined,
      role: (data.role as 'user' | 'admin') || 'user',
      createdAt: data.createdAt as string | undefined,
      updatedAt: data.updatedAt as string | undefined,
      phone: data.phone as string | undefined,
      nickname: data.nickname as string | undefined
    };
  }

  // 从登录响应标准化用户数据（User类型）
  private normalizeUserDataFromLogin(data: User): User {
    console.log('AuthStore: 标准化登录用户数据，原始数据:', data);

    return {
      id: data.id,
      username: data.username || data.nickname || data.email || '未知用户',
      email: data.email || '',
      avatar: data.avatar,
      isActive: data.isActive !== undefined ? data.isActive : true,
      lastLoginAt: data.lastLoginAt,
      role: data.role || 'user',
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      phone: data.phone,
      nickname: data.nickname
    };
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
        await this.storageService.put('auth_token', this.token);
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
      const updateData = userData as Partial<User>;
      const newUser: User = {
        id: this.user.id,
        username: updateData.username || this.user.username,
        email: updateData.email || this.user.email,
        nickname: updateData.nickname !== undefined ? updateData.nickname : this.user.nickname,
        phone: updateData.phone !== undefined ? updateData.phone : this.user.phone,
        avatar: updateData.avatar !== undefined ? updateData.avatar : this.user.avatar,
        role: updateData.role || this.user.role,
        isActive: updateData.isActive !== undefined ? updateData.isActive : this.user.isActive,
        createdAt: this.user.createdAt,
        updatedAt: new Date().toISOString()
      };
      this.user = newUser;
      this.storageService.putObject('user_info', this.user);
    }
  }

  // 清除错误
  clearError(): void {
    this.error = null;
  }
}

// 全局单例实例
let globalAuthStore: AuthStore | null = null;

// 导出工厂函数
export function createAuthStore(storageService: StorageService): AuthStore {
  if (!globalAuthStore) {
    globalAuthStore = new AuthStore(storageService);
  }
  return globalAuthStore;
}

// 获取全局实例
export function getGlobalAuthStore(): AuthStore | null {
  return globalAuthStore;
}

// 清除全局实例（用于测试或重置）
export function clearGlobalAuthStore(): void {
  globalAuthStore = null;
}