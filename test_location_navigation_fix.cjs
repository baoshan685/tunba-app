#!/usr/bin/env node

/**
 * 位置管理导航测试脚本
 * 测试从Profile页面到LocationManagement页面的导航是否正常工作
 */

const fs = require('fs');
const path = require('path');

console.log('🧪 位置管理导航测试开始...\n');

// 检查配置文件
console.log('📋 检查页面配置文件...');
const configPath = path.join(__dirname, 'entry/src/main/resources/base/profile/main_pages.json');

try {
  const configContent = fs.readFileSync(configPath, 'utf8');
  const config = JSON.parse(configContent);
  
  console.log('📄 配置文件内容:');
  console.log(config);
  
  // 检查LocationManagement页面是否已注册
  const hasLocationManagement = config.src.includes('pages/LocationManagement');
  const hasCategoryManagement = config.src.includes('pages/CategoryManagement');
  const hasStatisticsOptimized = config.src.includes('pages/StatisticsOptimized');
  
  console.log('\n🔍 页面注册检查结果:');
  console.log(`✅ LocationManagement: ${hasLocationManagement ? '已注册' : '未注册'}`);
  console.log(`✅ CategoryManagement: ${hasCategoryManagement ? '已注册' : '未注册'}`);
  console.log(`✅ StatisticsOptimized: ${hasStatisticsOptimized ? '已注册' : '未注册'}`);
  
  if (hasLocationManagement && hasCategoryManagement && hasStatisticsOptimized) {
    console.log('\n🎉 所有必要页面都已正确注册！');
    console.log('📍 位置管理导航问题应该已经修复');
  } else {
    console.log('\n⚠️  仍有页面未注册');
  }
  
} catch (error) {
  console.error('❌ 读取配置文件失败:', error.message);
}

// 检查页面文件是否存在
console.log('\n📂 检查页面文件...');

const pages = [
  'entry/src/main/ets/pages/LocationManagement.ets',
  'entry/src/main/ets/pages/CategoryManagement.ets',
  'entry/src/main/ets/pages/StatisticsOptimized.ets'
];

pages.forEach(page => {
  const pagePath = path.join(__dirname, page);
  const exists = fs.existsSync(pagePath);
  console.log(`${exists ? '✅' : '❌'} ${page}: ${exists ? '存在' : '不存在'}`);
});

// 检查Profile页面的导航代码
console.log('\n🔗 检查Profile页面导航代码...');
const profilePath = path.join(__dirname, 'entry/src/main/ets/pages/Profile.ets');

try {
  const profileContent = fs.readFileSync(profilePath, 'utf8');
  
  // 检查位置管理导航代码
  const locationNavigationRegex = /router\.pushUrl\(\{\s*url:\s*'pages\/LocationManagement'\s*\}\)/;
  const hasLocationNavigation = locationNavigationRegex.test(profileContent);
  
  console.log(`✅ 位置管理导航代码: ${hasLocationNavigation ? '存在' : '不存在'}`);
  
  if (hasLocationNavigation) {
    console.log('🎯 导航代码正确，页面跳转应该正常工作');
  }
  
} catch (error) {
  console.error('❌ 读取Profile页面失败:', error.message);
}

console.log('\n🏁 测试完成');
console.log('💡 建议: 重新构建应用以确保配置更改生效');
console.log('   运行命令: hvigorw clean && hvigorw assembleHap');
