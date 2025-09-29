# 鸿蒙和iOS客户端AI识别API调用指南

## 📋 基础信息

### 服务器地址
- **开发环境**：`http://211.159.179.141:3001`
- **生产环境**：`https://t.3i0.cn`

### API基础路径
所有API请求都需要在基础URL后添加 `/api` 前缀：
- 完整格式：`{服务器地址}/api/{端点}`
- 示例：`https://t.3i0.cn/api/ai/recognize`

### 通用请求头
```http
Content-Type: application/json
Authorization: Bearer {JWT_TOKEN}  # 需要认证的接口
```

## 🤖 AI识别API接口

### 1. 物品识别（实物识别）

**接口地址**：`POST /api/ai/recognize`

**功能**：识别单个物品图片，返回物品详细信息

**请求格式**：
```http
POST /api/ai/recognize
Authorization: Bearer {JWT_TOKEN}
Content-Type: multipart/form-data

image: <图片文件>
```

#### iOS (Swift) 调用示例：
```swift
import UIKit
import Alamofire

class AIRecognitionService {
    
    static let shared = AIRecognitionService()
    private let baseURL = "https://t.3i0.cn/api"
    
    func recognizeItem(image: UIImage, completion: @escaping (Result<RecognitionResponse, Error>) -> Void) {
        guard let token = UserDefaults.standard.string(forKey: "auth_token") else {
            completion(.failure(NSError(domain: "", code: 401, userInfo: [NSLocalizedDescriptionKey: "未登录"])))
            return
        }
        
        let headers: HTTPHeaders = [
            "Authorization": "Bearer \\(token)"
        ]
        
        AF.upload(multipartFormData: { multipartFormData in
            if let imageData = image.jpegData(compressionQuality: 0.8) {
                multipartFormData.append(imageData, withName: "image", fileName: "item.jpg", mimeType: "image/jpeg")
            }
        }, to: "\\(baseURL)/ai/recognize", headers: headers)
        .responseDecodable(of: RecognitionResponse.self) { response in
            switch response.result {
            case .success(let recognitionResponse):
                completion(.success(recognitionResponse))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

// 数据模型
struct RecognitionResponse: Codable {
    let success: Bool
    let data: RecognitionData
}

struct RecognitionData: Codable {
    let items: [AIItem]
    let processingTime: Double
}

struct AIItem: Codable {
    let name: String
    let category: String
    let brand: String?
    let price: Double?
    let quantity: Int
    let unit: String
    let location: String?
    let confidence: Double
    let expiryDays: Int?
    let purchaseDate: String?
    let expiryDate: String?
    let consumptionRate: ConsumptionRate?
}

struct ConsumptionRate: Codable {
    let quantity: Int
    let period: Int
    let unit: String
}
```

#### 鸿蒙 (ArkTS) 调用示例：
```typescript
import http from '@ohos.net.http';
import { BusinessError } from '@ohos.base';

class AIRecognitionService {
  private baseURL: string = 'https://t.3i0.cn/api';
  
  async recognizeItem(imageUri: string): Promise<RecognitionResponse> {
    const token = AppStorage.Get('auth_token');
    if (!token) {
      throw new Error('未登录');
    }
    
    // 创建FormData
    const formData = new FormData();
    const imageBuffer = await this.getImageBuffer(imageUri);
    formData.append('image', imageBuffer, 'item.jpg');
    
    const httpRequest = http.createHttp();
    const response = await httpRequest.request(
      `${this.baseURL}/ai/recognize`,
      {
        method: http.RequestMethod.POST,
        header: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'multipart/form-data'
        },
        extraData: formData
      }
    );
    
    if (response.responseCode === 200) {
      const result = JSON.parse(response.result.toString());
      if (result.success) {
        return result.data;
      } else {
        throw new Error(result.message || '识别失败');
      }
    } else {
      throw new Error(`HTTP ${response.responseCode}`);
    }
  }
  
  private async getImageBuffer(uri: string): Promise<ArrayBuffer> {
    // 实现图片转换为ArrayBuffer的逻辑
    // 这里需要根据具体的图片获取方式实现
    return new ArrayBuffer(0);
  }
}

interface RecognitionResponse {
  items: AIItem[];
  processingTime: number;
}

interface AIItem {
  name: string;
  category: string;
  brand?: string;
  price?: number;
  quantity: number;
  unit: string;
  location?: string;
  confidence: number;
  expiryDays?: number;
  purchaseDate?: string;
  expiryDate?: string;
  consumptionRate?: ConsumptionRate;
}

interface ConsumptionRate {
  quantity: number;
  period: number;
  unit: string;
}
```

