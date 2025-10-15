/**
 * 图标系统使用指南
 *
 * 本文件提供了 tunba 应用图标系统的完整使用说明和最佳实践
 */

import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "./CompatibleIcon";
import { Icon, StatusIcon, CategoryIcon, IconButton, IconHelper } from '../components/IconComponents';

export class IconSystemGuide {

  // ========== 图标系统概述 ==========
  static readonly OVERVIEW = {
    PURPOSE: '提供统一、一致、易用的图标系统，增强用户体验和界面美观性',
    COMPONENTS: [
      'Icon - 基础图标组件',
      'StatusIcon - 状态图标组件',
      'CategoryIcon - 分类图标组件',
      'IconButton - 图标按钮组件',
      'IconHelper - 图标工具类'
    ],
    BENEFITS: [
      '统一的视觉风格',
      '简化的使用方式',
      '自动化的图标选择',
      '良好的无障碍支持',
      '易于维护和扩展'
    ]
  };

  // ========== 组件使用指南 ==========
  static readonly COMPONENT_GUIDES = {
    // 基础图标组件
    ICON: {
      DESCRIPTION: '用于显示单个图标的基础组件',
      USAGE: `Icon({
  icon: ModernIconConstants.ICON_ADD,
  size: 20,
  color: StyleConstants.PRIMARY_COLOR,
  clickable: true,
  onClick: () => {
    // 点击处理逻辑
  }
})`,
      PROPS: [
        'icon: string - 图标资源路径',
        'size: number | string - 图标尺寸',
        'color: string - 图标颜色',
        'clickable: boolean - 是否可点击',
        'onClick: () => void - 点击回调',
        'accessibilityLabel: string - 无障碍标签'
      ],
      BEST_PRACTICES: [
        '使用 IconConstants 中定义的常量',
        '为可点击图标提供无障碍标签',
        '根据使用场景选择合适的尺寸',
        '保持图标颜色的一致性'
      ]
    },

    // 状态图标组件
    STATUS_ICON: {
      DESCRIPTION: '根据状态类型自动选择合适图标的组件',
      USAGE: `StatusIcon({
  status: 'success',
  size: 20,
  showText: true,
  text: '操作成功'
})`,
      PROPS: [
        'status: string - 状态类型',
        'size: number | string - 图标尺寸',
        'showText: boolean - 是否显示文本',
        'text: string - 自定义文本'
      ],
      STATUS_TYPES: [
        'success - 成功状态',
        'warning - 警告状态',
        'error - 错误状态',
        'info - 信息状态',
        'loading - 加载状态',
        'empty - 空状态'
      ],
      BEST_PRACTICES: [
        '使用预定义的状态类型',
        '为重要状态提供文本说明',
        '根据场景选择是否显示文本',
        '保持状态颜色的一致性'
      ]
    },

    // 分类图标组件
    CATEGORY_ICON: {
      DESCRIPTION: '根据分类名称自动选择合适图标的组件',
      USAGE: `CategoryIcon({
  category: '食品',
  size: 20,
  showLabel: true,
  labelPosition: 'bottom'
})`,
      PROPS: [
        'category: string - 分类名称',
        'size: number | string - 图标尺寸',
        'showLabel: boolean - 是否显示标签',
        'labelPosition: string - 标签位置'
      ],
      SUPPORTED_CATEGORIES: [
        '食品, 水果, 蔬菜, 肉类, 饮料, 零食',
        '日用品, 清洁用品, 纸制品, 卫浴用品',
        '药品, 药片, 药膏, 维生素',
        '化妆品, 护肤品, 彩妆, 香水',
        '电子产品, 服装, 书籍, 工具, 其他'
      ],
      BEST_PRACTICES: [
        '使用标准化的分类名称',
        '为重要分类提供标签显示',
        '根据布局选择合适的标签位置',
        '保持分类图标的一致性'
      ]
    },

    // 图标按钮组件
    ICON_BUTTON: {
      DESCRIPTION: '结合图标和按钮功能的组件',
      USAGE: `IconButton({
  icon: ModernIconConstants.ICON_ADD,
  size: 20,
  color: StyleConstants.TEXT_WHITE,
  backgroundColor: StyleConstants.PRIMARY_COLOR,
  onClick: () => {
    // 点击处理逻辑
  }
})`,
      PROPS: [
        'icon: string - 图标资源路径',
        'size: number | string - 图标尺寸',
        'color: string - 图标颜色',
        'backgroundColor: string - 背景颜色',
        'onClick: () => void - 点击回调'
      ],
      BEST_PRACTICES: [
        '为重要操作使用图标按钮',
        '确保点击区域足够大',
        '提供视觉反馈',
        '保持按钮样式的一致性'
      ]
    }
  };

  // ========== 工具类使用指南 ==========
  static readonly HELPER_GUIDES = {
    // 快速操作图标
    QUICK_ACTION_ICON: {
      DESCRIPTION: '创建快速操作图标按钮',
      USAGE: `IconHelper.createQuickActionIcon(
  IconConstants.EMOJI_CAMERA,
  '拍照添加',
  StyleConstants.SUCCESS_COLOR,
  () => {
    // 点击处理逻辑
  }
)`,
      SCENARIOS: [
        '首页快速操作',
        '常用功能入口',
        '快捷操作面板'
      ]
    },

    // 状态标签
    STATUS_TAG: {
      DESCRIPTION: '创建状态标签',
      USAGE: `IconHelper.createStatusTag(
  'success',
  '已完成',
  'small'
)`,
      SCENARIOS: [
        '物品状态显示',
        '操作结果反馈',
        '数据状态标识'
      ]
    },

    // 返回按钮
    BACK_BUTTON: {
      DESCRIPTION: '创建导航返回按钮',
      USAGE: `IconHelper.createBackButton(() => {
  router.back();
})`,
      SCENARIOS: [
        '页面顶部导航',
        '弹窗关闭按钮',
        '返回上一级'
      ]
    },

    // 操作按钮
    ACTION_BUTTON: {
      DESCRIPTION: '创建带图标的操作按钮',
      USAGE: `IconHelper.createActionButton(
  ModernIconConstants.ICON_EDIT,
  '编辑',
  () => {
    // 编辑操作
  },
  'primary'
)`,
      SCENARIOS: [
        '列表项操作',
        '表单操作',
        '功能按钮'
      ]
    }
  };

