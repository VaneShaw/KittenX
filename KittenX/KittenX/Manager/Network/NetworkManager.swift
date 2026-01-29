//
//  NetworkManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation
import Alamofire
import SVProgressHUD

/// 网络请求成功回调
typealias NetworkSuccessBlock = (Any) -> Void

/// 网络请求失败回调
typealias NetworkFailureBlock = (Error) -> Void

/// 网络管理器
/// 负责所有网络请求的统一管理
class NetworkManager {
    
    /// 单例实例
    static let shared = NetworkManager()
    
    /// Alamofire Session
    private var session: Session
    
    /// 初始化
    private init() {
        // 配置Session
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = NetworkTimeout.request
        configuration.timeoutIntervalForResource = NetworkTimeout.download
        
        // 创建Session
        self.session = Session(configuration: configuration)
        
        // 设置公共请求头
        setupCommonHeaders()
    }
    
    // MARK: - Setup Common Headers
    
    /// 设置公共请求头
    private func setupCommonHeaders() {
        updateCommonHeaders()
    }
    
    /// 更新公共请求头
    func updateCommonHeaders() {
        // 获取设备信息
        let deviceInfo = DeviceIdentifierManager.shared.getDeviceInfo()
        let device = UIDevice.current
        let bundle = Bundle.main
        
        let shortVersion = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let buildVersion = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        let deviceId = deviceInfo["uuid"] as? String ?? ""
        
        // 设置公共请求头（这些会在每次请求时自动添加）
        // 注意：Alamofire的请求头需要在每次请求时设置，这里先定义方法
    }
    
    /// 获取当前语言代码
    private func getCurrentLanguageCode() -> String {
        let languageCode = LanguageManager.shared.currentLanguageCode
        if languageCode.isEmpty {
            let preferredLanguages = Locale.preferredLanguages
            if let firstLanguage = preferredLanguages.first {
                return languageHeaderValueForCode(firstLanguage)
            }
        }
        return languageHeaderValueForCode(languageCode)
    }
    
    /// 将语言代码转换为请求头值
    private func languageHeaderValueForCode(_ languageCode: String) -> String {
        let normalized = languageCode.lowercased()
        if normalized.contains("zh-hant") || normalized.contains("zh_tw") {
            return LanguageCode.zhTW
        }
        if normalized.hasPrefix("en") {
            return LanguageCode.enUS
        }
        return LanguageCode.zhCN
    }
    
    /// 构建公共请求头
    private func buildCommonHeaders() -> HTTPHeaders {
        let deviceInfo = DeviceIdentifierManager.shared.getDeviceInfo()
        let device = UIDevice.current
        let bundle = Bundle.main
        
        let shortVersion = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let buildVersion = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        let deviceId = deviceInfo["uuid"] as? String ?? ""
        
        var headers: HTTPHeaders = [
            HeaderField.accept: "*/*",
            HeaderField.acceptLanguage: getCurrentLanguageCode(),
            HeaderField.appVersion: shortVersion,
            HeaderField.versionName: shortVersion,
            HeaderField.versionCode: buildVersion,
            HeaderField.systemName: SystemInfo.systemName,
            HeaderField.systemVersion: device.systemVersion,
            HeaderField.deviceId: deviceId,
            HeaderField.deviceModel: device.model,
            HeaderField.apiVersion: APIVersion.version,
            HeaderField.effectiveIMEI: deviceId,
            HeaderField.equipmentBrand: SystemInfo.equipmentBrand,
            "Package-Name": SystemInfo.packageName
        ]
        
        // TODO: 后续再开放 Adjust 和 NSUserTrackingUsageDescription 功能
        // 暂时注释掉 Adjust 相关请求头
        /*
        // 添加Adjust相关请求头
        let adjustManager = AdjustManager.shared
        
        // channel
        if let channel = adjustManager.getChannel(), !channel.isEmpty {
            headers[HeaderField.channel] = channel
        }
        
        // idfa
        if let idfa = adjustManager.getIDFA(), !idfa.isEmpty {
            headers[HeaderField.idfa] = idfa
        }
        
        // adid
        if let adid = adjustManager.getAdid(), !adid.isEmpty {
            headers[HeaderField.adid] = adid
        }
        */
        
        return headers
    }
    
    // MARK: - Authentication Methods
    
    /// 设置Basic认证（用于登录和刷新token接口）
    func setBasicAuth() {
        // Basic认证在请求时通过headers设置（与OC版本保持一致，使用硬编码的Base64字符串）
        // 这里保留方法以保持API一致性
        KittenXLog("设置Basic认证完成")
    }
    
    /// 设置Bearer认证（用于除登录和刷新token外的其他接口）
    /// - Parameter token: 从登录或刷新token接口返回的token
    func setBearerAuthWithToken(_ token: String) {
        if !token.isEmpty {
            let tokenType = UserManager.shared.getTokenType()
            // Bearer认证在请求时通过headers设置
            KittenXLog("设置Bearer认证完成: \(tokenType) \(token)")
        } else {
            KittenXLog("Token为空，跳过Bearer认证设置")
        }
    }
    
