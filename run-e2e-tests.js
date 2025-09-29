#!/usr/bin/env node

/**
 * 端到端测试主运行器
 * 执行所有测试用例并生成详细报告
 */

import { TestRunner } from './e2e-test-framework.js';

// 导入所有测试模块
import {
  StandardAPIResponseTest,
  ArrayAPIResponseTest,
  DirectArrayAPIResponseTest,
  EmptyDataAPIResponseTest,
  ErrorAPIResponseTest,
  MixedStatusItemsTest,
  LargeDataVolumeTest
} from './api-response-test.js';

import {
  NormalLoginFlowTest,
  TokenValidationTest,
  TokenExpirationTest,
  InvalidTokenTest,
  SessionRestoreTest,
  ConcurrentAuthTest,
  AuthStateSyncTest
} from './authentication-test.js';

import {
  PageInitializationTimingTest,
  DataLoadingConcurrencyTest,
  CacheStrategyTest,
  DataUpdateTimingTest,
  ErrorRecoveryTimingTest,
  RealtimeDataSyncTest
} from './data-loading-test.js';

import {
  APIToItemStoreTransferTest,
  ItemStoreToPageTransferTest,
  StatsCalculationConsistencyTest,
  EventBusDataTransferTest,
  DataPersistenceTransferTest
} from './data-transfer-test.js';

import {
  NetworkConnectionErrorTest,
  AuthenticationErrorTest,
  APIResponseErrorTest,
  DataBoundaryTest,
  ConcurrencyRaceConditionTest,
  MemoryResourceLimitTest
} from './error-scenario-test.js';

