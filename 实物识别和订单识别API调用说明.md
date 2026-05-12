# 实物识别和订单识别 API 调用说明

## 1. 文档目的

本文档面向其他客户端接入方，提供以下两个 AI 识别接口的实际调用方式：

- 实物识别：识别单个商品实物图片
- 订单识别：识别购物小票、订单截图或多商品图片

本文档以当前后端真实路由为准，推荐统一使用 `/api/v1` 前缀。

## 2. 服务地址

### 2.1 环境地址

- 生产环境：`https://www.bietun.cn`
- 本地开发：`http://localhost:3001`

### 2.2 API 前缀

- 推荐新路径：`/api/v1`
- 兼容旧路径：`/api`

示例：

- 实物识别推荐地址：`https://www.bietun.cn/api/v1/ai/physical-recognize`
- 订单识别推荐地址：`https://www.bietun.cn/api/v1/ai/photo-recognize`

## 3. 鉴权方式

两个接口都必须登录后调用，请在请求头中携带 JWT：

```http
Authorization: Bearer <JWT_TOKEN>
```

## 4. 调用流程

```mermaid
sequenceDiagram
    participant Client as 客户端
    participant API as 后端 API

    Client->>API: POST /api/v1/auth/login
    API-->>Client: token / refreshToken

    Client->>API: POST /api/v1/ai/physical-recognize
    API-->>Client: 单商品识别结果

    Client->>API: POST /api/v1/ai/photo-recognize
    API-->>Client: 订单/图片识别结果
```

## 5. 登录获取 Token

### 5.1 接口地址

`POST /api/v1/auth/login`

### 5.2 请求头

```http
Content-Type: application/json
Accept: application/json
```

### 5.3 请求体

`email` 字段实际支持“邮箱或用户名”。

```json
{
  "email": "你的用户名或邮箱",
  "password": "你的密码"
}
```

如果系统开启二次验证，则需要额外传：

```json
{
  "email": "你的用户名或邮箱",
  "password": "你的密码",
  "captcha": "ABCD",
  "captchaId": "uuid"
}
```

### 5.4 登录示例

```bash
curl -X POST "https://www.bietun.cn/api/v1/auth/login" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "email": "your_account",
    "password": "your_password"
  }'
```

### 5.5 登录成功响应

```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "refreshToken": "refresh_token_xxx",
    "user": {
      "id": 1,
      "username": "testuser"
    }
  }
}
```

## 6. 实物识别

### 6.1 接口地址

`POST /api/v1/ai/physical-recognize`

兼容旧地址：`POST /api/ai/physical-recognize`

### 6.2 功能说明

用于识别单个商品实物图片，提取商品名称、分类、品牌、数量、单位、建议价格、生产日期、保质期、到期日期、推荐存放位置、建议消耗速度等信息。

### 6.3 请求头

不要手动写死 `multipart/form-data` 的 boundary，让客户端库自动生成即可。

```http
Accept: application/json
Authorization: Bearer <JWT_TOKEN>
```

### 6.4 请求体

`multipart/form-data`

字段：

- `image`：图片文件，必填

### 6.5 curl 示例

```bash
curl -X POST "https://www.bietun.cn/api/v1/ai/physical-recognize" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -F "image=@/path/to/item.jpg"
```

### 6.6 成功响应示例

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "name": "可口可乐",
        "category": "food",
        "subCategory": "beverage",
        "brand": "可口可乐",
        "suggestedPrice": 3.5,
        "quantity": 1,
        "unit": "瓶",
        "productionDate": "2024-01-01",
        "shelfLife": 12,
        "shelfLifeUnit": "月",
        "expiryDate": "2025-01-01",
        "location": "冰箱",
        "consumptionRate": {
          "quantity": 1,
          "unit": "瓶",
          "period": "每月"
        },
        "confidence": 0.99
      }
    ],
    "message": "成功识别到 1 个商品"
  }
}
```

### 6.7 字段说明

- `name`：商品名称
- `category`：一级分类，如 `food`、`daily`、`skincare`、`medicine`
- `subCategory`：二级分类
- `brand`：品牌
- `suggestedPrice`：建议价格
- `quantity`：数量
- `unit`：单位
- `productionDate`：生产日期
- `shelfLife`：保质期数值
- `shelfLifeUnit`：保质期单位
- `expiryDate`：到期日期
- `location`：推荐存放位置
- `consumptionRate`：建议消耗速度
- `confidence`：置信度

## 7. 订单识别

### 7.1 接口地址

`POST /api/v1/ai/photo-recognize`

兼容旧地址：`POST /api/ai/photo-recognize`

### 7.2 功能说明

用于识别购物小票、订单截图或商品图片。服务端会先做图片标准化预处理，再调用 AI 进行识别。

### 7.3 请求头

```http
Accept: application/json
Authorization: Bearer <JWT_TOKEN>
```

### 7.4 请求体

`multipart/form-data`

字段：

- `image`：图片文件，必填

### 7.5 curl 示例

```bash
curl -X POST "https://www.bietun.cn/api/v1/ai/photo-recognize" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -F "image=@/path/to/order.jpg"
```

### 7.6 成功响应示例

当前后端会返回：

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "name": "牛奶",
        "category": "food",
        "brand": "蒙牛",
        "quantity": 2,
        "unit": "盒",
        "price": 12.5,
        "purchaseDate": "2026-05-12",
        "confidence": 0.95
      },
      {
        "name": "面包",
        "category": "food",
        "brand": "达利园",
        "quantity": 1,
        "unit": "袋",
        "price": 8.0,
        "purchaseDate": "2026-05-12",
        "confidence": 0.91
      }
    ],
    "totalItems": 2,
    "processingTime": 1.24
  },
  "message": "商品识别成功"
}
```

