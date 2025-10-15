import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "./CompatibleIcon";
/**
 * UI设计系统规范
 * 统一管理设计原则、组件规范和使用指南
 */

export class UIDesignSystem {

  // 设计原则
  static readonly DESIGN_PRINCIPLES = {
    CONSISTENCY: '一致性 - 保持视觉和交互的一致性',
    CLARITY: '清晰性 - 界面简洁明了，易于理解',
    ACCESSIBILITY: '无障碍 - 确保所有用户都能使用',
    EFFICIENCY: '高效性 - 操作流畅，减少用户负担',
    BEAUTY: '美观性 - 视觉效果优雅舒适'
  };

  // 组件使用规范
  static readonly COMPONENT_GUIDELINES = {
    // 卡片组件规范
    CARD: {
      DEFAULT_PADDING: '12px',
      BORDER_RADIUS: '8px',
      BACKGROUND_COLOR: '#FFFFFF',
      BORDER_COLOR: '#E5E7EB',
      SHADOW: '轻微阴影',
      USAGE: '用于承载信息模块，提供视觉分组'
    },

    // 按钮组件规范
    BUTTON: {
      MIN_HEIGHT: '48px',
      BORDER_RADIUS: '24px',
      PADDING_HORIZONTAL: '16px',
      FONT_SIZE: '14px',
      PRIMARY_COLOR: '#3B82F6',
      USAGE: '主要操作使用实心按钮，次要操作使用轮廓按钮'
    },

    // 文本组件规范
    TYPOGRAPHY: {
      TITLE_SIZE: '20px',
      SUBTITLE_SIZE: '16px',
      BODY_SIZE: '14px',
      CAPTION_SIZE: '12px',
      SMALL_SIZE: '10px',
      LINE_HEIGHT: '1.5',
      USAGE: '遵循视觉层次，重要信息使用更大的字号和更粗的字重'
    },

    // 图标组件规范
    ICON: {
      SIZE_SMALL: '16px',
      SIZE_MEDIUM: '24px',
      SIZE_LARGE: '32px',
      SIZE_XLARGE: '48px',
      COLOR_PRIMARY: '#3B82F6',
      COLOR_SECONDARY: '#6B7280',
      COLOR_SUCCESS: '#10B981',
      COLOR_WARNING: '#F59E0B',
      COLOR_DANGER: '#EF4444',
      COLOR_INFO: '#06B6D4',
      USAGE: '图标风格统一，尺寸标准化，避免过度使用'
    },

    // 间距规范
    SPACING: {
      XS: '4px',
      SM: '8px',
      MD: '12px',
      LG: '16px',
      XL: '20px',
      XXL: '24px',
      XXXL: '32px',
      USAGE: '使用8点网格系统，保持一致的间距'
    }
  };

  // 颜色使用规范
  static readonly COLOR_GUIDELINES = {
    PRIMARY: {
      MAIN: '#3B82F6',
      LIGHT: '#60A5FA',
      DARK: '#2563EB',
      USAGE: '主要品牌色，用于主要操作和重要信息'
    },

    SEMANTIC: {
      SUCCESS: '#10B981',
      WARNING: '#F59E0B',
      DANGER: '#EF4444',
      INFO: '#06B6D4',
      USAGE: '语义化颜色，用于状态反馈和提示'
    },

    NEUTRAL: {
      GRAY_50: '#F9FAFB',
      GRAY_100: '#F3F4F6',
      GRAY_200: '#E5E7EB',
      GRAY_300: '#D1D5DB',
      GRAY_400: '#9CA3AF',
      GRAY_500: '#6B7280',
      GRAY_600: '#4B5563',
      GRAY_700: '#374151',
      GRAY_800: '#1F2937',
      GRAY_900: '#111827',
      USAGE: '中性色用于文本、边框和背景'
    },

    COLOR_RULES: {
      // 对比度要求
      CONTRAST_RATIO: '至少4.5:1',
      // 颜色限制
      MAX_COLORS_PER_SCREEN: '不超过6种主要颜色',
      // 避免的颜色组合
      AVOID_COMBINATIONS: [
        '红绿搭配（色盲用户不友好）',
        '相近色对比度过低',
        '纯色背景上使用高饱和度文字'
      ]
    }
  };

