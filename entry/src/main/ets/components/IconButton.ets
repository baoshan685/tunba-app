/**
 * 图标按钮组件
 * 提供统一的图标按钮样式和交互
 */

import { StyleConstants } from '../common/StyleConstants';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "./CompatibleIcon";
import { Icon } from './IconComponents';
import { themeManager } from '../common/ThemeManager';

// 图标按钮变体
export type IconButtonVariant = 'filled' | 'outlined' | 'ghost' | 'floating';
export type IconButtonSize = 'small' | 'medium' | 'large' | 'xlarge';

// 图标按钮属性接口
export interface IconButtonProps {
  icon: string | Resource;
  variant?: IconButtonVariant;
  size?: IconButtonSize;
  color?: string;
  backgroundColor?: string;
  disabled?: boolean;
  loading?: boolean;
  badge?: string | number;
  tooltip?: string;
  onClick?: () => void;
}

@Component
export struct IconButton {
  @Prop icon: string | Resource = '';
  @Prop variant: IconButtonVariant = 'ghost';
  @Prop size: IconButtonSize = 'medium';
  @Prop color: string = '';
  @Prop backgroundColor: string = '';
  @Prop disabled: boolean = false;
  @Prop loading: boolean = false;
  @Prop badge: string | number = '';
  @Prop tooltip: string = '';

  onClick?: () => void;

  build() {
    Stack() {
      // 主按钮
      Button() {
        if (this.loading) {
          LoadingProgress()
            .width(this.getIconSize())
            .height(this.getIconSize())
            .color(this.getIconColor());
        } else {
          CompatibleIcon({ name: this.icon, size: this.getIconSize(),
            color: this.getIconColor()
          });
        }
      }
      .width(this.getButtonSize())
      .height(this.getButtonSize())
      .backgroundColor(this.getBackgroundColor())
      .borderRadius(this.getBorderRadius())
      .border(this.getBorder())
      .enabled(!this.disabled && !this.loading)
      .opacity(this.disabled ? 0.6 : 1)
      .onClick(() => {
        if (!this.disabled && !this.loading && this.onClick) {
          this.onClick();
        }
      })
      .stateStyles({
        pressed: {
          .backgroundColor(this.getPressedColor())
          .scale({ x: 0.95, y: 0.95 })
        },
        normal: {
          .backgroundColor(this.getBackgroundColor())
          .scale({ x: 1, y: 1 })
        }
      })
      .animation({
        duration: 150,
        curve: Curve.EaseOut
      })
      .shadow(this.getShadow());

      // 徽章
      if (this.badge && !this.loading) {
        this.BadgeComponent();
      }
    }
    .alignContent(Alignment.TopEnd);
  }

  @Builder BadgeComponent() {
    Text(this.badge.toString())
      .fontSize(this.getBadgeFontSize())
      .fontColor(StyleConstants.TEXT_WHITE)
      .fontWeight(FontWeight.Bold)
      .textAlign(TextAlign.Center)
      .width(this.getBadgeSize())
      .height(this.getBadgeSize())
      .backgroundColor(StyleConstants.DANGER_COLOR)
      .borderRadius(this.getBadgeSize() / 2)
      .border({
        width: 2,
        color: StyleConstants.BACKGROUND_CARD,
        style: BorderStyle.Solid
      })
      .position({
        x: this.getButtonSize() - this.getBadgeSize() / 2,
        y: -this.getBadgeSize() / 2
      });
  }

  // 获取按钮尺寸
  private getButtonSize(): number {
    const sizeMap = {
      'small': 32,
      'medium': 40,
      'large': 48,
      'xlarge': 56
    };
    return sizeMap[this.size];
  }

  // 获取图标尺寸
  private getIconSize(): number {
    const sizeMap = {
      'small': IconConstants.ICON_SIZE_SMALL,
      'medium': IconConstants.ICON_SIZE_MD,
      'large': IconConstants.ICON_SIZE_LG,
      'xlarge': IconConstants.ICON_SIZE_XLARGE
    };
    return sizeMap[this.size];
  }

  // 获取边框半径
  private getBorderRadius(): number {
    switch (this.variant) {
      case 'floating': return this.getButtonSize() / 2;
      default: return StyleConstants.BORDER_RADIUS_MD;
    }
  }

