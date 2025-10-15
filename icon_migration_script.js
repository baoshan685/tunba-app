#!/usr/bin/env node

/**
 * 图标系统迁移脚本
 * 自动将旧版图标代码迁移到新的现代化图标系统
 */

import fs from 'fs';
import path from 'path';

// 图标映射表
const iconMapping = {
  // 底部导航图标
  'IconConstants.TAB_HOME': 'ModernIconConstants.TAB_HOME',
  'IconConstants.TAB_LIST': 'ModernIconConstants.TAB_LIST',
  'IconConstants.TAB_ADD': 'ModernIconConstants.TAB_ADD',
  'IconConstants.TAB_CHART': 'ModernIconConstants.TAB_CHART',
  'IconConstants.TAB_PROFILE': 'ModernIconConstants.TAB_PROFILE',

  // 基础操作图标
  'IconConstants.ICON_ADD': 'ModernIconConstants.ICON_ADD',
  'IconConstants.ICON_EDIT': 'ModernIconConstants.ICON_EDIT',
  'IconConstants.ICON_DELETE': 'ModernIconConstants.ICON_DELETE',
  'IconConstants.ICON_SAVE': 'ModernIconConstants.ICON_SAVE',
  'IconConstants.ICON_CANCEL': 'ModernIconConstants.ICON_CANCEL',
  'IconConstants.ICON_CHECK': 'ModernIconConstants.ICON_CHECK',
  'IconConstants.ICON_CLOSE': 'ModernIconConstants.ICON_CLOSE',

  // 导航图标
  'IconConstants.ICON_BACK': 'ModernIconConstants.ICON_BACK',
  'IconConstants.ICON_FORWARD': 'ModernIconConstants.ICON_FORWARD',
  'IconConstants.ICON_HOME': 'ModernIconConstants.ICON_HOME',
  'IconConstants.ICON_MENU': 'ModernIconConstants.ICON_MENU',
  'IconConstants.ICON_MORE': 'ModernIconConstants.ICON_MORE',

  // 功能图标
  'IconConstants.ICON_SEARCH': 'ModernIconConstants.ICON_SEARCH',
  'IconConstants.ICON_FILTER': 'ModernIconConstants.ICON_FILTER',
  'IconConstants.ICON_SORT': 'ModernIconConstants.ICON_SORT',
  'IconConstants.ICON_CLEAR': 'ModernIconConstants.ICON_CLEAR',
  'IconConstants.ICON_REFRESH': 'ModernIconConstants.ICON_REFRESH',

  // 状态图标
  'IconConstants.STATUS_SUCCESS': 'ModernIconConstants.STATUS_SUCCESS',
  'IconConstants.STATUS_WARNING': 'ModernIconConstants.STATUS_WARNING',
  'IconConstants.STATUS_ERROR': 'ModernIconConstants.STATUS_ERROR',
  'IconConstants.STATUS_INFO': 'ModernIconConstants.STATUS_INFO',
  'IconConstants.STATUS_LOADING': 'ModernIconConstants.STATUS_LOADING',
  'IconConstants.STATUS_EMPTY': 'ModernIconConstants.STATUS_EMPTY',

  // 分类图标
  'IconConstants.CATEGORY_FOOD': 'ModernIconConstants.CATEGORY_FOOD',
  'IconConstants.CATEGORY_FRUIT': 'ModernIconConstants.CATEGORY_FRUIT',
  'IconConstants.CATEGORY_VEGETABLE': 'ModernIconConstants.CATEGORY_VEGETABLE',
  'IconConstants.CATEGORY_MEAT': 'ModernIconConstants.CATEGORY_MEAT',
  'IconConstants.CATEGORY_DRINK': 'ModernIconConstants.CATEGORY_DRINK',
  'IconConstants.CATEGORY_SNACK': 'ModernIconConstants.CATEGORY_SNACK',

  // 资源引用映射
  '$r(\'app.media.ic_category_daily_use\')': 'ModernIconConstants.TAB_HOME',
  '$r(\'app.media.ic_list\')': 'ModernIconConstants.TAB_LIST',
  '$r(\'app.media.ic_add_circle\')': 'ModernIconConstants.TAB_ADD',
  '$r(\'app.media.ic_chart\')': 'ModernIconConstants.TAB_CHART',
  '$r(\'app.media.ic_profile\')': 'ModernIconConstants.TAB_PROFILE',
  '$r(\'app.media.ic_add\')': 'ModernIconConstants.ICON_ADD',
  '$r(\'app.media.ic_edit\')': 'ModernIconConstants.ICON_EDIT',
  '$r(\'app.media.ic_clear\')': 'ModernIconConstants.ICON_DELETE',
  '$r(\'app.media.ic_save\')': 'ModernIconConstants.ICON_SAVE',
  '$r(\'app.media.ic_back\')': 'ModernIconConstants.ICON_BACK',
  '$r(\'app.media.ic_search\')': 'ModernIconConstants.ICON_SEARCH',
  '$r(\'app.media.ic_settings\')': 'ModernIconConstants.ICON_SETTINGS',
  '$r(\'app.media.ic_notification\')': 'ModernIconConstants.ICON_NOTIFICATION',
  '$r(\'app.media.ic_camera\')': 'ModernIconConstants.ICON_CAMERA',
  '$r(\'app.media.ic_scan\')': 'ModernIconConstants.ICON_CAMERA',
};