  // ========== 图标选择指南 ==========
  static readonly SELECTION_GUIDES = {
    // 按功能选择
    BY_FUNCTION: {
      NAVIGATION: [
        'ICON_BACK - 返回',
        'ICON_HOME - 首页',
        'ICON_MENU - 菜单',
        'ICON_MORE - 更多'
      ],
      CRUD: [
        'ICON_ADD - 添加',
        'ICON_EDIT - 编辑',
        'ICON_DELETE - 删除',
        'ICON_SAVE - 保存'
      ],
      SEARCH: [
        'ICON_SEARCH - 搜索',
        'ICON_FILTER - 筛选',
        'ICON_SORT - 排序',
        'ICON_CLEAR - 清除'
      ],
      DATA: [
        'ICON_REFRESH - 刷新',
        'ICON_SYNC - 同步',
        'ICON_EXPORT - 导出',
        'ICON_DOWNLOAD - 下载'
      ]
    },

    // 按状态选择
    BY_STATUS: {
      SUCCESS: [
        'STATUS_SUCCESS - 成功',
        'STATUS_CHECK_CIRCLE - 完成确认',
        'STATUS_DONE - 已完成'
      ],
      WARNING: [
        'STATUS_WARNING - 警告',
        'STATUS_ALERT - 提醒',
        'STATUS_EXPIRING - 即将过期'
      ],
      ERROR: [
        'STATUS_ERROR - 错误',
        'STATUS_CANCEL - 取消',
        'STATUS_FAILED - 失败'
      ],
      LOADING: [
        'STATUS_LOADING - 加载中',
        'STATUS_SPINNER - 转圈',
        'STATUS_PROGRESS - 进度'
      ]
    },

    // 按分类选择
    BY_CATEGORY: {
      FOOD: [
        'CATEGORY_FOOD - 食品',
        'CATEGORY_FRUIT - 水果',
        'CATEGORY_VEGETABLE - 蔬菜',
        'CATEGORY_DRINK - 饮料'
      ],
      DAILY: [
        'CATEGORY_DAILY_USE - 日用品',
        'CATEGORY_CLEANING - 清洁用品',
        'CATEGORY_BATH - 卫浴用品'
      ],
      MEDICAL: [
        'CATEGORY_MEDICINE - 药品',
        'CATEGORY_PILLS - 药片',
        'CATEGORY_VITAMIN - 维生素'
      ]
    }
  };

  // ========== 最佳实践 ==========
  static readonly BEST_PRACTICES = {
    // 设计原则
    DESIGN: [
      '保持图标风格的一致性',
      '使用清晰的、易于理解的图标',
      '为图标提供足够的对比度',
      '避免过度使用装饰性图标',
      '考虑不同文化背景的用户'
    ],

    // 使用原则
    USAGE: [
      '优先使用预定义的图标常量',
      '为可点击图标提供适当的反馈',
      '为图标提供替代文本',
      '保持图标尺寸的一致性',
      '根据场景选择合适的图标组件'
    ],

    // 性能优化
    PERFORMANCE: [
      '使用矢量图标而非位图',
      '避免过多的图标动画',
      '合理使用图标缓存',
      '减少图标的重复加载',
      '优化图标资源大小'
    ],

    // 无障碍设计
    ACCESSIBILITY: [
      '为所有图标提供替代文本',
        '确保图标有足够的对比度',
        '为重要图标提供文本说明',
        '支持屏幕阅读器',
        '考虑色盲用户的需求'
    ]
  };

  // ========== 常见问题解答 ==========
  static readonly FAQ = {
    Q1: {
      QUESTION: '如何添加新的图标？',
      ANSWER: `1. 在 IconConstants 中添加新的图标常量
2. 将图标资源添加到 resources/media 目录
3. 在组件中使用新的图标常量
4. 更新相关文档`
    },
    Q2: {
      QUESTION: '如何自定义图标颜色？',
      ANSWER: `所有图标组件都支持 color 属性：
- Icon 组件：直接设置 color 属性
- StatusIcon 组件：自动根据状态选择颜色，可覆盖
- IconButton 组件：同时支持图标颜色和背景颜色`
    },
    Q3: {
      QUESTION: '如何处理图标的点击事件？',
      ANSWER: `可点击图标有两种处理方式：
1. 使用 Icon 组件的 clickable 和 onClick 属性
2. 使用 IconButton 组件，专为点击设计
3. 使用 IconHelper 创建的快捷按钮`
    },
    Q4: {
      QUESTION: '如何确保图标在不同设备上的一致性？',
      ANSWER: `1. 使用相对尺寸（small, medium, large）
2. 避免使用固定像素值
3. 使用响应式布局
4. 在不同设备上测试显示效果`
    }
  };

  // ========== 版本更新记录 ==========
  static readonly CHANGELOG = {
    'v1.0.0': [
      '初始化图标系统',
      '创建基础图标组件',
      '添加状态和分类图标支持',
      '集成到现有页面和组件'
    ],
    'v1.1.0': [
      '添加图标工具类',
      '改进无障碍支持',
      '优化性能表现',
      '完善使用文档'
    ]
  };
}