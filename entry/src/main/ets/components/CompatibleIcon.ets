/**
 * 兼容的图标组件 - 简化版本
 * 使用表情符号替代复杂的SVG，解决ArkTS编译问题
 */

@Component
export struct CompatibleIcon {
  @Prop name: string = 'info';
  @Prop iconSize: number = 24;
  @Prop iconColor: string = '#333333';
  @Prop clickable: boolean = false;

  build() {
    Text(this.getEmojiIcon(this.name))
      .fontSize(this.iconSize)
      .fontColor(this.iconColor)
      .opacity(this.clickable ? 1 : 0.8);
  }

  private getEmojiIcon(name: string): string {
    const iconMap: Record<string, string> = {
      // 底部导航
      'home': '🏠',
      'menu': '📋',
      'plus-circle': '➕',
      'bar-chart': '📊',
      'user': '👤',

      // 功能图标
      'plus': '+',
      'edit': '✏️',
      'trash': '🗑️',
      'save': '💾',
      'arrow-left': '←',
      'search': '🔍',
      'settings': '⚙️',
      'bell': '🔔',
      'camera': '📷',
      'check-circle': '✅',
      'alert-circle': '⚠️',
      'x-circle': '❌',
      'refresh-cw': '🔄',
      'inbox': '📥',
      'apple': '🍎',
      'info': 'ℹ️',

      // 其他图标
      'back': '←',
      'close': '✕',
      'delete': '🗑️',
      'export': '📊',
      'location': '📍'
    };

    return iconMap[name] || 'ℹ️';
  }
}

@Component
export struct CompatibleStatusIcon {
  @Prop status: 'success' | 'warning' | 'error' | 'info' | 'loading' | 'empty' = 'info';
  @Prop iconSize: number = 24;
  @Prop showText: boolean = false;
  @Prop text: string = '';

  build() {
    Column() {
      // 状态图标
      Text(this.getStatusEmoji())
        .fontSize(this.iconSize)
        .fontColor(this.getStatusColor())
        .margin({ bottom: this.showText ? 4 : 0 });

      // 状态文本
      if (this.showText) {
        Text(this.getStatusText())
          .fontSize(12)
          .fontColor(this.getStatusColor())
          .fontWeight(FontWeight.Medium);
      }

      // 加载动画
      if (this.status === 'loading') {
        LoadingProgress()
          .width(this.iconSize)
          .height(this.iconSize)
          .color('#155DFC');
      }
    }
    .alignItems(HorizontalAlign.Center);
  }

  private getStatusEmoji(): string {
    const emojiMap: Record<string, string> = {
      'success': '✅',
      'warning': '⚠️',
      'error': '❌',
      'info': 'ℹ️',
      'loading': '⏳',
      'empty': '📭'
    };
    return emojiMap[this.status] || 'ℹ️';
  }

  private getStatusColor(): string {
    const colorMap: Record<string, string> = {
      'success': '#00A63E',
      'warning': '#E17100',
      'error': '#E7000B',
      'info': '#155DFC',
      'loading': '#155DFC',
      'empty': '#62748E'
    };
    return colorMap[this.status] || '#155DFC';
  }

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
}

@Component
export struct CompatibleCategoryIcon {
  @Prop category: string = '';
  @Prop iconSize: number = 24;
  @Prop showLabel: boolean = false;
  @Prop withBackground: boolean = false;

  build() {
    Column() {
      if (this.withBackground) {
        // 带背景的图标
        Stack() {
          Circle()
            .width(this.iconSize + 12)
            .height(this.iconSize + 12)
            .fill(this.getCategoryColor())
            .opacity(0.15);

          Text(this.getCategoryEmoji())
            .fontSize(this.iconSize)
            .fontColor(this.getCategoryColor());
        }
      } else {
        // 纯图标
        Text(this.getCategoryEmoji())
          .fontSize(this.iconSize)
          .fontColor(this.getCategoryColor());
      }

      // 标签
      if (this.showLabel) {
        Text(this.category)
          .fontSize(12)
          .fontColor(this.getCategoryColor())
          .fontWeight(FontWeight.Medium)
          .margin({ top: 4 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
    }
    .alignItems(HorizontalAlign.Center);
  }

  private getCategoryEmoji(): string {
    const emojiMap: Record<string, string> = {
      '食品': '🍎',
      '水果': '🍎',
      '蔬菜': '🥬',
      '肉类': '🥩',
      '饮料': '🥤',
      '零食': '🍿',
      '日用品': '🏠',
      '清洁用品': '🧹',
      '药品': '💊',
      '化妆品': '💄',
      '其他': '📦'
    };
    return emojiMap[this.category] || '📦';
  }

  private getCategoryColor(): string {
    const colorMap: Record<string, string> = {
      '食品': '#00A63E',
      '水果': '#00A63E',
      '蔬菜': '#00A63E',
      '肉类': '#E7000B',
      '饮料': '#155DFC',
      '零食': '#E17100',
      '日用品': '#155DFC',
      '清洁用品': '#155DFC',
      '药品': '#E17100',
      '化妆品': '#155DFC',
      '其他': '#62748E'
    };
    return colorMap[this.category] || '#62748E';
  }
}