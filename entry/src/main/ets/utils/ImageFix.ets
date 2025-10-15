/**
 * Image组件修复工具
 * 用于修复被错误迁移的Image组件调用
 */

// 图标资源映射
const ICON_RESOURCE_MAP = {
  'this.capturedImage': '$r(\'app.media.ic_placeholder\')',
  'ModernIconConstants.ICON_ADD': '$r(\'app.media.ic_add\')',
  'icon': '$r(\'app.media.ic_default\')'
};

// 获取正确的资源引用
export function getIconResource(iconKey: string): string {
  return ICON_RESOURCE_MAP[iconKey as keyof typeof ICON_RESOURCE_MAP] || '$r(\'app.media.ic_default\')';
}

// 修复Image组件的资源引用
export function fixImageResource(iconName: string): string {
  // 如果是字符串类型的图标名，尝试转换为资源引用
  if (typeof iconName === 'string' && iconName.startsWith('ModernIconConstants.')) {
    return getIconResource(iconName);
  }
  return iconName;
}