import { FixedAIRecognitionService } from '../services/FixedAIRecognitionService';
import { PermissionManager } from '../utils/PermissionManager';
import { NetworkManager } from '../utils/NetworkManager';
import { UnifiedFileHandler } from '../utils/UnifiedFileHandler';
import common from '@ohos.app.ability.common';

/**
 * 修复版AI识别服务使用示例
 * 展示如何正确使用修复后的订单识别功能
 */
export class FixedAIRecognitionExample {

  private aiService: FixedAIRecognitionService;

  constructor() {
    this.aiService = FixedAIRecognitionService.getInstance();
  }

  /**
   * 示例1: 基本的单图片订单识别
   */
  async basicOrderRecognition(context: common.UIAbilityContext, imageUri: string) {
    console.log('=== 示例1: 基本订单识别 ===');

    try {
      const result = await this.aiService.recognizeImage(
        imageUri,
        'order',
        context,
        (progress) => {
          console.log(`识别进度: ${progress.percentage}%`);
        }
      );

      if (result.success) {
        console.log('识别成功:', result.data);
        console.log('网络信息:', result.networkInfo);
        console.log('文件信息:', result.fileInfo);
      } else {
        console.error('识别失败:', result.error);
      }

    } catch (error) {
      console.error('识别异常:', error);
    }
  }

  /**
   * 示例2: 多商品订单识别
   */
  async multiOrderRecognition(context: common.UIAbilityContext, imageUri: string) {
    console.log('=== 示例2: 多商品订单识别 ===');

    try {
      const result = await this.aiService.recognizeImage(
        imageUri,
        'multi-order',
        context,
        (progress) => {
          console.log(`上传进度: ${progress.loaded}/${progress.total} bytes`);
          console.log(`上传速度: ${progress.speed} bytes/s`);
        }
      );

      if (result.success) {
        console.log('多商品识别结果:', result.data);

        // 处理多个识别到的商品
        if (result.data.items && Array.isArray(result.data.items)) {
          console.log(`识别到 ${result.data.items.length} 个商品:`);
          result.data.items.forEach((item, index) => {
            console.log(`商品${index + 1}: ${item.name} - ${item.price}`);
          });
        }
      } else {
        console.error('多商品识别失败:', result.error);
      }

    } catch (error) {
      console.error('多商品识别异常:', error);
    }
  }

  /**
   * 示例3: 批量图片识别
   */
  async batchRecognition(context: common.UIAbilityContext, imageUris: string[]) {
    console.log('=== 示例3: 批量图片识别 ===');

    try {
      const { results, summary } = await this.aiService.recognizeMultipleImages(
        imageUris,
        'multi-order',
        context,
        (current, total, currentImage) => {
          console.log(`处理进度: ${current}/${total} - ${currentImage}`);
        }
      );

      console.log('批量识别完成:');
      console.log(`- 总数: ${summary.total}`);
      console.log(`- 成功: ${summary.successful}`);
      console.log(`- 失败: ${summary.failed}`);
      console.log(`- 总耗时: ${summary.totalTime}ms`);

      // 分析结果
      results.forEach((result, index) => {
        if (result.success) {
          console.log(`图片${index + 1}: 识别成功`);
        } else {
          console.log(`图片${index + 1}: 识别失败 - ${result.error}`);
        }
      });

    } catch (error) {
      console.error('批量识别异常:', error);
    }
  }