  // 布局规范
  static readonly LAYOUT_GUIDELINES = {
    GRID_SYSTEM: {
      COLUMNS: 4,
      GUTTER: '16px',
      MARGIN: '16px',
      USAGE: '使用4列网格系统，确保布局一致性'
    },

    RESPONSIVE: {
      BREAKPOINTS: {
        MOBILE: '360px',
        TABLET: '768px',
        DESKTOP: '1024px'
      },
      USAGE: '采用移动优先设计，确保跨设备兼容性'
    },

    WHITESPACE: {
      PRINCIPLE: '留白是设计的重要元素',
      MINIMUM_SPACING: '8px',
      MAXIMUM_DENSITY: '避免信息过度密集'
    }
  };

  // 交互规范
  static readonly INTERACTION_GUIDELINES = {
    TOUCH_TARGETS: {
      MIN_SIZE: '44px × 44px',
      RECOMMENDED_SIZE: '48px × 48px',
      USAGE: '确保触摸目标足够大，易于点击'
    },

    FEEDBACK: {
      VISUAL: '提供视觉反馈',
      HAPTIC: '提供触觉反馈',
      AUDITORY: '谨慎使用声音反馈',
      USAGE: '所有交互都应有明确的反馈'
    },

    ANIMATION: {
      DURATION: '150-300ms',
      EASING: '使用缓动函数',
      USAGE: '动画应自然流畅，不干扰用户操作'
    }
  };

  // 无障碍设计规范
  static readonly ACCESSIBILITY_GUIDELINES = {
    VISUAL: {
      COLOR_BLIND_FRIENDLY: '不仅依赖颜色传达信息',
      HIGH_CONTRAST: '提供足够的对比度',
      FONT_SIZE: '支持可调整字体大小',
      USAGE: '确保视觉信息对所有用户都可用'
    },

    MOTOR: {
      LARGE_TOUCH_TARGETS: '提供足够大的触摸目标',
      GESTURE_SUPPORT: '支持手势操作',
      USAGE: '考虑行动不便用户的需求'
    },

    COGNITIVE: {
      SIMPLE_LANGUAGE: '使用简单明了的语言',
      CONSISTENT_LAYOUT: '保持布局一致性',
      ERROR_PREVENTION: '防止用户犯错',
      USAGE: '降低认知负荷，提高可用性'
    }
  };

  // 组件使用检查清单
  static readonly COMPONENT_CHECKLIST = {
    BEFORE_USING: [
      '是否确实需要这个组件？',
      '是否有现有组件可以复用？',
      '是否符合设计原则？'
    ],
    DURING_DESIGN: [
      '是否使用了统一的颜色和间距？',
      '是否考虑了不同的屏幕尺寸？',
      '是否提供了足够的反馈？'
    ],
    AFTER_IMPLEMENTATION: [
      '是否进行了跨设备测试？',
      '是否检查了无障碍性？',
      '是否与现有设计保持一致？'
    ]
  };

  // 颜色使用检查清单
  static readonly COLOR_CHECKLIST = {
    CONTRAST: [
      '文字与背景对比度是否足够？',
      '色盲用户能否区分状态？',
      '是否在不同光照条件下测试？'
    ],
    HARMONY: [
      '颜色组合是否和谐？',
      '是否使用了过多的颜色？',
      '是否符合品牌规范？'
    ],
    ACCESSIBILITY: [
      '是否仅通过颜色传达信息？',
      '是否有高对比度模式？',
      '是否支持用户自定义主题？'
    ]
  };

  // 图标使用检查清单
  static readonly ICON_CHECKLIST = {
    CLARITY: [
      '图标含义是否明确？',
      '是否与文化背景相关？',
      '是否有文字说明？'
    ],
    CONSISTENCY: [
      '图标风格是否统一？',
      '尺寸是否标准化？',
      '使用场景是否一致？'
    ],
    ACCESSIBILITY: [
      '是否为图标提供了替代文本？',
      '是否考虑了视觉障碍用户？',
      '是否支持屏幕阅读器？'
    ],
    PERFORMANCE: [
      '图标资源是否优化？',
      '是否使用了矢量图标？',
      '是否避免了过度动画？'
    ],
    SEMANTIC: [
      '图标是否语义化？',
      '状态图标是否准确传达含义？',
      '分类图标是否易于理解？'
    ]
  };

