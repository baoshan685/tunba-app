#!/usr/bin/env node

/**
 * 图标系统测试脚本
 * 验证新图标系统的功能完整性
 */

import fs from 'fs';
import path from 'path';

// 测试结果统计
let testResults = {
  passed: 0,
  failed: 0,
  total: 0
};

/**
 * 测试函数
 */
function test(name, testFn) {
  testResults.total++;
  try {
    const result = testFn();
    if (result) {
      console.log(`✅ ${name}`);
      testResults.passed++;
    } else {
      console.log(`❌ ${name}`);
      testResults.failed++;
    }
  } catch (error) {
    console.log(`❌ ${name} - ${error.message}`);
    testResults.failed++;
  }
}

/**
 * 检查文件是否存在
 */
function fileExists(filePath) {
  return fs.existsSync(path.join(process.cwd(), filePath));
}

/**
 * 检查文件内容
 */
function fileContains(filePath, content) {
  if (!fileExists(filePath)) return false;
  const fileContent = fs.readFileSync(path.join(process.cwd(), filePath), 'utf8');
  return fileContent.includes(content);
}

/**
 * 主测试函数
 */
function runTests() {
  console.log('🧪 图标系统功能测试\n');

  // 测试核心文件存在性
  test('ModernIconSystem.ets 文件存在', () => {
    return fileExists('entry/src/main/ets/common/ModernIconSystem.ets');
  });

  test('ModernIcon.ets 组件文件存在', () => {
    return fileExists('entry/src/main/ets/components/ModernIcon.ets');
  });

  test('ModernIconConstants.ets 常量文件存在', () => {
    return fileExists('entry/src/main/ets/common/ModernIconConstants.ets');
  });

  test('ModernTabBar.ets 组件文件存在', () => {
    return fileExists('entry/src/main/ets/components/ModernTabBar.ets');
  });

  test('IconShowcase.ets 展示页面存在', () => {
    return fileExists('entry/src/main/ets/pages/IconShowcase.ets');
  });

  test('使用指南文档存在', () => {
    return fileExists('entry/src/main/ets/common/ModernIconUsageGuide.md');
  });

  // 测试文件内容完整性
  test('ModernIconSystem 包含图标类型定义', () => {
    return fileContains('entry/src/main/ets/common/ModernIconSystem.ets', 'export type IconName');
  });

  test('ModernIconSystem 包含图标尺寸枚举', () => {
    return fileContains('entry/src/main/ets/common/ModernIconSystem.ets', 'export enum IconSize');
  });

  test('ModernIconSystem 包含 IconData 类', () => {
    return fileContains('entry/src/main/ets/common/ModernIconSystem.ets', 'export class IconData');
  });

  test('ModernIcon 包含基础组件', () => {
    const content = fs.readFileSync(
      path.join(process.cwd(), 'entry/src/main/ets/components/ModernIcon.ets'),
      'utf8'
    );
    return content.includes('@Component') && content.includes('export struct ModernIcon');
  });

  test('StatusIcon 包含状态组件', () => {
    const content = fs.readFileSync(
      path.join(process.cwd(), 'entry/src/main/ets/components/ModernIcon.ets'),
      'utf8'
    );
    return content.includes('@Component') && content.includes('export struct StatusIcon');
  });

  test('CategoryIcon 包含分类组件', () => {
    const content = fs.readFileSync(
      path.join(process.cwd(), 'entry/src/main/ets/components/ModernIcon.ets'),
      'utf8'
    );
    return content.includes('@Component') && content.includes('export struct CategoryIcon');
  });

  test('AnimatedIcon 包含动画组件', () => {
    const content = fs.readFileSync(
      path.join(process.cwd(), 'entry/src/main/ets/components/ModernIcon.ets'),
      'utf8'
    );
    return content.includes('@Component') && content.includes('export struct AnimatedIcon');
  });

  test('ModernIconConstants 包含常量定义', () => {
    return fileContains('entry/src/main/ets/common/ModernIconConstants.ets', 'export class ModernIconConstants');
  });

  test('ModernIconConstants 包含向后兼容别名', () => {
    return fileContains('entry/src/main/ets/common/ModernIconConstants.ets', 'export const IconConstants = ModernIconConstants');
  });

  test('ModernTabBar 包含现代化底部导航', () => {
    const content = fs.readFileSync(
      path.join(process.cwd(), 'entry/src/main/ets/components/ModernTabBar.ets'),
      'utf8'
    );
    return content.includes('@Component') && content.includes('export struct ModernTabBar');
  });

  test('ModernTabBar 包含浮动操作按钮', () => {
    const content = fs.readFileSync(
      path.join(process.cwd(), 'entry/src/main/ets/components/ModernTabBar.ets'),
      'utf8'
    );
    return content.includes('@Component') && content.includes('export struct ModernFloatingActionButton');
  });

  // 测试图标数量和质量
  test('ModernIconSystem 包含足够的图标类型', () => {
    const content = fs.readFileSync(
      path.join(process.cwd(), 'entry/src/main/ets/common/ModernIconSystem.ets'),
      'utf8'
    );
    const iconTypes = content.match(/export type IconName =[^;]+;/);
    if (!iconTypes) return false;

    // 检查图标数量（应该有50个以上的图标类型）
    const iconCount = (iconTypes[0].match(/'/g) || []).length;
    return iconCount >= 50;
  });

  test('IconData 包含常用图标路径', () => {
    const content = fs.readFileSync(
      path.join(process.cwd(), 'entry/src/main/ets/common/ModernIconSystem.ets'),
      'utf8'
    );
    const requiredIcons = ['HOME', 'SEARCH', 'PLUS', 'CHECK', 'X', 'HEART'];
    return requiredIcons.every(icon => content.includes(`${icon} = '`));
  });

  test('ModernIconConstants 包含完整的图标组', () => {
    const content = fs.readFileSync(
      path.join(process.cwd(), 'entry/src/main/ets/common/ModernIconConstants.ets'),
      'utf8'
    );
    const requiredGroups = [
      '底部导航图标',
      '功能图标',
      '状态图标',
      '物品分类图标',
      '用户操作图标'
    ];
    return requiredGroups.every(group => content.includes(group));
  });

  // 测试迁移支持
  test('迁移脚本存在', () => {
    return fileExists('icon_migration_script.js');
  });

  test('迁移脚本包含图标映射', () => {
    return fileContains('icon_migration_script.js', 'const iconMapping = {');
  });

  test('迁移脚本包含组件映射规则', () => {
    return fileContains('icon_migration_script.js', 'const componentMapping = [');
  });

  // 测试文档完整性
  test('使用指南包含快速开始部分', () => {
    return fileContains('entry/src/main/ets/common/ModernIconUsageGuide.md', '## 快速开始');
  });

  test('使用指南包含组件详解', () => {
    return fileContains('entry/src/main/ets/common/ModernIconUsageGuide.md', '## 组件详解');
  });

  test('使用指南包含最佳实践', () => {
    return fileContains('entry/src/main/ets/common/ModernIconUsageGuide.md', '## 最佳实践');
  });

  test('使用指南包含迁移指南', () => {
    return fileContains('entry/src/main/ets/common/ModernIconUsageGuide.md', '## 迁移指南');
  });

  // 输出测试结果
  console.log('\n📊 测试结果统计:');
  console.log(`总计: ${testResults.total}`);
  console.log(`通过: ${testResults.passed}`);
  console.log(`失败: ${testResults.failed}`);
  console.log(`成功率: ${((testResults.passed / testResults.total) * 100).toFixed(1)}%`);

  if (testResults.failed > 0) {
    console.log('\n⚠️  存在失败的测试，请检查相关文件');
    process.exit(1);
  } else {
    console.log('\n🎉 所有测试通过！图标系统功能完整');

    console.log('\n📋 下一步建议:');
    console.log('1. 运行迁移脚本: node icon_migration_script.js');
    console.log('2. 编译项目: hvigorw assembleHap --mode debug');
    console.log('3. 测试图标显示效果');
    console.log('4. 查看展示页面: pages/IconShowcase');
  }
}

// 运行主函数
if (import.meta.url === `file://${process.argv[1]}`) {
  runTests();
}