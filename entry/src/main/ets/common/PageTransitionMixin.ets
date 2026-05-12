/**
 * 页面转场混入
 * 提供符合HarmonyOS UX规范的页面转场动效
 */

export enum PageTransitionType {
  // 层级转场 - 左右平移（用于详情页面、二级页面等）
  HORIZONTAL = 'horizontal',
  // 编辑转场 - 淡入淡出（用于添加、编辑页面）
  FADE = 'fade',
  // 新建转场 - 上下位移（用于手机端新建页面）
  VERTICAL = 'vertical',
  // 默认转场
  DEFAULT = 'default'
}

// 组件转场类型
enum ComponentTransitionType {
  All = 0,
  Insert = 1,
  Delete = 2
}

// 页面转场配置接口
interface PageTransitionConfig {
  duration: number;
  curve: string;
  type: string;
}

// 组件转场配置接口
interface ComponentTransitionConfig {
  duration: number;
  curve: string;
  delay: number;
  type: ComponentTransitionType;
  translate: TranslateOptions;
  opacity: number;
  scale: ScaleOptions;
}

// 平移配置
interface TranslateOptions {
  x: string | number;
  y: string | number;
}

// 缩放配置
interface ScaleOptions {
  x: number;
  y: number;
}

/**
 * 获取页面转场配置
 * 根据HarmonyOS UX规范：
 * - 全屏页面转场至少200ms
 * - 层级转场使用左右平移
 * - 编辑转场使用淡入淡出
 */
export function getPageTransition(type: PageTransitionType = PageTransitionType.HORIZONTAL): PageTransitionConfig {
  return {
    duration: 250, // 250ms符合规范要求（>200ms）
    curve: Curve.FastOutSlowIn.toString(),
    type: type === PageTransitionType.FADE ? 'fade' : 'push'
  };
}

/**
 * 页面进入转场
 */
export function pageTransitionIn(type: PageTransitionType = PageTransitionType.HORIZONTAL): ComponentTransitionConfig {
  const duration = 250;
  const curve = Curve.FastOutSlowIn.toString();

  switch (type) {
    case PageTransitionType.HORIZONTAL:
      // 层级转场 - 从右侧进入
      return {
        duration: duration,
        curve: curve,
        delay: 0,
        type: ComponentTransitionType.All,
        translate: { x: '100%', y: 0 },
        opacity: 0,
        scale: { x: 1, y: 1 }
      };

    case PageTransitionType.FADE:
      // 编辑转场 - 淡入
      return {
        duration: duration,
        curve: curve,
        delay: 0,
        type: ComponentTransitionType.All,
        translate: { x: 0, y: 0 },
        opacity: 0,
        scale: { x: 0.95, y: 0.95 }
      };

    case PageTransitionType.VERTICAL:
      // 新建转场 - 从下方进入
      return {
        duration: duration,
        curve: curve,
        delay: 0,
        type: ComponentTransitionType.All,
        translate: { x: 0, y: '100%' },
        opacity: 0,
        scale: { x: 1, y: 1 }
      };

    default:
      return {
        duration: duration,
        curve: curve,
        delay: 0,
        type: ComponentTransitionType.All,
        translate: { x: 0, y: 0 },
        opacity: 0,
        scale: { x: 1, y: 1 }
      };
  }
}

/**
 * 页面退出转场
 */
export function pageTransitionOut(type: PageTransitionType = PageTransitionType.HORIZONTAL): ComponentTransitionConfig {
  const duration = 250;
  const curve = Curve.FastOutSlowIn.toString();

  switch (type) {
    case PageTransitionType.HORIZONTAL:
      // 层级转场 - 向左侧退出
      return {
        duration: duration,
        curve: curve,
        delay: 0,
        type: ComponentTransitionType.All,
        translate: { x: '-30%', y: 0 },
        opacity: 1,
        scale: { x: 1, y: 1 }
      };

    case PageTransitionType.FADE:
      // 编辑转场 - 淡出
      return {
        duration: duration,
        curve: curve,
        delay: 0,
        type: ComponentTransitionType.All,
        translate: { x: 0, y: 0 },
        opacity: 1,
        scale: { x: 1, y: 1 }
      };

    case PageTransitionType.VERTICAL:
      // 新建转场 - 向下方退出
      return {
        duration: duration,
        curve: curve,
        delay: 0,
        type: ComponentTransitionType.All,
        translate: { x: 0, y: '30%' },
        opacity: 1,
        scale: { x: 1, y: 1 }
      };

    default:
      return {
        duration: duration,
        curve: curve,
        delay: 0,
        type: ComponentTransitionType.All,
        translate: { x: 0, y: 0 },
        opacity: 1,
        scale: { x: 1, y: 1 }
      };
  }
}
