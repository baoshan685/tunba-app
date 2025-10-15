# 囤吧APP 后端API文档 - 鸿蒙客户端开发

## 项目概述

囤吧APP是一个智能家庭库存管理系统，支持AI识别物品、过期提醒、消耗统计等功能。本文档提供鸿蒙客户端开发所需的所有后端API接口信息。

**服务器基础信息：**
- 开发环境：`http://localhost:3001`
- 生产环境：`https://your-domain.com`
- API版本：v1
- 数据格式：JSON

---

## 1. 认证机制

### JWT Token认证
所有需要认证的接口都使用JWT Bearer Token认证方式：

```http
Authorization: Bearer <your-jwt-token>
```

### Token刷新
- Access Token有效期：7天
- 支持Token刷新机制
- 建议在Token过期前自动刷新

---

## 2. 登录认证相关API

### 2.1 获取验证码
**接口：** `GET /api/auth/captcha`

**描述：** 获取图形验证码（当系统启用双因子认证时需要）

**响应示例：**
```json
{
  "success": true,
  "data": {
    "captchaId": "uuid-string",
    "image": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAA..."
  }
}
```

### 2.2 用户注册
**接口：** `POST /api/auth/register`

**请求体：**
```json
{
  "username": "testuser",
  "email": "test@example.com",
  "password": "password123",
  "captcha": "ABCD",
  "captchaId": "uuid-string"
}
```

**响应示例：**
```json
{
  "success": true,
  "message": "Registration successful",
  "data": {
    "token": "jwt-token-string",
    "user": {
      "id": 1,
      "username": "testuser",
      "email": "test@example.com",
      "role": "user",
      "isActive": true,
      "createdAt": "2024-01-01T00:00:00.000Z"
    }
  }
}
```

### 2.3 用户登录
**接口：** `POST /api/auth/login`

**请求体：**
```json
{
  "email": "test@example.com",
  "password": "password123",
  "captcha": "ABCD",
  "captchaId": "uuid-string"
}
```

**响应示例：**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "jwt-token-string",
    "user": {
      "id": 1,
      "username": "testuser",
      "email": "test@example.com",
      "role": "user",
      "isActive": true,
      "lastLogin": "2024-01-01T12:00:00.000Z"
    }
  }
}
```

### 2.4 获取当前用户信息
**接口：** `GET /api/auth/me`

**请求头：**
```
Authorization: Bearer <jwt-token>
```

**响应示例：**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": 1,
      "username": "testuser",
      "email": "test@example.com",
      "role": "user",
      "avatar": "/uploads/avatars/user_1_1640995200000.jpg",
      "profile": {
        "nickname": "昵称",
        "bio": "个人简介",
        "location": "北京"
      }
    }
  }
}
```

### 2.5 刷新Token
**接口：** `POST /api/auth/refresh`

**请求体：**
```json
{
  "refreshToken": "refresh-token-string"
}
```

### 2.6 登出
**接口：** `POST /api/auth/logout`

**请求头：**
```
Authorization: Bearer <jwt-token>
```

---

## 3. 图片识别到录入完整流程

### 3.1 图片识别流程概述

系统提供三种图片识别方式：

1. **通用商品识别** (`/api/ai/recognize`) - 识别购物小票、订单截图等多商品场景
2. **简化商品识别** (`/api/ai/photo-recognize`) - 单一商品的快速识别
3. **实物商品识别** (`/api/ai/physical-recognize`) - 针对实物包装的生产日期、保质期识别

### 3.2 通用商品识别（多商品）

**接口：** `POST /api/ai/recognize`

**请求头：**
```
Authorization: Bearer <jwt-token>
Content-Type: multipart/form-data
```

**请求体：**
- `image`: 图片文件（支持JPG、PNG、WebP格式，最大10MB）

**识别能力：**
- 自动识别图片中的多个商品
- 提取商品名称、品牌、价格、数量
- 智能推荐存放位置和消耗速度
- 计算到期时间（基于生产日期+保质期）

**注意：** AI识别返回的价格字段名为`suggestedPrice`，表示建议价格，客户端在创建物品时需要转换为`price`字段。

**响应示例：**
```json
{
  "success": true,
  "message": "成功识别 2 个商品",
  "data": {
    "items": [
      {
        "name": "可口可乐330ml",
        "category": "food",
        "brand": "可口可乐",
        "quantity": 6,
        "unit": "瓶",
        "suggestedPrice": 12.9,
        "productionDate": "2024-01-01",
        "shelfLife": 9,
        "shelfLifeUnit": "months",
        "expiryDate": "2024-10-01",
        "location": "厨房",
        "consumptionRate": {
          "quantity": 1,
          "unit": "瓶",
          "period": "daily"
        },
        "confidence": 0.95,
        "aiRecognition": {
          "confidence": 0.95,
          "originalData": {...},
          "recommendedLocation": "厨房",
          "aiSuggestedLocation": "厨房",
          "isVerified": false
        }
      }
    ],
    "metadata": {
      "imageSize": 1024000,
      "processingTime": 1500,
      "aiProvider": "智谱GLM"
    }
  }
}
```

