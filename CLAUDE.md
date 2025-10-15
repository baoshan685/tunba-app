# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

这是一个基于 OpenHarmony/HarmonyOS 的家庭物品管理应用，使用 ArkTS/ETS 语言开发。项目名称为 "tunba"，主要用于管理家庭物品的库存、有效期、使用记录、AI物品识别等功能。

## 开发环境要求

- DevEco Studio 4.0+
- OpenHarmony SDK 5.0.0(12)
- Node.js (用于hvigor构建工具)

## 构建和开发命令

### 构建命令
```bash
# 清理构建
hvigorw clean

# 编译调试版本
hvigorw assembleHap --mode debug

# 编译发布版本
hvigorw assembleHap --mode release

# 查看构建任务
hvigorw tasks
```

### 测试命令
```bash
# 运行单元测试
hvigorw test

# 运行特定测试文件
hvigorw test --testFile entry/src/test/List.test.ets

# 运行集成测试
hvigorw ohosTest
```

### 调试和部署
```bash
# 连接设备
hdc devices

# 安装应用到设备
hdc install entry/build/default/outputs/default/entry-default-signed.hap

# 启动应用
hdc shell aa start -a com.example.tunba.EntryAbility -b com.example.tunba
```

### API测试
```bash
# 运行API连接测试
node harmonyos_api_test.js

# 运行API格式测试
node test_api_format.js

# 运行综合API测试
node api_comprehensive_test.js
```

## 代码架构

### 项目结构
```
├── entry/src/main/ets/          # 主应用代码
│   ├── entryability/            # 应用入口
│   ├── models/                  # 数据模型
│   ├── pages/                   # 页面组件
│   ├── components/              # 可复用组件
│   ├── services/                # 业务服务
│   ├── utils/                   # 工具函数
│   └── common/                  # 公共资源
├── entry/src/test/              # 单元测试
└── entry/src/ohosTest/           # 集成测试
```

### 核心模块架构

#### 数据模型层 (models/)
- `ItemModel.ets` - 核心数据模型定义
  - `Item` 接口：物品完整信息结构，支持多图片、标签、AI识别数据
  - `ItemStatus` 枚举：物品状态（NORMAL/EXPIRING_SOON/EXPIRED/USED_UP/EXPIRING）
  - `User` 接口：用户信息和权限管理
  - `UsageRecord` 接口：物品使用记录跟踪
  - `ConsumptionRate` 和 `AutoConsumption` 接口：自动消耗功能
  - `Pagination` 和 `ApiResponse` 接口：API响应标准化

- `ApiModels.ets` - API相关模型
- `RequestOptions.ets` 和 `HeaderOptions.ets` - HTTP请求配置

#### 服务层 (services/)
- `ApiService.ets` - 核心API服务实现
  - `ItemsAPI` 接口和 `ItemsServiceImpl` 类：物品CRUD操作
  - `AuthAPI` 接口和 `AuthServiceImpl` 类：用户认证管理
  - 统一的错误处理和响应格式化
  - 支持多种API响应格式的适配

- `APIConfig.ets` - API配置管理
  - 生产环境：`https://t.3i0.cn/api`
  - 开发环境：`http://211.159.179.141:3001/api`
  - 超时配置、重试机制、文件上传配置
  - 完整的API端点定义

- `AuthAPIService.ets` - 认证相关API服务
- `StorageService.ets` - 本地存储服务
- `AIRecognitionService.ets` - AI物品识别服务
- `EnhancedAIRecognitionService.ets` - 增强AI识别功能
- `StatisticsService.ets` - 统计数据服务

#### 页面层 (pages/)
- `Index.ets` - 主页面
- `ItemList.ets` - 物品列表页面
- `ItemDetail.ets` - 物品详情页面
- `AddItem.ets` - 添加物品页面
- `EditItem.ets` - 编辑物品页面
- `Statistics.ets` 和 `StatisticsOptimized.ets` - 统计页面
- `Login.ets` 和 `Register.ets` - 用户认证页面
- `Profile.ets` - 用户资料页面
- `LocationManagement.ets` - 位置管理页面

## 开发规范