    /// 清除认证信息
    func clearAuth() {
        // Alamofire中认证信息通过headers设置，这里保留方法以保持API一致性
        KittenXLog("清除认证信息完成")
    }
    
    // MARK: - GET Request
    
    /// GET请求
    /// - Parameters:
    ///   - url: 请求地址
    ///   - parameters: 请求参数
    ///   - success: 成功回调
    ///   - failure: 失败回调
    func GET(_ url: String, parameters: [String: Any]? = nil, success: @escaping NetworkSuccessBlock, failure: @escaping NetworkFailureBlock) {
        updateCommonHeaders()
        
        // 构建请求头
        var headers = buildCommonHeaders()
        
        // 检查是否需要认证
        let isNoAuthApi = url.contains("/getChannelByAdjust") || 
                         url.contains("/addAdjustEvent") ||
                         url.contains("/getAppConfig")
        
        if !url.contains("/login") && !url.contains("/refresh/token") && !isNoAuthApi {
            if let accessToken = UserManager.shared.getAccessToken(), !accessToken.isEmpty {
                let tokenType = UserManager.shared.getTokenType()
                headers[HeaderField.authorization] = "\(tokenType) \(accessToken)"
            }
        }
        
        // 打印请求信息
        KittenXLog("GET \(url)\nHeaders: \(headers)\nParams: \(parameters ?? [:])")
        
        // 发送请求
        session.request(url, method: .get, parameters: parameters, headers: headers)
            .validate()
            .responseJSON { [weak self] response in
                self?.handleResponse(response: response, success: success, failure: failure)
            }
    }
    
    // MARK: - POST Request
    
    /// POST请求（使用x-www-form-urlencoded格式）
    /// - Parameters:
    ///   - url: 请求地址
    ///   - parameters: 请求参数
    ///   - success: 成功回调
    ///   - failure: 失败回调
    func POST(_ url: String, parameters: [String: Any]? = nil, success: @escaping NetworkSuccessBlock, failure: @escaping NetworkFailureBlock) {
        updateCommonHeaders()
        
        // 构建请求头
        var headers = buildCommonHeaders()
        headers[HeaderField.contentType] = ContentType.form
        
        // 检查是否需要认证
        let isNoAuthApi = url.contains("/getChannelByAdjust") || 
                         url.contains("/addAdjustEvent") ||
                         url.contains("/getAppConfig")
        
        if url.contains("/login") || url.contains("/refresh/token") {
            // Basic认证（与OC版本保持一致，使用硬编码的Base64字符串）
            headers[HeaderField.authorization] = "Basic d2VraW5nOndla2luZw=="
        } else if !isNoAuthApi {
            // Bearer认证
            if let accessToken = UserManager.shared.getAccessToken(), !accessToken.isEmpty {
                let tokenType = UserManager.shared.getTokenType()
                headers[HeaderField.authorization] = "\(tokenType) \(accessToken)"
            }
        }
        
        // 打印请求信息
        KittenXLog("POST \(url)\nHeaders: \(headers)\nParams: \(parameters ?? [:])")
        
        if let params = parameters {
            do {
                let requestData = try JSONSerialization.data(withJSONObject: params, options: [])
                if let requestBody = String(data: requestData, encoding: .utf8) {
                    KittenXLog("Request Body: \(requestBody)")
                }
            } catch {
                KittenXLog("Request Body: (序列化失败)")
            }
        } else {
            KittenXLog("Request Body: (无参数)")
        }
        
        // 发送请求
        session.request(url, method: .post, parameters: parameters, encoding: URLEncoding.default, headers: headers)
            .validate()
            .responseJSON { [weak self] response in
                self?.handleResponse(response: response, success: success, failure: failure)
            }
    }
    
    // MARK: - Response Handling
    
    /// 处理响应
    private func handleResponse(response: AFDataResponse<Any>, success: @escaping NetworkSuccessBlock, failure: @escaping NetworkFailureBlock) {
        switch response.result {
        case .success(let value):
            // 校验响应对象
            guard let dict = value as? [String: Any] else {
                let errorMessage = LocalString("服务器响应格式错误")
                DispatchQueue.main.async {
                    SVProgressHUD.showError(withStatus: errorMessage)
                }
                let error = NSError(domain: "NetworkError", code: -1002, userInfo: [NSLocalizedDescriptionKey: errorMessage])
                failure(error)
                return
            }
            
            let code = dict["code"] as? Int ?? -1
            if code == 0 {
                success(value)
            } else if code == 1 {
                // Token失效
                KittenXLog("Token失效，准备跳转登录页")
                let accessToken = UserManager.shared.getAccessToken()
                let errorMessage = (accessToken == nil || accessToken!.isEmpty) ? "" : LocalString("登录已过期，请重新登录")
                handleTokenExpired(message: errorMessage)
                let error = NSError(domain: "TokenExpiredError", code: 1, userInfo: [NSLocalizedDescriptionKey: errorMessage])
                failure(error)
            } else {
                let message = dict["message"] as? String ?? LocalString("请求失败，请稍后重试")
                DispatchQueue.main.async {
                    SVProgressHUD.showError(withStatus: message)
                }
                let error = NSError(domain: "BusinessError", code: code, userInfo: [NSLocalizedDescriptionKey: message, "responseObject": dict])
                failure(error)
            }
            
        case .failure(let error):
            KittenXLog("请求失败: \(error)")
            if let data = response.data, let responseString = String(data: data, encoding: .utf8) {
                KittenXLog("响应数据: \(responseString)")
            }
            
            // 自动显示错误提示
            showErrorToast(error)
            failure(error)
        }
    }
    
