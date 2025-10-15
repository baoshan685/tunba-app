/**
 * 图标系统展示页面
 * 展示新图标系统的各种使用方法和效果
 */

import { CompatibleIcon } from "../components/CompatibleIcon";
import { ModernIconConstants } from "../common/ModernIconConstants";
import { ModernColors, ModernSpacing, ModernRadius } from '../common/ModernDesignSystem';

@Entry
@Component
struct IconShowcase {
  @State selectedCategory: string = 'all';
  @State searchTerm: string = '';
  @State selectedIcon: IconName = 'home';
  @State iconSize: IconSize = IconSize.MD;
  @State iconColor: string = ModernColors.BRAND_PRIMARY;

  // 图标分类
  private categories = [
    { id: 'all', name: '全部图标', count: 100 },
    { id: 'navigation', name: '导航图标', count: 20 },
    { id: 'actions', name: '操作图标', count: 30 },
    { id: 'status', name: '状态图标', count: 15 },
    { id: 'category', name: '分类图标', count: 25 },
    { id: 'media', name: '媒体图标', count: 10 }
  ];

  // 常用图标列表
  private commonIcons: IconName[] = [
    'home', 'search', 'plus', 'edit', 'delete', 'save', 'cancel',
    'arrow-left', 'arrow-right', 'arrow-up', 'arrow-down',
    'check-circle', 'x-circle', 'alert-circle', 'info',
    'camera', 'image', 'video', 'mic',
    'heart', 'star', 'bookmark', 'flag',
    'settings', 'menu', 'more-horizontal', 'more-vertical'
  ];

  // 分类图标示例
  private categoryExamples = [
    '食品', '水果', '蔬菜', '肉类', '饮料', '零食',
    '日用品', '清洁用品', '药品', '化妆品',
    '电子产品', '服装', '书籍', '其他'
  ];

  // 状态示例
  private statusExamples = [
    { status: 'success', label: '成功状态' },
    { status: 'warning', label: '警告状态' },
    { status: 'error', label: '错误状态' },
    { status: 'info', label: '信息状态' },
    { status: 'loading', label: '加载状态' },
    { status: 'empty', label: '空状态' }
  ];

  aboutToAppear() {
    console.log('图标系统展示页面加载完成');
  }

  build() {
    Scroll() {
      Column() {
        // 页面标题
        this.HeaderSection();

        // 搜索和筛选
        this.SearchAndFilterSection();

        // 图标展示区域
        this.IconDisplaySection();

        // 分类图标展示
        this.CategoryIconSection();

        // 状态图标展示
        this.StatusIconSection();

        // 动画图标展示
        this.AnimatedIconSection();

        // 使用示例
        this.UsageExamplesSection();

        // 性能优化建议
        this.PerformanceTipsSection();
      }
      .padding(ModernSpacing.MD)
      .spacing(ModernSpacing.LG);
    }
    .backgroundColor(ModernColors.BACKGROUND_PAGE)
    .scrollBar(BarState.Off);
  }

  @Builder HeaderSection() {
    Column() {
      Text('图标系统展示')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(ModernColors.TEXT_PRIMARY)
        .margin({ bottom: ModernSpacing.SM });

      Text('基于 Lucide Icons 的免费图标库')
        .fontSize(16)
        .fontColor(ModernColors.TEXT_SECONDARY)
        .margin({ bottom: ModernSpacing.MD });

      Row() {
        Text("📋");
        Text('MIT 许可证')
          .fontSize(14)
          .fontColor(ModernColors.TEXT_SECONDARY)
          .margin({ left: ModernSpacing.XS });
      }
    }
    .alignItems(HorizontalAlign.Center);
  }