  // 图标系统规范
  static readonly ICON_SYSTEM = {
    // 图标分类
    CATEGORIES: {
      NAVIGATION: '导航图标',
      FUNCTION: '功能图标',
      STATUS: '状态图标',
      CATEGORY: '分类图标',
      ACTION: '操作图标',
      FEEDBACK: '反馈图标'
    },

    // 图标尺寸规范
    SIZES: {
      SMALL: { value: 16, usage: '用于表单、按钮内小图标' },
      MEDIUM: { value: 24, usage: '用于导航栏、列表项图标' },
      LARGE: { value: 32, usage: '用于快速操作、卡片图标' },
      XLARGE: { value: 48, usage: '用于主要操作、装饰性图标' }
    },

    // 图标颜色规范
    COLORS: {
      PRIMARY: { value: '#3B82F6', usage: '主要操作、重要信息' },
      SECONDARY: { value: '#6B7280', usage: '次要信息、装饰性图标' },
      SUCCESS: { value: '#10B981', usage: '成功状态、完成状态' },
      WARNING: { value: '#F59E0B', usage: '警告状态、注意提醒' },
      DANGER: { value: '#EF4444', usage: '错误状态、危险操作' },
      INFO: { value: '#06B6D4', usage: '信息提示、中性状态' }
    },

    // 图标使用原则
    PRINCIPLES: {
      CONSISTENCY: '保持图标风格一致，避免混合不同风格',
      CLARITY: '图标含义明确，易于理解',
      SCALABILITY: '图标在不同尺寸下都能清晰显示',
      ACCESSIBILITY: '为图标提供替代文本，支持屏幕阅读器',
      PERFORMANCE: '优化图标资源，提高加载性能'
    },

    // 图标命名规范
    NAMING: {
      PREFIX: {
        NAV: 'nav_', // 导航图标
        IC: 'ic_', // 功能图标
        STATUS: 'status_', // 状态图标
        CATEGORY: 'category_', // 分类图标
        USER: 'user_', // 用户相关
        STATS: 'stats_' // 统计相关
      },
      FORMAT: 'prefix_description_variant',
      EXAMPLES: [
        'ic_home', 'ic_search', 'ic_add',
        'status_success', 'category_food',
        'user_profile', 'stats_chart'
      ]
    },

    // 图标组件使用规范
    COMPONENTS: {
      ICON: {
        USAGE: '基础图标组件，用于显示单个图标',
        PROPS: 'icon, size, color, clickable, onClick',
        EXAMPLE: 'Icon({ icon: ModernIconConstants.ICON_ADD })'
      },
      STATUS_ICON: {
        USAGE: '状态图标组件，根据状态类型自动选择图标',
        PROPS: 'status, size, showText, text',
        EXAMPLE: 'StatusIcon({ status: "success", showText: true })'
      },
      CATEGORY_ICON: {
        USAGE: '分类图标组件，根据分类名称自动选择图标',
        PROPS: 'category, size, showLabel, labelPosition',
        EXAMPLE: 'CategoryIcon({ category: "食品", showLabel: true })'
      },
      ICON_BUTTON: {
        USAGE: '图标按钮组件，结合图标和按钮功能',
        PROPS: 'icon, size, color, backgroundColor',
        EXAMPLE: 'IconButton({ icon: ModernIconConstants.ICON_ADD })'
      }
    }
  };

  // 常见设计错误
  static readonly COMMON_MISTAKES = {
    COLOR: [
      '使用过多相似的颜色',
      '颜色对比度不足',
      '仅依赖颜色传达信息',
      '使用过于鲜艳的颜色',
      '忽略品牌色彩规范'
    ],
    SPACING: [
      '间距不一致',
      '留白过多或过少',
      '信息过于密集',
      '对齐不规范',
      '忽略呼吸空间'
    ],
    TYPOGRAPHY: [
      '字体层级混乱',
      '行高不合适',
      '文字过长或过短',
      '使用过多字体样式',
      '忽略可读性'
    ],
    ICONS: [
      '图标含义不明确',
      '风格不统一',
      '尺寸不一致',
      '过度使用图标',
      '图标与文字不匹配'
    ]
  };

  // 最佳实践建议
  static readonly BEST_PRACTICES = {
    CONSISTENCY: [
      '使用设计系统和组件库',
      '建立颜色和字体规范',
      '保持交互模式一致',
      '定期进行设计审查'
    ],
    ACCESSIBILITY: [
      '从一开始就考虑无障碍设计',
      '使用语义化颜色和图标',
      '提供多种反馈方式',
      '进行用户测试'
    ],
    PERFORMANCE: [
      '优化图片和资源',
      '减少不必要的装饰',
      '使用原生组件',
      '测试在低端设备上的表现'
    ],
    MAINTAINABILITY: [
      '创建设计文档',
      '建立组件库',
      '使用设计令牌',
      '定期更新设计规范'
    ]
  };
}