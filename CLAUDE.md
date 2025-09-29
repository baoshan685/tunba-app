# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

这是一个基于 OpenHarmony/HarmonyOS 的家庭物品管理应用，使用 ArkTS/ETS 语言开发。项目名称为 "tunba"，主要用于管理家庭物品的库存、有效期、使用记录等。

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
│   ├── store/                   # 状态管理
│   ├── utils/                   # 工具函数
│   └── common/                  # 公共资源
├── entry/src/test/              # 单元测试
└── entry/src/ohosTest/           # 集成测试
```

### 核心模块

#### 数据模型 (models/)
- `ItemModel.ets` - 物品管理相关数据模型
  - `Item` 接口：物品基本信息
  - `ItemStatus` 枚举：物品状态（正常、即将过期、已过期、已用完）
  - `User` 接口：用户信息
  - `ItemFilter` 接口：过滤条件
  - `UsageRecord` 接口：使用记录

#### 应用入口 (entryability/)
- `EntryAbility.ets` - 主应用入口，负责应用生命周期管理

#### 服务层 (services/)
- `ItemService.ets` - 物品管理服务
- `UserService.ets` - 用户管理服务
- `ApiService.ets` - 网络请求服务

#### 页面组件 (pages/)
- `Index.ets` - 主页面
- `ItemDetail.ets` - 物品详情页面
- `ItemList.ets` - 物品列表页面
- `AddItem.ets` - 添加物品页面

#### 状态管理 (store/)
- 使用 ArkTS 的状态管理机制
- 全局状态存储在 `AppStorage` 和 `LocalStorage` 中

## 开发规范

### 代码风格
- 使用 ArkTS/ETS 语法
- 遵循 OpenHarmony 开发规范
- 文件扩展名：`.ets`

### 安全规则
代码已配置安全规则检查：
- 禁止使用不安全的加密算法 (AES, RSA, DH, DSA, ECDSA, 3DES)
- 性能优化规则 (TypeScript/ESLint)

### 测试要求
- 单元测试文件放在 `entry/src/test/` 目录
- 集成测试文件放在 `entry/src/ohosTest/` 目录
- 使用 Hypium 测试框架

## 配置文件

### 主要配置文件
- `build-profile.json5` - 构建配置
- `code-linter.json5` - 代码检查规则
- `hvigorfile.ts` - 构建任务配置
- `oh-package.json5` - 项目依赖

### 构建配置
- 目标SDK版本：5.0.0(12)
- 兼容SDK版本：5.0.0(12)
- 运行环境：HarmonyOS
- 构建模式：debug / release

## API集成

应用与后端API集成，基础URL：`https://t.3i0.cn`

主要功能：
- 物品管理（CRUD操作）
- 用户认证（登录/注册）
- 使用记录跟踪
- 数据同步

## 注意事项

1. 不要修改 `local.properties` 文件（本地配置）
2. 遵循 OpenHarmony 安全开发规范
3. 使用官方推荐的组件和API
4. 保持代码结构与现有架构一致