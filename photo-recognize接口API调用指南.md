# `POST /api/ai/photo-recognize` API调用指南

## 1. 接口概览

- **接口名称**：图片识别（简化版）
- **请求方法**：`POST`
- **兼容路径**：
  - `POST /api/ai/photo-recognize`
  - `POST /api/v1/ai/photo-recognize`
- **认证方式**：`Bearer Token`
- **请求类型**：`multipart/form-data`
- **文件字段**：`image`
- **核心能力**：
  - 上传商品图片后，服务端会先做标准化预处理
  - 自动旋转图片方向
  - 将最长边压缩到 `1024`
  - 去除透明通道并转成标准 `JPEG`
  - 调用 AI 返回单个商品的结构化信息

## 2. 适用场景

- 识别单个商品图片
- 从商品包装图中提取名称、分类、品牌、数量、价格等信息
- 推断保质期、到期时间、推荐存放位置、消耗速度

> 说明：该接口返回的是**单商品结构化结果**，适合“拍一个商品直接识别”的场景。

## 3. 请求说明

### 3.1 请求头

```http
Authorization: Bearer <JWT_TOKEN>
Content-Type: multipart/form-data
Accept: application/json
```

### 3.2 表单字段

| 字段名 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `image` | file | 是 | 待识别图片文件 |

### 3.3 文件校验规则

- 必须上传 `image` 文件，否则返回 `400`
- 文件大小不能超过 `10MB`
- 图片尺寸不能小于 `16x16`
- 标准支持的 MIME 类型：
  - `image/jpeg`
  - `image/png`
  - `image/webp`
  - `image/gif`
- 若客户端上传的 MIME 类型是 `application/octet-stream` 或未正确设置 MIME，服务端会结合文件扩展名辅助判断，以下扩展名可通过校验：
  - `jpg`
  - `jpeg`
  - `png`
  - `gif`
  - `webp`
  - `bmp`

### 3.4 限流规则

- 所有 AI 路由共享限流策略
- 限流阈值：`5分钟内最多 10 次请求`
- 超限后返回提示：

```json
{
  "success": false,
  "message": "AI识别请求过于频繁，请5分钟后再试"
}
```

## 4. 成功响应

### 4.1 响应结构

```json
{
  "success": true,
  "data": {
    "name": "可口可乐",
    "category": "food",
    "subCategory": "beverage",
    "icon": "beverage",
    "brand": "可口可乐",
    "suggestedPrice": 3.5,
    "quantity": 1,
    "unit": "瓶",
    "purchaseDate": "2026-05-14",
    "shelfLife": 9,
    "shelfLifeUnit": "月",
    "expiryDate": "2027-02-14",
    "location": "厨房",
    "consumptionRate": {
      "quantity": 1,
      "unit": "瓶",
      "period": "每天"
    },
    "confidence": 0.92
  },
  "message": "商品识别成功"
}
```

### 4.2 字段说明

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `success` | boolean | 是否成功 |
| `message` | string | 响应说明 |
| `data.name` | string | 商品名称 |
| `data.category` | string | 一级分类，可能值如 `food`、`daily`、`skincare`、`cosmetics`、`medicine`、`cleaning`、`other` |
| `data.subCategory` | string | 二级分类值，用于图标/分类匹配，可能为空字符串 |
| `data.icon` | string | 服务端解析出的图标标识 |
| `data.brand` | string | 品牌，缺失时默认 `未知品牌` |
| `data.suggestedPrice` | number \| null | 建议价格，无法识别时可能为 `null` |
| `data.quantity` | number | 数量，最小为 `1` |
| `data.unit` | string | 单位，缺失时默认 `个` |
| `data.purchaseDate` | string \| null | 购买日期，格式 `YYYY-MM-DD` |
| `data.shelfLife` | number | 保质期数值 |
| `data.shelfLifeUnit` | string | 保质期单位，如 `天`、`月`、`年` |
| `data.expiryDate` | string \| null | 到期日期，格式 `YYYY-MM-DD` |
| `data.location` | string | 推荐存放位置 |
| `data.consumptionRate.quantity` | number | 消耗速度数量 |
| `data.consumptionRate.unit` | string | 消耗速度单位 |
| `data.consumptionRate.period` | string | 消耗周期，如 `每天`、`每周`、`每月` |
| `data.confidence` | number | 置信度，通常为 `0-1` |

## 5. 失败响应

### 5.1 通用失败结构

