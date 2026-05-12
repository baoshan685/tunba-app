/**
 * 图标组件
 * 提供统一的图标渲染和使用规范
 */

import { StyleConstants } from '../common/StyleConstants';
import { AppIconConstants } from '../common/AppIconConstants';
import { CompatibleIcon } from "./CompatibleIcon";

// 图标属性接口
export interface IconProps {
  // 图标资源路径
  icon: string | Resource;
  // 图标尺寸
  size?: number | 'small' | 'medium' | 'large' | 'xlarge';
  // 图标颜色
  color?: string;
  // 是否可点击
  clickable?: boolean;
  // 点击回调
  onIconClick?: () => void;
  // 图标描述（用于无障碍）
  accessibilityLabel?: string;
  // 是否启用
  enabled?: boolean;
  // 透明度
  opacity?: number;
}

// 状态图标组件属性接口
export interface StatusIconProps extends Omit<IconProps, 'icon'> {
  // 状态类型
  status: 'success' | 'warning' | 'error' | 'info' | 'loading' | 'empty';
  // 是否显示文本
  showText?: boolean;
  // 自定义文本
  text?: string;
}

// 分类图标组件属性接口
export interface CategoryIconProps extends Omit<IconProps, 'icon'> {
  // 分类名称
  category: string;
  // 是否显示分类名称
  showLabel?: boolean;
  // 标签位置
  labelPosition?: 'top' | 'bottom' | 'left' | 'right';
  // 是否使用带背景的容器
  withBackground?: boolean;
}

@Component
export struct Icon {
  @Prop icon: string | Resource = '';
  @Prop iconSize: number | 'small' | 'medium' | 'large' | 'xlarge' = 'medium';
  @Prop color: string = '';
  @Prop clickable: boolean = false;
  @Prop isEnabled: boolean = true;
  @Prop iconOpacity: number = 1;

  onIconClick?: () => void;

  build() {
    Image(this.icon)
      .width(this.getIconSize())
      .height(this.getIconSize())
      .objectFit(ImageFit.Contain)
      .fillColor(this.color || StyleConstants.TEXT_PRIMARY)
      .opacity(this.isEnabled ? this.iconOpacity : 0.5)
      .hitTestBehavior(HitTestMode.None)
      .focusable(this.clickable && this.isEnabled);
  }

  // 获取图标尺寸
  private getIconSize(): number {
    if (typeof this.iconSize === 'number') {
      return this.iconSize;
    }
    const sizeMap: Record<string, number> = {
      'small': 16,
      'medium': 20,
      'large': 24,
      'xlarge': 28
    };
    return sizeMap[this.iconSize] || 20;
  }

}

@Component
export struct StatusIcon {
  @Prop status: 'success' | 'warning' | 'error' | 'info' | 'loading' | 'empty' = 'info';
  @Prop iconSize: number | 'small' | 'medium' | 'large' | 'xlarge' = 'medium';
  @Prop showText: boolean = false;
  @Prop text: string = '';
  @Prop clickable: boolean = false;
  @Prop isEnabled: boolean = true;
  @Prop iconOpacity: number = 1;

  onIconClick?: () => void;

  build() {
    Column() {
      // 状态图标
      CompatibleIcon({ name: this.getStatusIcon(), iconSize: this.getIconSizeNumber(),
        iconColor: this.getStatusColor(),
        clickable: this.clickable
      });

      // 状态文本
      if (this.showText) {
        Text(this.getStatusText())
          .fontSize(this.getTextSize())
          .fontColor(this.getStatusColor())
          .fontWeight(FontWeight.Medium)
          .margin({ top: 4 });
      }
    }
    .alignItems(HorizontalAlign.Center);
  }

  // 获取状态图标
  private getStatusIcon(): string {
    const iconMap: Record<string, string> = {
      'success': '✅',
      'warning': '⚠️',
      'error': '❌',
      'info': 'ℹ️',
      'loading': '⏳',
      'empty': '📭'
    };
    return iconMap[this.status] || 'ℹ️';
  }

  // 获取状态颜色
  private getStatusColor(): string {
    const colorMap: Record<string, string> = {
      'success': StyleConstants.SUCCESS_COLOR,
      'warning': StyleConstants.WARNING_COLOR,
      'error': StyleConstants.DANGER_COLOR,
      'info': StyleConstants.INFO_COLOR,
      'loading': StyleConstants.PRIMARY_COLOR,
      'empty': StyleConstants.TEXT_SECONDARY
    };
    return colorMap[this.status] || StyleConstants.TEXT_SECONDARY;
  }

  // 获取状态文本
  private getStatusText(): string {
    if (this.text) {
      return this.text;
    }

    const statusTextMap: Record<string, string> = {
      'success': '成功',
      'warning': '警告',
      'error': '错误',
      'info': '信息',
      'loading': '加载中',
      'empty': '暂无数据'
    };

    return statusTextMap[this.status] || '未知状态';
  }

