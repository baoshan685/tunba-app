import router from '@ohos.router';
import { AppColors, AppSpacing, AppRadius, AppFontSize } from '../common/AppDesignSystem';

@Entry
@Component
struct TermsPage {
  @State pageTitle: string = '服务条款';

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    this.pageTitle = params?.title || '服务条款';
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_back_new'))
          .width(24)
          .height(24)
          .onClick(() => router.back());

        Text(this.pageTitle)
          .fontSize(AppFontSize.LG)
          .fontWeight(600)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .margin({ right: 24 });
      }
      .width('100%')
      .height(56)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(AppColors.BG_PRIMARY);

      Scroll() {
        Column() {
          this.Section('欢迎使用"囤吧"（以下简称"本应用"）。本应用由北京雪岳科技有限公司（以下简称"我们"）开发并运营。请您在使用本应用前，务必仔细阅读本《服务条款》（以下简称"本条款"）。您使用本应用即表示您已阅读并同意本条款的全部内容。如果您不同意本条款的任何内容，请立即停止使用本应用。');

          this.SectionTitle('1. 服务说明');
          this.Section('本应用是一款家庭物品管理工具，为用户提供物品录入、分类管理、过期提醒、数据同步等功能。');
          this.Section('我们保留随时修改、中断或终止部分或全部服务的权利，无需事先通知。我们将尽力提前在应用内公告重大变更。');
          this.Section('本应用提供的服务仅供个人、非商业用途使用。');

          this.SectionTitle('2. 账号注册与安全');
          this.Section('您在注册账号时，应提供真实、准确、最新和完整的个人资料，并在资料发生变更时及时更新。');
          this.Section('您有责任妥善保管账号信息及密码的安全。因您保管不善导致的账号被盗或密码泄露，由您自行承担相关责任。');
          this.Section('账号注销：您可以通过"设置-注销账号"功能注销您的账号。账号注销后，我们将在15个工作日内删除或匿名化处理您的个人信息，法律法规另有规定的除外。注销后，与该账号相关的数据将无法恢复。');

          this.SectionTitle('3. 用户行为规范');
          this.Section('您在使用本应用时，必须遵守中华人民共和国法律法规，不得利用本应用从事以下活动：');
          this.BulletPoint('发布、传播侮辱、诽谤他人，侵害他人合法权益的内容');
          this.BulletPoint('发布、传播含有淫秽、色情、暴力、恐怖或教唆犯罪的内容');
          this.BulletPoint('进行任何可能对互联网正常运转造成不利影响的行为，包括但不限于发布病毒、恶意程序等');
          this.BulletPoint('利用本应用从事任何违法违规或侵害第三方权益的活动');
          this.Section('如发现您存在上述行为，我们有权在不事先通知的情况下，采取警告、限制功能、暂停服务或永久封禁账号等措施。');

          this.SectionTitle('4. 知识产权');
          this.Section('本应用中的所有内容，包括但不限于软件、界面设计、图标、文字、图片、商标、Logo等，均受中华人民共和国知识产权法律保护，归我们或相关权利人所有。');
          this.Section('未经我们事先书面许可，您不得以任何方式复制、修改、传播、出售本应用的任何部分。');
          this.Section('您通过本应用上传的物品图片、描述等信息，其知识产权归您所有。您授予我们仅为提供本应用服务之目的，在必要范围内使用、存储和传输这些内容的许可。');

          this.SectionTitle('5. 隐私保护');
          this.Section('我们高度重视您的隐私保护。关于我们如何收集、使用、存储和保护您的个人信息，请详见我们的《隐私政策》。本条款与《隐私政策》如有不一致之处，以《隐私政策》为准。');

          this.SectionTitle('6. 免责声明');
          this.Section('本应用按"现状"提供服务，我们不对服务的及时性、安全性、准确性作任何明示或暗示的保证。');
          this.Section('对于因不可抗力、系统故障、网络中断或其他我们不能控制的原因导致的服务中断或数据丢失，我们不承担责任。');
          this.Section('您通过本应用录入的物品信息（如保质期、过期日期等）仅供参考，我们不对其准确性负责，建议您以实物标注为准。');
          this.Section('因您违反本条款或法律法规导致我们遭受损失，您应承担相应的赔偿责任。');

          this.SectionTitle('7. 条款修改');
          this.Section('我们有权在必要时修改本条款。修改后的条款将在本页面更新，并通过应用内通知或其他合理方式提示您。');
          this.Section('如果您不同意修改后的条款内容，您可以停止使用本应用并注销您的账号。');
          this.Section('修改后的条款自公布之日起生效。如果您在条款修改后继续使用本应用，即视为您同意接受修改后的条款。');

          this.SectionTitle('8. 法律适用');
          this.Section('本条款的订立、效力、解释和履行均适用中华人民共和国法律。');
          this.Section('因本条款或本应用引起的任何争议，双方应首先通过友好协商解决。协商不成的，任何一方均有权向我们所在地有管辖权的人民法院提起诉讼。');

          this.SectionTitle('9. 其他条款');
          this.Section('本条款构成您与我们之间关于使用本应用的完整协议，取代此前的所有口头或书面沟通。');
          this.Section('本条款中任何条款被认定为无效或不可执行的，不影响其他条款的效力。');
          this.Section('我们未行使或延迟行使本条款下的任何权利，不构成对该权利的放弃。');

          this.SectionTitle('10. 联系我们');
          this.Section('如果您对本服务条款有任何疑问或建议，请通过邮箱 noin@163.com 与我们联系。');

          Text(' ')
            .height(AppSpacing.XL);
        }
        .padding(AppSpacing.LG);
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder SectionTitle(title: string) {
    Text(title)
      .fontSize(AppFontSize.MD)
      .fontWeight(600)
      .fontColor(AppColors.TEXT_PRIMARY)
      .width('100%')
      .margin({ top: AppSpacing.LG, bottom: AppSpacing.SM });
  }

  @Builder Section(content: string) {
    Text(content)
      .fontSize(AppFontSize.SM)
      .fontColor(AppColors.TEXT_SECONDARY)
      .lineHeight(22)
      .width('100%')
      .margin({ bottom: AppSpacing.SM });
  }

  @Builder BulletPoint(content: string) {
    Row() {
      Text('•')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ right: AppSpacing.SM });

      Text(content)
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .lineHeight(22)
        .layoutWeight(1);
    }
    .width('100%')
    .margin({ bottom: 4, left: AppSpacing.MD });
  }
}