  @Builder SearchAndFilterSection() {
    Column() {
      // 搜索框
      Row() {
        Text("📋");
        TextInput({ placeholder: '搜索图标...' })
          .layoutWeight(1)
          .height(40)
          .fontSize(14)
          .backgroundColor(ModernColors.SURFACE_SECONDARY)
          .borderRadius(ModernRadius.MD)
          .margin({ left: ModernSpacing.SM });
      }
      .padding(ModernSpacing.SM)
      .backgroundColor(ModernColors.SURFACE_SECONDARY)
      .borderRadius(ModernRadius.MD)
      .margin({ bottom: ModernSpacing.MD });

      // 分类筛选
      Scroll() {
        Row() {
          ForEach(this.categories, (category) => {
            Button(category.name)
              .fontSize(12)
              .fontColor(this.selectedCategory === category.id ?
                ModernColors.TEXT_WHITE : ModernColors.TEXT_SECONDARY)
              .backgroundColor(this.selectedCategory === category.id ?
                ModernColors.BRAND_PRIMARY : ModernColors.SURFACE_TERTIARY)
              .padding({ left: ModernSpacing.MD, right: ModernSpacing.MD })
              .height(32)
              .borderRadius(ModernRadius.FULL)
              .margin({ right: ModernSpacing.SM })
              .onClick(() => {
                this.selectedCategory = category.id;
              });
          });
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off);
    }
  }

  @Builder IconDisplaySection() {
    Column() {
      Text('常用图标展示')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(ModernColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      // 图标网格
      Grid() {
        ForEach(this.commonIcons, (iconName: IconName) => {
          GridItem() {
            this.IconCard(iconName);
          };
        });
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
      .rowsGap(ModernSpacing.SM)
      .columnsGap(ModernSpacing.SM)
      .height(200)
      .width('100%');

      // 尺寸调节器
      this.SizeControlSection();

      // 颜色选择器
      this.ColorPickerSection();
    }
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE_PRIMARY)
    .borderRadius(ModernRadius.MD);
  }

  @Builder IconCard(iconName: IconName) {
    Column() {
      CompatibleIcon({
        name: iconName,
        size: this.iconSize,
        color: this.iconColor,
        clickable: true,
        onClick: () => {
          this.selectedIcon = iconName;
          console.log('选中图标:', iconName);
        }
      })
      .padding(ModernSpacing.SM);

      Text(iconName)
        .fontSize(10)
        .fontColor(ModernColors.TEXT_TERTIARY)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
    }
    .padding(ModernSpacing.SM)
    .backgroundColor(this.selectedIcon === iconName ?
      ModernColors.BRAND_PRIMARY + '15' : ModernColors.SURFACE_SECONDARY)
    .borderRadius(ModernRadius.MD)
    .border({
      width: 1,
      color: this.selectedIcon === iconName ?
        ModernColors.BRAND_PRIMARY : ModernColors.OUTLINE
    })
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      this.selectedIcon = iconName;
    });
  }