### 2. 订单识别（多商品识别）

**接口地址**：`POST /api/ai/photo-recognize`

**功能**：识别购物小票或订单截图，返回多个商品信息

**请求格式**：
```http
POST /api/ai/photo-recognize
Authorization: Bearer {JWT_TOKEN}
Content-Type: multipart/form-data

image: <图片文件>
```

#### iOS (Swift) 调用示例：
```swift
func recognizeOrder(image: UIImage, completion: @escaping (Result<OrderRecognitionResponse, Error>) -> Void) {
    guard let token = UserDefaults.standard.string(forKey: "auth_token") else {
        completion(.failure(NSError(domain: "", code: 401, userInfo: [NSLocalizedDescriptionKey: "未登录"])))
        return
    }
    
    let headers: HTTPHeaders = [
        "Authorization": "Bearer \\(token)"
    ]
    
    AF.upload(multipartFormData: { multipartFormData in
        if let imageData = image.jpegData(compressionQuality: 0.8) {
            multipartFormData.append(imageData, withName: "image", fileName: "order.jpg", mimeType: "image/jpeg")
        }
    }, to: "\\(baseURL)/ai/photo-recognize", headers: headers)
    .responseDecodable(of: OrderRecognitionResponse.self) { response in
        switch response.result {
        case .success(let orderResponse):
            completion(.success(orderResponse))
        case .failure(let error):
            completion(.failure(error))
        }
    }
}

struct OrderRecognitionResponse: Codable {
    let success: Bool
    let data: OrderRecognitionData
}

struct OrderRecognitionData: Codable {
    let items: [AIOrderItem]
    let processingTime: Double
    let totalItems: Int
}

struct AIOrderItem: Codable {
    let name: String
    let category: String
    let brand: String?
    let price: Double?
    let quantity: Int
    let unit: String
    let confidence: Double
}
```

#### 鸿蒙 (ArkTS) 调用示例：
```typescript
async recognizeOrder(imageUri: string): Promise<OrderRecognitionResponse> {
  const token = AppStorage.Get('auth_token');
  if (!token) {
    throw new Error('未登录');
  }
  
  const formData = new FormData();
  const imageBuffer = await this.getImageBuffer(imageUri);
  formData.append('image', imageBuffer, 'order.jpg');
  
  const httpRequest = http.createHttp();
  const response = await httpRequest.request(
    `${this.baseURL}/ai/photo-recognize`,
    {
      method: http.RequestMethod.POST,
      header: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'multipart/form-data'
      },
      extraData: formData
    }
  );
  
  if (response.responseCode === 200) {
    const result = JSON.parse(response.result.toString());
    if (result.success) {
      return result.data;
    } else {
      throw new Error(result.message || '识别失败');
    }
  } else {
    throw new Error(`HTTP ${response.responseCode}`);
  }
}

interface OrderRecognitionResponse {
  items: AIOrderItem[];
  processingTime: number;
  totalItems: number;
}

interface AIOrderItem {
  name: string;
  category: string;
  brand?: string;
  price?: number;
  quantity: number;
  unit: string;
  confidence: number;
}
```

### 3. AI服务状态检查

**接口地址**：`GET /api/ai/status`

**功能**：检查AI服务是否可用

#### iOS (Swift) 调用示例：
```swift
func checkAIStatus(completion: @escaping (Result<AIStatusResponse, Error>) -> Void) {
    guard let token = UserDefaults.standard.string(forKey: "auth_token") else {
        completion(.failure(NSError(domain: "", code: 401, userInfo: [NSLocalizedDescriptionKey: "未登录"])))
        return
    }
    
    let headers: HTTPHeaders = [
        "Authorization": "Bearer \\(token)"
    ]
    
    AF.request("\\(baseURL)/ai/status", headers: headers)
        .responseDecodable(of: AIStatusResponse.self) { response in
            switch response.result {
            case .success(let statusResponse):
                completion(.success(statusResponse))
            case .failure(let error):
                completion(.failure(error))
            }
        }
}

struct AIStatusResponse: Codable {
    let success: Bool
    let data: AIStatusData
}

struct AIStatusData: Codable {
    let aiService: AIServiceInfo
    let lastCheck: String
}

struct AIServiceInfo: Codable {
    let available: Bool
    let model: String
    let provider: String
    let features: [String]
}
```