async function runAllTests() {
  console.log('🚀 开始运行完整的端到端测试套件');
  console.log('='.repeat(80));

  // 创建测试运行器
  const testRunner = new TestRunner();

  // 添加API响应测试
  console.log('📊 添加API响应测试用例...');
  testRunner.addTest(new StandardAPIResponseTest());
  testRunner.addTest(new ArrayAPIResponseTest());
  testRunner.addTest(new DirectArrayAPIResponseTest());
  testRunner.addTest(new EmptyDataAPIResponseTest());
  testRunner.addTest(new ErrorAPIResponseTest());
  testRunner.addTest(new MixedStatusItemsTest());
  testRunner.addTest(new LargeDataVolumeTest());

  // 添加认证流程测试
  console.log('🔐 添加认证流程测试用例...');
  testRunner.addTest(new NormalLoginFlowTest());
  testRunner.addTest(new TokenValidationTest());
  testRunner.addTest(new TokenExpirationTest());
  testRunner.addTest(new InvalidTokenTest());
  testRunner.addTest(new SessionRestoreTest());
  testRunner.addTest(new ConcurrentAuthTest());
  testRunner.addTest(new AuthStateSyncTest());

  // 添加数据加载时序测试
  console.log('⏱️ 添加数据加载时序测试用例...');
  testRunner.addTest(new PageInitializationTimingTest());
  testRunner.addTest(new DataLoadingConcurrencyTest());
  testRunner.addTest(new CacheStrategyTest());
  testRunner.addTest(new DataUpdateTimingTest());
  testRunner.addTest(new ErrorRecoveryTimingTest());
  testRunner.addTest(new RealtimeDataSyncTest());

  // 添加数据传递验证测试
  console.log('🔄 添加数据传递验证测试用例...');
  testRunner.addTest(new APIToItemStoreTransferTest());
  testRunner.addTest(new ItemStoreToPageTransferTest());
  testRunner.addTest(new StatsCalculationConsistencyTest());
  testRunner.addTest(new EventBusDataTransferTest());
  testRunner.addTest(new DataPersistenceTransferTest());

  // 添加错误场景测试
  console.log('⚠️ 添加错误场景测试用例...');
  testRunner.addTest(new NetworkConnectionErrorTest());
  testRunner.addTest(new AuthenticationErrorTest());
  testRunner.addTest(new APIResponseErrorTest());
  testRunner.addTest(new DataBoundaryTest());
  testRunner.addTest(new ConcurrencyRaceConditionTest());
  testRunner.addTest(new MemoryResourceLimitTest());

  console.log(`✅ 总共添加了 ${testRunner.testCases.length} 个测试用例`);
  console.log('='.repeat(80));

  // 运行所有测试
  console.log('🏃 开始执行测试...');
  const report = await testRunner.runAll();

  // 输出测试结果
  console.log('='.repeat(80));
  console.log('📋 测试执行完成');
  console.log('='.repeat(80));

  // 显示汇总统计
  console.log('📊 测试结果汇总:');
  console.log(`   总测试数: ${report.summary.total}`);
  console.log(`   通过: ${report.summary.passed} ✅`);
  console.log(`   失败: ${report.summary.failed} ❌`);
  console.log(`   跳过: ${report.summary.skipped} ⏭️`);
  console.log(`   成功率: ${((report.summary.passed / report.summary.total) * 100).toFixed(1)}%`);
  console.log();

  // 显示失败的测试详情
  if (report.summary.failed > 0) {
    console.log('❌ 失败的测试:');
    report.results
      .filter(result => result.status === 'failed')
      .forEach(result => {
        console.log(`   - ${result.name}: ${result.error}`);
      });
    console.log();
  }

  // 显示测试类别统计
  const testCategories = {
    'API响应测试': 7,
    '认证流程测试': 7,
    '数据加载时序测试': 6,
    '数据传递验证测试': 5,
    '错误场景测试': 6
  };

  console.log('📈 各类测试统计:');
  let currentTest = 0;
  Object.entries(testCategories).forEach(([category, count]) => {
    const categoryResults = report.results.slice(currentTest, currentTest + count);
    const passed = categoryResults.filter(r => r.status === 'passed').length;
    const successRate = ((passed / count) * 100).toFixed(1);
    console.log(`   ${category}: ${passed}/${count} (${successRate}%)`);
    currentTest += count;
  });
  console.log();

  // 显示性能统计
  const durations = report.results.map(r => r.duration).filter(d => d > 0);
  if (durations.length > 0) {
    const avgDuration = durations.reduce((a, b) => a + b, 0) / durations.length;
    const maxDuration = Math.max(...durations);
    const minDuration = Math.min(...durations);

    console.log('⏱️ 性能统计:');
    console.log(`   平均执行时间: ${avgDuration.toFixed(0)}ms`);
    console.log(`   最长执行时间: ${maxDuration.toFixed(0)}ms`);
    console.log(`   最短执行时间: ${minDuration.toFixed(0)}ms`);
    console.log();
  }

  // 显示关键发现和建议
  if (report.recommendations.length > 0) {
    console.log('💡 测试建议:');
    report.recommendations.forEach((rec, index) => {
      console.log(`   ${index + 1}. ${rec.message} (${rec.type})`);
    });
    console.log();
  }

  // 专门针对统计数据显示问题的分析
  console.log('🎯 统计数据显示问题专项分析:');
  console.log();

  // 分析相关测试结果
  const statsRelatedTests = report.results.filter(result =>
    result.name.includes('统计') ||
    result.name.includes('数据传递') ||
    result.name.includes('API响应') ||
    result.name.includes('ItemStore')
  );

  const statsIssues = statsRelatedTests.filter(r => r.status === 'failed');

  if (statsIssues.length === 0) {
    console.log('✅ 统计数据相关测试全部通过，数据流程正常');
    console.log('📝 可能的问题原因:');
    console.log('   1. 实际API返回的数据与测试数据格式不同');
    console.log('   2. 认证令牌在实际环境中存在问题');
    console.log('   3. 网络延迟或API响应时间过长');
    console.log('   4. 前端状态管理时序问题');
  } else {
    console.log('❌ 发现统计数据相关问题:');
    statsIssues.forEach(issue => {
      console.log(`   - ${issue.name}: ${issue.error}`);
    });
  }

  console.log();

  // 显示数据流程分析
  console.log('🔄 数据流程分析:');
  console.log('   API → ItemStore → Statistics页面 → UI显示');
  console.log();

  // 分析数据流程各个环节的测试结果
  const dataFlowTests = {
    'API响应处理': report.results.slice(0, 7),
    '认证流程': report.results.slice(7, 14),
    '数据加载时序': report.results.slice(14, 20),
    '数据传递验证': report.results.slice(20, 25),
    '错误处理': report.results.slice(25, 31)
  };

  Object.entries(dataFlowTests).forEach(([stage, tests]) => {
    const passed = tests.filter(t => t.status === 'passed').length;
    const total = tests.length;
    const status = passed === total ? '✅' : '❌';
    console.log(`   ${status} ${stage}: ${passed}/${total}`);
  });

  console.log();
  console.log('='.repeat(80));

  if (report.summary.failed === 0) {
    console.log('🎉 所有测试通过！系统数据流程正常工作。');
    console.log('   如果仍然显示统计数据为0，请检查:');
    console.log('   1. 实际API返回的数据格式');
    console.log('   2. 网络连接和API响应时间');
    console.log('   3. 认证令牌的有效性');
    console.log('   4. 浏览器控制台的错误信息');
  } else {
    console.log('⚠️ 发现问题，请查看上述失败的测试用例进行修复。');
  }

  // 返回退出码
  process.exit(report.summary.failed > 0 ? 1 : 0);
}

// 运行测试
if (import.meta.url === `file://${process.argv[1]}`) {
  runAllTests().catch(error => {
    console.error('测试运行失败:', error);
    process.exit(1);
  });
}

export { runAllTests };