### 代码风格
- 使用 ArkTS/ETS 语法
- 遵循 OpenHarmony 开发规范
- 文件扩展名：`.ets`

### 安全规则
代码已配置安全规则检查（`code-linter.json5`）：
- 禁止使用不安全的加密算法 (AES, RSA, DH, DSA, ECDSA, 3DES)
- 性能优化规则 (TypeScript/ESLint)
- 安全相关的代码检查

### 测试要求
- 单元测试文件放在 `entry/src/test/` 目录
- 集成测试文件放在 `entry/src/ohosTest/` 目录
- 使用 Hypium 测试框架
- 测试文件命名规范：`*.test.ets`

## 配置文件

### 主要配置文件
- `build-profile.json5` - 构建配置
  - 目标SDK版本：5.0.0(12)
  - 兼容SDK版本：5.0.0(12)
  - 运行环境：HarmonyOS
  - 支持debug/release构建模式

- `code-linter.json5` - 代码检查规则配置
- `hvigorfile.ts` - 构建任务配置
- `oh-package.json5` - 项目依赖管理
- `AppScope/app.json5` - 应用配置
- `entry/src/main/module.json5` - 模块配置

### API测试配置
- `harmonyos_api_test.js` - API连接测试脚本
  - 测试后端API连通性
  - 支持健康检查、认证流程测试
  - 自动生成测试报告和建议
- `test_api_format.js` - API格式测试
- `api_comprehensive_test.js` - 综合API测试
- `debug_items_api.js` - 物品API调试
- `authentication-test.js` - 认证测试
- `data-loading-test.js` - 数据加载测试
- `e2e-test-framework.js` - 端到端测试框架

## API集成

### 后端服务配置
- 生产环境：`https://t.3i0.cn/api`
- 开发环境：`http://211.159.179.141:3001/api`

### 主要API端点
- 物品管理：`/items` (CRUD操作)
- 用户认证：`/auth/login`, `/auth/register`, `/auth/me`
- AI识别：`/ai/recognize`, `/ai/photo-recognize`
- 统计数据：`/statistics`
- 位置管理：`/locations`
- 分类管理：`/categories`

### 认证机制
- JWT Bearer Token认证
- Token刷新机制
- 支持验证码验证

## 功能特性

### 核心功能
1. 物品管理：添加、编辑、删除、查看物品详情
2. 库存管理：数量跟踪、自动消耗计算
3. 有效期管理：状态自动判断、过期提醒
4. 使用记录：跟踪物品使用历史
5. AI识别：支持拍照识别物品
6. 统计分析：物品使用统计、趋势分析
7. 用户管理：注册、登录、资料管理
8. 位置管理：物品位置分类管理

### 技术特点
- 支持多图片上传和管理
- 条形码扫描支持
- 标签系统
- 分页加载
- 离线数据缓存
- 网络状态处理

## 开发流程和最佳实践

### 数据流架构
应用采用MVVM架构模式：
- **Models**：定义数据结构和接口，位于 `models/`
- **Services**：处理API调用和业务逻辑，位于 `services/`
- **Pages**：UI页面组件，位于 `pages/`
- **Components**：可复用UI组件，位于 `components/`

### 错误处理机制
- API服务层统一处理错误响应
- 网络请求已配置超时和重试机制
- 支持离线数据缓存和网络状态检测

### 图片处理
- 支持多图片上传和管理
- 文件大小限制：10MB
- 支持多种图片格式
- 已配置图片质量压缩

### 数据状态管理
- 物品状态自动判断：NORMAL/EXPIRING_SOON/EXPIRED/USED_UP/EXPIRING
- 自动消耗计算和使用记录跟踪
- 支持标签系统和位置分类管理

## 注意事项

1. 不要修改 `local.properties` 文件（本地配置）
2. 遵循 OpenHarmony 安全开发规范
3. 使用官方推荐的组件和API
4. 保持代码结构与现有架构一致
5. API调用已配置统一的错误处理和日志记录
6. 网络请求已配置超时和重试机制
7. 安全规则已配置在 `code-linter.json5` 中，包括加密算法限制
8. 依赖管理通过 `oh-package.json5` 配置
9. 模块配置在 `entry/src/main/module.json5` 中定义