  // 获取背景颜色
  private getBackgroundColor(): string {
    if (this.backgroundColor) {
      return this.backgroundColor;
    }

    switch (this.variant) {
      case 'filled': return this.color || StyleConstants.PRIMARY_COLOR;
      case 'outlined': return 'transparent';
      case 'ghost': return 'transparent';
      case 'floating': return this.color || StyleConstants.PRIMARY_COLOR;
      default: return 'transparent';
    }
  }

  // 获取按下时的颜色
  private getPressedColor(): string {
    switch (this.variant) {
      case 'filled': return StyleConstants.PRIMARY_DARK;
      case 'outlined': return StyleConstants.BACKGROUND_HOVER;
      case 'ghost': return StyleConstants.BACKGROUND_HOVER;
      case 'floating': return StyleConstants.PRIMARY_DARK;
      default: return StyleConstants.BACKGROUND_HOVER;
    }
  }

  // 获取图标颜色
  private getIconColor(): string {
    if (this.color && (this.variant === 'outlined' || this.variant === 'ghost')) {
      return this.color;
    }

    switch (this.variant) {
      case 'filled': return StyleConstants.TEXT_WHITE;
      case 'outlined': return this.color || StyleConstants.PRIMARY_COLOR;
      case 'ghost': return this.color || StyleConstants.TEXT_PRIMARY;
      case 'floating': return StyleConstants.TEXT_WHITE;
      default: return StyleConstants.TEXT_PRIMARY;
    }
  }

  // 获取边框
  private getBorder(): BorderOptions {
    if (this.variant === 'outlined') {
      return {
        width: 1,
        color: this.color || StyleConstants.PRIMARY_COLOR,
        style: BorderStyle.Solid
      };
    }
    return {};
  }

  // 获取阴影
  private getShadow(): ShadowOptions {
    if (this.variant === 'floating') {
      return {
        radius: StyleConstants.SHADOW_MD.radius,
        color: StyleConstants.SHADOW_MD.color,
        offsetX: StyleConstants.SHADOW_MD.offsetX,
        offsetY: StyleConstants.SHADOW_MD.offsetY
      };
    }
    return {};
  }

  // 获取徽章尺寸
  private getBadgeSize(): number {
    const sizeMap = {
      'small': 16,
      'medium': 18,
      'large': 20,
      'xlarge': 22
    };
    return sizeMap[this.size];
  }

  // 获取徽章字体大小
  private getBadgeFontSize(): number {
    const sizeMap = {
      'small': 8,
      'medium': 9,
      'large': 10,
      'xlarge': 11
    };
    return sizeMap[this.size];
  }
}

// 预定义的常用图标按钮
@Component
export struct AddButton {
  @Prop size: IconButtonSize = 'large';
  @Prop variant: IconButtonVariant = 'floating';
  
  onClick?: () => void;

  build() {
    IconButton({
      icon: ModernIconConstants.ICON_ADD,
      variant: this.variant,
      size: this.size,
      onClick: this.onClick
    });
  }
}

@Component
export struct BackButton {
  @Prop size: IconButtonSize = 'medium';
  @Prop variant: IconButtonVariant = 'ghost';
  
  onClick?: () => void;

  build() {
    IconButton({
      icon: ModernIconConstants.ICON_BACK,
      variant: this.variant,
      size: this.size,
      onClick: this.onClick
    });
  }
}

@Component
export struct SearchButton {
  @Prop size: IconButtonSize = 'medium';
  @Prop variant: IconButtonVariant = 'ghost';
  
  onClick?: () => void;

  build() {
    IconButton({
      icon: ModernIconConstants.ICON_SEARCH,
      variant: this.variant,
      size: this.size,
      onClick: this.onClick
    });
  }
}

@Component
export struct MoreButton {
  @Prop size: IconButtonSize = 'medium';
  @Prop variant: IconButtonVariant = 'ghost';
  
  onClick?: () => void;

  build() {
    IconButton({
      icon: ModernIconConstants.ICON_MORE,
      variant: this.variant,
      size: this.size,
      onClick: this.onClick
    });
  }
}