### 3.3 简化商品识别（单商品）

**接口：** `POST /api/ai/photo-recognize`

**请求头：**
```
Authorization: Bearer <jwt-token>
Content-Type: multipart/form-data
```

**请求体：**
- `image`: 图片文件

**特点：**
- 快速识别单一商品
- 简化的AI提示词，响应更快
- 适合拍照添加物品场景

**响应格式：** 与通用识别相同，但data.items数组只包含一个商品

### 3.4 实物商品识别

**接口：** `POST /api/ai/physical-recognize`

**请求头：**
```
Authorization: Bearer <jwt-token>
Content-Type: multipart/form-data
```

**请求体：**
- `image`: 图片文件

**特点：**
- 专门针对商品实物包装
- 重点识别生产日期和保质期
- 支持文字型保质期转换（如"三年"转换为"3年"）

**响应格式：** 与通用识别相同，但针对实物商品优化

### 3.5 多商品订单识别

**接口：** `POST /api/ai/multi-recognize`

**请求头：**
```
Authorization: Bearer <jwt-token>
Content-Type: multipart/form-data
```

**请求体：**
- `image`: 图片文件（订单截图）

**特点：**
- 专门识别电商订单截图
- 自动提取订单中的多个商品
- 智能处理订单价格信息

### 3.6 识别结果录入

在获得AI识别结果后，调用物品创建接口将识别结果保存到系统：

**接口：** `POST /api/items`

**请求头：**
```
Authorization: Bearer <jwt-token>
Content-Type: application/json
```

**请求体：** （基于AI识别结果，注意需要将`suggestedPrice`转换为`price`）
```json
{
  "name": "可口可乐330ml",
  "category": "food",
  "brand": "可口可乐",
  "quantity": 6,
  "unit": "瓶",
  "price": 12.9,
  "productionDate": "2024-01-01",
  "shelfLife": 9,
  "shelfLifeUnit": "months",
  "expiryDate": "2024-10-01",
  "location": "厨房",
  "consumptionRate": {
    "quantity": 1,
    "unit": "瓶",
    "period": "daily"
  },
  "aiRecognition": {
    "confidence": 0.95,
    "originalData": {...},
    "recommendedLocation": "厨房",
    "aiSuggestedLocation": "厨房",
    "isVerified": false
  }
}
```

**成功响应：**
```json
{
  "success": true,
  "message": "物品创建成功",
  "data": {
    "item": {
      "id": 123,
      "userId": 1,
      "name": "可口可乐330ml",
      "category": "food",
      // ... 其他字段
      "createdAt": "2024-01-01T12:00:00.000Z",
      "updatedAt": "2024-01-01T12:00:00.000Z"
    }
  }
}
```

---

## 4. 物品管理API

### 4.1 获取物品列表
**接口：** `GET /api/items`

**请求参数：**
- `page`: 页码（默认1）
- `limit`: 每页数量（默认20，最大100）
- `category`: 分类筛选（food/daily/skincare/medicine/cleaning/other）
- `status`: 状态筛选（normal/expiring/expired/used）
- `location`: 位置筛选
- `search`: 搜索关键词（搜索名称、品牌、备注）
- `sortBy`: 排序字段（createdAt/name/expiryDate）
- `sortOrder`: 排序方向（asc/desc）

**示例：** `GET /api/items?page=1&limit=20&category=food&status=expiring`

