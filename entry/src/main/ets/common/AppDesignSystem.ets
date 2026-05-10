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

  // 中性色
  static readonly TEXT_PRIMARY = '#1A1A1A';
  static readonly TEXT_SECONDARY = '#666666';
  static readonly TEXT_TERTIARY = '#999999';
  static readonly TEXT_DISABLED = '#CCCCCC';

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
  static readonly EXPIRING_BORDER = #FFD591;
  static readonly EXPIRED_BG = '#FFF0F0';
  static readonly EXPIRED_BORDER = '#FFCCC7';
  static readonly LOW_STOCK_BG = '#FFF1F0';
  static readonly LOW_STOCK_BORDER = '#FFCCC7';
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
export class AppShadow {
  static readonly SM = {
    radius: 4,
    color: AppColors.SHADOW_LIGHT,
    offsetX: 0,
    offsetY: 2
  };

  static readonly MD = {
    radius: 8,
    color: AppColors.SHADOW_BASE,
    offsetX: 0,
    offsetY: 4
  };

  static readonly LG = {
    radius: 16,
    color: AppColors.SHADOW_DARK,
    offsetX: 0,
    offsetY: 8
  };
}

// ========== 卡片样式 ==========
export class CardStyle {
  static readonly BASE = {
    backgroundColor: AppColors.BG_CARD,
    borderRadius: AppRadius.XXL,
    padding: AppSpacing.LG
  };

  static readonly ELEVATED = {
    backgroundColor: AppColors.BG_CARD,
    borderRadius: AppRadius.XXL,
    padding: AppSpacing.LG,
    shadow: AppShadow.MD
  };
}

// ========== 按钮样式 ==========
export class ButtonStyle {
  static readonly PRIMARY = {
    backgroundColor: AppColors.PRIMARY,
    fontColor: AppColors.BG_PRIMARY,
    borderRadius: AppRadius.MD
  };

  static readonly SECONDARY = {
    backgroundColor: AppColors.BG_SECONDARY,
    fontColor: AppColors.TEXT_PRIMARY,
    borderRadius: AppRadius.MD
  };

  static readonly OUTLINE = {
    backgroundColor: 'transparent',
    fontColor: AppColors.PRIMARY,
    borderRadius: AppRadius.MD,
    border: { width: 1, color: AppColors.PRIMARY }
  };
}

// ========== 输入框样式 ==========
export class InputStyle {
  static readonly BASE = {
    backgroundColor: AppColors.BG_SECONDARY,
    borderRadius: AppRadius.MD,
    padding: { left: AppSpacing.MD, right: AppSpacing.MD, top: AppSpacing.SM, bottom: AppSpacing.SM },
    fontSize: AppFontSize.MD,
    fontColor: AppColors.TEXT_PRIMARY,
    placeholderColor: AppColors.TEXT_TERTIARY
  };
}
