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
            .fontSize(12)
            .fontColor('#6B7280')
            .margin({ bottom: 4 });

          Text(this.value.toString())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937');

          if (this.subtitle) {
            Text(this.subtitle)
              .fontSize(10)
              .fontColor('#9CA3AF')
              .margin({ top: 2 });
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        // 图标
        if (typeof this.icon === 'string') {
          Text(this.icon)
            .fontSize(24)
            .fontColor(this.color);
        } else {
          Image(this.icon)
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain);
        }
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center);
    }
    .height(80)
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .border({ width: 1, color: '#E5E7EB' });
  }
}