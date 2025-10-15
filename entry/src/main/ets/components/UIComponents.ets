/**
 * 统一UI组件库
 * 提供标准化的UI组件，确保设计一致性
 */

import { StyleConstants } from '../common/StyleConstants';
import { ModernIconConstants as IconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "./CompatibleIcon";
import { Icon, StatusIcon } from './IconComponents';

// 按钮变体类型
export type ButtonVariant = 'primary' | 'secondary' | 'outline' | 'ghost' | 'danger';
export type ButtonSize = 'small' | 'medium' | 'large';

// 按钮属性接口
export interface ButtonProps {
  text: string;
  variant?: ButtonVariant;
  size?: ButtonSize;
  icon?: string | Resource;
  iconPosition?: 'left' | 'right';
  disabled?: boolean;
  loading?: boolean;
  fullWidth?: boolean;
  onButtonClick?: () => void;
}

// 卡片属性接口
export interface CardProps {
  title?: string;
  subtitle?: string;
  padding?: number;
  margin?: number;
  elevation?: 'none' | 'small' | 'medium' | 'large';
  borderRadius?: number;
  backgroundColor?: string;
  clickable?: boolean;
  onCardClick?: () => void;
}

// 输入框属性接口
export interface InputProps {
  placeholder?: string;
  value?: string;
  type?: 'text' | 'password' | 'number' | 'email';
  maxLength?: number;
  disabled?: boolean;
  error?: string;
  label?: string;
  required?: boolean;
  icon?: string | Resource;
  onTextChange?: (value: string) => void;
}

// 标准化按钮组件
@Component
export struct UIButton {
  @Prop text: string = '';
  @Prop variant: ButtonVariant = 'primary';
  @Prop btnSize: 'small' | 'medium' | 'large' = 'medium';
  @Prop icon: string | Resource = '';
  @Prop iconPosition: 'left' | 'right' = 'left';
  @Prop disabled: boolean = false;
  @Prop loading: boolean = false;
  @Prop fullWidth: boolean = false;

  onButtonClick?: () => void;

  build() {
    Button() {
      Row() {
        if (this.loading) {
          // 加载状态
          LoadingProgress()
            .width(this.getIconSize())
            .height(this.getIconSize())
            .color(this.getTextColor());
        } else {
          // 图标和文字
          if (this.icon && this.iconPosition === 'left') {
            Text(this.getIconEmoji(this.icon))
              .fontSize(this.getIconSize())
              .fontColor(this.getTextColor())
              .margin({ right: StyleConstants.SPACING_SM });
          }

          Text(this.text)
            .fontSize(this.getFontSize())
            .fontColor(this.getTextColor())
            .fontWeight(FontWeight.Medium);

          if (this.icon && this.iconPosition === 'right') {
            Text(this.getIconEmoji(this.icon))
              .fontSize(this.getIconSize())
              .fontColor(this.getTextColor())
              .margin({ left: StyleConstants.SPACING_SM });
          }
        }
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center);
    }
    .width(this.fullWidth ? '100%' : undefined)
    .height(this.getButtonHeight())
    .backgroundColor(this.getBackgroundColor())
    .borderRadius(this.getBorderRadius())
    .border(this.getBorder())
    .enabled(!this.disabled && !this.loading)
    .opacity(this.disabled ? 0.6 : 1)
    .onClick(() => {
      if (!this.disabled && !this.loading && this.onButtonClick) {
        this.onButtonClick();
      }
    })
    .stateStyles({
      pressed: {
        .backgroundColor(this.getPressedColor())
        .scale({ x: 0.98, y: 0.98 })
      },
      normal: {
        .backgroundColor(this.getBackgroundColor())
        .scale({ x: 1, y: 1 })
      }
    })
    .animation({
      duration: 150,
      curve: Curve.EaseOut
    });
  }

  private getButtonHeight(): number {
    switch (this.btnSize) {
      case 'small': return StyleConstants.BUTTON_HEIGHT_SM;
      case 'large': return StyleConstants.BUTTON_HEIGHT_LG;
      default: return StyleConstants.BUTTON_HEIGHT_MD;
    }
  }

  private getFontSize(): number {
    switch (this.btnSize) {
      case 'small': return StyleConstants.FONT_SIZE_CAPTION;
      case 'large': return StyleConstants.FONT_SIZE_SUBTITLE;
      default: return StyleConstants.FONT_SIZE_BODY;
    }
  }

  private getIconSize(): number {
    switch (this.btnSize) {
      case 'small': return IconConstants.ICON_SIZE_SM;
      case 'large': return IconConstants.ICON_SIZE_LG;
      default: return IconConstants.ICON_SIZE_MD;
    }
  }

  private getBorderRadius(): number {
    return this.getButtonHeight() / 2;
  }

  private getBackgroundColor(): string {
    switch (this.variant) {
      case 'primary': return StyleConstants.PRIMARY_COLOR;
      case 'secondary': return StyleConstants.GRAY_100;
      case 'outline': return 'transparent';
      case 'ghost': return 'transparent';
      case 'danger': return StyleConstants.DANGER_COLOR;
      default: return StyleConstants.PRIMARY_COLOR;
    }
  }

  private getPressedColor(): string {
    switch (this.variant) {
      case 'primary': return StyleConstants.PRIMARY_DARK;
      case 'secondary': return StyleConstants.GRAY_200;
      case 'outline': return StyleConstants.GRAY_50;
      case 'ghost': return StyleConstants.GRAY_50;
      case 'danger': return '#DC2626';
      default: return StyleConstants.PRIMARY_DARK;
    }
  }

  private getTextColor(): string {
    switch (this.variant) {
      case 'primary': return StyleConstants.TEXT_WHITE;
      case 'secondary': return StyleConstants.TEXT_PRIMARY;
      case 'outline': return StyleConstants.PRIMARY_COLOR;
      case 'ghost': return StyleConstants.TEXT_PRIMARY;
      case 'danger': return StyleConstants.TEXT_WHITE;
      default: return StyleConstants.TEXT_WHITE;
    }
  }

  private getBorder(): BorderOptions {
    if (this.variant === 'outline') {
      return {
        width: 1,
        color: StyleConstants.PRIMARY_COLOR,
        style: BorderStyle.Solid
      };
    }
    return {};
  }

  private getIconEmoji(icon: string | Resource): string {
    // 简单的图标映射，可以扩展
    if (typeof icon === 'string') {
      return icon;
    }
    // 默认返回通用图标
    return '🔷';
  }
}

// 标准化卡片组件
@Component
export struct UICard {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop cardPadding: number = StyleConstants.SPACING_LG;
  @Prop cardMargin: number = StyleConstants.SPACING_MD;
  @Prop elevation: 'none' | 'small' | 'medium' | 'large' = 'small';
  @Prop cardBorderRadius: number = StyleConstants.BORDER_RADIUS_LG;
  @Prop cardBackgroundColor: string = StyleConstants.BACKGROUND_CARD;
  @Prop clickable: boolean = false;

  onCardClick?: () => void;
  @BuilderParam content?: () => void;

  build() {
    Column() {
      // 卡片标题
      if (this.title) {
        Column() {
          Text(this.title)
            .fontSize(StyleConstants.FONT_SIZE_SUBTITLE)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .width('100%');

          if (this.subtitle) {
            Text(this.subtitle)
              .fontSize(StyleConstants.FONT_SIZE_BODY)
              .fontColor(StyleConstants.TEXT_SECONDARY)
              .width('100%')
              .margin({ top: StyleConstants.SPACING_XS });
          }
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .margin({ bottom: this.title ? StyleConstants.SPACING_MD : 0 });
      }

      // 卡片内容
      if (this.content) {
        this.content();
      }
    }
    .width('100%')
    .padding(this.cardPadding)
    .margin(this.cardMargin)
    .backgroundColor(this.cardBackgroundColor)
    .borderRadius(this.cardBorderRadius)
    .shadow(this.getShadow())
    .onClick(() => {
      if (this.clickable && this.onCardClick) {
        this.onCardClick();
      }
    })
    .stateStyles({
      pressed: this.clickable ? {
        .backgroundColor(StyleConstants.BACKGROUND_HOVER)
        .scale({ x: 0.99, y: 0.99 })
      } : {},
      normal: {
        .backgroundColor(this.cardBackgroundColor)
        .scale({ x: 1, y: 1 })
      }
    })
    .animation({
      duration: 150,
      curve: Curve.EaseOut
    });
  }

  private getShadow(): ShadowOptions {
    switch (this.elevation) {
      case 'none': return {
        radius: 0,
        color: 'transparent',
        offsetX: 0,
        offsetY: 0
      };
      case 'small': return {
        radius: StyleConstants.SHADOW_SM.radius,
        color: StyleConstants.SHADOW_SM.color,
        offsetX: StyleConstants.SHADOW_SM.offsetX,
        offsetY: StyleConstants.SHADOW_SM.offsetY
      };
      case 'medium': return {
        radius: StyleConstants.SHADOW_MD.radius,
        color: StyleConstants.SHADOW_MD.color,
        offsetX: StyleConstants.SHADOW_MD.offsetX,
        offsetY: StyleConstants.SHADOW_MD.offsetY
      };
      case 'large': return {
        radius: StyleConstants.SHADOW_LG.radius,
        color: StyleConstants.SHADOW_LG.color,
        offsetX: StyleConstants.SHADOW_LG.offsetX,
        offsetY: StyleConstants.SHADOW_LG.offsetY
      };
      default: return {
        radius: 0,
        color: 'transparent',
        offsetX: 0,
        offsetY: 0
      };
    }
  }
}

// 标准化输入框组件
@Component
export struct UIInput {
  @Prop placeholder: string = '';
  @State inputValue: string = '';
  @Prop inputType: 'text' | 'password' | 'number' | 'email' = 'text';
  @Prop maxLength: number = 100;
  @Prop disabled: boolean = false;
  @Prop error: string = '';
  @Prop label: string = '';
  @Prop required: boolean = false;
  @Prop icon: string | Resource = '';

  onTextChange?: (value: string) => void;

  build() {
    Column() {
      // 标签
      if (this.label) {
        Row() {
          Text(this.label)
            .fontSize(StyleConstants.FONT_SIZE_BODY)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium);

          if (this.required) {
            Text(' *')
              .fontSize(StyleConstants.FONT_SIZE_BODY)
              .fontColor(StyleConstants.DANGER_COLOR);
          }
        }
        .width('100%')
        .margin({ bottom: StyleConstants.SPACING_SM });
      }

      // 输入框容器
      Row() {
        if (this.icon) {
          Text(this.getIconEmoji(this.icon))
            .fontSize(20)
            .fontColor(StyleConstants.TEXT_SECONDARY)
            .margin({ right: StyleConstants.SPACING_SM });
        }

        TextInput({
          placeholder: this.placeholder,
          text: this.inputValue
        })
        .layoutWeight(1)
        .backgroundColor('transparent')
        .border({ width: 0 })
        .fontSize(StyleConstants.FONT_SIZE_BODY)
        .fontColor(StyleConstants.TEXT_PRIMARY)
        .placeholderColor(StyleConstants.TEXT_PLACEHOLDER)
        .maxLength(this.maxLength)
        .type(this.getInputType())
        .enabled(!this.disabled)
        .onChange((value: string) => {
          this.inputValue = value;
          if (this.onTextChange) {
            this.onTextChange(value);
          }
        });
      }
      .width('100%')
      .height(StyleConstants.BUTTON_HEIGHT_MD)
      .padding({
        left: StyleConstants.SPACING_MD,
        right: StyleConstants.SPACING_MD
      })
      .backgroundColor(this.disabled ? StyleConstants.GRAY_100 : StyleConstants.BACKGROUND_INPUT)
      .borderRadius(StyleConstants.BORDER_RADIUS_MD)
      .border({
        width: 1,
        color: this.error ? StyleConstants.DANGER_COLOR : StyleConstants.GRAY_300,
        style: BorderStyle.Solid
      })
      .stateStyles({
        focused: {
          .border({
            width: 2,
            color: this.error ? StyleConstants.DANGER_COLOR : StyleConstants.PRIMARY_COLOR,
            style: BorderStyle.Solid
          })
        }
      });

      // 错误信息
      if (this.error) {
        Text(this.error)
          .fontSize(StyleConstants.FONT_SIZE_CAPTION)
          .fontColor(StyleConstants.DANGER_COLOR)
          .width('100%')
          .margin({ top: StyleConstants.SPACING_XS });
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%');
  }

  private getInputType(): InputType {
    switch (this.inputType) {
      case 'password': return InputType.Password;
      case 'number': return InputType.Number;
      case 'email': return InputType.Email;
      default: return InputType.Normal;
    }
  }

  private getIconEmoji(icon: string | Resource): string {
    // 简单的图标映射，可以扩展
    if (typeof icon === 'string') {
      return icon;
    }
    // 默认返回通用图标
    return '🔍';
  }
}

// 标准化分割线组件
@Component
export struct UIDivider {
  @Prop thickness: number = 1;
  @Prop color: string = StyleConstants.GRAY_200;
  @Prop dividerMargin: number = StyleConstants.SPACING_MD;

  build() {
    Divider()
      .strokeWidth(this.thickness)
      .color(this.color)
      .margin({ top: this.dividerMargin, bottom: this.dividerMargin });
  }
}

// 标准化空状态组件
@Component
export struct UIEmptyState {
  @Prop icon: string | Resource = IconConstants.STATUS_EMPTY;
  @Prop title: string = '暂无数据';
  @Prop description: string = '';
  @Prop actionText: string = '';

  onAction?: () => void;

  build() {
    Column() {
      Text(this.getIconEmoji(this.icon))
        .fontSize(28)
        .fontColor(StyleConstants.TEXT_PLACEHOLDER)
        .margin({ bottom: StyleConstants.SPACING_LG });

      Text(this.title)
        .fontSize(StyleConstants.FONT_SIZE_SUBTITLE)
        .fontColor(StyleConstants.TEXT_SECONDARY)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: StyleConstants.SPACING_SM });

      if (this.description) {
        Text(this.description)
          .fontSize(StyleConstants.FONT_SIZE_BODY)
          .fontColor(StyleConstants.TEXT_PLACEHOLDER)
          .textAlign(TextAlign.Center)
          .margin({ bottom: StyleConstants.SPACING_LG });
      }

      if (this.actionText && this.onAction) {
        UIButton({
          text: this.actionText,
          variant: 'outline',
          onButtonClick: this.onAction
        });
      }
    }
    .width('100%')
    .padding(StyleConstants.SPACING_XXL)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center);
  }

  private getIconEmoji(icon: string | Resource): string {
    // 简单的图标映射，可以扩展
    if (typeof icon === 'string') {
      return icon;
    }
    // 默认返回通用图标
    return '📦';
  }
}