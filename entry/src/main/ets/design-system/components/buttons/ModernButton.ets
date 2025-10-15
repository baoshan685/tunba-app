/**
 * 现代按钮组件
 * 基于设计系统的高度可定制按钮组件
 */

import { DesignTokens } from '../../tokens/index';

export enum ButtonVariant {
  Primary = 'primary',
  Secondary = 'secondary',
  Outline = 'outline',
  Ghost = 'ghost',
  Link = 'link'
}

export enum ButtonSize {
  Small = 'sm',
  Medium = 'md',
  Large = 'lg'
}

interface ComponentStyle {
  backgroundColor: string;
  fontColor: string;
  borderColor: string;
  borderWidth: number;
  borderRadius: number;
  fontSize: number;
  fontWeight: number;
  padding: EdgeInsets;
}

@Component
export struct ModernButton {
  @Prop text: string = '';
  @Prop variant: ButtonVariant = ButtonVariant.Primary;
  @Prop size: ButtonSize = ButtonSize.Medium;
  @Prop disabled: boolean = false;
  @Prop loading: boolean = false;
  @Prop icon?: Resource;
  @Prop iconPosition?: 'left' | 'right' = 'left';
  @Prop fullWidth: boolean = false;
  @Prop onClick?: () => void;
  @Prop customStyles?: Partial<ComponentStyle>;

  @State isPressed: boolean = false;

  private getButtonStyles(): ComponentStyle {
    const baseStyles: ComponentStyle = {
      backgroundColor: DesignTokens.Colors.brand.primary[500],
      fontColor: DesignTokens.Colors.text.onPrimary,
      borderColor: DesignTokens.Colors.brand.primary[500],
      borderWidth: 1,
      borderRadius: DesignTokens.Common.borderRadius.md,
      fontSize: this.getFontSize(),
      fontWeight: DesignTokens.Typography.fontWeight.medium,
      padding: this.getPadding()
    };

    // 应用变体样式
    switch (this.variant) {
      case ButtonVariant.Primary:
        return {
          ...baseStyles,
          backgroundColor: this.disabled ? DesignTokens.Colors.neutral[300] : DesignTokens.Colors.brand.primary[500],
          fontColor: DesignTokens.Colors.text.onPrimary,
          borderColor: DesignTokens.Colors.brand.primary[500]
        };

      case ButtonVariant.Secondary:
        return {
          ...baseStyles,
          backgroundColor: this.disabled ? DesignTokens.Colors.neutral[100] : DesignTokens.Colors.brand.secondary[500],
          fontColor: DesignTokens.Colors.text.onPrimary,
          borderColor: DesignTokens.Colors.brand.secondary[500]
        };

      case ButtonVariant.Outline:
        return {
          ...baseStyles,
          backgroundColor: Color.Transparent,
          fontColor: this.disabled ? DesignTokens.Colors.neutral[400] : DesignTokens.Colors.brand.primary[500],
          borderColor: this.disabled ? DesignTokens.Colors.neutral[300] : DesignTokens.Colors.brand.primary[500]
        };

      case ButtonVariant.Ghost:
        return {
          ...baseStyles,
          backgroundColor: this.disabled ? DesignTokens.Colors.neutral[100] : DesignTokens.Colors.brand.primary[50],
          fontColor: this.disabled ? DesignTokens.Colors.neutral[400] : DesignTokens.Colors.brand.primary[500],
          borderColor: Color.Transparent,
          borderWidth: 0
        };

      case ButtonVariant.Link:
        return {
          backgroundColor: Color.Transparent,
          fontColor: this.disabled ? DesignTokens.Colors.neutral[400] : DesignTokens.Colors.brand.primary[500],
          borderColor: Color.Transparent,
          borderWidth: 0,
          fontSize: baseStyles.fontSize,
          fontWeight: baseStyles.fontWeight,
          borderRadius: baseStyles.borderRadius,
          padding: { left: 0, right: 0, top: 0, bottom: 0 }
        };

      default:
        return baseStyles;
    }
  }

  private getFontSize(): number {
    switch (this.size) {
      case ButtonSize.Small:
        return DesignTokens.Typography.fontSize.sm;
      case ButtonSize.Medium:
        return DesignTokens.Typography.fontSize.base;
      case ButtonSize.Large:
        return DesignTokens.Typography.fontSize.lg;
      default:
        return DesignTokens.Typography.fontSize.base;
    }
  }