```json
{
  "success": false,
  "data": null,
  "message": "错误说明"
}
```

### 5.2 常见错误示例

#### 1）未上传图片

```json
{
  "success": false,
  "data": null,
  "message": "请选择图片文件"
}
```

#### 2）文件类型不支持

```json
{
  "success": false,
  "data": null,
  "message": "不支持的文件类型，请使用JPG、PNG或WebP图片"
}
```

#### 3）图片过大

```json
{
  "success": false,
  "data": null,
  "message": "图片文件过大，请压缩后重试"
}
```

#### 4）图片太小或无法解析

```json
{
  "success": false,
  "data": null,
  "message": "图片尺寸太小，至少16x16像素"
}
```

或：

```json
{
  "success": false,
  "data": null,
  "message": "图片无法解析，请重新选择或拍摄更清晰图片"
}
```

#### 5）AI 服务异常

```json
{
  "success": false,
  "data": null,
  "message": "AI识别服务暂时不可用，请稍后重试"
}
```

接口内部还可能根据 AI 服务返回不同错误，例如：

- `AI服务响应超时，请稍后重试`
- `AI服务连接失败`
- `AI服务连接被重置，请稍后重试`
- `AI服务调用频率过高，请稍后重试`
- `无法识别商品信息，请确保图片清晰`

### 5.3 典型 HTTP 状态码

| 状态码 | 含义 |
| --- | --- |
| `200` | 请求成功 |
| `400` | 请求参数错误、文件不合法、上传失败 |
| `401` | 未登录或 Token 无效 |
| `429` | 请求过于频繁 |
| `500` | 服务端内部错误 |
| `502` | AI 上游连接异常 |
| `504` | AI 上游响应超时 |

## 6. 调用示例

### 6.1 cURL

```bash
curl -X POST "https://www.bietun.cn/api/ai/photo-recognize" \
  -H "Authorization: Bearer <JWT_TOKEN>" \
  -H "Accept: application/json" \
  -F "image=@/path/to/product.jpg"
```

如果你走版本化路由：

```bash
curl -X POST "https://www.bietun.cn/api/v1/ai/photo-recognize" \
  -H "Authorization: Bearer <JWT_TOKEN>" \
  -H "Accept: application/json" \
  -F "image=@/path/to/product.jpg"
```

### 6.2 JavaScript `fetch`

```javascript
async function photoRecognize(file, token) {
  const formData = new FormData();
  formData.append('image', file);

  const response = await fetch('https://www.bietun.cn/api/ai/photo-recognize', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      Accept: 'application/json'
    },
    body: formData
  });

  const result = await response.json();

  if (!response.ok || !result.success) {
    throw new Error(result.message || '识别失败');
  }

  return result.data;
}
```

### 6.3 Axios

```javascript
import axios from 'axios';

async function photoRecognize(file, token) {
  const formData = new FormData();
  formData.append('image', file);

  const { data } = await axios.post(
    'https://www.bietun.cn/api/ai/photo-recognize',
    formData,
    {
      headers: {
        Authorization: `Bearer ${token}`,
        Accept: 'application/json'
      }
    }
  );

  if (!data.success) {
    throw new Error(data.message || '识别失败');
  }

  return data.data;
}
```

## 7. 服务端处理流程

1. 校验登录态，要求携带有效 `Bearer Token`
2. 通过 `multer` 接收 `image` 文件并存入内存
3. 校验文件类型、大小、尺寸
4. 使用 `sharp` 进行图片标准化处理
5. 调用 AI 模型识别商品信息
6. 清洗 AI 返回内容并解析 JSON
7. 返回统一响应结构

## 8. 接入建议

- 优先上传清晰、正向、主体居中的单商品图片
- 建议客户端在上传前压缩到 `10MB` 以内
- 不要手动设置 `multipart/form-data` 的 boundary，让浏览器或请求库自动生成
- 对 `401`、`429`、`504` 做明确重试或登录态处理
- 对 `suggestedPrice`、`purchaseDate`、`expiryDate` 做空值兼容
- 如果用于表单回填，建议允许用户在识别结果基础上手动修正

## 9. 与实际实现对齐说明

- 当前代码实际返回的是**单商品对象**，不是商品数组
- 当前实现中价格字段名为 `suggestedPrice`
- 当前实现会额外返回 `subCategory` 和 `icon`
- 当前接口兼容旧路径 `/api/ai/photo-recognize`，同时也可通过 `/api/v1/ai/photo-recognize` 访问

