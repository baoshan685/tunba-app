#!/bin/bash

# 临时最小化包大小脚本
echo "临时最小化包大小以解决安装问题..."

# 备份现代化页面
mkdir -p backup/modern_pages
cp entry/src/main/ets/pages/IndexModern.ets backup/modern_pages/ 2>/dev/null || true
cp entry/src/main/ets/pages/ItemListModern.ets backup/modern_pages/ 2>/dev/null || true
cp entry/src/main/ets/pages/AddItemModern.ets backup/modern_pages/ 2>/dev/null || true
cp entry/src/main/ets/pages/StatisticsModern.ets backup/modern_pages/ 2>/dev/null || true
cp entry/src/main/ets/pages/LoginModern.ets backup/modern_pages/ 2>/dev/null || true

# 备份现代化组件
mkdir -p backup/modern_components
cp entry/src/main/ets/components/ModernItemCard.ets backup/modern_components/ 2>/dev/null || true
cp entry/src/main/ets/components/ModernStatsCard.ets backup/modern_components/ 2>/dev/null || true
cp entry/src/main/ets/components/ModernFormComponents.ets backup/modern_components/ 2>/dev/null || true

# 移除较大的现代化文件（临时）
rm -f entry/src/main/ets/pages/IndexModern.ets
rm -f entry/src/main/ets/pages/ItemListModern.ets
rm -f entry/src/main/ets/pages/AddItemModern.ets
rm -f entry/src/main/ets/pages/StatisticsModern.ets
rm -f entry/src/main/ets/pages/LoginModern.ets

rm -f entry/src/main/ets/components/ModernItemCard.ets
rm -f entry/src/main/ets/components/ModernStatsCard.ets
rm -f entry/src/main/ets/components/ModernFormComponents.ets

echo "现代化文件已备份到 backup/ 目录"
echo "现在重新构建..."

# 重新构建
hvigorw clean
hvigorw assembleHap

echo "构建完成！新的大小："
ls -lh entry/build/default/outputs/default/*.hap

echo ""
echo "要恢复现代化文件，运行:"
echo "cp backup/modern_pages/* entry/src/main/ets/pages/"
echo "cp backup/modern_components/* entry/src/main/ets/components/"