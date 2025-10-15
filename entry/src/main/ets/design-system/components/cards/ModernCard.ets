/**
 * 现代卡片组件
 * 基于设计系统的多功能卡片组件
 */

import { DesignTokens } from '../../tokens/index';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "./CompatibleIcon";


export enum CardVariant {
  Elevated = 'elevated',
  Outlined = 'outlined',
  Filled = 'filled',
  Ghost = 'ghost'
}

export enum CardPadding {
  None = 'none',
  Small = 'sm',
  Medium = 'md',
  Large = 'lg',
  ExtraLarge = 'xl'
}

interface CardStyle {
  backgroundColor: string;
  borderColor: string;
  borderWidth: number;
  borderRadius: number;
  shadow: {
    radius: number;
    color: string;
    offsetX: number;
    offsetY: number;
  } | undefined;
  padding: EdgeInsets;
}

@Component
export struct ModernCard {
  @Prop variant: CardVariant = CardVariant.Elevated;
  @Prop padding: CardPadding | number = CardPadding.Medium;
  @Prop clickable: boolean = false;
  @Prop fullWidth: boolean = false;
  @Prop customStyles?: Partial<CardStyle>;
  @Prop onClick?: () => void;
  @Prop onHover?: (isHovered: boolean) => void;
  @BuilderParam content: () => void;

  @State isHovered: boolean = false;
  @State isPressed: boolean = false;

  private getCardStyles(): CardStyle {
    const baseStyles: CardStyle = {
      backgroundColor: DesignTokens.Colors.background.primary,
      borderColor: DesignTokens.Colors.border.primary,
      borderWidth: 1,
      borderRadius: DesignTokens.Common.borderRadius.lg,
      shadow: undefined,
      padding: this.getPadding()
    };

    // 应用变体样式
    switch (this.variant) {
      case CardVariant.Elevated:
        return {
          ...baseStyles,
          backgroundColor: DesignTokens.Colors.background.primary,
          shadow: DesignTokens.Common.shadow.md,
          borderWidth: 0
        };

      case CardVariant.Outlined:
        return {
          ...baseStyles,
          backgroundColor: Color.Transparent,
          borderColor: DesignTokens.Colors.border.primary,
          borderWidth: 1,
          shadow: undefined
        };

      case CardVariant.Filled:
        return {
          ...baseStyles,
          backgroundColor: DesignTokens.Colors.background.secondary,
          borderColor: DesignTokens.Colors.border.secondary,
          shadow: undefined
        };

      case CardVariant.Ghost:
        return {
          ...baseStyles,
          backgroundColor: Color.Transparent,
          borderColor: Color.Transparent,
          borderWidth: 0,
          shadow: undefined
        };

      default:
        return baseStyles;
    }
  }

  private getPadding(): EdgeInsets {
    if (typeof this.padding === 'number') {
      return {
        left: this.padding,
        right: this.padding,
        top: this.padding,
        bottom: this.padding
      };
    }

    switch (this.padding) {
      case CardPadding.None:
        return { left: 0, right: 0, top: 0, bottom: 0 };
      case CardPadding.Small:
        return DesignTokens.Spacing.createPadding(CardPadding.Small);
      case CardPadding.Medium:
        return DesignTokens.Spacing.createPadding(CardPadding.Medium);
      case CardPadding.Large:
        return DesignTokens.Spacing.createPadding(CardPadding.Large);
      case CardPadding.ExtraLarge:
        return DesignTokens.Spacing.createPadding(CardPadding.ExtraLarge);
      default:
        return DesignTokens.Spacing.createPadding(CardPadding.Medium);
    }
  }