#### 鸿蒙 (ArkTS) 调用示例：
```typescript
async checkAIStatus(): Promise<AIStatusResponse> {
  const token = AppStorage.Get('auth_token');
  if (!token) {
    throw new Error('未登录');
  }
  
  const httpRequest = http.createHttp();
  const response = await httpRequest.request(
    `${this.baseURL}/ai/status`,
    {
      method: http.RequestMethod.GET,
      header: {
        'Authorization': `Bearer ${token}`
      }
    }
  );
  
  if (response.responseCode === 200) {
    const result = JSON.parse(response.result.toString());
    if (result.success) {
      return result.data;
    } else {
      throw new Error(result.message || '状态检查失败');
    }
  } else {
    throw new Error(`HTTP ${response.responseCode}`);
  }
}

interface AIStatusResponse {
  aiService: AIServiceInfo;
  lastCheck: string;
}

interface AIServiceInfo {
  available: boolean;
  model: string;
  provider: string;
  features: string[];
}
```

## 🔐 用户认证API接口

### 用户登录

**接口地址**：`POST /api/auth/login`

**功能**：用户登录，获取JWT访问令牌

**请求格式**：
```http
POST /api/auth/login
Content-Type: application/json

{
  "username": "用户名或邮箱",
  "password": "密码",
  "captcha": "验证码",
  "captchaId": "验证码ID"
}
```

#### iOS (Swift) 调用示例：
```swift
struct LoginRequest: Codable {
    let username: String
    let password: String
    let captcha: String
    let captchaId: String
}

struct LoginResponse: Codable {
    let success: Bool
    let data: LoginData
}

struct LoginData: Codable {
    let token: String
    let user: UserInfo
}

struct UserInfo: Codable {
    let id: Int
    let username: String
    let email: String
}

class AuthService {
    
    static let shared = AuthService()
    private let baseURL = "https://t.3i0.cn/api"
    
    func login(username: String, password: String, captcha: String, captchaId: String, completion: @escaping (Result<LoginData, Error>) -> Void) {
        let loginRequest = LoginRequest(username: username, password: password, captcha: captcha, captchaId: captchaId)
        
        AF.request("\\(baseURL)/auth/login", method: .post, parameters: loginRequest, encoder: JSONParameterEncoder.default)
            .responseDecodable(of: LoginResponse.self) { response in
                switch response.result {
                case .success(let loginResponse):
                    if loginResponse.success {
                        // 保存Token到Keychain
                        KeychainHelper.saveToken(loginResponse.data.token)
                        // 保存用户信息
                        UserDefaults.standard.set(loginResponse.data.user.id, forKey: "user_id")
                        UserDefaults.standard.set(loginResponse.data.user.username, forKey: "username")
                        UserDefaults.standard.set(loginResponse.data.user.email, forKey: "email")
                        
                        completion(.success(loginResponse.data))
                    } else {
                        completion(.failure(NSError(domain: "", code: 400, userInfo: [NSLocalizedDescriptionKey: "登录失败"])))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    func getToken() -> String? {
        return KeychainHelper.getToken()
    }
    
    func isLoggedIn() -> Bool {
        return getToken() != nil
    }
    
    func logout() {
        KeychainHelper.deleteToken()
        UserDefaults.standard.removeObject(forKey: "user_id")
        UserDefaults.standard.removeObject(forKey: "username")
        UserDefaults.standard.removeObject(forKey: "email")
    }
}

// Keychain助手类
class KeychainHelper {
    static func saveToken(_ token: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: "auth_token",
            kSecValueData as String: token.data(using: .utf8)!
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    static func getToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: "auth_token",
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        
        if let data = result as? Data {
            return String(data: data, encoding: .utf8)
        }
        return nil
    }
    
    static func deleteToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: "auth_token"
        ]
        SecItemDelete(query as CFDictionary)
    }
}
```