说明：

- `data.items`：识别出的商品数组
- `totalItems`：识别出的商品数量
- `processingTime`：处理耗时，单位通常为秒

如果 AI 返回结构因模型版本存在轻微变化，客户端应优先兼容：

- `success`
- `message`
- `data.items`

## 8. 图片要求

### 8.1 支持格式

- `image/jpeg`
- `image/png`
- `image/gif`
- `image/webp`

### 8.2 特殊兼容

部分 Android、鸿蒙或跨端框架可能把文件 MIME 传成 `application/octet-stream`，服务端会结合文件扩展名做兼容校验。建议客户端仍尽量传正确 MIME。

### 8.3 大小限制

- 实际校验上限：`10MB`

### 8.4 其他建议

- 建议上传清晰图片，避免强反光、模糊、过暗
- 建议将单张图片压缩到 `2MB` 左右，兼顾速度与识别率
- 小票类图片尽量裁掉无关背景
- 实物识别尽量保证主体占图像主要区域

## 9. JavaScript 调用示例

### 9.1 通用上传函数

```javascript
async function uploadAIImage(url, file, token) {
  const formData = new FormData();
  formData.append('image', file);

  const response = await fetch(url, {
    method: 'POST',
    headers: {
      Accept: 'application/json',
      Authorization: `Bearer ${token}`
    },
    body: formData
  });

  const result = await response.json();

  if (!response.ok || !result.success) {
    throw new Error(result.message || '请求失败');
  }

  return result;
}
```

### 9.2 实物识别

```javascript
async function physicalRecognize(file, token) {
  return uploadAIImage(
    'https://www.bietun.cn/api/v1/ai/physical-recognize',
    file,
    token
  );
}
```

### 9.3 订单识别

```javascript
async function orderRecognize(file, token) {
  return uploadAIImage(
    'https://www.bietun.cn/api/v1/ai/photo-recognize',
    file,
    token
  );
}
```

## 10. Java / Android 调用示例

```java
OkHttpClient client = new OkHttpClient();

File file = new File("/path/to/image.jpg");
RequestBody fileBody = RequestBody.create(file, MediaType.parse("image/jpeg"));

MultipartBody requestBody = new MultipartBody.Builder()
    .setType(MultipartBody.FORM)
    .addFormDataPart("image", file.getName(), fileBody)
    .build();

Request request = new Request.Builder()
    .url("https://www.bietun.cn/api/v1/ai/physical-recognize")
    .addHeader("Accept", "application/json")
    .addHeader("Authorization", "Bearer " + token)
    .post(requestBody)
    .build();

Response response = client.newCall(request).execute();
String body = response.body().string();
System.out.println(body);
```

订单识别只需要把 URL 改成：

```text
https://www.bietun.cn/api/v1/ai/photo-recognize
```

## 11. iOS / Swift 调用示例

```swift
func uploadImage(
    apiUrl: String,
    imageData: Data,
    token: String
) async throws -> Data {
    var request = URLRequest(url: URL(string: apiUrl)!)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

    let boundary = UUID().uuidString
    request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

    var body = Data()
    body.append("--\(boundary)\r\n".data(using: .utf8)!)
    body.append("Content-Disposition: form-data; name=\"image\"; filename=\"upload.jpg\"\r\n".data(using: .utf8)!)
    body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
    body.append(imageData)
    body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

    request.httpBody = body

    let (data, _) = try await URLSession.shared.data(for: request)
    return data
}
```

实物识别调用：

```swift
let data = try await uploadImage(
    apiUrl: "https://www.bietun.cn/api/v1/ai/physical-recognize",
    imageData: imageData,
    token: token
)
```

订单识别调用：

```swift
let data = try await uploadImage(
    apiUrl: "https://www.bietun.cn/api/v1/ai/photo-recognize",
    imageData: imageData,
    token: token
)
```

## 12. 常见错误码

- `200`：请求成功
- `400`：参数错误、未上传图片、图片无效、格式不支持
- `401`：未登录、Token 无效、Token 过期
- `500`：服务端异常或 AI 服务暂时不可用

错误响应示例：

```json
{
  "success": false,
  "message": "请上传图片文件"
}
```

## 13. 接入建议

- 新客户端统一使用 `/api/v1`
- 业务层统一检查 `success` 和 `message`
- 识别结果优先读取 `data.items`
- 对价格、日期、位置等 AI 推断字段增加人工确认
- 上传前做图片压缩和旋转修正，可以提升识别速度和成功率

## 14. 快速对照

| 场景 | 方法 | 路径 | Content-Type | 是否鉴权 | 上传字段 |
| --- | --- | --- | --- | --- | --- |
| 登录 | POST | `/api/v1/auth/login` | `application/json` | 否 | 无 |
| 实物识别 | POST | `/api/v1/ai/physical-recognize` | `multipart/form-data` | 是 | `image` |
| 订单识别 | POST | `/api/v1/ai/photo-recognize` | `multipart/form-data` | 是 | `image` |

