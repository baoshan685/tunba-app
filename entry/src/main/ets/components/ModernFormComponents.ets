/**
 * 现代化表单组件
 * 基于Material Design 3设计规范
 */

import { ModernColors, ModernTypography, ModernSpacing, ModernRadius, ModernShadows } from '../common/ModernDesignSystem';
import { StyleConstants } from '../common/StyleConstants';

// 现代化输入框组件
@Component
export struct ModernTextInput {
  @Prop label?: string;
  @Prop placeholder?: string;
  @Prop text: string;
  @Prop required?: boolean;
  @Prop error?: string;
  @Prop type?: 'text' | 'password' | 'number' | 'date';
  @Prop maxLength?: number;
  @Prop icon?: string;
  @Prop helperText?: string;
  @Prop disabled?: boolean;
  @Prop multiline?: boolean;
  @Prop maxLines?: number;
  @Prop onChange?: (value: string) => void;

  @State private showPassword: boolean = false;
  @State private charCount: number = 0;

  aboutToAppear() {
    this.charCount = this.text.length;
  }

  private handleTextChange(value: string) {
    this.charCount = value.length;
    if (this.onChange) {
      this.onChange(value);
    }
  }

  private getInputBorder() {
    if (this.error) {
      return {
        borderWidth: 1,
        borderColor: ModernColors.ERROR,
        backgroundColor: ModernColors.ERROR_CONTAINER + '30'
      };
    } else {
      return {
        borderWidth: 1,
        borderColor: ModernColors.OUTLINE,
        backgroundColor: ModernColors.SURFACE_CONTAINER
      };
    }
  }

  build() {
    Column() {
      // 标签
      if (this.label) {
        Row() {
          Text(this.label)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE);

          if (this.required) {
            Text(' *')
              .fontSize(ModernTypography.BODY_SMALL)
              .fontWeight(ModernTypography.WEIGHT_BOLD)
              .fontColor(ModernColors.ERROR);
          }
        }
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.XS });
      }

      // 输入框容器
      Row() {
        // 左侧图标
        if (this.icon) {
          // 这里需要根据你的图标组件来显示
          Text('📋') // 占位图标
            .fontSize(ModernTypography.BODY_MEDIUM)
            .margin({ right: ModernSpacing.SM });
        }

        // 输入框
        if (this.multiline) {
          TextArea({
            placeholder: this.placeholder,
            text: this.text
          })
            .fontSize(ModernTypography.BODY_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE)
            .backgroundColor('transparent')
            .layoutWeight(1)
            .maxLength(this.maxLength || 1000)
            .maxLines(this.maxLines || 5)
            .onChange((value: string) => this.handleTextChange(value));
        } else {
          TextInput({
            placeholder: this.placeholder,
            text: this.text,
            type: this.type === 'password' && !this.showPassword ? InputType.Password : InputType.Normal
          })
            .fontSize(ModernTypography.BODY_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE)
            .backgroundColor('transparent')
            .layoutWeight(1)
            .maxLength(this.maxLength || 100)
            .onChange((value: string) => this.handleTextChange(value));
        }

        // 密码显示/隐藏按钮
        if (this.type === 'password') {
          Button() {
            Text(this.showPassword ? '👁️' : '👁️‍🗨️')
              .fontSize(ModernTypography.BODY_MEDIUM);
          }
          .width(32)
          .height(32)
          .backgroundColor('transparent')
          .onClick(() => {
            this.showPassword = !this.showPassword;
          });
        }
      }
      .width('100%')
      .padding(ModernSpacing.MD)
      .backgroundColor(this.getInputBorder().backgroundColor)
      .borderRadius(ModernRadius.MD)
      .border({
        width: this.getInputBorder().borderWidth,
        color: this.getInputBorder().borderColor
      });

      // 底部信息行
      Row() {
        // 错误信息
        if (this.error) {
          Text(this.error)
            .fontSize(ModernTypography.LABEL_SMALL)
            .fontColor(ModernColors.ERROR)
            .layoutWeight(1);
        }

        // 帮助文本
        if (this.helperText && !this.error) {
          Text(this.helperText)
            .fontSize(ModernTypography.LABEL_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .layoutWeight(1);
        }

        // 字符计数
        if (this.maxLength) {
          Text(`${this.charCount}/${this.maxLength}`)
            .fontSize(ModernTypography.LABEL_SMALL)
            .fontColor(this.charCount > this.maxLength * 0.9 ? ModernColors.WARNING : ModernColors.ON_SURFACE_VARIANT_MEDIUM);
        }
      }
      .width('100%')
      .margin({ top: ModernSpacing.XS });
    }
    .width('100%');
  }
}

