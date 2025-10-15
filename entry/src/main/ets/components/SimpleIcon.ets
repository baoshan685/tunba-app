/**
 * 简化的图标组件
 * 基于SVG路径的轻量级图标组件
 */

import { getSvgPath, IconSize } from '../common/SimpleIconSystem';

@Component
export struct SimpleIcon {
  @Prop name: string = 'info';
  @Prop size: number | IconSize = IconSize.MD;
  @Prop color: string = '#333333';
  @Prop strokeWidth: number = 2;

  aboutToAppear() {
    // 自动设置默认颜色
    if (!this.color) {
      this.color = '#333333';
    }
  }

  build() {
    Shape() {
      Path()
        .commands(getSvgPath(this.name))
        .fill('none')
        .stroke(this.color)
        .strokeWidth(this.strokeWidth)
        .strokeLineCap(LineCap.Round)
        .strokeLineJoin(LineJoin.Round);
    }
    .viewBox({ x: 0, y: 0, width: 24, height: 24 })
    .width(this.getSizeValue())
    .height(this.getSizeValue());
  }

  private getSizeValue(): number {
    if (typeof this.size === 'number') {
      return this.size;
    }
    return this.size;
  }
}