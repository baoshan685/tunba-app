import abilityAccessCtrl from '@ohos.abilityAccessCtrl';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';

/**
 * 权限检查结果
 */
export interface PermissionCheckResult {
  granted: string[];
  denied: string[];
}

/**
 * 文件权限状态
 */
export interface FilePermissionStatus {
  canRead: boolean;
  canWrite: boolean;
  missingPermissions: string[];
}

/**
 * 网络权限状态
 */
export interface NetworkPermissionStatus {
  hasInternet: boolean;
  canGetNetworkInfo: boolean;
  missingPermissions: string[];
}

/**
 * 权限信息
 */
export interface PermissionInfo {
  name: string;
  description: string;
  granted: boolean;
}

/**
 * 权限报告摘要
 */
export interface PermissionReportSummary {
  totalRequired: number;
  grantedRequired: number;
  totalOptional: number;
  grantedOptional: number;
}

/**
 * 完整权限报告
 */
export interface PermissionReport {
  requiredPermissions: PermissionInfo[];
  optionalPermissions: PermissionInfo[];
  summary: PermissionReportSummary;
}

/**
 * AbilityAccessCtrl Any接口
 */
export interface AbilityAccessCtrlAny {
  checkAccessToken(tokenId: number, permission: Permissions): Promise<number>;
  requestPermissionsFromUser(
    context: common.UIAbilityContext,
    permissions: Permissions[],
    callback: (err: BusinessError, data: PermissionRequestResultAny) => void
  ): void;
}

/**
 * 权限请求结果Any接口
 */
export interface PermissionRequestResultAny {
  grantStatus: number[];
  permissions: string[];
}

/**
 * 权限类型（兼容性定义）
 */
export type Permissions = string;

/**
 * 权限管理器
 * 处理OpenHarmony应用权限申请和验证
 */
export class PermissionManager {

  /**
   * 应用需要的权限列表
   */
  static readonly REQUIRED_PERMISSIONS: string[] = [
    'ohos.permission.READ_IMAGEVIDEO',
    'ohos.permission.WRITE_IMAGEVIDEO',
    'ohos.permission.INTERNET',
    'ohos.permission.GET_NETWORK_INFO'
  ];

  /**
   * 可选权限列表
   */
  static readonly OPTIONAL_PERMISSIONS: string[] = [
    'ohos.permission.CAMERA',
    'ohos.permission.MICROPHONE',
    'ohos.permission.READ_WRITE_DOWNLOAD_DIRECTORY'
  ];

  /**
   * 权限类型映射
   */
  private static readonly PERMISSION_DESCRIPTIONS: Map<string, string> = new Map([
    ['ohos.permission.READ_IMAGEVIDEO', '读取图片和视频'],
    ['ohos.permission.WRITE_IMAGEVIDEO', '保存图片和视频'],
    ['ohos.permission.INTERNET', '网络连接'],
    ['ohos.permission.GET_NETWORK_INFO', '获取网络状态'],
    ['ohos.permission.CAMERA', '使用相机'],
    ['ohos.permission.MICROPHONE', '使用麦克风'],
    ['ohos.permission.READ_WRITE_DOWNLOAD_DIRECTORY', '访问下载目录']
  ]);

  /**
   * 检查单个权限
   * @param permission 权限名称
   * @param context 应用上下文
   * @returns 是否有权限
   */
  static async checkPermission(permission: string, context: common.UIAbilityContext): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const bundleInfo = context.applicationInfo;
      const tokenID = bundleInfo.accessTokenId;

      // 使用显式接口避免any类型
      const atManagerAny: AbilityAccessCtrlAny = atManager as AbilityAccessCtrlAny;
      const permissionAny: Permissions = permission;
      const grantStatus = await atManagerAny.checkAccessToken(tokenID, permissionAny);
      console.log(`[PermissionManager] 权限检查: ${permission} - ${grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED ? '已授权' : '未授权'}`);