  build() {
    const styles = this.getCardStyles();
    const finalStyles = styles;

    Column() {
      this.content()
    }
    .width(this.fullWidth ? '100%' : 'auto')
    .backgroundColor(finalStyles.backgroundColor)
    .borderWidth(finalStyles.borderWidth)
    .borderColor(finalStyles.borderColor)
    .borderRadius(finalStyles.borderRadius)
    .padding(finalStyles.padding)
    .shadow(finalStyles.shadow)
    .stateStyles({
      normal: {
        .backgroundColor(finalStyles.backgroundColor),
        .shadow(finalStyles.shadow)
      },
      pressed: {
        .backgroundColor(this.isPressed ? this.getPressedColor(finalStyles.backgroundColor) : finalStyles.backgroundColor)
      }
    })
    .onClick(() => {
      if (this.clickable && this.onClick) {
        this.onClick();
      }
    })
    .onTouch((event: TouchEvent) => {
      if (this.clickable) {
        if (event.type === TouchType.Down) {
          this.isPressed = true;
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.isPressed = false;
        }
      }
    })
    .onHover((isHovered: boolean) => {
      this.isHovered = isHovered;
      this.onHover?.(isHovered);
    })
    .animation({
      duration: 200,
      curve: Curve.EaseInOut
    })
    .gesture(
      TapGesture({ count: 1 })
        .onAction(() => {
          if (this.clickable && this.onClick) {
            this.onClick();
          }
        })
    )
    .accessible(true)
    .accessibilityRole(this.clickable ? 'button' : 'none')
    .accessibilityHint(this.clickable ? '可点击的卡片' : undefined)
  }

  private getPressedColor(backgroundColor: string): string {
    if (backgroundColor === Color.Transparent) {
      return DesignTokens.Colors.brand.primary[50];
    }
    return DesignTokens.Colors.getOpacity(backgroundColor, 0.9);
  }
}

// 可扩展卡片组件
@Component
export struct ExpandableCard {
  @Prop title?: string;
  @Prop subtitle?: string;
  @Prop expanded: boolean = false;
  @Prop variant: CardVariant = CardVariant.Elevated;
  @Prop showExpandIcon: boolean = true;
  @Prop onExpandChange?: (expanded: boolean) => void;
  @BuilderParam headerContent?: () => void;
  @BuilderParam expandContent?: () => void;
  @BuilderParam collapseContent?: () => void;

  @State isExpanded: boolean = false;

  aboutAppear() {
    this.isExpanded = this.expanded;
  }

