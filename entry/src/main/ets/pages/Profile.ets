import router from '@ohos.router';
import { TabBar } from '../components/TabBar';
import { StyleConstants } from '../common/StyleConstants';

@Entry
@Component
struct Profile {
  @State private userInfo: UserInfo = {
    avatar: '',
    nickname: '用户昵称',
    phone: '138****8888',
    email: 'user@example.com'
  };
  
  @State private stats: UserStats = {
    totalItems: 156,
    categories: 8,
    expiringSoon: 3,
    daysUsed: 365
  };

  build() {
    Column() {
      // 主要内容区域
      Column() {
        // 顶部标题栏
        Row() {
          Text('我的')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
            .layoutWeight(1)
            .textAlign(TextAlign.Center);

          Image($r('app.media.ic_settings'))
            .width(24)
            .height(24)
            .onClick(() => {
              // 设置功能
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF');

        Scroll() {
          Column() {
            // 用户信息卡片
            this.UserInfoCard();
            
            // 数据统计
            this.StatsSection();
            
            // 功能菜单
            this.MenuSection();
            
            // 其他设置
            this.SettingsSection();
          }
          .width('100%')
          .padding(16);
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off);
      }
      .layoutWeight(1)
      .backgroundColor(StyleConstants.BACKGROUND_SECONDARY);
      
      // 底部Tab导航
      TabBar();
    }
    .width('100%')
    .height('100%');
  }

  @Builder UserInfoCard() {
    Column() {
      Row() {
        // 头像
        Column() {
          if (this.userInfo.avatar) {
            Image(this.userInfo.avatar)
              .width(60)
              .height(60)
              .borderRadius(30)
              .objectFit(ImageFit.Cover);
          } else {
            Text('头')
              .fontSize(24)
              .fontColor('#FFFFFF')
              .width(60)
              .height(60)
              .borderRadius(30)
              .backgroundColor('#3B82F6')
              .textAlign(TextAlign.Center)
              .fontWeight(FontWeight.Bold);
          }
        }
        .margin({ right: 16 });
        
        // 用户信息
        Column() {
          Text(this.userInfo.nickname)
            .fontSize(StyleConstants.FONT_SIZE_TITLE)
            .fontWeight(FontWeight.Bold)
            .fontColor(StyleConstants.TEXT_PRIMARY)
            .width('100%')
            .margin({ bottom: 4 });
          
          Text(this.userInfo.phone)
            .fontSize(StyleConstants.FONT_SIZE_BODY)
            .fontColor(StyleConstants.TEXT_SECONDARY)
            .width('100%')
            .margin({ bottom: 2 });
          
          Text(this.userInfo.email)
            .fontSize(14)
            .fontColor('#6B7280')
            .width('100%');
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);
        
        // 编辑按钮
        Image($r('app.media.ic_edit'))
          .width(20)
          .height(20)
          .onClick(() => {
            // 编辑用户信息
          });
      }
      .width('100%')
      .padding(20);
    }
    .width('100%')
    .backgroundColor(StyleConstants.BACKGROUND_CARD)
    .borderRadius(StyleConstants.BORDER_RADIUS_LG)
    .margin({ bottom: 16 })
    .shadow(StyleConstants.SHADOW_MD);
  }

  @Builder StatsSection() {
    Column() {
      Text('我的数据')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .width('100%')
        .margin({ bottom: 12 });
      
      Row() {
        this.StatItem('总物品', this.stats.totalItems.toString(), '个');
        this.StatItem('分类数', this.stats.categories.toString(), '类');
        this.StatItem('即将到期', this.stats.expiringSoon.toString(), '个');
        this.StatItem('使用天数', this.stats.daysUsed.toString(), '天');
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 16 });
  }

  @Builder StatItem(title: string, value: string, unit: string) {
    Column() {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#3B82F6')
        .margin({ bottom: 4 });
      
      Text(title)
        .fontSize(12)
        .fontColor('#6B7280')
        .margin({ bottom: 2 });
      
      Text(unit)
        .fontSize(10)
        .fontColor('#9CA3AF');
    }
    .width('22%')
    .alignItems(HorizontalAlign.Center);
  }

  @Builder MenuSection() {
    Column() {
      Text('功能菜单')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .width('100%')
        .margin({ bottom: 12 });
      
      this.MenuItem('📦', '物品管理', '管理所有物品信息', () => {
        router.pushUrl({ url: 'pages/ItemList' });
      });
      
      this.MenuItem('📊', '数据统计', '查看详细统计报告', () => {
        router.pushUrl({ url: 'pages/Statistics' });
      });
      
      this.MenuItem('🏷️', '分类管理', '自定义物品分类', () => {
        // 分类管理功能
      });
      
      this.MenuItem('📍', '位置管理', '管理存储位置', () => {
        // 位置管理功能
      });
      
      this.MenuItem('🔔', '提醒设置', '设置到期提醒', () => {
        // 提醒设置功能
      });
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 16 });
  }

  @Builder MenuItem(icon: string, title: string, subtitle: string, onClick: () => void) {
    Row() {
      Text(icon)
        .fontSize(20)
        .margin({ right: 12 });
      
      Column() {
        Text(title)
          .fontSize(16)
          .fontColor('#1F2937')
          .width('100%')
          .margin({ bottom: 2 });
        
        Text(subtitle)
          .fontSize(12)
          .fontColor('#6B7280')
          .width('100%');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
      
      Image($r('app.media.ic_arrow_right'))
        .width(16)
        .height(16);
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .onClick(onClick);
  }

  @Builder SettingsSection() {
    Column() {
      Text('设置')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .width('100%')
        .margin({ bottom: 12 });
      
      this.MenuItem('🌙', '深色模式', '切换应用主题', () => {
        // 主题切换功能
      });
      
      this.MenuItem('🔒', '隐私设置', '管理隐私权限', () => {
        // 隐私设置功能
      });
      
      this.MenuItem('📱', '关于应用', '版本信息和帮助', () => {
        // 关于页面
      });
      
      this.MenuItem('🚪', '退出登录', '安全退出当前账户', () => {
        // 退出登录功能
      });
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 16 });
  }
}

interface UserInfo {
  avatar: string;
  nickname: string;
  phone: string;
  email: string;
}

interface UserStats {
  totalItems: number;
  categories: number;
  expiringSoon: number;
  daysUsed: number;
}