      return grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
    } catch (error) {
      console.error(`[PermissionManager] 检查权限失败: ${permission}`, error);
      return false;
    }
  }

  /**
   * 批量检查权限
   * @param permissions 权限列表
   * @param context 应用上下文
   * @returns 权限检查结果
   */
  static async checkPermissions(
    permissions: string[],
    context: common.UIAbilityContext
  ): Promise<PermissionCheckResult> {
    const granted: string[] = [];
    const denied: string[] = [];

    for (const permission of permissions) {
      const hasPermission = await PermissionManager.checkPermission(permission, context);
      if (hasPermission) {
        granted.push(permission);
      } else {
        denied.push(permission);
      }
    }

    console.log(`[PermissionManager] 批量权限检查结果 - 已授权: ${granted.length}, 未授权: ${denied.length}`);
    return { granted, denied };
  }

  /**
   * 申请单个权限
   * @param permission 权限名称
   * @param context 应用上下文
   * @param requestCode 请求码
   * @returns 是否申请成功
   */
  static async requestPermission(
    permission: string,
    context: common.UIAbilityContext,
    requestCode: number = 1
  ): Promise<boolean> {
    try {
      console.log(`[PermissionManager] 申请权限: ${permission}`);

      const atManager = abilityAccessCtrl.createAtManager();
      const bundleInfo = context.applicationInfo;
      const tokenID = bundleInfo.accessTokenId;

      return new Promise((resolve) => {
        // 使用显式接口避免权限参数类型问题
        const atManagerAny: AbilityAccessCtrlAny = atManager as AbilityAccessCtrlAny;
        const permissionAny: Permissions = permission;
        atManagerAny.requestPermissionsFromUser(context, [permissionAny], (err: BusinessError, data: PermissionRequestResultAny) => {
          if (err) {
            console.error(`[PermissionManager] 申请权限失败: ${permission}`, err);
            resolve(false);
            return;
          }

          const granted = data.grantStatus[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
          console.log(`[PermissionManager] 权限申请结果: ${permission} - ${granted ? '成功' : '失败'}`);
          resolve(granted);
        });
      });
    } catch (error) {
      console.error(`[PermissionManager] 申请权限异常: ${permission}`, error);
      return false;
    }
  }

  /**
   * 批量申请权限
   * @param permissions 权限列表
   * @param context 应用上下文
   * @param requestCode 请求码
   * @returns 申请结果
   */
  static async requestPermissions(
    permissions: string[],
    context: common.UIAbilityContext,
    requestCode: number = 1
  ): Promise<PermissionCheckResult> {
    try {
      console.log(`[PermissionManager] 批量申请权限: ${permissions.join(', ')}`);

      const atManager = abilityAccessCtrl.createAtManager();

      return new Promise((resolve) => {
        // 使用显式接口避免权限参数类型问题
        const atManagerAny: AbilityAccessCtrlAny = atManager as AbilityAccessCtrlAny;
        const permissionsAny: Permissions[] = permissions as Permissions[];
        atManagerAny.requestPermissionsFromUser(context, permissionsAny, (err: BusinessError, data: PermissionRequestResultAny) => {
          if (err) {
            console.error(`[PermissionManager] 批量申请权限失败`, err);
            resolve({ granted: [], denied: permissions });
            return;
          }

          const granted: string[] = [];
          const denied: string[] = [];

          data.grantStatus.forEach((status: abilityAccessCtrl.GrantStatus, index: number) => {
            const permission = data.permissions[index];
            if (status === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
              granted.push(permission);
            } else {
              denied.push(permission);
            }
          });

          console.log(`[PermissionManager] 批量申请结果 - 成功: ${granted.length}, 失败: ${denied.length}`);
          resolve({ granted, denied });
        });
      });
    } catch (error) {
      console.error(`[PermissionManager] 批量申请权限异常`, error);
      return { granted: [], denied: permissions };
    }
  }

  /**
   * 检查并申请必要权限
   * @param context 应用上下文
   * @returns 是否拥有所有必要权限
   */
  static async ensureRequiredPermissions(context: common.UIAbilityContext): Promise<boolean> {
    try {
      console.log(`[PermissionManager] 检查必要权限`);

      // 1. 检查当前权限状态
      const checkResult = await PermissionManager.checkPermissions([...PermissionManager.REQUIRED_PERMISSIONS], context);

      if (checkResult.denied.length === 0) {
        console.log(`[PermissionManager] 所有必要权限已授权`);
        return true;
      }

      // 2. 申请缺失的权限
      console.log(`[PermissionManager] 需要申请权限: ${checkResult.denied.join(', ')}`);
      const requestResult = await PermissionManager.requestPermissions(checkResult.denied, context);

      // 3. 检查申请结果
      if (requestResult.denied.length === 0) {
        console.log(`[PermissionManager] 所有必要权限申请成功`);
        return true;
      }

      // 4. 显示被拒绝的权限信息
      PermissionManager.logDeniedPermissions(requestResult.denied);
      return false;

    } catch (error) {
      console.error(`[PermissionManager] 确保权限失败`, error);
      return false;
    }
  }

  /**
   * 检查文件相关权限
   * @param context 应用上下文
   * @returns 文件权限状态
   */
  static async checkFilePermissions(context: common.UIAbilityContext): Promise<FilePermissionStatus> {
    const filePermissions = [
      'ohos.permission.READ_IMAGEVIDEO',
      'ohos.permission.WRITE_IMAGEVIDEO'
    ];

    const checkResult = await PermissionManager.checkPermissions(filePermissions, context);
    const canRead = checkResult.granted.includes('ohos.permission.READ_IMAGEVIDEO');
    const canWrite = checkResult.granted.includes('ohos.permission.WRITE_IMAGEVIDEO');

    return {
      canRead,
      canWrite,
      missingPermissions: checkResult.denied
    };
  }

  /**
   * 申请文件权限
   * @param context 应用上下文
   * @returns 是否成功
   */
  static async requestFilePermissions(context: common.UIAbilityContext): Promise<boolean> {
    const filePermissions = [
      'ohos.permission.READ_IMAGEVIDEO',
      'ohos.permission.WRITE_IMAGEVIDEO'
    ];

    const requestResult = await PermissionManager.requestPermissions(filePermissions, context);
    return requestResult.denied.length === 0;
  }

  /**
   * 检查网络权限
   * @param context 应用上下文
   * @returns 网络权限状态
   */
  static async checkNetworkPermissions(context: common.UIAbilityContext): Promise<NetworkPermissionStatus> {
    const networkPermissions = [
      'ohos.permission.INTERNET',
      'ohos.permission.GET_NETWORK_INFO'
    ];

    const checkResult = await PermissionManager.checkPermissions(networkPermissions, context);
    const hasInternet = checkResult.granted.includes('ohos.permission.INTERNET');
    const canGetNetworkInfo = checkResult.granted.includes('ohos.permission.GET_NETWORK_INFO');

    return {
      hasInternet,
      canGetNetworkInfo,
      missingPermissions: checkResult.denied
    };
  }

  /**
   * 检查相机权限
   * @param context 应用上下文
   * @returns 是否有相机权限
   */
  static async checkCameraPermission(context: common.UIAbilityContext): Promise<boolean> {
    return await PermissionManager.checkPermission('ohos.permission.CAMERA', context);
  }

  /**
   * 申请相机权限
   * @param context 应用上下文
   * @returns 是否成功
   */
  static async requestCameraPermission(context: common.UIAbilityContext): Promise<boolean> {
    return await PermissionManager.requestPermission('ohos.permission.CAMERA', context);
  }

  /**
   * 获取权限描述
   * @param permission 权限名称
   * @returns 权限描述
   */
  static getPermissionDescription(permission: string): string {
    return PermissionManager.PERMISSION_DESCRIPTIONS.get(permission) || permission;
  }

  /**
   * 记录被拒绝的权限
   * @param deniedPermissions 被拒绝的权限列表
   */
  private static logDeniedPermissions(deniedPermissions: string[]): void {
    if (deniedPermissions.length === 0) return;

    console.warn(`[PermissionManager] 以下权限被拒绝:`);
    deniedPermissions.forEach(permission => {
      const description = PermissionManager.getPermissionDescription(permission);
      console.warn(`[PermissionManager] - ${permission} (${description})`);
    });

    console.warn(`[PermissionManager] 建议用户在系统设置中手动授予这些权限`);
  }

  /**
   * 生成权限状态报告
   * @param context 应用上下文
   * @returns 权限状态报告
   */
  static async generatePermissionReport(context: common.UIAbilityContext): Promise<PermissionReport> {
    const allRequiredPermissions = [...PermissionManager.REQUIRED_PERMISSIONS];
    const allOptionalPermissions = [...PermissionManager.OPTIONAL_PERMISSIONS];

    // 检查必要权限
    const requiredCheckResult = await PermissionManager.checkPermissions(allRequiredPermissions, context);
    const requiredPermissions: PermissionInfo[] = [];
    for (let i = 0; i < allRequiredPermissions.length; i++) {
      const permission = allRequiredPermissions[i];
      const permInfo: PermissionInfo = {
        name: permission,
        description: PermissionManager.getPermissionDescription(permission),
        granted: requiredCheckResult.granted.includes(permission)
      };
      requiredPermissions.push(permInfo);
    }

    // 检查可选权限
    const optionalCheckResult = await PermissionManager.checkPermissions(allOptionalPermissions, context);
    const optionalPermissions: PermissionInfo[] = [];
    for (let i = 0; i < allOptionalPermissions.length; i++) {
      const permission = allOptionalPermissions[i];
      const permInfo: PermissionInfo = {
        name: permission,
        description: PermissionManager.getPermissionDescription(permission),
        granted: optionalCheckResult.granted.includes(permission)
      };
      optionalPermissions.push(permInfo);
    }

    // 生成摘要
    const summary: PermissionReportSummary = {
      totalRequired: allRequiredPermissions.length,
      grantedRequired: requiredCheckResult.granted.length,
      totalOptional: allOptionalPermissions.length,
      grantedOptional: optionalCheckResult.granted.length
    };

    console.log(`[PermissionManager] 权限报告 - 必要权限: ${summary.grantedRequired}/${summary.totalRequired}, 可选权限: ${summary.grantedOptional}/${summary.totalOptional}`);

    return {
      requiredPermissions,
      optionalPermissions,
      summary
    };
  }

  /**
   * 检查应用是否在系统设置中被永久拒绝了权限
   * @param permission 权限名称
   * @param context 应用上下文
   * @returns 是否被永久拒绝
   */
  static async isPermissionPermanentlyDenied(permission: string, context: common.UIAbilityContext): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const bundleInfo = context.applicationInfo;
      const tokenID = bundleInfo.accessTokenId;

      // 使用显式接口避免权限类型问题
      const atManagerAny: AbilityAccessCtrlAny = atManager as AbilityAccessCtrlAny;
      const permissionAny: Permissions = permission;
      const grantStatus = await atManagerAny.checkAccessToken(tokenID, permissionAny);

      // 如果权限未授予，检查是否可以申请
      if (grantStatus !== abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        // 尝试申请权限，如果用户选择了"不再询问"，则会被永久拒绝
        // 这里简化处理，实际可能需要更复杂的逻辑
        return false;
      }

      return false;
    } catch (error) {
      console.error(`[PermissionManager] 检查权限永久拒绝状态失败: ${permission}`, error);
      return false;
    }
  }

  /**
   * 获取权限申请建议
   * @param deniedPermissions 被拒绝的权限列表
   * @returns 申请建议
   */
  static getPermissionSuggestions(deniedPermissions: string[]): string[] {
    const suggestions: string[] = [];

    if (deniedPermissions.includes('ohos.permission.READ_IMAGEVIDEO')) {
      suggestions.push('需要读取图片权限才能从相册选择图片');
    }

    if (deniedPermissions.includes('ohos.permission.WRITE_IMAGEVIDEO')) {
      suggestions.push('需要写入图片权限才能保存识别结果');
    }

    if (deniedPermissions.includes('ohos.permission.CAMERA')) {
      suggestions.push('需要相机权限才能拍照识别物品');
    }

    if (deniedPermissions.includes('ohos.permission.INTERNET')) {
      suggestions.push('需要网络权限才能连接AI识别服务');
    }

    if (suggestions.length === 0) {
      suggestions.push('请在系统设置中授予必要权限');
    }

    return suggestions;
  }
}