  /**
   * 示例4: 服务测试和诊断
   */
  async diagnoseService(context: common.UIAbilityContext) {
    console.log('=== 示例4: 服务诊断 ===');

    try {
      // 1. 基本服务测试
      const testResult = await this.aiService.testRecognitionService(context);
      console.log('服务测试结果:');
      console.log(`- 网络状态: ${testResult.networkStatus ? '正常' : '异常'}`);
      console.log(`- 权限状态: ${testResult.permissionsStatus ? '已授权' : '未授权'}`);
      console.log(`- API连接: ${testResult.apiConnection ? '正常' : '异常'}`);
      console.log(`- 整体状态: ${testResult.overallStatus ? '良好' : '需要修复'}`);

      if (testResult.recommendations.length > 0) {
        console.log('建议:');
        testResult.recommendations.forEach(rec => console.log(`- ${rec}`));
      }

      // 2. 详细状态报告
      const statusReport = await this.aiService.getServiceStatusReport(context);
      console.log('\n详细状态报告:');
      console.log(`生成时间: ${statusReport.timestamp}`);
      console.log(`权限状态: ${statusReport.permissions.summary.grantedRequired}/${statusReport.permissions.summary.totalRequired}`);
      console.log(`网络类型: ${statusReport.network.status.type}`);
      console.log(`网络质量: ${statusReport.network.quality.quality}`);

      // 3. 网络质量测试
      const networkQuality = await NetworkManager.getNetworkQuality();
      console.log(`\n网络质量评分: ${networkQuality.score}/100 (${networkQuality.quality})`);
      if (networkQuality.details.responseTime) {
        console.log(`响应时间: ${networkQuality.details.responseTime}ms`);
      }

    } catch (error) {
      console.error('服务诊断异常:', error);
    }
  }

  /**
   * 示例5: 权限管理
   */
  async managePermissions(context: common.UIAbilityContext) {
    console.log('=== 示例5: 权限管理 ===');

    try {
      // 1. 检查权限状态
      const filePermissions = await PermissionManager.checkFilePermissions(context);
      console.log('文件权限状态:');
      console.log(`- 读取权限: ${filePermissions.canRead ? '已授权' : '未授权'}`);
      console.log(`- 写入权限: ${filePermissions.canWrite ? '已授权' : '未授权'}`);

      // 2. 申请缺失权限
      if (!filePermissions.canRead || !filePermissions.canWrite) {
        console.log('申请文件权限...');
        const success = await PermissionManager.requestFilePermissions(context);
        console.log(`权限申请结果: ${success ? '成功' : '失败'}`);
      }

      // 3. 检查网络权限
      const networkPermissions = await PermissionManager.checkNetworkPermissions(context);
      console.log('网络权限状态:');
      console.log(`- 网络访问: ${networkPermissions.hasInternet ? '已授权' : '未授权'}`);
      console.log(`- 网络信息: ${networkPermissions.canGetNetworkInfo ? '已授权' : '未授权'}`);

    } catch (error) {
      console.error('权限管理异常:', error);
    }
  }

  /**
   * 示例6: 文件处理和验证
   */
  async fileHandling(context: common.UIAbilityContext, imageUri: string) {
    console.log('=== 示例6: 文件处理 ===');

    try {
      // 1. 文件验证
      console.log('验证图片文件...');
      const validation = await UnifiedFileHandler.validateFile(imageUri, context);

      if (validation.isValid) {
        console.log('文件验证通过:');
        console.log(`- 文件大小: ${Math.round((validation.fileSize || 0) / 1024)}KB`);
        console.log(`- 图片尺寸: ${validation.imageInfo?.width}x${validation.imageInfo?.height}`);
      } else {
        console.error('文件验证失败:', validation.error);
        return;
      }

      // 2. 网络适配性检查
      console.log('检查文件大小是否适合当前网络...');
      const sizeCheck = await NetworkManager.checkFileSizeForCurrentNetwork(validation.fileSize || 0);

      if (sizeCheck.allowed) {
        console.log('文件大小适合当前网络');
      } else {
        console.log('文件大小不适合当前网络:');
        console.log(sizeCheck.recommendation);
      }

      // 3. 读取文件测试
      console.log('测试文件读取...');
      const startTime = Date.now();
      const fileBuffer = await UnifiedFileHandler.readFileAsArrayBuffer(imageUri, context);
      const readTime = Date.now() - startTime;

      console.log(`文件读取成功: ${fileBuffer.byteLength} bytes, 耗时: ${readTime}ms`);

    } catch (error) {
      console.error('文件处理异常:', error);
    }
  }