#### 鸿蒙 (ArkTS) 调用示例：
```typescript
interface LoginRequest {
  username: string;
  password: string;
  captcha: string;
  captchaId: string;
}

interface LoginResponse {
  success: boolean;
  data: LoginData;
}

interface LoginData {
  token: string;
  user: UserInfo;
}

interface UserInfo {
  id: number;
  username: string;
  email: string;
}

class AuthService {
  private baseURL: string = 'https://t.3i0.cn/api';
  private storage: LocalStorage = new LocalStorage();
  
  async login(username: string, password: string, captcha: string, captchaId: string): Promise<LoginData> {
    const loginRequest: LoginRequest = {
      username,
      password,
      captcha,
      captchaId
    };
    
    const httpRequest = http.createHttp();
    const response = await httpRequest.request(
      `${this.baseURL}/auth/login`,
      {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: JSON.stringify(loginRequest)
      }
    );
    
    if (response.responseCode === 200) {
      const result = JSON.parse(response.result.toString()) as LoginResponse;
      if (result.success) {
        // 保存Token和用户信息
        this.storage.set('auth_token', result.data.token);
        this.storage.set('user_id', result.data.user.id.toString());
        this.storage.set('username', result.data.user.username);
        this.storage.set('email', result.data.user.email);
        
        return result.data;
      } else {
        throw new Error(result.message || '登录失败');
      }
    } else {
      throw new Error(`HTTP ${response.responseCode}`);
    }
  }
  
  getToken(): string | null {
    return this.storage.get('auth_token');
  }
  
  isLoggedIn(): boolean {
    return this.getToken() !== null;
  }
  
  logout(): void {
    this.storage.delete('auth_token');
    this.storage.delete('user_id');
    this.storage.delete('username');
    this.storage.delete('email');
  }
  
  getUserInfo(): UserInfo | null {
    const userId = this.storage.get('user_id');
    const username = this.storage.get('username');
    const email = this.storage.get('email');
    
    if (userId && username && email) {
      return {
        id: parseInt(userId),
        username,
        email
      };
    }
    return null;
  }
}
```

### 获取验证码（登录前调用）

**接口地址**：`GET /api/auth/captcha`

**功能**：获取验证码图片和ID

**请求格式**：
```http
GET /api/auth/captcha
```

#### iOS (Swift) 调用示例：
```swift
struct CaptchaResponse: Codable {
    let success: Bool
    let data: CaptchaData
}

struct CaptchaData: Codable {
    let captchaId: String
    let image: String  // Base64编码的图片
}

func getCaptcha(completion: @escaping (Result<CaptchaData, Error>) -> Void) {
    AF.request("\\(baseURL)/auth/captcha", method: .get)
        .responseDecodable(of: CaptchaResponse.self) { response in
            switch response.result {
            case .success(let captchaResponse):
                if captchaResponse.success {
                    completion(.success(captchaResponse.data))
                } else {
                    completion(.failure(NSError(domain: "", code: 400, userInfo: [NSLocalizedDescriptionKey: "获取验证码失败"])))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
}
```

#### 鸿蒙 (ArkTS) 调用示例：
```typescript
interface CaptchaResponse {
  success: boolean;
  data: CaptchaData;
}

interface CaptchaData {
  captchaId: string;
  image: string; // Base64编码的图片
}

async getCaptcha(): Promise<CaptchaData> {
  const httpRequest = http.createHttp();
  const response = await httpRequest.request(
    `${this.baseURL}/auth/captcha`,
    {
      method: http.RequestMethod.GET
    }
  );
  
  if (response.responseCode === 200) {
    const result = JSON.parse(response.result.toString()) as CaptchaResponse;
    if (result.success) {
      return result.data;
    } else {
      throw new Error(result.message || '获取验证码失败');
    }
  } else {
    throw new Error(`HTTP ${response.responseCode}`);
  }
}
```

## 📱 使用示例

### 完整登录流程