  private getPadding(): EdgeInsets {
    const horizontalPadding = this.size === ButtonSize.Small ? DesignTokens.Spacing.scale[3] :
                             this.size === ButtonSize.Large ? DesignTokens.Spacing.scale[6] :
                             DesignTokens.Spacing.scale[4];
    const verticalPadding = this.size === ButtonSize.Small ? DesignTokens.Spacing.scale[2] :
                           this.size === ButtonSize.Large ? DesignTokens.Spacing.scale[4] :
                           DesignTokens.Spacing.scale[3];

    return {
      left: horizontalPadding,
      right: horizontalPadding,
      top: verticalPadding,
      bottom: verticalPadding
    };
  }

  private getIconSize(): number {
    switch (this.size) {
      case ButtonSize.Small:
        return 16;
      case ButtonSize.Medium:
        return 20;
      case ButtonSize.Large:
        return 24;
      default:
        return 20;
    }
  }

  private getHorizontalGap(): number {
    return this.size === ButtonSize.Small ? DesignTokens.Spacing.scale[2] :
           this.size === ButtonSize.Large ? DesignTokens.Spacing.scale[3] :
           DesignTokens.Spacing.scale[2];
  }

  build() {
    const styles = this.getButtonStyles();
    const finalStyles = { ...styles, ...this.customStyles };

    Button(this.getContent())
      .fontSize(finalStyles.fontSize)
      .fontWeight(finalStyles.fontWeight)
      .fontColor(finalStyles.fontColor)
      .backgroundColor(finalStyles.backgroundColor)
      .borderWidth(finalStyles.borderWidth)
      .borderColor(finalStyles.borderColor)
      .borderRadius(finalStyles.borderRadius)
      .padding(finalStyles.padding)
      .width(this.fullWidth ? '100%' : 'auto')
      .height(this.size === ButtonSize.Large ? 56 : this.size === ButtonSize.Small ? 32 : 44)
      .enabled(!this.disabled && !this.loading)
      .stateStyles({
        normal: {
          .backgroundColor(finalStyles.backgroundColor)
        },
        pressed: {
          .backgroundColor(this.isPressed ? this.getPressedColor(finalStyles.backgroundColor) : finalStyles.backgroundColor)
        }
      })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.isPressed = true;
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.isPressed = false;
        }
      })
      .onClick(() => {
        if (!this.disabled && !this.loading) {
          this.onClick?.();
        }
      })
      .animation({
        duration: 200,
        curve: Curve.EaseInOut
      })
      .focusable(true)
      .focusable(this.variant !== ButtonVariant.Link)
  }

  private getPressedColor(backgroundColor: string): string {
    // 为按下状态创建稍微深一点的颜色
    if (backgroundColor === Color.Transparent) {
      return DesignTokens.Colors.brand.primary[50];
    }
    return DesignTokens.Colors.getOpacity(backgroundColor, 0.8);
  }

  private getContent(): string | ResourceStr {
    if (this.loading) {
      return this.loadingText();
    }

    if (this.text) {
      return this.text;
    }

    return '';
  }

  private loadingText(): string {
    switch (this.size) {
      case ButtonSize.Small:
        return '...';
      case ButtonSize.Large:
        return '加载中...';
      default:
        return '加载中';
    }
  }
}

// 按钮组组件
@Component
export struct ButtonGroup {
  @Prop buttons: ButtonProps[] = [];
  @Prop direction: 'horizontal' | 'vertical' = 'horizontal';
  @Prop gap: number = DesignTokens.Spacing.semantic.sm;
  @Prop align: 'start' | 'center' | 'end' | 'stretch' = 'start';

  build() {
    if (this.direction === 'horizontal') {
      Row() {
        ForEach(this.buttons, (buttonProps: ButtonProps, index: number) => {
          ModernButton(buttonProps)
            .flexGrow(1)
            .margin({
              left: index > 0 ? this.gap : 0,
              right: 0,
              top: 0,
              bottom: 0
            })
        })
      }
      .width('100%')
      .justifyContent(this.getJustifyContent())
    } else {
      Column() {
        ForEach(this.buttons, (buttonProps: ButtonProps, index: number) => {
          ModernButton(buttonProps)
            .width('100%')
            .margin({
              left: 0,
              right: 0,
              top: index > 0 ? this.gap : 0,
              bottom: 0
            })
        })
      }
      .width('100%')
      .alignItems(this.getAlignItems())
    }
  }

