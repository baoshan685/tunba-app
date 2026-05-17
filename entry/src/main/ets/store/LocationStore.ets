import { locationAPI, Location, LocationCreateRequest, LocationUpdateRequest, SubLocation, SubLocationCreateRequest, SubLocationUpdateRequest } from '../services/ApiService';
import { Item } from '../models/ItemModel';

// API响应数据格式接口
interface LocationData {
  locations: Location[];
}

interface SubLocationData {
  subLocations: SubLocation[];
}

// 子位置存储接口
export interface SubLocationWithItemStats extends SubLocation {
  itemCount?: number;
  expiringCount?: number;
  usedUpCount?: number;
}

// 位置选项接口
export interface LocationOption {
  value: string;
  label: string;
}

// 位置映射接口
interface LocationMap {
  name: string;
  id: string;
}

// 默认位置接口
interface DefaultLocation extends LocationMap {
  itemCount?: number;
  expiringCount?: number;
  usedUpCount?: number;
}

// 位置存储类
class LocationStoreClass {
  private locations: Location[] = [];
  private authToken: string = '';
  private loading: boolean = false;

  private isExpiringStatus(status: string | undefined): boolean {
    return status === 'expiring' || status === 'expiring_soon';
  }

  private isUsedUpStatus(status: string | undefined): boolean {
    return status === 'used' || status === 'used_up';
  }

  // 设置认证令牌
  setAuthToken(token: string) {
    this.authToken = token;
  }

  // 获取位置列表
  getLocations(): Location[] {
    return this.locations;
  }

  // 获取位置选项（用于下拉选择）
  getLocationOptions(): LocationOption[] {
    return this.locations.map((loc: Location): LocationOption => {
      const option: LocationOption = {
        value: loc.name,
        label: loc.name
      };
      return option;
    });
  }

  // 根据名称查找位置
  findLocationByName(name: string): Location | undefined {
    return this.locations.find(loc => loc.name === name);
  }

  // 从服务器获取位置列表
  async fetchLocations(): Promise<boolean> {
    if (this.loading) {
      return false;
    }

    this.loading = true;
    try {
      console.log('LocationStore: 开始获取位置列表，token:', this.authToken ? '已设置' : '未设置');
      const response = await locationAPI.getLocations(this.authToken);

      if (response.success && response.data) {
        // 将data转为JSON字符串再解析，以便检查数据结构
        const dataJson = JSON.stringify(response.data);
        console.log('LocationStore: 原始data JSON:', dataJson.substring(0, 200));
        const parsedData: LocationData | Location[] = JSON.parse(dataJson) as LocationData | Location[];

        // 先检查是否是数组（格式2：直接是数组）
        if (Array.isArray(parsedData)) {
          this.locations = parsedData as Location[];
          await this.loadSubLocationsForLocations(this.locations);
          console.log('LocationStore: 成功获取位置列表（格式2-数组），共', this.locations.length, '个位置');
          return true;
        }

        // 再检查是否是包含locations字段的对象（格式1）
        const objData = parsedData as LocationData;
        if (objData.locations && Array.isArray(objData.locations)) {
          this.locations = objData.locations as Location[];
          await this.loadSubLocationsForLocations(this.locations);
          console.log('LocationStore: 成功获取位置列表（格式1-对象），共', this.locations.length, '个位置');
          return true;
        }

        console.error('LocationStore: API数据格式错误，data=', dataJson);
        return false;
      } else {
        console.error('LocationStore: API返回失败，success=', response.success);
        return false;
      }
    } catch (error) {
      console.error('LocationStore: 获取位置列表出错:', error);
      return false;
    } finally {
      this.loading = false;
    }
  }

  private async loadSubLocationsForLocations(locations: Location[]): Promise<void> {
    for (let index = 0; index < locations.length; index++) {
      const location = locations[index];
      if (!location.id) {
        location.subLocations = location.subLocations || [];
        continue;
      }

      try {
        const response = await locationAPI.getSubLocations(location.id, this.authToken);
        if (response.success && response.data) {
          location.subLocations = this.parseSubLocations(response.data);
        } else {
          location.subLocations = location.subLocations || [];
        }
      } catch (error) {
        console.error('LocationStore: 获取子位置失败:', location.id, error);
        location.subLocations = location.subLocations || [];
      }
    }
  }

