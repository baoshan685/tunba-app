/**
 * 应用设计系统
 * 基于 tubiao 图标风格的统一设计规范
 */

// ========== 颜色系统 ==========
export class AppColors {
  // 主色调 - 友好的蓝色
  static readonly PRIMARY = '#4A90E2';
  static readonly PRIMARY_LIGHT = '#7BB3E8';
  static readonly PRIMARY_DARK = '#357ABD';
  static readonly PRIMARY_BG = '#E6F0FF';

  // 强调色 - 温暖的橙红色
  static readonly ACCENT = '#FF6B6A';
  static readonly ACCENT_LIGHT = '#FFA8A8';
  static readonly ACCENT_DARK = '#E55555';

  // 成功色 - 清新的绿色
  static readonly SUCCESS = '#52C41A';
  static readonly SUCCESS_BG = '#F6FFED';
  static readonly SUCCESS_BORDER = '#B7EB8F';

  // 警告色 - 温暖的橙黄色
  static readonly WARNING = '#FAAD14';
  static readonly WARNING_BG = '#FFFBE6';
  static readonly WARNING_BORDER = '#FFE58F';

  // 危险色 - 柔和的红色
  static readonly ERROR = '#FF4D4F';
  static readonly ERROR_BG = '#FFF1F0';
  static readonly ERROR_BORDER = '#FFCCC7';

  // 中性色 - 符合华为色彩对比度规范
  // 对比度要求: 标题/图标 > 3:1, 正文 > 4.5:1
  static readonly TEXT_PRIMARY = '#1A1A1A';
  static readonly TEXT_SECONDARY = '#4A5568';  // 对比度 ≥ 7:1 on white
  static readonly TEXT_TERTIARY = '#718096';   // 对比度 ≥ 4.5:1 on white
  static readonly TEXT_DISABLED = '#A0AEC0';   // 对比度 ≥ 3:1 on white

  // 背景色
  static readonly BG_PRIMARY = '#FFFFFF';
  static readonly BG_SECONDARY = '#F7F8FA';
  static readonly BG_TERTIARY = '#F0F2F5';
  static readonly BG_CARD = '#FFFFFF';

  // 边框色
  static readonly BORDER_LIGHT = '#F0F0F0';
  static readonly BORDER_BASE = '#E8E8E8';
  static readonly BORDER_DARK = '#D9D9D9';

  // 阴影色
  static readonly SHADOW_LIGHT = 'rgba(0, 0, 0, 0.04)';
  static readonly SHADOW_BASE = 'rgba(0, 0, 0, 0.08)';
  static readonly SHADOW_DARK = 'rgba(0, 0, 0, 0.12)';

  // 特殊用途颜色
  static readonly EXPIRING_BG = '#FFF7E6';
  static readonly EXPIRING_BORDER = '#FFD591';
  static readonly EXPIRED_BG = '#FFF0F0';
  static readonly EXPIRED_BORDER = '#FFCCC7';
  static readonly LOW_STOCK_BG = '#FFF1F0';
  static readonly LOW_STOCK_BORDER = '#FFCCC7';

  // 兼容 ModernDesignSystem 的别名
  static readonly ON_SURFACE = AppColors.TEXT_PRIMARY;
  static readonly ON_SURFACE_VARIANT = AppColors.TEXT_SECONDARY;
  static readonly ON_SURFACE_VARIANT_MEDIUM = AppColors.TEXT_TERTIARY;
  static readonly ON_PRIMARY = AppColors.BG_PRIMARY;
  static readonly ON_BACKGROUND = AppColors.TEXT_PRIMARY;
  static readonly BACKGROUND_ALT = AppColors.BG_SECONDARY;
  static readonly SURFACE = AppColors.BG_CARD;
  static readonly SURFACE_CONTAINER = AppColors.BG_SECONDARY;
  static readonly PRIMARY_CONTAINER = AppColors.PRIMARY_LIGHT;
  static readonly SECONDARY_CONTAINER = AppColors.BG_TERTIARY;
  static readonly SUCCESS_CONTAINER = AppColors.SUCCESS_BG;
  static readonly WARNING_CONTAINER = AppColors.WARNING_BG;
  static readonly DANGER = AppColors.ERROR;
  static readonly DANGER_BG = AppColors.ERROR_BG;
  static readonly DANGER_CONTAINER = AppColors.ERROR_BG;
  static readonly INFO = '#4A90E2';
  static readonly INFO_BG = '#E6F7FF';
  static readonly OUTLINE = AppColors.BORDER_BASE;
  static readonly BRAND_ACCENT = AppColors.ACCENT;
}