    // MARK: - Error Handling
    
    /// 显示错误Toast
    private func showErrorToast(_ error: Error) {
        let errorMessage = getErrorMessageFromError(error)
        DispatchQueue.main.async {
            SVProgressHUD.showError(withStatus: errorMessage)
        }
    }
    
    /// 从错误中获取错误信息
    private func getErrorMessageFromError(_ error: Error) -> String {
        var errorMessage = LocalString("网络请求失败")
        
        if let localizedError = error as? AFError {
            switch localizedError {
            case .sessionTaskFailed(let sessionError):
                if let urlError = sessionError as? URLError {
                    switch urlError.code {
                    case .notConnectedToInternet:
                        errorMessage = LocalString("网络错误")
                    case .timedOut:
                        errorMessage = LocalString("网络连接超时")
                    case .cannotFindHost:
                        errorMessage = LocalString("无法连接到服务器")
                    case .cannotConnectToHost:
                        errorMessage = LocalString("服务器连接失败")
                    case .networkConnectionLost:
                        errorMessage = LocalString("网络连接中断")
                    case .badServerResponse:
                        errorMessage = LocalString("服务器响应异常")
                    default:
                        errorMessage = String(format: LocalString("请求失败 (错误码: %ld)"), urlError.code.rawValue)
                    }
                }
            default:
                let description = error.localizedDescription
                if !description.isEmpty {
                    errorMessage = description
                }
            }
        } else {
            let description = error.localizedDescription
            if !description.isEmpty {
                errorMessage = description
            }
        }
        
        return errorMessage
    }
    
    // MARK: - Token Expired Handling
    
    /// 处理Token过期
    private func handleTokenExpired(message: String) {
        // 清除所有用户信息
        UserManager.shared.logout()
        
        // 如果有错误消息，显示提示
        if !message.isEmpty {
            DispatchQueue.main.async {
                SVProgressHUD.showError(withStatus: message)
            }
        }
        
        // 跳转到登录页
        DispatchQueue.main.async {
            self.navigateToLoginPage()
        }
    }
    
    /// 跳转到登录页
    private func navigateToLoginPage() {
        var window: UIWindow?
        
        // iOS 13+
        if #available(iOS 13.0, *) {
            // iOS 13+ 从所有connectedScenes中查找window
            for scene in UIApplication.shared.connectedScenes {
                if let windowScene = scene as? UIWindowScene {
                    // 优先查找激活的scene
                    if windowScene.activationState == .foregroundActive {
                        window = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
                        if window != nil {
                            break
                        }
                    }
                }
            }
            
            // 如果还没找到，尝试从所有scene中查找
            if window == nil {
                for scene in UIApplication.shared.connectedScenes {
                    if let windowScene = scene as? UIWindowScene {
                        window = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
                        if window != nil {
                            break
                        }
                    }
                }
            }
        } else {
            // iOS 12及以下版本
            window = UIApplication.shared.delegate?.window ?? nil
            if window == nil {
                window = UIApplication.shared.windows.first(where: { $0.isKeyWindow })
            }
        }
        
        guard let targetWindow = window else {
            KittenXError("无法获取window，无法跳转到登录页")
            return
        }
        
        // 创建登录页面（使用动态类创建，与OC版本保持一致）
        if let loginClass = NSClassFromString("KittenX.LoginViewController") as? UIViewController.Type {
            let loginVC = loginClass.init()
            // 淡入淡出动画切换
            UIView.transition(with: targetWindow, duration: 0.5, options: .transitionCrossDissolve, animations: {
                targetWindow.rootViewController = loginVC
            }, completion: nil)
        } else {
            // 如果没有找到LoginViewController，创建一个简单的提示页面
            let vc = UIViewController()
            vc.view.backgroundColor = .white
            
            let label = UILabel()
            label.text = LocalString("登录已过期，请重新登录")
            label.textAlignment = .center
            label.frame = vc.view.bounds
            vc.view.addSubview(label)
            
            UIView.transition(with: targetWindow, duration: 0.5, options: .transitionCrossDissolve, animations: {
                targetWindow.rootViewController = vc
            }, completion: nil)
        }
    }
}