  private parseSubLocations(data: Object): SubLocation[] {
    const dataJson = JSON.stringify(data);
    const parsedData: SubLocation[] | SubLocationData = JSON.parse(dataJson) as SubLocation[] | SubLocationData;

    if (Array.isArray(parsedData)) {
      return parsedData as SubLocation[];
    }

    const objectData = parsedData as SubLocationData;
    if (objectData.subLocations && Array.isArray(objectData.subLocations)) {
      return objectData.subLocations as SubLocation[];
    }

    return [];
  }

  // 创建新位置
  async createLocation(name: string): Promise<Location | null> {
    try {
      const request: LocationCreateRequest = { name: name };
      const response = await locationAPI.createLocation(request, this.authToken);
      if (response.success && response.data) {
        const newLocation = response.data as Location;
        this.locations.push(newLocation);
        console.log('LocationStore: 成功创建位置:', name);
        return newLocation;
      }
      return null;
    } catch (error) {
      console.error('LocationStore: 创建位置失败:', error);
      return null;
    }
  }

  // 更新位置
  async updateLocation(id: string, updates: LocationUpdateRequest): Promise<boolean> {
    try {
      const response = await locationAPI.updateLocation(id, updates, this.authToken);
      if (response.success) {
        if (updates.isDefault) {
          this.locations.forEach((location: Location) => {
            location.isDefault = location.id === id;
          });
        }

        const index = this.locations.findIndex(loc => loc.id === id);
        if (index !== -1) {
          const original = this.locations[index];
          this.locations[index] = {
            id: original.id,
            name: updates.name !== undefined ? updates.name : original.name,
            description: updates.description !== undefined ? updates.description : original.description,
            icon: updates.icon !== undefined ? updates.icon : original.icon,
            color: updates.color !== undefined ? updates.color : original.color,
            isDefault: updates.isDefault !== undefined ? updates.isDefault : original.isDefault,
            sortOrder: original.sortOrder,
            itemCount: original.itemCount,
            subLocations: original.subLocations,
            createdAt: original.createdAt
          };
        }
        console.log('LocationStore: 成功更新位置:', id);
        return true;
      }
      return false;
    } catch (error) {
      console.error('LocationStore: 更新位置失败:', error);
      return false;
    }
  }

  // 删除位置
  async deleteLocation(id: string): Promise<boolean> {
    try {
      const response = await locationAPI.deleteLocation(id, this.authToken);
      if (response.success) {
        this.locations = this.locations.filter(loc => loc.id !== id);
        console.log('LocationStore: 成功删除位置:', id);
        return true;
      }
      return false;
    } catch (error) {
      console.error('LocationStore: 删除位置失败:', error);
      return false;
    }
  }

  // 初始化默认位置（当API不可用时，从物品中提取实际使用的位置）
  initializeLocationsFromItems(items: Item[]): void {
    const locationSet = new Set<string>();
    items.forEach((item: Item) => {
      if (item.location) {
        locationSet.add(item.location);
      }
    });

    const extractedLocations: Location[] = Array.from(locationSet).map((name: string, index: number): Location => {
      const locationId = `extracted_${index}`;
      const subLocationNames = new Set<string>();
      items.forEach((item: Item): void => {
        if (item.location === name && item.subLocation) {
          subLocationNames.add(item.subLocation);
        }
      });
      const loc: Location = {
        name: name,
        id: locationId,
        subLocations: Array.from(subLocationNames).map((subLocationName: string, subIndex: number): SubLocation => ({
          id: `${locationId}_sub_${subIndex}`,
          locationId: locationId,
          name: subLocationName
        }))
      };
      return loc;
    });
    this.locations = extractedLocations;

    console.log('LocationStore: 从物品中提取位置，共', this.locations.length, '个位置');
  }

  // 清除缓存
  clear() {
    this.locations = [];
    this.authToken = '';
    this.loading = false;
  }

  // 获取指定位置的子位置列表
  getSubLocationsByLocationId(locationId: string | number): SubLocation[] {
    const location = this.locations.find(loc => loc.id === locationId);
    return location?.subLocations || [];
  }