#### iOS 完整示例：
```swift
class LoginViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var captchaTextField: UITextField!
    @IBOutlet weak var captchaImageView: UIImageView!
    
    private var captchaId: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        loadCaptcha()
    }
    
    private func loadCaptcha() {
        AuthService.shared.getCaptcha { [weak self] result in
            switch result {
            case .success(let captchaData):
                self?.captchaId = captchaData.captchaId
                if let imageData = Data(base64Encoded: captchaData.image),
                   let image = UIImage(data: imageData) {
                    self?.captchaImageView.image = image
                }
            case .failure(let error):
                self?.showAlert(message: "加载验证码失败: \\(error.localizedDescription)")
            }
        }
    }
    
    @IBAction func loginButtonTapped(_ sender: UIButton) {
        guard let username = usernameTextField.text,
              let password = passwordTextField.text,
              let captcha = captchaTextField.text else {
            showAlert(message: "请填写完整信息")
            return
        }
        
        AuthService.shared.login(
            username: username,
            password: password,
            captcha: captcha,
            captchaId: captchaId
        ) { [weak self] result in
            switch result {
            case .success(let loginData):
                // 登录成功，跳转到主页面
                self?.navigateToMainScreen()
                
            case .failure(let error):
                self?.showAlert(message: "登录失败: \\(error.localizedDescription)")
                self?.loadCaptcha() // 重新加载验证码
            }
        }
    }
    
    private func navigateToMainScreen() {
        // 跳转到主页面
        let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let mainVC = mainStoryboard.instantiateViewController(withIdentifier: "MainTabBarController")
        UIApplication.shared.windows.first?.rootViewController = mainVC
    }
}
```

#### 鸿蒙 完整示例：
```typescript
@Entry
@Component
struct LoginPage {
  @State username: string = ''
  @State password: string = ''
  @State captcha: string = ''
  @State captchaImage: string = ''
  @State captchaId: string = ''
  @State isLoading: boolean = false
  
  private authService = new AuthService()
  
  aboutToAppear() {
    this.loadCaptcha()
  }
  
  private async loadCaptcha() {
    try {
      const captchaData = await this.authService.getCaptcha()
      this.captchaId = captchaData.captchaId
      this.captchaImage = captchaData.image
    } catch (error) {
      promptAction.showToast({ message: `加载验证码失败: ${error.message}` })
    }
  }
  
  build() {
    Column({ space: 20 }) {
      Text('用户登录')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
      
      TextInput({ placeholder: '用户名或邮箱' })
        .onChange((value: string) => {
          this.username = value
        })
      
      TextInput({ placeholder: '密码' })
        .type(InputType.Password)
        .onChange((value: string) => {
          this.password = value
        })
      
      Row() {
        TextInput({ placeholder: '验证码' })
          .width('60%')
          .onChange((value: string) => {
            this.captcha = value
          })
        
        if (this.captchaImage) {
          Image(`data:image/png;base64,${this.captchaImage}`)
            .width('35%')
            .height(40)
            .onClick(() => this.loadCaptcha())
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      
      Button('登录')
        .onClick(() => this.login())
        .enabled(!this.isLoading)
      
      if (this.isLoading) {
        LoadingProgress()
      }
    }
    .padding(20)
    .width('100%')
    .height('100%')
  }
  
  private async login() {
    if (!this.username || !this.password || !this.captcha) {
      promptAction.showToast({ message: '请填写完整信息' })
      return
    }
    
    this.isLoading = true
    
    try {
      await this.authService.login(
        this.username,
        this.password,
        this.captcha,
        this.captchaId
      )
      
      // 登录成功，跳转到主页面
      router.pushUrl({ url: 'pages/MainPage' })
      
    } catch (error) {
      promptAction.showToast({ message: `登录失败: ${error.message}` })
      this.loadCaptcha() // 重新加载验证码
    } finally {
      this.isLoading = false
    }
  }
}
```

## 🔗 集成使用

### 登录后调用AI识别API