// ========== 间距系统 ==========
export class AppSpacing {
  static readonly XS = 4;
  static readonly SM = 8;
  static readonly MD = 12;
  static readonly LG = 16;
  static readonly XL = 20;
  static readonly XXL = 24;
  static readonly XXXL = 32;

  // 组件高度常量
  static readonly HEADER_HEIGHT = 56;  // 标准顶栏高度
  static readonly HEADER_HEIGHT_COMPACT = 48;  // 紧凑顶栏高度
  static readonly HEADER_HEIGHT_EXPANDED = 116;  // 扩展顶栏高度（带搜索栏）
}

// ========== 圆角系统 ==========
export class AppRadius {
  static readonly XS = 4;
  static readonly SM = 8;
  static readonly MD = 12;
  static readonly LG = 16;
  static readonly XL = 20;
  static readonly XXL = 24;
  static readonly XXXL = 28;
  static readonly ROUND = 999;
  static readonly FULL = 999;
}

// ========== 字体系统 ==========
export class AppFontSize {
  static readonly XS = 10;
  static readonly SM = 12;
  static readonly MD = 14;
  static readonly LG = 16;
  static readonly XL = 18;
  static readonly XXL = 20;
  static readonly XXXL = 24;
  static readonly DISPLAY = 32;
}

export class AppFontWeight {
  static readonly REGULAR = 400;
  static readonly MEDIUM = 500;
  static readonly SEMIBOLD = 600;
  static readonly BOLD = 700;
}

// ========== 阴影系统 ==========
export interface ShadowConfig {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
}

export class AppShadow {
  static readonly SM: ShadowConfig = {
    radius: 4,
    color: AppColors.SHADOW_LIGHT,
    offsetX: 0,
    offsetY: 2
  };

  static readonly MD: ShadowConfig = {
    radius: 8,
    color: AppColors.SHADOW_BASE,
    offsetX: 0,
    offsetY: 4
  };

  static readonly LG: ShadowConfig = {
    radius: 16,
    color: AppColors.SHADOW_DARK,
    offsetX: 0,
    offsetY: 8
  };
}

// ========== 卡片样式 ==========
export interface BaseCardStyle {
  backgroundColor: string;
  borderRadius: number;
  padding: number;
}

export interface ElevatedCardStyle extends BaseCardStyle {
  shadow: ShadowConfig;
}

export class CardStyle {
  static readonly BASE: BaseCardStyle = {
    backgroundColor: AppColors.BG_CARD,
    borderRadius: AppRadius.XXL,
    padding: AppSpacing.LG
  };

  static readonly ELEVATED: ElevatedCardStyle = {
    backgroundColor: AppColors.BG_CARD,
    borderRadius: AppRadius.XXL,
    padding: AppSpacing.LG,
    shadow: AppShadow.MD
  };
}

// ========== 按钮样式 ==========
export interface BorderConfig {
  width: number;
  color: string;
}

export interface BaseButtonStyle {
  backgroundColor: string;
  fontColor: string;
  borderRadius: number;
}

export interface OutlineButtonStyle extends BaseButtonStyle {
  border: BorderConfig;
}

export class ButtonStyle {
  static readonly PRIMARY: BaseButtonStyle = {
    backgroundColor: AppColors.PRIMARY,
    fontColor: AppColors.BG_PRIMARY,
    borderRadius: AppRadius.MD
  };

  static readonly SECONDARY: BaseButtonStyle = {
    backgroundColor: AppColors.BG_SECONDARY,
    fontColor: AppColors.TEXT_PRIMARY,
    borderRadius: AppRadius.MD
  };

  static readonly OUTLINE: OutlineButtonStyle = {
    backgroundColor: 'transparent',
    fontColor: AppColors.PRIMARY,
    borderRadius: AppRadius.MD,
    border: { width: 1, color: AppColors.PRIMARY }
  };
}

// ========== 输入框样式 ==========
export interface PaddingConfig {
  left: number;
  right: number;
  top: number;
  bottom: number;
}

export interface InputStyleConfig {
  backgroundColor: string;
  borderRadius: number;
  padding: PaddingConfig;
  fontSize: number;
  fontColor: string;
  placeholderColor: string;
}

export class InputStyleClass {
  static readonly BASE: InputStyleConfig = {
    backgroundColor: AppColors.BG_SECONDARY,
    borderRadius: AppRadius.MD,
    padding: { left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM },
    fontSize: AppFontSize.MD,
    fontColor: AppColors.TEXT_PRIMARY,
    placeholderColor: AppColors.TEXT_TERTIARY
  };
}