// 组件映射规则
const componentMapping = [
  // Image 组件替换为 ModernIcon
  {
    pattern: /Image\(([^)]+)\)\s*\.width\(([^)]+)\)\s*\.height\(([^)]+)\)/g,
    replacement: 'ModernIcon({ name: $1, size: Number($2) })'
  },
  // 带颜色的 Image 组件
  {
    pattern: /Image\(([^)]+)\)\s*\.width\(([^)]+)\)\s*\.height\(([^)]+)\)\s*\.fillColor\(([^)]+)\)/g,
    replacement: 'ModernIcon({ name: $1, size: Number($2), color: $4 })'
  },
  // Icon 组件直接替换
  {
    pattern: /Icon\({\s*icon:\s*([^,]+),\s*iconSize:\s*([^,}]+)/g,
    replacement: 'ModernIcon({ name: $1, size: $2'
  }
];

/**
 * 迁移单个文件
 */
function migrateFile(filePath) {
  console.log(`正在迁移文件: ${filePath}`);

  try {
    let content = fs.readFileSync(filePath, 'utf8');
    let hasChanges = false;

    // 替换图标常量
    for (const [oldIcon, newIcon] of Object.entries(iconMapping)) {
      const regex = new RegExp(oldIcon.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'g');
      if (content.includes(oldIcon)) {
        content = content.replace(regex, newIcon);
        hasChanges = true;
        console.log(`  替换: ${oldIcon} -> ${newIcon}`);
      }
    }

    // 应用组件映射规则
    for (const rule of componentMapping) {
      const matches = content.match(rule.pattern);
      if (matches) {
        content = content.replace(rule.pattern, rule.replacement);
        hasChanges = true;
        console.log(`  应用规则: ${matches.length} 处匹配`);
      }
    }

    // 添加必要的导入语句
    if (hasChanges && !content.includes('import { ModernIcon')) {
      if (content.includes('import { IconConstants')) {
        // 替换现有的 IconConstants 导入
        content = content.replace(
          /import\s*{\s*IconConstants[^}]*}\s*from\s*['"][^'"]*['"]/,
          "import { ModernIconConstants } from '../common/ModernIconConstants';\nimport { ModernIcon, StatusIcon, CategoryIcon } from '../components/ModernIcon';"
        );
      } else {
        // 添加新的导入语句
        const importStatement = "import { ModernIconConstants } from '../common/ModernIconConstants';\nimport { ModernIcon, StatusIcon, CategoryIcon } from '../components/ModernIcon';\n";

        // 在第一个 import 语句后添加
        const importRegex = /(import\s+[^;]+;)/;
        if (importRegex.test(content)) {
          content = content.replace(importRegex, `$1\n${importStatement}`);
        } else {
          // 如果没有 import 语句，在文件开头添加
          content = importStatement + content;
        }
      }
    }

    // 保存修改后的文件
    if (hasChanges) {
      fs.writeFileSync(filePath, content, 'utf8');
      console.log(`✅ 文件迁移完成: ${filePath}`);
    } else {
      console.log(`ℹ️  无需修改: ${filePath}`);
    }

  } catch (error) {
    console.error(`❌ 迁移文件失败: ${filePath}`, error.message);
  }
}

/**
 * 递归查找所有 .ets 文件
 */
function findEtsFiles(dir) {
  const files = [];

  function traverse(currentDir) {
    const items = fs.readdirSync(currentDir);

    for (const item of items) {
      const fullPath = path.join(currentDir, item);
      const stat = fs.statSync(fullPath);

      if (stat.isDirectory()) {
        // 跳过 node_modules 等目录
        if (!['node_modules', '.git', '.idea', 'build'].includes(item)) {
          traverse(fullPath);
        }
      } else if (item.endsWith('.ets')) {
        files.push(fullPath);
      }
    }
  }

  traverse(dir);
  return files;
}

/**
 * 主函数
 */
function main() {
  const projectDir = process.argv[2] || '.';

  if (!fs.existsSync(projectDir)) {
    console.error(`❌ 项目目录不存在: ${projectDir}`);
    process.exit(1);
  }

  console.log('🚀 开始图标系统迁移...\n');

  // 查找所有 .ets 文件
  const etsFiles = findEtsFiles(projectDir);
  console.log(`📁 找到 ${etsFiles.length} 个 .ets 文件\n`);

  // 迁移每个文件
  let migratedCount = 0;
  for (const file of etsFiles) {
    migrateFile(file);
    migratedCount++;
  }

  console.log(`\n✨ 迁移完成! 共处理 ${migratedCount} 个文件`);
  console.log('\n📋 后续步骤:');
  console.log('1. 检查迁移后的代码是否正确');
  console.log('2. 运行项目确保没有编译错误');
  console.log('3. 测试图标显示效果');
  console.log('4. 根据需要调整图标样式');
  console.log('\n📚 更多信息请参考: entry/src/main/ets/common/ModernIconUsageGuide.md');
}

// 运行主函数
if (import.meta.url === `file://${process.argv[1]}`) {
  main();
}

export {
  migrateFile,
  findEtsFiles,
  iconMapping,
  componentMapping
};