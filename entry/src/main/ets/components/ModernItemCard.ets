/**
 * 现代化物品卡片组件
 * 基于Material Design 3设计规范
 */

import { Item, ItemStatus } from '../models/ItemModel';
import { formatRelativeTime, formatQuantity } from '../utils/DateUtils';
import { ModernColors, ModernTypography, ModernSpacing, ModernRadius, ModernShadows, ModernComponentStyles, ModernAnimations } from '../common/ModernDesignSystem';
import { ModernIconConstants } from "../common/ModernIconConstants";
import { CompatibleIcon } from "./CompatibleIcon";
import { CategoryIcon, StatusIcon, Icon } from './IconComponents';

@Component
export struct ModernItemCard {
  @Prop item: Item;
  @Prop showImage: boolean = true;
  @Prop compact: boolean = false;
  @Prop onTap?: () => void;

  aboutToAppear() {
    console.log('ModernItemCard: 渲染物品:', this.item.name, '状态:', this.item.status);
  }

  private getStatusColor(status: string): string {
    switch (status) {
      case 'normal':
      case 'sufficient':
        return ModernColors.SUCCESS;
      case 'warning':
      case 'low':
      case 'expiring_soon':
        return ModernColors.WARNING;
      case 'expired':
      case 'danger':
        return ModernColors.ERROR;
      case 'used_up':
        return ModernColors.ON_SURFACE_VARIANT;
      default:
        return ModernColors.ON_SURFACE_VARIANT;
    }
  }

  private getStatusText(status: string): string {
    const statusMap = {
      'normal': '正常',
      'sufficient': '充足',
      'warning': '低库存',
      'low': '不足',
      'expiring_soon': '即将过期',
      'expired': '已过期',
      'danger': '紧急',
      'used_up': '已用完'
    };
    return statusMap[status] || '未知';
  }

  private getExpiryInfo(): string {
    if (!this.item.expiryDate) return '';
    return formatRelativeTime(new Date(this.item.expiryDate));
  }

  build() {
    Column() {
      // 主内容区域
      if (this.compact) {
        this.CompactView();
      } else {
        this.StandardView();
      }
    }
    .width('100%')
    .backgroundColor(ModernColors.SURFACE)
    .borderRadius(ModernRadius.MD)
    .shadow(ModernShadows.LIGHT)
    .onClick(() => {
      if (this.onTap) {
        this.onTap();
      }
    });
  }