  private getJustifyContent(): FlexAlign {
    switch (this.align) {
      case 'start':
        return FlexAlign.Start;
      case 'center':
        return FlexAlign.Center;
      case 'end':
        return FlexAlign.End;
      case 'stretch':
        return FlexAlign.SpaceAround;
      default:
        return FlexAlign.Start;
    }
  }

  private getAlignItems(): HorizontalAlign {
    switch (this.align) {
      case 'start':
        return HorizontalAlign.Start;
      case 'center':
        return HorizontalAlign.Center;
      case 'end':
        return HorizontalAlign.End;
      case 'stretch':
        return HorizontalAlign.Stretch;
      default:
        return HorizontalAlign.Start;
    }
  }
}

// 图标按钮组件
@Component
export struct IconButton {
  @Prop icon: Resource;
  @Prop variant: ButtonVariant = ButtonVariant.Ghost;
  @Prop size: ButtonSize = ButtonSize.Medium;
  @Prop disabled: boolean = false;
  @Prop loading: boolean = false;
  @Prop onClick?: () => void;
  @Prop tooltip?: string;

  @State showTooltip: boolean = false;

  private getButtonSize(): number {
    switch (this.size) {
      case ButtonSize.Small:
        return 32;
      case ButtonSize.Medium:
        return 44;
      case ButtonSize.Large:
        return 56;
      default:
        return 44;
    }
  }

  private getIconSize(): number {
    switch (this.size) {
      case ButtonSize.Small:
        return 16;
      case ButtonSize.Medium:
        return 20;
      case ButtonSize.Large:
        return 24;
      default:
        return 20;
    }
  }

  build() {
    Stack() {
      ModernButton({
        variant: this.variant,
        size: this.size,
        disabled: this.disabled,
        loading: this.loading,
        fullWidth: false,
        onClick: this.onClick
      })
        .width(this.getButtonSize())
        .height(this.getButtonSize())
        .padding(0)

      if (!this.loading && this.icon) {
        Image(this.icon)
          .width(this.getIconSize())
          .height(this.getIconSize())
          .fillColor(this.getIconColor())
      }

      if (this.loading) {
        LoadingProgress()
          .width(this.getIconSize())
          .height(this.getIconSize())
          .color(this.getIconColor())
      }

      // 工具提示
      if (this.tooltip && this.showTooltip) {
        Text(this.tooltip)
          .fontSize(DesignTokens.Typography.fontSize.sm)
          .fontColor(DesignTokens.Colors.text.onPrimary)
          .backgroundColor(DesignTokens.Colors.neutral[800])
          .padding({
            left: DesignTokens.Spacing.semantic.sm,
            right: DesignTokens.Spacing.semantic.sm,
            top: DesignTokens.Spacing.semantic.xs,
            bottom: DesignTokens.Spacing.semantic.xs
          })
          .borderRadius(DesignTokens.Common.borderRadius.sm)
          .margin({ bottom: this.getButtonSize() + 8 })
          .position({ x: 0, y: 0 })
          .zIndex(1000)
      }
    }
    .onHover((isHovered: boolean) => {
      this.showTooltip = isHovered && !!this.tooltip;
    })
  }

  private getIconColor(): string {
    switch (this.variant) {
      case ButtonVariant.Primary:
        return DesignTokens.Colors.text.onPrimary;
      case ButtonVariant.Secondary:
        return DesignTokens.Colors.text.onPrimary;
      case ButtonVariant.Outline:
        return this.disabled ? DesignTokens.Colors.neutral[400] : DesignTokens.Colors.brand.primary[500];
      case ButtonVariant.Ghost:
        return this.disabled ? DesignTokens.Colors.neutral[400] : DesignTokens.Colors.brand.primary[500];
      case ButtonVariant.Link:
        return this.disabled ? DesignTokens.Colors.neutral[400] : DesignTokens.Colors.brand.primary[500];
      default:
        return DesignTokens.Colors.brand.primary[500];
    }
  }
}