// 现代化选择器组件
@Component
export struct ModernSelect {
  @Prop label?: string;
  @Prop placeholder?: string;
  @Prop value: string;
  @Prop required?: boolean;
  @Prop error?: string;
  @Prop options: Array<{ label: string; value: string; disabled?: boolean }>;
  @Prop helperText?: string;
  @Prop disabled?: boolean;
  @Prop onChange?: (value: string) => void;

  @State private showDropdown: boolean = false;

  private getSelectedLabel() {
    const option = this.options.find(opt => opt.value === this.value);
    return option ? option.label : this.placeholder;
  }

  build() {
    Column() {
      // 标签
      if (this.label) {
        Row() {
          Text(this.label)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontWeight(ModernTypography.WEIGHT_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE);

          if (this.required) {
            Text(' *')
              .fontSize(ModernTypography.BODY_SMALL)
              .fontWeight(ModernTypography.WEIGHT_BOLD)
              .fontColor(ModernColors.ERROR);
          }
        }
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.XS });
      }

      // 选择器容器
      Stack() {
        // 选择器按钮
        Button() {
          Row() {
            Text(this.getSelectedLabel())
              .fontSize(ModernTypography.BODY_MEDIUM)
              .fontColor(this.value ? ModernColors.ON_SURFACE : ModernColors.ON_SURFACE_VARIANT)
              .layoutWeight(1)
              .textAlign(TextAlign.Start);

            Text('▼')
              .fontSize(ModernTypography.BODY_SMALL)
              .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM);
          }
          .width('100%');
        }
        .width('100%')
        .padding(ModernSpacing.MD)
        .backgroundColor(ModernColors.SURFACE_CONTAINER)
        .borderRadius(ModernRadius.MD)
        .border({
          width: 1,
          color: this.error ? ModernColors.ERROR : ModernColors.OUTLINE
        })
        .onClick(() => {
          if (!this.disabled) {
            this.showDropdown = !this.showDropdown;
          }
        });

        // 下拉菜单
        if (this.showDropdown && !this.disabled) {
          Column() {
            ForEach(this.options, (option: { label: string; value: string; disabled?: boolean }) => {
              Button(option.label)
                .fontSize(ModernTypography.BODY_MEDIUM)
                .fontColor(option.disabled ? ModernColors.ON_SURFACE_VARIANT_MEDIUM : ModernColors.ON_SURFACE)
                .backgroundColor(option.value === this.value ? ModernColors.PRIMARY_CONTAINER : 'transparent')
                .borderRadius(ModernRadius.SM)
                .padding({
                  horizontal: ModernSpacing.MD,
                  vertical: ModernSpacing.SM
                })
                .width('100%')
                .alignSelf(ItemAlign.Start)
                .onClick(() => {
                  if (!option.disabled && this.onChange) {
                    this.onChange(option.value);
                  }
                  this.showDropdown = false;
                });
            });
          }
          .width('100%')
          .maxHeight(200)
          .backgroundColor(ModernColors.SURFACE)
          .borderRadius(ModernRadius.MD)
          .shadow(ModernShadows.MEDIUM)
          .padding(ModernSpacing.SM)
          .zIndex(1);
        }
      }
      .width('100%');

      // 底部信息行
      Row() {
        // 错误信息
        if (this.error) {
          Text(this.error)
            .fontSize(ModernTypography.LABEL_SMALL)
            .fontColor(ModernColors.ERROR)
            .layoutWeight(1);
        }

        // 帮助文本
        if (this.helperText && !this.error) {
          Text(this.helperText)
            .fontSize(ModernTypography.LABEL_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .layoutWeight(1);
        }
      }
      .width('100%')
      .margin({ top: ModernSpacing.XS });
    }
    .width('100%');
  }
}

