import router from '@ohos.router';
import { AppColors, AppSpacing, AppRadius, AppFontSize } from '../common/AppDesignSystem';

@Entry
@Component
struct PrivacyPage {
  @State pageTitle: string = '隐私政策';

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    this.pageTitle = params?.title || '隐私政策';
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
          this.Section('欢迎使用"囤吧"（以下简称"本应用"）。北京雪岳科技有限公司（以下简称"我们"）深知个人信息对您的重要性，我们将按照法律法规要求，采取相应的安全保护措施，尽力保护您的个人信息安全可控。');

          this.SectionTitle('1. 我们收集的信息');
          this.SubTitle('1.1 您主动提供的信息');
          this.BulletPoint('账号信息：包括用户名、邮箱、密码（加密存储）');
          this.BulletPoint('物品信息：包括物品名称、图片、分类、位置、数量、保质期等');
          this.BulletPoint('使用记录：物品使用、消耗记录等');

          this.SubTitle('1.2 自动收集的信息');
          this.BulletPoint('设备信息：设备型号、操作系统版本、唯一设备标识符');
          this.BulletPoint('日志信息：应用使用记录、操作日志、错误日志');
          this.BulletPoint('位置信息：仅在您授权情况下，用于记录物品存放位置');

          this.SectionTitle('2. 信息的使用');
          this.Section('我们会将收集的信息用于以下目的：');
          this.BulletPoint('提供核心功能：物品管理、过期提醒、数据同步等');
          this.BulletPoint('账号管理：身份验证、安全保护、密码找回');
          this.BulletPoint('服务改进：统计分析、产品优化、新功能开发');
          this.BulletPoint('安全防护：防范欺诈、滥用、安全事件调查');
          this.BulletPoint('法律合规：履行法律法规要求的义务');

          this.SectionTitle('3. 信息的共享');
          this.Section('除以下情况外，我们不会与任何第三方共享您的个人信息：');
          this.BulletPoint('获得您的明确同意');
          this.BulletPoint('根据法律法规或政府主管部门要求');
          this.BulletPoint('为维护我们的合法权益，如诉讼、仲裁需要');
          this.BulletPoint('与关联公司共享：仅为实现本应用功能之目的，在最小必要范围内');
          this.BulletPoint('与授权合作伙伴共享：如云服务提供商、数据分析服务提供商等');

          this.SectionTitle('4. 信息的存储');
          this.Section('存储地点：您的个人信息将存储在中华人民共和国境内的服务器上。');
          this.Section('存储期限：我们仅在实现本政策所述目的所需的期间内保留您的个人信息。账号注销后，我们将在15个工作日内删除或匿名化处理您的个人信息，法律法规另有规定的除外。');

          this.SectionTitle('5. 信息安全');
          this.Section('我们采取以下安全措施保护您的信息：');
          this.BulletPoint('数据加密：传输和存储过程中使用SSL/TLS加密');
          this.BulletPoint('访问控制：严格的权限管理和身份验证机制');
          this.BulletPoint('安全审计：定期进行安全检查和漏洞修复');
          this.BulletPoint('事件响应：建立安全事件应急响应机制');
          this.Section('尽管如此，请您理解，由于技术的限制和网络环境的复杂性，我们不能保证信息的绝对安全。');

          this.SectionTitle('6. 您的权利');
          this.Section('您对个人信息享有以下权利：');
          this.BulletPoint('访问权：通过"设置-个人信息"查看您的信息');
          this.BulletPoint('更正权：随时更新或修改您的个人信息');
          this.BulletPoint('删除权：通过"设置-注销账号"删除您的账号及相关信息');
          this.BulletPoint('撤回同意：通过"设置-隐私设置"管理授权偏好');
          this.BulletPoint('数据导出：通过"设置-导出数据"获取您的个人数据副本');

          this.SectionTitle('7. 未成年人保护');
          this.Section('本应用主要面向成年人用户。如果您是未满18周岁的未成年人，请在监护人的指导下使用本应用。');
          this.Section('如果我们发现收集了未成年人的个人信息，将采取措施尽快删除。');

          this.SectionTitle('8. 隐私政策的变更');
          this.Section('我们可能会适时修订本隐私政策。修订后的政策将在应用内公布，重大变更将通过弹窗或推送通知等方式告知您。');
          this.Section('如果您不同意修订后的政策，请停止使用本应用并注销您的账号。');

          this.SectionTitle('9. 联系我们');
          this.Section('如您对本隐私政策或个人信息保护有任何疑问、意见或建议，请通过以下方式联系我们：');
          this.BulletPoint('应用内：设置-联系客服');
          this.BulletPoint('邮箱：privacy@xueyue.tech');
          this.BulletPoint('公司：北京雪岳科技有限公司');

          this.Section('我们将在15个工作日内回复您的请求。');

          Text('更新日期：2024年12月')
            .fontSize(AppFontSize.XS)
            .fontColor(AppColors.TEXT_TERTIARY)
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: AppSpacing.XL });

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

  @Builder SubTitle(title: string) {
    Text(title)
      .fontSize(AppFontSize.SM)
      .fontWeight(500)
      .fontColor(AppColors.TEXT_PRIMARY)
      .width('100%')
      .margin({ top: AppSpacing.SM, bottom: 4 });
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
