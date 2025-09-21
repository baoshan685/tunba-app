/**
 * 应用统一样式常量配置
 * 根据产品需求文档定义的设计规范
 */

// 阴影样式接口
interface ShadowStyle {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
}

export class StyleConstants {
  // 主色调配置
  static readonly PRIMARY_COLOR = '#3B82F6';  // 蓝色系主色
  static readonly PRIMARY_LIGHT = '#60A5FA';
  static readonly PRIMARY_DARK = '#2563EB';

  // 辅助色配置
  static readonly WARNING_COLOR = '#F59E0B';   // 橙色警告
  static readonly DANGER_COLOR = '#EF4444';    // 红色过期
  static readonly SUCCESS_COLOR = '#10B981';   // 绿色正常
  static readonly INFO_COLOR = '#06B6D4';      // 青色信息

  // 中性色配置
  static readonly WHITE = '#FFFFFF';
  static readonly BLACK = '#000000';
  static readonly GRAY_50 = '#F9FAFB';
  static readonly GRAY_100 = '#F3F4F6';
  static readonly GRAY_200 = '#E5E7EB';
  static readonly GRAY_300 = '#D1D5DB';
  static readonly GRAY_400 = '#9CA3AF';
  static readonly GRAY_500 = '#6B7280';
  static readonly GRAY_600 = '#4B5563';
  static readonly GRAY_700 = '#374151';
  static readonly GRAY_800 = '#1F2937';
  static readonly GRAY_900 = '#111827';

  // 背景色配置
  static readonly BACKGROUND_PRIMARY = '#FFFFFF';
  static readonly BACKGROUND_SECONDARY = '#F9FAFB';
  static readonly BACKGROUND_CARD = '#FFFFFF';
  static readonly BACKGROUND_INPUT = '#F3F4F6';

  // 文字颜色配置
  static readonly TEXT_PRIMARY = '#111827';
  static readonly TEXT_SECONDARY = '#6B7280';
  static readonly TEXT_PLACEHOLDER = '#9CA3AF';
  static readonly TEXT_WHITE = '#FFFFFF';

  // 字体大小配置
  static readonly FONT_SIZE_LARGE = 20;     // 大标题
  static readonly FONT_SIZE_TITLE = 18;     // 标题
  static readonly FONT_SIZE_SUBTITLE = 16;  // 副标题
  static readonly FONT_SIZE_BODY = 14;      // 正文
  static readonly FONT_SIZE_CAPTION = 12;   // 辅助信息
  static readonly FONT_SIZE_SMALL = 10;     // 小字

  // 间距配置
  static readonly SPACING_XS = 4;
  static readonly SPACING_SM = 8;
  static readonly SPACING_MD = 12;
  static readonly SPACING_LG = 16;
  static readonly SPACING_XL = 20;
  static readonly SPACING_XXL = 24;
  static readonly SPACING_XXXL = 32;

  // 圆角配置
  static readonly BORDER_RADIUS_SM = 4;
  static readonly BORDER_RADIUS_MD = 8;
  static readonly BORDER_RADIUS_LG = 12;
  static readonly BORDER_RADIUS_XL = 16;
  static readonly BORDER_RADIUS_FULL = 9999;

  // 阴影配置
  static readonly SHADOW_SM: ShadowStyle = {
    radius: 2,
    color: '#00000010',
    offsetX: 0,
    offsetY: 1
  };

  static readonly SHADOW_MD: ShadowStyle = {
    radius: 4,
    color: '#00000015',
    offsetX: 0,
    offsetY: 2
  };

  static readonly SHADOW_LG: ShadowStyle = {
    radius: 8,
    color: '#00000020',
    offsetX: 0,
    offsetY: 4
  };

  // 按钮样式配置
  static readonly BUTTON_HEIGHT_SM = 32;
  static readonly BUTTON_HEIGHT_MD = 40;
  static readonly BUTTON_HEIGHT_LG = 48;

  // 最小触摸区域
  static readonly MIN_TOUCH_SIZE = 44;

  // 状态颜色映射
  static getStatusColor(status: string): string {
    switch (status) {
      case 'normal':
      case 'sufficient':
        return StyleConstants.SUCCESS_COLOR;
      case 'warning':
      case 'low':
        return StyleConstants.WARNING_COLOR;
      case 'expired':
      case 'danger':
        return StyleConstants.DANGER_COLOR;
      default:
        return StyleConstants.GRAY_500;
    }
  }

  // 分类颜色映射
  static getCategoryColor(category: string): string {
    const colorMap: Record<string, string> = {
      '食品': '#F59E0B',
      '日用品': '#3B82F6',
      '药品': '#EF4444',
      '电子产品': '#8B5CF6',
      '服装': '#EC4899',
      '书籍': '#10B981',
      '其他': '#6B7280'
    };
    return colorMap[category] || StyleConstants.GRAY_500;
  }
}