**响应示例：**
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "name": "可口可乐330ml",
        "category": "food",
        "brand": "可口可乐",
        "quantity": 6,
        "unit": "瓶",
        "price": 12.9,
        "expiryDate": "2024-10-01",
        "location": "厨房",
        "status": "normal",
        "createdAt": "2024-01-01T12:00:00.000Z"
      }
    ],
    "pagination": {
      "current": 1,
      "total": 10,
      "count": 20,
      "totalItems": 200
    }
  }
}
```

### 4.2 获取单个物品详情
**接口：** `GET /api/items/:id`

### 4.3 更新物品
**接口：** `PUT /api/items/:id`

### 4.4 删除物品
**接口：** `DELETE /api/items/:id`

### 4.5 批量操作
**接口：** `POST /api/items/batch`

**请求体：**
```json
{
  "action": "delete", // 或 "markUsed"
  "itemIds": [1, 2, 3, 4, 5]
}
```

### 4.6 获取统计信息
**接口：** `GET /api/items/stats/overview`

**响应示例：**
```json
{
  "success": true,
  "data": {
    "totalItems": 150,
    "expiringItems": 8,
    "expiredItems": 3,
    "categoryStats": {
      "food": 80,
      "daily": 30,
      "skincare": 20,
      "medicine": 10,
      "cleaning": 8,
      "other": 2
    }
  }
}
```

---

## 5. 使用记录管理

### 5.1 创建使用记录
**接口：** `POST /api/items/:id/usage`

**请求体：**
```json
{
  "quantity": 1,
  "notes": "午餐使用"
}
```

### 5.2 获取物品使用记录
**接口：** `GET /api/items/:id/usage`

### 5.3 获取所有使用记录
**接口：** `GET /api/items/usage/all`

---

## 6. 位置管理API

### 6.1 获取位置列表
**接口：** `GET /api/locations`

**响应示例：**
```json
{
  "success": true,
  "data": {
    "locations": [
      {
        "id": 1,
        "name": "厨房",
        "description": "厨房储物区域",
        "icon": "ChefHat",
        "color": "#F59E0B",
        "isDefault": true,
        "sortOrder": 1,
        "itemCount": 25,
        "subLocations": [
          {
            "id": 1,
            "locationId": 1,
            "name": "冰箱",
            "description": "冷藏冷冻",
            "icon": "Refrigerator",
            "color": "#F59E0B",
            "sortOrder": 1
          }
        ]
      }
    ]
  }
}
```

### 6.2 创建位置
**接口：** `POST /api/locations`

### 6.3 更新位置
**接口：** `PUT /api/locations/:id`

### 6.4 删除位置
**接口：** `DELETE /api/locations/:id`

### 6.5 子位置管理
- 获取子位置：`GET /api/locations/:id/sublocations`
- 创建子位置：`POST /api/locations/:id/sublocations`
- 更新子位置：`PUT /api/locations/sublocations/:id`
- 删除子位置：`DELETE /api/locations/sublocations/:id`

---

## 7. 分类管理API

### 7.1 获取分类列表
**接口：** `GET /api/categories`

**响应示例：**
```json
{
  "success": true,
  "data": {
    "categories": [
      {
        "_id": "60d5ecb74b24a1234567890a",
        "name": "food",
        "displayName": "食品",
        "description": "各类食品饮料",
        "icon": "🍎",
        "color": "#10B981",
        "defaultShelfLife": 30,
        "defaultLocation": "厨房",
        "isActive": true,
        "sortOrder": 1,
        "createdAt": "2024-01-01T00:00:00.000Z",
        "updatedAt": "2024-01-01T00:00:00.000Z"
      }
    ]
  }
}
```

---

## 8. 用户管理API

### 8.1 获取用户资料
**接口：** `GET /api/users/profile`

### 8.2 更新用户资料
**接口：** `PUT /api/users/profile`

**请求体：**
```json
{
  "username": "newusername",
  "avatar": "头像URL",
  "profile": {
    "nickname": "昵称",
    "bio": "个人简介",
    "location": "位置",
    "website": "https://example.com",
    "birthday": "1990-01-01"
  },
  "preferences": {
    "language": "zh-CN",
    "theme": "light",
    "notifications": {
      "email": true,
      "push": true,
      "expiry": true,
      "lowStock": true
    }
  }
}
```

### 8.3 修改密码
**接口：** `PUT /api/users/password`

**请求体：**
```json
{
  "currentPassword": "oldpassword",
  "newPassword": "newpassword",
  "confirmPassword": "newpassword"
}
```

### 8.4 上传头像
**接口：** `POST /api/users/avatar`

**请求头：**
```
Authorization: Bearer <jwt-token>
Content-Type: multipart/form-data
```

**请求体：**
- `avatar`: 头像图片文件（最大5MB）

---

## 9. AI服务管理

### 9.1 AI服务状态
**接口：** `GET /api/ai/status`

**响应示例：**
```json
{
  "success": true,
  "data": {
    "aiService": {
      "available": true,
      "model": "glm-4.5v",
      "provider": "智谱GLM",
      "features": ["图片识别", "商品信息提取", "价格识别"]
    },
    "lastCheck": "2024-01-01T12:00:00.000Z"
  }
}
```

### 9.2 AI使用统计
**接口：** `GET /api/ai-usage/my-stats`

---

## 10. 自动消耗管理

### 10.1 切换自动消耗状态
**接口：** `POST /api/auto-consumption/toggle`

**请求体：**
```json
{
  "itemId": 123,
  "enabled": true
}
```

### 10.2 手动触发自动消耗任务
**接口：** `POST /api/auto-consumption/trigger`

### 10.3 获取任务状态
**接口：** `GET /api/auto-consumption/status`

---

## 11. 错误处理

### 标准错误响应格式
```json
{
  "success": false,
  "message": "错误描述",
  "details": "详细错误信息（开发环境）",
  "error": "错误代码"
}
```

### 常见错误码
- `400`: 请求参数错误
- `401`: 未授权（Token无效或过期）
- `403`: 权限不足
- `404`: 资源不存在
- `429`: 请求频率过高
- `500`: 服务器内部错误

### AI相关错误
- `AI_SERVICE_UNAVAILABLE`: AI服务暂时不可用
- `NO_ITEMS_RECOGNIZED`: 未能识别到商品信息
- `INVALID_IMAGE_FORMAT`: 图片格式不支持
- `IMAGE_TOO_LARGE`: 图片文件过大

---

## 12. 数据类型定义

### 物品对象（Item）
```typescript
interface Item {
  id: number;
  userId: number;
  name: string;
  category: 'food' | 'daily' | 'skincare' | 'medicine' | 'cleaning' | 'other';
  brand?: string;
  quantity: number;
  unit: string;
  suggestedPrice?: number;
  purchaseDate?: string; // YYYY-MM-DD
  productionDate?: string; // YYYY-MM-DD
  shelfLife?: number;
  shelfLifeUnit?: 'days' | 'months' | 'years';
  expiryDate?: string; // YYYY-MM-DD
  location: string;
  subLocation?: string;
  notes?: string;
  images?: string[];
  barcode?: string;
  tags?: string[];
  consumptionRate?: {
    quantity: number;
    unit: string;
    period: 'daily' | 'weekly' | 'monthly';
  };
  aiRecognition?: {
    confidence: number;
    originalData: any;
    recommendedLocation: string;
    aiSuggestedLocation: string;
    isVerified: boolean;
  };
  status: 'normal' | 'expiring' | 'expired' | 'used';
  createdAt: string;
  updatedAt: string;
}
```

### 位置对象（Location）
```typescript
interface Location {
  id: number;
  userId: number;
  name: string;
  description?: string;
  icon: string;
  color: string;
  isDefault: boolean;
  sortOrder: number;
  itemCount?: number;
  subLocations?: SubLocation[];
}
```

### 用户对象（User）
```typescript
interface User {
  id: number;
  username: string;
  email: string;
  role: 'user' | 'admin';
  avatar?: string;
  isActive: boolean;
  profile?: {
    nickname?: string;
    bio?: string;
    location?: string;
    website?: string;
    birthday?: string;
  };
  preferences?: {
    language: string;
    theme: string;
    notifications: {
      email: boolean;
      push: boolean;
      expiry: boolean;
      lowStock: boolean;
    };
  };
  createdAt: string;
  lastLogin?: string;
}
```

---

## 13. 开发建议

### 13.1 图片上传优化
- 建议客户端压缩图片至1024x1024以下
- 使用JPEG格式，质量90%
- 文件大小控制在5MB以内

### 13.2 AI识别数据处理
- **重要：** AI识别返回的价格字段为`suggestedPrice`，在调用物品创建API时需要转换为`price`字段
- **字段映射：** `suggestedPrice` → `price`
- 建议客户端在展示识别结果时使用`suggestedPrice`，用户确认后再转换为`price`提交

### 13.3 Token管理
- 建议实现自动Token刷新机制
- 在Token过期前主动刷新
- 安全存储Token，避免泄露

### 13.4 错误处理
- 实现统一的错误处理机制
- 对AI服务错误进行友好提示
- 记录错误日志用于问题排查

### 13.5 性能优化
- 合理使用分页，避免一次加载过多数据
- 实现数据缓存机制
- 对图片识别结果进行本地缓存

### 13.6 离线支持
- 支持离线数据存储
- 网络恢复后自动同步
- 提供离线状态提示

---

## 14. 测试建议

### 14.1 测试环境
- 开发环境：`http://localhost:3001`
- 测试账号：联系开发团队获取

### 14.2 测试用例
1. **认证流程测试**：注册、登录、Token刷新
2. **图片识别测试**：各类商品的识别准确率
3. **数据同步测试**：多设备数据一致性
4. **异常情况测试**：网络中断、服务不可用等

---

## 15. 技术支持

如有任何技术问题，请联系：
- 后端开发团队
- 项目文档：见项目仓库
- 问题反馈：通过项目管理系统提交

---

*最后更新：2024年1月*
*文档版本：v1.0*