  // 根据名称查找子位置
  findSubLocationByName(locationId: string | number, name: string): SubLocation | undefined {
    const subLocations = this.getSubLocationsByLocationId(locationId);
    return subLocations.find(sub => sub.name === name);
  }

  // 创建子位置
  async createSubLocation(locationId: string | number, name: string, description?: string): Promise<SubLocation | null> {
    try {
      const request: SubLocationCreateRequest = { name, description };
      const response = await locationAPI.createSubLocation(locationId, request, this.authToken);
      if (response.success && response.data) {
        const newSubLocation = response.data as SubLocation;
        // 更新本地缓存
        const location = this.locations.find(loc => loc.id === locationId);
        if (location) {
          if (!location.subLocations) {
            location.subLocations = [];
          }
          location.subLocations.push(newSubLocation);
        }
        console.log('LocationStore: 成功创建子位置:', name);
        return newSubLocation;
      }
      return null;
    } catch (error) {
      console.error('LocationStore: 创建子位置失败:', error);
      return null;
    }
  }

  // 更新子位置
  async updateSubLocation(id: string | number, locationId: string | number, updates: SubLocationUpdateRequest): Promise<boolean> {
    try {
      const response = await locationAPI.updateSubLocation(id, updates, this.authToken);
      if (response.success) {
        // 更新本地缓存
        const location = this.locations.find(loc => loc.id === locationId);
        if (location && location.subLocations) {
          const index = location.subLocations.findIndex(sub => sub.id === id);
          if (index !== -1) {
            const original = location.subLocations[index];
            location.subLocations[index] = {
              id: original.id,
              locationId: original.locationId,
              name: updates.name !== undefined ? updates.name : original.name,
              description: updates.description !== undefined ? updates.description : original.description,
              icon: updates.icon !== undefined ? updates.icon : original.icon,
              color: updates.color !== undefined ? updates.color : original.color,
              sortOrder: updates.sortOrder !== undefined ? updates.sortOrder : original.sortOrder
            };
          }
        }
        console.log('LocationStore: 成功更新子位置:', id);
        return true;
      }
      return false;
    } catch (error) {
      console.error('LocationStore: 更新子位置失败:', error);
      return false;
    }
  }

  // 删除子位置
  async deleteSubLocation(id: string | number, locationId: string | number): Promise<boolean> {
    try {
      const response = await locationAPI.deleteSubLocation(id, this.authToken);
      if (response.success) {
        // 更新本地缓存
        const location = this.locations.find(loc => loc.id === locationId);
        if (location && location.subLocations) {
          location.subLocations = location.subLocations.filter(sub => sub.id !== id);
        }
        console.log('LocationStore: 成功删除子位置:', id);
        return true;
      }
      return false;
    } catch (error) {
      console.error('LocationStore: 删除子位置失败:', error);
      return false;
    }
  }

  // 计算子位置的物品统计
  calculateSubLocationStats(items: Item[], locationName: string): Map<string, SubLocationWithItemStats> {
    const statsMap = new Map<string, SubLocationWithItemStats>();

    // 获取该位置的所有子位置
    const location = this.locations.find(loc => loc.name === locationName);
    if (!location || !location.subLocations) {
      return statsMap;
    }

    // 初始化子位置统计（使用子位置名称作为key）
    location.subLocations.forEach(sub => {
      const subWithStats: SubLocationWithItemStats = {
        id: sub.id,
        locationId: sub.locationId,
        name: sub.name,
        itemCount: 0,
        expiringCount: 0,
        usedUpCount: 0
      };
      statsMap.set(sub.name, subWithStats);
    });

    // 统计物品数据（使用 item.subLocation 字段）
    items.forEach(item => {
      if (item.location === locationName && item.subLocation) {
        const stat = statsMap.get(item.subLocation);
        if (stat) {
          stat.itemCount = (stat.itemCount || 0) + 1;
          if (this.isExpiringStatus(item.status)) {
            stat.expiringCount = (stat.expiringCount || 0) + 1;
          } else if (this.isUsedUpStatus(item.status)) {
            stat.usedUpCount = (stat.usedUpCount || 0) + 1;
          }
        }
      }
    });

    return statsMap;
  }
}

// 导出单例实例
export const locationStore = new LocationStoreClass();