  /**
   * 示例7: 网络监控
   */
  async networkMonitoring() {
    console.log('=== 示例7: 网络监控 ===');

    try {
      // 1. 获取当前网络状态
      const networkStatus = await NetworkManager.getNetworkStatus();
      console.log('当前网络状态:');
      console.log(`- 连接状态: ${networkStatus.isConnected ? '已连接' : '未连接'}`);
      console.log(`- 网络类型: ${networkStatus.type}`);
      console.log(`- 计费网络: ${networkStatus.isMetered ? '是' : '否'}`);

      // 2. 网络质量评估
      const quality = await NetworkManager.getNetworkQuality();
      console.log('\n网络质量评估:');
      console.log(`- 质量等级: ${quality.quality}`);
      console.log(`- 质量评分: ${quality.score}/100`);
      console.log(`- 稳定性: ${quality.details.stability}`);

      // 3. 网络建议
      const recommendations = await NetworkManager.getNetworkRecommendations();
      console.log('\n网络使用建议:');
      recommendations.forEach(rec => console.log(`- ${rec}`));

      // 4. 创建网络监听器（实际使用中需要在适当的时候清理）
      console.log('创建网络监听器...');
      const cleanupListener = NetworkManager.createNetworkListener((status) => {
        console.log('网络状态变化:', status);
      });

      // 模拟使用一段时间后清理监听器
      setTimeout(() => {
        cleanupListener();
        console.log('网络监听器已清理');
      }, 10000);

    } catch (error) {
      console.error('网络监控异常:', error);
    }
  }

  /**
   * 完整的使用流程示例
   */
  async completeWorkflow(context: common.UIAbilityContext, imageUri: string) {
    console.log('=== 完整工作流程示例 ===');

    try {
      // 1. 服务诊断
      console.log('1. 执行服务诊断...');
      const diagnosis = await this.aiService.testRecognitionService(context);
      if (!diagnosis.overallStatus) {
        console.error('服务状态异常，请修复后再试');
        return;
      }

      // 2. 文件验证
      console.log('2. 验证图片文件...');
      const validation = await UnifiedFileHandler.validateFile(imageUri, context);
      if (!validation.isValid) {
        console.error('文件验证失败:', validation.error);
        return;
      }

      // 3. 网络检查
      console.log('3. 检查网络状态...');
      const networkStatus = await NetworkManager.getNetworkStatus();
      if (!networkStatus.isConnected) {
        console.error('网络不可用');
        return;
      }

      // 4. 执行识别
      console.log('4. 执行订单识别...');
      const result = await this.aiService.recognizeImage(
        imageUri,
        'order',
        context,
        (progress) => {
          console.log(`识别进度: ${progress.percentage}%`);
        }
      );

      // 5. 处理结果
      console.log('5. 处理识别结果...');
      if (result.success) {
        console.log('🎉 识别成功!');
        console.log('识别数据:', result.data);
        console.log('网络信息:', result.networkInfo);
        console.log('性能数据:', result.fileInfo);
      } else {
        console.error('❌ 识别失败:', result.error);
      }

    } catch (error) {
      console.error('完整工作流程异常:', error);
    }
  }
}

/**
 * 使用示例的说明
 */
export const UsageInstructions = `
修复版AI识别服务使用指南:

1. **基本使用**:
   const aiService = FixedAIRecognitionService.getInstance();
   const result = await aiService.recognizeImage(imageUri, 'order', context, progressCallback);

2. **支持的功能**:
   - 单图片订单识别 ('order')
   - 多商品订单识别 ('multi-order')
   - 通用物品识别 ('item')
   - 实物商品识别 ('physical')

3. **关键修复**:
   - ✅ 统一URI格式处理
   - ✅ 完善权限管理
   - ✅ 优化HTTP请求性能
   - ✅ 智能网络适配
   - ✅ 上传进度回调
   - ✅ 智能重试机制

4. **最佳实践**:
   - 使用前先调用 testRecognitionService() 检查服务状态
   - 监听网络状态变化，在网络良好时使用
   - 处理识别失败的情况，提供用户友好的错误提示
   - 在批量识别时添加适当的延迟

5. **性能优化**:
   - 大文件会在移动网络环境下被拒绝
   - 根据网络质量自动调整超时和重试策略
   - 使用ArrayBuffer优化文件传输效率
   - 提供详细的进度反馈
`;