  @Builder CompactView() {
    Row() {
      // 左侧：分类图标
      CategoryIcon({
        category: this.item.category,
        iconSize: 'medium',
        showLabel: false,
        withBackground: true
      })
      .margin({ right: ModernSpacing.SM });

      // 中间：基本信息
      Column() {
        Text(this.item.name)
          .fontSize(ModernTypography.BODY_MEDIUM)
          .fontWeight(ModernTypography.WEIGHT_SEMI_BOLD)
          .fontColor(ModernColors.ON_SURFACE)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Row() {
          Text(`${formatQuantity(typeof this.item.quantity === 'string' ? parseFloat(this.item.quantity) : this.item.quantity, this.item.unit)}`)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .margin({ right: ModernSpacing.XS });

          Text(this.item.location)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 右侧：状态标签
      this.StatusBadge();
    }
    .width('100%')
    .padding(ModernSpacing.SM);
  }

  @Builder StandardView() {
    Column() {
      // 顶部：图片和基本信息
      Row() {
        if (this.showImage && (this.item.image || this.item.images?.length)) {
          this.ImageSection();
        } else {
          this.IconSection();
        }
        this.InfoSection();
      }
      .width('100%');

      Divider()
        .color(ModernColors.OUTLINE_VARIANT)
        .margin({ vertical: ModernSpacing.SM });

      // 底部：详细信息和操作
      this.DetailsSection();
    }
    .width('100%')
    .padding(ModernSpacing.MD);
  }

  @Builder ImageSection() {
    CompatibleIcon({ name: this.item.image || this.item.images?.[0], size: 80 })
      .borderRadius(ModernRadius.MD)
      .objectFit(ImageFit.Cover)
      .margin({ right: ModernSpacing.MD });
  }

  @Builder IconSection() {
    CategoryIcon({
      category: this.item.category,
      iconSize: 'large',
      showLabel: false,
      withBackground: true
    })
    .width(80)
    .height(80)
    .margin({ right: ModernSpacing.MD });
  }

  @Builder InfoSection() {
    Column() {
      // 名称和品牌
      Column() {
        Text(this.item.name)
          .fontSize(ModernTypography.TITLE_LARGE)
          .fontWeight(ModernTypography.WEIGHT_BOLD)
          .fontColor(ModernColors.ON_SURFACE)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        if (this.item.brand) {
          Text(this.item.brand)
            .fontSize(ModernTypography.BODY_MEDIUM)
            .fontColor(ModernColors.ON_SURFACE_VARIANT)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: ModernSpacing.XS });

      // 数量和位置
      Row() {
        Row() {
          CompatibleIcon({ name: IconConstants.ICON_TAG, size: 16,
            color: ModernColors.ON_SURFACE_VARIANT_MEDIUM
          })
          .margin({ right: ModernSpacing.XS });

          Text(`${formatQuantity(typeof this.item.quantity === 'string' ? parseFloat(this.item.quantity) : this.item.quantity, this.item.unit)}`)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM);
        }
        .margin({ right: ModernSpacing.SM });

        Row() {
          CompatibleIcon({ name: IconConstants.ICON_LOCATION, size: 16,
            color: ModernColors.ON_SURFACE_VARIANT_MEDIUM
          })
          .margin({ right: ModernSpacing.XS });

          Text(this.item.location)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT_MEDIUM)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
      }
      .flexWrap(FlexWrap.Wrap);

      // 状态标签
      this.StatusBadge();
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1);
  }

  @Builder StatusBadge() {
    Row() {
      if (this.item.status === 'expiring_soon' && this.item.expiryDate) {
        Text(this.getExpiryInfo())
          .fontSize(ModernTypography.LABEL_SMALL)
          .fontColor(this.getStatusColor(this.item.status));
      }

      Text(this.getStatusText(this.item.status))
        .fontSize(ModernTypography.LABEL_MEDIUM)
        .fontWeight(ModernTypography.WEIGHT_MEDIUM)
        .fontColor(this.getStatusColor(this.item.status))
        .padding({
          horizontal: ModernSpacing.SM,
          vertical: ModernSpacing.XS
        })
        .backgroundColor(this.getStatusColor(this.item.status) + '15')
        .borderRadius(ModernRadius.FULL);
    }
    .justifyContent(FlexAlign.End);
  }

  @Builder DetailsSection() {
    Column() {
      // 有效期信息
      if (this.item.expiryDate) {
        Row() {
          CompatibleIcon({ name: IconConstants.ICON_CALENDAR, size: 16,
            color: ModernColors.ON_SURFACE_VARIANT_MEDIUM
          })
          .margin({ right: ModernSpacing.XS });

          Text(`有效期: ${this.item.expiryDate}`)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT);

          Blank();

          Text(this.getExpiryInfo())
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(this.getStatusColor(this.item.status));
        }
        .width('100%')
        .margin({ bottom: ModernSpacing.XS });
      }

      // 价格信息
      if (this.item.price) {
        Row() {
          CompatibleIcon({ name: IconConstants.ICON_PRICE, size: 16,
            color: ModernColors.ON_SURFACE_VARIANT_MEDIUM
          })
          .margin({ right: ModernSpacing.XS });

          Text(`价格: ¥${this.item.price}`)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT);
        }
        .width('100%')
        .margin({ bottom: ModernSpacing.XS });
      }

      // 备注信息
      if (this.item.notes) {
        Row() {
          CompatibleIcon({ name: IconConstants.ICON_NOTE, size: 16,
            color: ModernColors.ON_SURFACE_VARIANT_MEDIUM
          })
          .margin({ right: ModernSpacing.XS });

          Text(this.item.notes)
            .fontSize(ModernTypography.BODY_SMALL)
            .fontColor(ModernColors.ON_SURFACE_VARIANT)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
        .width('100%');
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%');
  }
}