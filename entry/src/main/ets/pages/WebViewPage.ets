import router from '@ohos.router';
import webview from '@ohos.web.webview';
import promptAction from '@ohos.prompt';
import pasteboard from '@ohos.pasteboard';
import { AppColors, AppSpacing, AppRadius, AppFontSize } from '../common/AppDesignSystem';

@Entry
@Component
struct WebViewPage {
  @State url: string = '';
  @State title: string = '';
  @State isLoading: boolean = true;
  @State hasError: boolean = false;
  @State isFeishuLink: boolean = false;
  private webViewController: webview.WebviewController = new webview.WebviewController();

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    this.url = params?.url || '';
    this.title = params?.title || '加载中...';
    this.isFeishuLink = this.url.includes('feishu.cn') || this.url.includes('larksuite.com');
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .fillColor(AppColors.TEXT_PRIMARY)
          .onClick(() => router.back());

        Text(this.title)
          .fontSize(AppFontSize.LG)
          .fontWeight(600)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .margin({ right: 24 });

        if (this.isLoading && !this.isFeishuLink) {
          LoadingProgress()
            .width(20)
            .height(20)
            .color(AppColors.PRIMARY);
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: AppSpacing.MD, right: AppSpacing.MD })
      .backgroundColor(AppColors.BG_PRIMARY);

      if (this.isFeishuLink) {
        this.FeishuLinkContent();
      } else if (this.hasError) {
        this.ErrorContent();
      } else {
        Web({ src: this.url, controller: this.webViewController })
          .width('100%')
          .layoutWeight(1)
          .domStorageAccess(true)
          .javaScriptAccess(true)
          .mixedMode(MixedMode.All)
          .cacheMode(CacheMode.Default)
          .onErrorReceive((event) => {
            console.error('WebView加载错误:', JSON.stringify(event));
            this.hasError = true;
            this.isLoading = false;
          })
          .onPageBegin(() => {
            this.isLoading = true;
            this.hasError = false;
          })
          .onPageEnd((event) => {
            console.log('WebView页面加载完成:', event.url);
            this.isLoading = false;
          });
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_SECONDARY);
  }

  @Builder FeishuLinkContent() {
    Column() {
      Text('📄')
        .fontSize(64)
        .margin({ bottom: AppSpacing.LG });

      Text('飞书文档')
        .fontSize(AppFontSize.XL)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(600)
        .margin({ bottom: AppSpacing.SM });

      Text('此文档需要在飞书App或浏览器中打开')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .textAlign(TextAlign.Center)
        .margin({ bottom: AppSpacing.XL });

      Column() {
        Text('链接已复制，请前往浏览器打开')
          .fontSize(AppFontSize.SM)
          .fontColor(AppColors.SUCCESS)
          .margin({ bottom: AppSpacing.MD });

        this.urlDisplay();

        Button('复制链接')
          .width('100%')
          .height(48)
          .backgroundColor(AppColors.PRIMARY)
          .fontColor(AppColors.ON_PRIMARY)
          .onClick(() => this.copyUrl());
      }
      .width('100%')
      .padding(AppSpacing.LG)
      .backgroundColor(AppColors.BG_PRIMARY)
      .borderRadius(AppRadius.LG)
      .margin({ bottom: AppSpacing.MD });
    }
    .width('100%')
    .layoutWeight(1)
    .padding(AppSpacing.XL)
    .justifyContent(FlexAlign.Center);
  }

  @Builder urlDisplay() {
    Text(this.url)
      .fontSize(AppFontSize.XS)
      .fontColor(AppColors.TEXT_TERTIARY)
      .textAlign(TextAlign.Center)
      .maxLines(3)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .margin({ bottom: AppSpacing.MD })
      .padding(AppSpacing.SM)
      .width('100%')
      .backgroundColor(AppColors.BG_SECONDARY)
      .borderRadius(AppRadius.MD);
  }

  @Builder ErrorContent() {
    Column() {
      Text('⚠️')
        .fontSize(48)
        .margin({ bottom: AppSpacing.MD });
      Text('页面加载失败')
        .fontSize(AppFontSize.MD)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(600)
        .margin({ bottom: AppSpacing.SM });
      Text('请检查网络连接或稍后重试')
        .fontSize(AppFontSize.SM)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ bottom: AppSpacing.LG });
      Button('重新加载')
        .onClick(() => this.reloadPage())
        .backgroundColor(AppColors.PRIMARY)
        .fontColor(AppColors.ON_PRIMARY);
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  private reloadPage() {
    this.hasError = false;
    this.isLoading = true;
    this.webViewController.refresh();
  }

  private async copyUrl() {
    try {
      const systemPasteboard = pasteboard.getSystemPasteboard();
      await systemPasteboard.setData(pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.url));
      promptAction.showToast({ message: '链接已复制到剪贴板' });
    } catch (error) {
      promptAction.showToast({ message: '复制失败，请手动复制' });
    }
  }
}