#### iOS 集成示例：
```swift
class ItemRecognitionViewController: UIViewController {
    
    @IBAction func recognizeButtonTapped(_ sender: UIButton) {
        // 1. 检查是否已登录
        guard AuthService.shared.isLoggedIn() else {
            // 未登录，跳转到登录页面
            let loginStoryboard = UIStoryboard(name: "Login", bundle: nil)
            let loginVC = loginStoryboard.instantiateViewController(withIdentifier: "LoginViewController")
            present(loginVC, animated: true)
            return
        }
        
        // 2. 检查AI服务状态
        AIRecognitionService.shared.checkAIStatus { [weak self] result in
            switch result {
            case .success(let statusResponse):
                if statusResponse.data.aiService.available {
                    // 3. 服务可用，进行识别
                    self?.performRecognition()
                } else {
                    self?.showAlert(message: "AI服务暂不可用")
                }
            case .failure(let error):
                self?.showAlert(message: "状态检查失败: \\(error.localizedDescription)")
            }
        }
    }
    
    private func performRecognition() {
        guard let image = selectedImage else { return }
        
        // 根据识别类型调用不同接口
        if isOrderRecognition {
            // 订单识别
            AIRecognitionService.shared.recognizeOrder(image: image) { [weak self] result in
                self?.handleRecognitionResult(result)
            }
        } else {
            // 物品识别
            AIRecognitionService.shared.recognizeItem(image: image) { [weak self] result in
                self?.handleRecognitionResult(result)
            }
        }
    }
    
    private func handleRecognitionResult<T>(_ result: Result<T, Error>) {
        switch result {
        case .success(let response):
            // 处理识别结果
            print("识别成功: \\(response)")
            // 跳转到确认页面
            navigateToConfirmation(response)
            
        case .failure(let error):
            showAlert(message: "识别失败: \\(error.localizedDescription)")
        }
    }
}
```

#### 鸿蒙 完整示例：
```typescript
@Entry
@Component
struct ItemRecognitionPage {
  @State selectedImage: string = ''
  @State isOrderRecognition: boolean = false
  @State isLoading: boolean = false
  
  private aiService = new AIRecognitionService()
  
  build() {
    Column() {
      // 图片选择区域
      Image(this.selectedImage)
        .width('100%')
        .height(200)
        .objectFit(ImageFit.Contain)
      
      // 识别按钮
      Button('开始识别')
        .onClick(() => this.startRecognition())
        .enabled(!this.isLoading)
      
      // 加载指示器
      if (this.isLoading) {
        LoadingProgress()
      }
    }
  }
  
  private async startRecognition() {
    if (!this.selectedImage) {
      promptAction.showToast({ message: '请先选择图片' })
      return
    }
    
    this.isLoading = true
    
    try {
      // 1. 检查AI服务状态
      const status = await this.aiService.checkAIStatus()
      if (!status.aiService.available) {
        promptAction.showToast({ message: 'AI服务暂不可用' })
        return
      }
      
      // 2. 进行识别
      let result
      if (this.isOrderRecognition) {
        result = await this.aiService.recognizeOrder(this.selectedImage)
      } else {
        result = await this.aiService.recognizeItem(this.selectedImage)
      }
      
      // 3. 处理结果
      this.handleRecognitionResult(result)
      
    } catch (error) {
      promptAction.showToast({ message: `识别失败: ${error.message}` })
    } finally {
      this.isLoading = false
    }
  }
  
  private handleRecognitionResult(result: any) {
    // 跳转到确认页面
    router.push({
      url: 'pages/RecognitionResult',
      params: { recognitionResult: JSON.stringify(result) }
    })
  }
}
```

## ⚠️ 错误处理

### 常见错误码
- `400`: 请求参数错误
- `401`: 未授权，需要登录
- `413`: 图片文件过大
- `415`: 不支持的图片格式
- `429`: 请求频率限制
- `500`: 服务器内部错误
- `503`: AI服务不可用

### 错误处理建议
1. **网络错误**：显示友好的网络错误提示
2. **认证失败**：引导用户重新登录
3. **图片过大**：提示用户压缩图片或选择其他图片
4. **AI服务不可用**：显示服务维护中的提示
5. **识别失败**：提供手动输入的备选方案

## 🔧 最佳实践

1. **图片预处理**：
   - 压缩图片到合适大小（建议不超过2MB）
   - 确保图片清晰度
   - 裁剪无关区域

2. **用户体验优化**：
   - 显示识别进度
   - 提供取消操作
   - 支持重试机制
   - 显示识别置信度

3. **性能优化**：
   - 缓存识别结果
   - 批量处理多个商品
   - 异步处理避免阻塞UI

4. **安全性**：
   - 验证用户权限
   - 限制请求频率
   - 加密敏感数据