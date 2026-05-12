import { StyleConstants } from '../common/StyleConstants';
import { Icon } from './IconComponents';
import { AppIconConstants } from "../common/AppIconConstants";
import { CompatibleIcon } from "./CompatibleIcon";

@Component
export struct StatsCard {
  @Prop title: string;
  @Prop value: string | number;
  @Prop subtitle: string = '';
  @Prop icon: Resource | string;
  @Prop color: string;

  build() {
    Column() {
      Row() {
        Column() {
          Text(this.title)
            .fontSize(StyleConstants.FONT_SIZE_CAPTION)
            .fontColor(StyleConstants.TEXT_SECONDARY)
            .margin({ bottom: StyleConstants.SPACING_XS });

          Text(this.value.toString())
            .fontSize(StyleConstants.FONT_SIZE_LARGE)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY);

          if (this.subtitle) {
            Text(this.subtitle)
              .fontSize(StyleConstants.FONT_SIZE_SMALL)
              .fontColor(StyleConstants.TEXT_PLACEHOLDER)
              .margin({ top: StyleConstants.SPACING_XS });
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 图标（带色块背景以增强识别度）
        Row() {
          // 处理不同类型的图标
          if (typeof this.icon === 'string') {
            // 表情符号图标
            if (this.icon.length <= 2) {
              Text(this.icon)
                .fontSize(24)
                .fontColor(this.color);
            } else {
              Text('📊')
                .fontSize(24)
                .fontColor(this.color);
            }
          } else {
            // Resource 类型图标
            Image(this.icon)
              .width(24)
              .height(24)
              .fillColor(this.color);
          }
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .backgroundColor(this.color + '20')
        .borderRadius(20)
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center);
    }
    .height(80)
    .padding(StyleConstants.SPACING_MD)
    .backgroundColor(StyleConstants.BACKGROUND_CARD)
    .borderRadius(StyleConstants.BORDER_RADIUS_MD)
    .border({ width: 1, color: StyleConstants.GRAY_200 })
    .shadow(StyleConstants.SHADOW_SM);
  }
}