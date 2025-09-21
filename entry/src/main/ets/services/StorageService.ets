import dataPreferences from '@ohos.data.preferences';
import { Context } from '@kit.AbilityKit';

export class StorageService {
  private context: Context;
  private preferences: dataPreferences.Preferences | null = null;

  constructor(context: Context) {
    this.context = context;
  }

  // 初始化存储
  async init(): Promise<void> {
    try {
      this.preferences = await dataPreferences.getPreferences(this.context, 'home_items_store');
    } catch (error) {
      console.error('初始化存储失败:', error);
      throw new Error('初始化存储失败');
    }
  }

  // 存储数据
  async put(key: string, value: string): Promise<void> {
    if (!this.preferences) {
      await this.init();
    }
    try {
      await this.preferences?.put(key, value);
      await this.preferences?.flush();
    } catch (error) {
      console.error('存储数据失败:', error);
      throw new Error('存储数据失败');
    }
  }

  // 获取数据
  async get(key: string, defaultValue: string = ''): Promise<string> {
    if (!this.preferences) {
      await this.init();
    }
    try {
      const value = await this.preferences?.get(key, defaultValue);
      return value ? value.toString() : defaultValue;
    } catch (error) {
      console.error('获取数据失败:', error);
      return defaultValue;
    }
  }

  // 删除数据
  async delete(key: string): Promise<void> {
    if (!this.preferences) {
      await this.init();
    }
    try {
      await this.preferences?.delete(key);
      await this.preferences?.flush();
    } catch (error) {
      console.error('删除数据失败:', error);
      throw new Error('删除数据失败');
    }
  }

  // 清除所有数据
  async clear(): Promise<void> {
    if (!this.preferences) {
      await this.init();
    }
    try {
      await this.preferences?.clear();
      await this.preferences?.flush();
    } catch (error) {
      console.error('清除数据失败:', error);
      throw new Error('清除数据失败');
    }
  }

  // 存储对象
  async putObject(key: string, value: Object): Promise<void> {
    try {
      const jsonValue = JSON.stringify(value);
      await this.put(key, jsonValue);
    } catch (error) {
      console.error('存储对象失败:', error);
      throw new Error('存储对象失败');
    }
  }

  // 获取对象
  async getObject<T>(key: string, defaultValue?: T): Promise<T | null> {
    try {
      const jsonValue = await this.get(key);
      if (!jsonValue) {
        return defaultValue || null;
      }
      return JSON.parse(jsonValue) as T;
    } catch (error) {
      console.error('获取对象失败:', error);
      return defaultValue || null;
    }
  }
}