  @Builder SizeControlSection() {
    Column() {
      Text('图标尺寸')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(ModernColors.TEXT_SECONDARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.SM });

      Row() {
        ForEach([
          { size: IconSize.XS, label: 'XS' },
          { size: IconSize.SM, label: 'SM' },
          { size: IconSize.MD, label: 'MD' },
          { size: IconSize.LG, label: 'LG' },
          { size: IconSize.XL, label: 'XL' }
        ], (item) => {
          Button(item.label)
            .fontSize(12)
            .fontColor(this.iconSize === item.size ?
              ModernColors.TEXT_WHITE : ModernColors.TEXT_SECONDARY)
            .backgroundColor(this.iconSize === item.size ?
              ModernColors.BRAND_PRIMARY : ModernColors.SURFACE_TERTIARY)
            .width(40)
            .height(28)
            .borderRadius(ModernRadius.SM)
            .margin({ right: ModernSpacing.XS })
            .onClick(() => {
              this.iconSize = item.size;
            });
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround);
    }
    .margin({ top: ModernSpacing.MD });
  }

  @Builder ColorPickerSection() {
    Column() {
      Text('图标颜色')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(ModernColors.TEXT_SECONDARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.SM });

      Row() {
        ForEach([
          { color: ModernColors.BRAND_PRIMARY, name: 'Primary' },
          { color: ModernColors.SUCCESS, name: 'Success' },
          { color: ModernColors.WARNING, name: 'Warning' },
          { color: ModernColors.DANGER, name: 'Danger' },
          { color: ModernColors.INFO, name: 'Info' },
          { color: ModernColors.TEXT_PRIMARY, name: 'Text' }
        ], (item) => {
          Button()
            .width(32)
            .height(32)
            .backgroundColor(item.color)
            .borderRadius(ModernRadius.FULL)
            .border({
              width: this.iconColor === item.color ? 2 : 0,
              color: ModernColors.TEXT_PRIMARY
            })
            .margin({ right: ModernSpacing.XS })
            .onClick(() => {
              this.iconColor = item.color;
            });
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround);
    }
    .margin({ top: ModernSpacing.MD });
  }

  @Builder CategoryIconSection() {
    Column() {
      Text('分类图标')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(ModernColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      Grid() {
        ForEach(this.categoryExamples, (category) => {
          GridItem() {
            CategoryIcon({
              category: category,
              size: IconSize.MD,
              showLabel: true,
              withBackground: true,
              clickable: true,
              onClick: () => {
                console.log('点击分类:', category);
              }
            });
          };
        });
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .rowsGap(ModernSpacing.MD)
      .columnsGap(ModernSpacing.MD);
    }
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE_PRIMARY)
    .borderRadius(ModernRadius.MD);
  }

  @Builder StatusIconSection() {
    Column() {
      Text('状态图标')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(ModernColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      Row() {
        ForEach(this.statusExamples, (statusItem) => {
          Column() {
            StatusIcon({
              status: statusItem.status,
              size: IconSize.LG,
              showText: true,
              text: statusItem.label,
              clickable: true,
              onClick: () => {
                console.log('点击状态:', statusItem.status);
              }
            });
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center);
        });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround);
    }
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE_PRIMARY)
    .borderRadius(ModernRadius.MD);
  }

  @Builder AnimatedIconSection() {
    Column() {
      Text('动画图标')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(ModernColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      Row() {
        // 加载动画图标
        Column() {
          AnimatedIcon({
            name: 'refresh-cw',
            size: IconSize.XL,
            color: ModernColors.BRAND_PRIMARY,
            autoRotate: true,
            clickable: true,
            onClick: () => {
              console.log('点击加载图标');
            }
          });
          Text('加载动画')
            .fontSize(12)
            .fontColor(ModernColors.TEXT_SECONDARY)
            .margin({ top: ModernSpacing.XS });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center);

        // 点击动画图标
        Column() {
          AnimatedIcon({
            name: 'heart',
            size: IconSize.XL,
            color: ModernColors.DANGER,
            animateOnClick: true,
            clickable: true,
            onClick: () => {
              console.log('点击爱心图标');
            }
          });
          Text('点击动画')
            .fontSize(12)
            .fontColor(ModernColors.TEXT_SECONDARY)
            .margin({ top: ModernSpacing.XS });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center);

        // 普通动画图标
        Column() {
          AnimatedIcon({
            name: 'star',
            size: IconSize.XL,
            color: ModernColors.WARNING,
            animateOnClick: true,
            clickable: true,
            onClick: () => {
              console.log('点击星星图标');
            }
          });
          Text('星标动画')
            .fontSize(12)
            .fontColor(ModernColors.TEXT_SECONDARY)
            .margin({ top: ModernSpacing.XS });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center);
      }
      .width('100%');
    }
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE_PRIMARY)
    .borderRadius(ModernRadius.MD);
  }

  @Builder UsageExamplesSection() {
    Column() {
      Text('使用示例')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(ModernColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      // 按钮示例
      Row() {
        Button() {
          Row() {
            Text("📋");
            Text('添加物品')
              .fontSize(14)
              .fontColor(ModernColors.TEXT_WHITE)
              .margin({ left: ModernSpacing.XS });
          }
        }
        .backgroundColor(ModernColors.SUCCESS)
        .borderRadius(ModernRadius.MD)
        .padding({ left: ModernSpacing.MD, right: ModernSpacing.MD });

        Button() {
          Row() {
            Text("📋");
            Text('编辑')
              .fontSize(14)
              .fontColor(ModernColors.TEXT_WHITE)
              .margin({ left: ModernSpacing.XS });
          }
        }
        .backgroundColor(ModernColors.BRAND_PRIMARY)
        .borderRadius(ModernRadius.MD)
        .padding({ left: ModernSpacing.MD, right: ModernSpacing.MD })
        .margin({ left: ModernSpacing.SM });

        Button() {
          Row() {
            Text("📋");
            Text('删除')
              .fontSize(14)
              .fontColor(ModernColors.TEXT_WHITE)
              .margin({ left: ModernSpacing.XS });
          }
        }
        .backgroundColor(ModernColors.DANGER)
        .borderRadius(ModernRadius.MD)
        .padding({ left: ModernSpacing.MD, right: ModernSpacing.MD })
        .margin({ left: ModernSpacing.SM });
      }
      .width('100%')
      .justifyContent(FlexAlign.Start);

      // 列表项示例
      Column() {
        this.ListItemExample('物品1', '食品', 'normal');
        this.ListItemExample('物品2', '药品', 'expiring');
        this.ListItemExample('物品3', '化妆品', 'expired');
      }
      .margin({ top: ModernSpacing.MD });
    }
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE_PRIMARY)
    .borderRadius(ModernRadius.MD);
  }

  @Builder ListItemExample(name: string, category: string, status: string) {
    Row() {
      CategoryIcon({
        category: category,
        size: IconSize.MD,
        withBackground: true
      })
      .margin({ right: ModernSpacing.MD });

      Column() {
        Text(name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(ModernColors.TEXT_PRIMARY)
          .alignSelf(ItemAlign.Start);

        Text(category)
          .fontSize(12)
          .fontColor(ModernColors.TEXT_SECONDARY)
          .alignSelf(ItemAlign.Start);
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      StatusIcon({
        status: status,
        size: IconSize.SM
      });
    }
    .width('100%')
    .padding(ModernSpacing.SM)
    .backgroundColor(ModernColors.SURFACE_SECONDARY)
    .borderRadius(ModernRadius.MD)
    .margin({ bottom: ModernSpacing.SM });
  }

  @Builder PerformanceTipsSection() {
    Column() {
      Text('性能优化建议')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(ModernColors.TEXT_PRIMARY)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: ModernSpacing.MD });

      ForEach(ModernIconConstants.getPerformanceTips(), (tip) => {
        Row() {
          Text("📋");
          Text(tip)
            .fontSize(12)
            .fontColor(ModernColors.TEXT_SECONDARY)
            .margin({ left: ModernSpacing.XS });
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .margin({ bottom: ModernSpacing.XS });
      });
    }
    .padding(ModernSpacing.MD)
    .backgroundColor(ModernColors.SURFACE_PRIMARY)
    .borderRadius(ModernRadius.MD);
  }
}