  build() {
    ModernCard({
      variant: this.variant,
      clickable: true,
      onClick: () => {
        this.isExpanded = !this.isExpanded;
        this.onExpandChange?.(this.isExpanded);
      }
    }) {
      Column() {
        // 头部区域
        Row() {
          Column() {
            if (this.headerContent) {
              this.headerContent()
            } else {
              if (this.title) {
                Text(this.title)
                  .fontSize(DesignTokens.Typography.fontSize.lg)
                  .fontWeight(DesignTokens.Typography.fontWeight.semibold)
                  .fontColor(DesignTokens.Colors.text.primary)
                  .margin({ bottom: this.subtitle ? DesignTokens.Spacing.semantic.xs : 0 })
                  .width('100%')
                  .textAlign(TextAlign.Start)
              }

              if (this.subtitle) {
                Text(this.subtitle)
                  .fontSize(DesignTokens.Typography.fontSize.sm)
                  .fontColor(DesignTokens.Colors.text.secondary)
                  .width('100%')
                  .textAlign(TextAlign.Start)
              }
            }
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          if (this.showExpandIcon) {
            Image($r('app.media.ic_expand_more'))
              .width(24)
              .height(24)
              .fillColor(DesignTokens.Colors.text.secondary)
              .rotate({
                angle: this.isExpanded ? 180 : 0,
                centerX: '50%',
                centerY: '50%'
              })
              .animation({
                duration: 300,
                curve: Curve.EaseInOut
              })
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)

        // 展开内容区域
        if (this.isExpanded) {
          Column() {
            Divider()
              .margin({ top: DesignTokens.Spacing.semantic.md, bottom: DesignTokens.Spacing.semantic.md })
              .color(DesignTokens.Colors.border.primary)

            if (this.expandContent) {
              this.expandContent()
            } else if (this.collapseContent) {
              this.collapseContent()
            }
          }
          .width('100%')
          .animation({
            duration: 300,
            curve: Curve.EaseInOut
          })
        }
      }
      .width('100%')
    }
  }
}

// 媒体卡片组件（支持图片、视频等媒体内容）
@Component
export struct MediaCard {
  @Prop image?: Resource | string;
  @Prop title?: string;
  @Prop subtitle?: string;
  @Prop description?: string;
  @Prop variant: CardVariant = CardVariant.Elevated;
  @Prop aspectRatio: number = 16 / 9;
  @Prop showOverlay: boolean = false;
  @Prop onClick?: () => void;

  build() {
    ModernCard({
      variant: this.variant,
      clickable: !!this.onClick,
      onClick: this.onClick
    }) {
      Column() {
        // 媒体区域
        if (this.image) {
          Stack() {
            Image(this.image)
              .width('100%')
              .aspectRatio(this.aspectRatio)
              .objectFit(ImageFit.Cover)
              .borderRadius({
                topLeft: DesignTokens.Common.borderRadius.lg,
                topRight: DesignTokens.Common.borderRadius.lg
              })

            if (this.showOverlay) {
              Column() {
                Blank()
                Row() {
                  Column() {
                    if (this.title) {
                      Text(this.title)
                        .fontSize(DesignTokens.Typography.fontSize.lg)
                        .fontWeight(DesignTokens.Typography.fontWeight.semibold)
                        .fontColor(DesignTokens.Colors.text.inverse)
                        .margin({ bottom: this.subtitle ? DesignTokens.Spacing.semantic.xs : 0 })
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .width('100%')
                    }

                    if (this.subtitle) {
                      Text(this.subtitle)
                        .fontSize(DesignTokens.Typography.fontSize.sm)
                        .fontColor(DesignTokens.Colors.text.inverse)
                        .opacity(0.9)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .width('100%')
                    }
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                }
                .padding(DesignTokens.Spacing.semantic.md)
                .width('100%')
                .backgroundColor({
                  colors: [
                    { color: Color.Transparent, offset: 0 },
                    { color: '#00000080', offset: 0.7 },
                    { color: '#000000CC', offset: 1 }
                  ]
                })
              }
              .width('100%')
              .height('100%')
              .borderRadius({
                topLeft: DesignTokens.Common.borderRadius.lg,
                topRight: DesignTokens.Common.borderRadius.lg
              })
            }
          }
          .width('100%')
        }

        // 内容区域
        Column() {
          if (!this.showOverlay && this.title) {
            Text(this.title)
              .fontSize(DesignTokens.Typography.fontSize.lg)
              .fontWeight(DesignTokens.Typography.fontWeight.semibold)
              .fontColor(DesignTokens.Colors.text.primary)
              .margin({ bottom: this.subtitle ? DesignTokens.Spacing.semantic.xs : 0 })
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }

          if (!this.showOverlay && this.subtitle) {
            Text(this.subtitle)
              .fontSize(DesignTokens.Typography.fontSize.sm)
              .fontColor(DesignTokens.Colors.text.secondary)
              .margin({ bottom: this.description ? DesignTokens.Spacing.semantic.sm : 0 })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }

          if (this.description) {
            Text(this.description)
              .fontSize(DesignTokens.Typography.fontSize.base)
              .fontColor(DesignTokens.Colors.text.secondary)
              .lineHeight(1.5)
              .maxLines(3)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }
        }
        .width('100%')
        .padding(DesignTokens.Spacing.semantic.md)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
    }
  }
}

// 统计卡片组件
@Component
export struct StatsCard {
  @Prop title: string;
  @Prop value: string | number;
  @Prop subtitle?: string;
  @Prop variant: 'primary' | 'success' | 'warning' | 'error' | 'info' = 'primary';
  @Prop icon?: Resource;
  @Prop trend?: {
    value: string;
    direction: 'up' | 'down' | 'neutral';
  };
  @Prop onClick?: () => void;

  private getVariantColors() {
    switch (this.variant) {
      case 'primary':
        return {
          background: DesignTokens.Colors.brand.primary[50],
          text: DesignTokens.Colors.brand.primary[600],
          icon: DesignTokens.Colors.brand.primary[500]
        };
      case 'success':
        return {
          background: DesignTokens.Colors.semantic.success[50],
          text: DesignTokens.Colors.semantic.success[600],
          icon: DesignTokens.Colors.semantic.success[500]
        };
      case 'warning':
        return {
          background: DesignTokens.Colors.semantic.warning[50],
          text: DesignTokens.Colors.semantic.warning[600],
          icon: DesignTokens.Colors.semantic.warning[500]
        };
      case 'error':
        return {
          background: DesignTokens.Colors.semantic.error[50],
          text: DesignTokens.Colors.semantic.error[600],
          icon: DesignTokens.Colors.semantic.error[500]
        };
      case 'info':
        return {
          background: DesignTokens.Colors.semantic.info[50],
          text: DesignTokens.Colors.semantic.info[600],
          icon: DesignTokens.Colors.semantic.info[500]
        };
      default:
        return {
          background: DesignTokens.Colors.brand.primary[50],
          text: DesignTokens.Colors.brand.primary[600],
          icon: DesignTokens.Colors.brand.primary[500]
        };
    }
  }

  build() {
    ModernCard({
      variant: CardVariant.Ghost,
      clickable: !!this.onClick,
      onClick: this.onClick
    }) {
      Column() {
        Row() {
          Column() {
            Text(this.title)
              .fontSize(DesignTokens.Typography.fontSize.sm)
              .fontColor(DesignTokens.Colors.text.secondary)
              .margin({ bottom: DesignTokens.Spacing.semantic.xs })
              .width('100%')
              .textAlign(TextAlign.Start)

            Text(this.value.toString())
              .fontSize(DesignTokens.Typography.fontSize['2xl'])
              .fontWeight(DesignTokens.Typography.fontWeight.bold)
              .fontColor(DesignTokens.Colors.text.primary)
              .margin({ bottom: this.subtitle || this.trend ? DesignTokens.Spacing.semantic.xs : 0 })
              .width('100%')
              .textAlign(TextAlign.Start)

            if (this.subtitle) {
              Text(this.subtitle)
                .fontSize(DesignTokens.Typography.fontSize.xs)
                .fontColor(DesignTokens.Colors.text.tertiary)
                .width('100%')
                .textAlign(TextAlign.Start)
            }

            if (this.trend) {
              Row() {
                Image(
                  this.trend.direction === 'up' ? $r('app.media.ic_trend_up') :
                  this.trend.direction === 'down' ? $r('app.media.ic_trend_down') :
                  $r('app.media.ic_trend_neutral')
                )
                  .width(16)
                  .height(16)
                  .fillColor(
                    this.trend.direction === 'up' ? DesignTokens.Colors.semantic.success[500] :
                    this.trend.direction === 'down' ? DesignTokens.Colors.semantic.error[500] :
                    DesignTokens.Colors.text.tertiary
                  )
                  .margin({ right: DesignTokens.Spacing.semantic.xs })

                Text(this.trend.value)
                  .fontSize(DesignTokens.Typography.fontSize.sm)
                  .fontColor(
                    this.trend.direction === 'up' ? DesignTokens.Colors.semantic.success[600] :
                    this.trend.direction === 'down' ? DesignTokens.Colors.semantic.error[600] :
                    DesignTokens.Colors.text.secondary
                  )
              }
              .alignItems(VerticalAlign.Center)
            }
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          if (this.icon) {
            Column() {
              CompatibleIcon({ name: this.icon, size: 40 })
                .fillColor(this.getVariantColors().icon)
                .backgroundColor(this.getVariantColors().background)
                .padding(DesignTokens.Spacing.semantic.sm)
                .borderRadius(DesignTokens.Common.borderRadius.md)
            }
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Top)
      }
      .width('100%')
      .padding(DesignTokens.Spacing.semantic.md)
    }
  }
}