// 现代化按钮组件
@Component
export struct ModernButton {
  @Prop label: string;
  @Prop type?: 'primary' | 'secondary' | 'outline' | 'ghost' | 'danger';
  @Prop size?: 'small' | 'medium' | 'large';
  @Prop disabled?: boolean;
  @Prop loading?: boolean;
  @Prop icon?: string;
  @Prop fullWidth?: boolean;
  @Prop onClick?: () => void;

  private getButtonStyles() {
    const sizeStyles = {
      small: {
        height: 32,
        fontSize: ModernTypography.LABEL_MEDIUM,
        padding: { horizontal: ModernSpacing.MD }
      },
      medium: {
        height: 44,
        fontSize: ModernTypography.BODY_MEDIUM,
        padding: { horizontal: ModernSpacing.LG }
      },
      large: {
        height: 52,
        fontSize: ModernTypography.TITLE_MEDIUM,
        padding: { horizontal: ModernSpacing.XL }
      }
    };

    const typeStyles = {
      primary: {
        backgroundColor: ModernColors.PRIMARY,
        fontColor: ModernColors.ON_PRIMARY,
        borderColor: 'transparent'
      },
      secondary: {
        backgroundColor: ModernColors.SECONDARY,
        fontColor: ModernColors.ON_SECONDARY,
        borderColor: 'transparent'
      },
      outline: {
        backgroundColor: 'transparent',
        fontColor: ModernColors.PRIMARY,
        borderColor: ModernColors.PRIMARY
      },
      ghost: {
        backgroundColor: 'transparent',
        fontColor: ModernColors.ON_SURFACE,
        borderColor: 'transparent'
      },
      danger: {
        backgroundColor: ModernColors.ERROR,
        fontColor: ModernColors.ON_ERROR,
        borderColor: 'transparent'
      }
    };

    const currentSize = sizeStyles[this.size || 'medium'];
    const currentType = typeStyles[this.type || 'primary'];

    return {
      ...currentSize,
      ...currentType,
      borderRadius: this.size === 'small' ? ModernRadius.SM : ModernRadius.LG,
      shadow: this.type === 'primary' || this.type === 'secondary' ? ModernShadows.LIGHT : ModernShadows.NONE
    };
  }

  build() {
    Button() {
      if (this.loading) {
        // 加载动画
        Row() {
          Text('⏳')
            .fontSize(this.getButtonStyles().fontSize)
            .margin({ right: ModernSpacing.XS });
          Text('处理中...')
            .fontSize(this.getButtonStyles().fontSize)
            .fontColor(this.getButtonStyles().fontColor);
        }
      } else {
        Row() {
          // 图标
          if (this.icon) {
            Text(this.icon)
              .fontSize(this.getButtonStyles().fontSize)
              .margin({ right: ModernSpacing.XS });
          }

          // 标签
          Text(this.label)
            .fontSize(this.getButtonStyles().fontSize)
            .fontColor(this.getButtonStyles().fontColor);
        }
      }
    }
    .width(this.fullWidth ? '100%' : 'auto')
    .height(this.getButtonStyles().height)
    .backgroundColor(this.disabled ? ModernColors.SURFACE_CONTAINER : this.getButtonStyles().backgroundColor)
    .borderRadius(this.getButtonStyles().borderRadius)
    .shadow(this.getButtonStyles().shadow)
    .border({
      width: this.type === 'outline' ? 1 : 0,
      color: this.getButtonStyles().borderColor
    })
    .onClick(() => {
      if (!this.disabled && !this.loading && this.onClick) {
        this.onClick();
      }
    })
    .enabled(!this.disabled && !this.loading);
  }
}