  // 获取图标尺寸数值
  private getIconSizeNumber(): number {
    if (typeof this.iconSize === 'number') {
      return this.iconSize;
    }
    const sizeMap: Record<string, number> = {
      'small': AppIconConstants.ICON_SIZE_SM,
      'medium': AppIconConstants.ICON_SIZE_MD,
      'large': AppIconConstants.ICON_SIZE_LG,
      'xlarge': AppIconConstants.ICON_SIZE_XL
    };
    return sizeMap[this.iconSize] || AppIconConstants.ICON_SIZE_MD;
  }

  // 获取文本尺寸
  private getTextSize(): number {
    const sizeMap: Record<string, number> = {
      'small': 10,
      'medium': 12,
      'large': 14,
      'xlarge': 16
    };

    if (typeof this.iconSize === 'number') {
      return this.iconSize > 32 ? 16 : 12;
    }

    return sizeMap[this.iconSize] || 12;
  }
}

@Component
export struct CategoryIcon {
  @Prop category: string = '';
  @Prop iconSize: number | 'small' | 'medium' | 'large' | 'xlarge' = 'medium';
  @Prop showLabel: boolean = false;
  @Prop labelPosition: 'top' | 'bottom' | 'left' | 'right' = 'bottom';
  @Prop clickable: boolean = false;
  @Prop isEnabled: boolean = true;
  @Prop iconOpacity: number = 1;
  @Prop withBackground: boolean = false;

  onIconClick?: () => void;

  build() {
    if (this.labelPosition === 'left' || this.labelPosition === 'right') {
      Row() {
        if (this.labelPosition === 'left') {
          this.LabelText();
        }

        this.CategoryIconCore();

        if (this.labelPosition === 'right') {
          this.LabelText();
        }
      }
      .alignItems(VerticalAlign.Center);
    } else {
      Column() {
        if (this.labelPosition === 'top') {
          this.LabelText();
        }

        this.CategoryIconCore();

        if (this.labelPosition === 'bottom') {
          this.LabelText();
        }
      }
      .alignItems(HorizontalAlign.Center);
    }
  }

  @Builder CategoryIconCore() {
    if (this.withBackground) {
      Row() {
        CompatibleIcon({ name: this.getCategoryEmoji(), iconSize: this.getIconSizeNumber(),
          clickable: this.clickable
        });
      }
      .width(this.getContainerSize())
      .height(this.getContainerSize())
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(StyleConstants.getCategoryColor(this.category) + '20')
      .borderRadius(this.getContainerSize() / 2);
    } else {
      CompatibleIcon({ name: this.getCategoryEmoji(), iconSize: this.getIconSizeNumber(),
        clickable: this.clickable
      });
    }
  }

  // 获取分类表情符号
  private getCategoryEmoji(): string {
    const emojiMap: Record<string, string> = {
      '食品': '🍎',
      '日用品': '🧴',
      '清洁用品': '🧹',
      '药品': '💊',
      '护肤品': '🧴',
      '化妆品': '💄',
      '其他': '📦',
      'food': '🍎',
      'daily': '🧴',
      'cleaning': '🧹',
      'medicine': '💊',
      'skincare': '🧴',
      'cosmetics': '💄',
      'other': '📦'
    };
    return emojiMap[this.category] || '📦';
  }

  @Builder LabelText() {
    if (this.showLabel) {
      Text(this.category)
        .fontSize(this.getLabelSize())
        .fontColor(StyleConstants.TEXT_SECONDARY)
        .fontWeight(FontWeight.Medium)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
    }
  }

  // 获取标签尺寸
  private getLabelSize(): number {
    const sizeMap: Record<string, number> = {
      'small': 10,
      'medium': 12,
      'large': 14,
      'xlarge': 16
    };

    if (typeof this.iconSize === 'number') {
      return this.iconSize > 32 ? 16 : 12;
    }

    return sizeMap[this.iconSize] || 12;
  }

  // 获取图标尺寸数值
  private getIconSizeNumber(): number {
    if (typeof this.iconSize === 'number') {
      return this.iconSize;
    }
    const sizeMap: Record<string, number> = {
      'small': AppIconConstants.ICON_SIZE_SM,
      'medium': AppIconConstants.ICON_SIZE_MD,
      'large': AppIconConstants.ICON_SIZE_LG,
      'xlarge': AppIconConstants.ICON_SIZE_XL
    };
    return sizeMap[this.iconSize] || AppIconConstants.ICON_SIZE_MD;
  }

  // 获取容器尺寸
  private getContainerSize(): number {
    const map: Record<string, number> = {
      'small': 28,
      'medium': 36,
      'large': 44,
      'xlarge': 56
    };
    if (typeof this.iconSize === 'number') {
      return Math.max(this.iconSize + 12, 28);
    }
    return map[this.iconSize] || 36;
  }
}
