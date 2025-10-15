#!/bin/bash

# 构建优化脚本 - 减小HAP包大小

echo "开始构建优化..."

# 1. 清理构建缓存
echo "清理构建缓存..."
hvigorw clean

# 2. 检查并删除不必要的文件
echo "清理不必要的文件..."
find . -name "*.tmp" -delete
find . -name "*.log" -delete
find . -name "node_modules" -type d -exec rm -rf {} + 2>/dev/null || true
find . -name "oh_modules" -type d -exec rm -rf {} + 2>/dev/null || true

# 3. 重新安装依赖（如果需要）
if [ ! -d "oh_modules" ]; then
    echo "重新安装依赖..."
    ohpm install
fi

# 4. 构建优化版本
echo "构建优化版本..."
hvigorw assembleHap

# 5. 显示结果
echo "构建完成！"
ls -lh entry/build/default/outputs/default/*.hap

echo ""
echo "优化建议："
echo "1. 在设备上清理不必要的应用和文件"
echo "2. 清理应用缓存"
echo "3. 如果仍有问题，可以考虑移除不必要的功能模块"
echo "4. 检查设备可用存储空间"