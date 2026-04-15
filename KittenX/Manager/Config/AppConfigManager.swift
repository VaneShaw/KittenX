//
//  AppConfigManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 应用配置成功回调
typealias AppConfigSuccessBlock = (AppConfigModel) -> Void

/// 应用配置失败回调
typealias AppConfigFailureBlock = (Error) -> Void

/// 应用配置管理器
/// 负责获取和管理应用配置信息
class AppConfigManager {
    
    /// 单例实例
    static let shared = AppConfigManager()
    
    /// 当前应用配置
    private(set) var currentConfig: AppConfigModel?
    
    /// 配置是否已加载
    private(set) var isConfigLoaded = false
    
    /// 配置最后更新时间
    private(set) var lastUpdateTime: Date?
    
    /// UserDefaults Key
    private let kConfigKey = "AppConfig"
    private let kConfigUpdateTimeKey = "AppConfigUpdateTime"
    
    /// 默认缓存时间（30分钟）
    private let defaultCacheTime: TimeInterval = 1800
    
    private init() {
        loadCachedConfig()
    }
    
    // MARK: - 配置获取
    
    /// 获取应用配置
    /// - Parameters:
    ///   - success: 成功回调
    ///   - failure: 失败回调
    func getAppConfig(success: @escaping AppConfigSuccessBlock, failure: @escaping AppConfigFailureBlock) {
        getAppConfig(forceRefresh: false, success: success, failure: failure)
    }
    
    /// 获取应用配置（带缓存）
    /// - Parameters:
    ///   - forceRefresh: 是否强制刷新
    ///   - success: 成功回调
    ///   - failure: 失败回调
    func getAppConfig(forceRefresh: Bool, success: @escaping AppConfigSuccessBlock, failure: @escaping AppConfigFailureBlock) {
        // 如果不强制刷新且已有缓存，直接返回缓存
        if !forceRefresh, let config = currentConfig, shouldUseCachedConfig() {
            KittenXLog("使用缓存的配置")
            success(config)
            return
        }
        
        // 构建请求URL
        let url = ServerAPI.getAppConfig
        
        KittenXLog("请求应用配置: \(url)")
        
        // 发送GET请求
        NetworkManager.shared.GET(url, parameters: nil, success: { [weak self] responseObject in
            self?.handleConfigResponse(responseObject: responseObject, success: success, failure: failure)
        }, failure: { [weak self] error in
            KittenXError("获取应用配置失败: \(error.localizedDescription)")
            failure(error)
        })
    }
    
    /// 处理配置响应
    private func handleConfigResponse(responseObject: Any, success: @escaping AppConfigSuccessBlock, failure: @escaping AppConfigFailureBlock) {
        // 解析响应（与OC版本保持一致，使用APIResponseModel）
        guard let dict = responseObject as? [String: Any] else {
            let error = NSError(domain: "AppConfigManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "响应数据解析失败"])
            KittenXError("响应数据不是字典类型")
            failure(error)
            return
        }
        
        // 使用APIResponseAnyModel解析（与OC版本的APIResponseModel对应）
        let response: APIResponseAnyModel
        do {
            // 序列化字典为JSON数据
            let responseData: Data
            do {
                responseData = try JSONSerialization.data(withJSONObject: dict, options: [])
                KittenXLog("响应数据序列化成功，数据大小: \(responseData.count) bytes")
            } catch {
                let error = NSError(domain: "AppConfigManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "响应数据序列化失败: \(error.localizedDescription)"])
                KittenXError("响应数据序列化失败: \(error.localizedDescription)")
                KittenXError("原始字典: \(dict)")
                failure(error)
                return
            }
            
            // 打印JSON字符串用于调试
            if let jsonString = String(data: responseData, encoding: .utf8) {
                KittenXLog("响应JSON数据: \(jsonString)")
            }
            
            // 解码JSON数据为APIResponseAnyModel
            do {
                response = try JSONDecoder().decode(APIResponseAnyModel.self, from: responseData)
                KittenXLog("响应数据解码成功，code: \(response.code)")
            } catch let decodingError as DecodingError {
                let errorMessage = getDecodingErrorMessage(decodingError)
                let error = NSError(domain: "AppConfigManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "响应数据解码失败: \(errorMessage)"])
                KittenXError("响应数据解码失败: \(errorMessage)")
                if let jsonString = String(data: responseData, encoding: .utf8) {
                    KittenXError("JSON数据: \(jsonString)")
                }
                failure(error)
                return
            } catch {
                let error = NSError(domain: "AppConfigManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "响应数据解析失败: \(error.localizedDescription)"])
                KittenXError("响应数据解析失败: \(error.localizedDescription)")
                failure(error)
                return
            }
        }
        
        // 检查响应是否成功（code 0 即为成功）
        if response.code != 0 {
            let error = NSError(domain: "AppConfigManager", code: response.code, userInfo: [NSLocalizedDescriptionKey: response.errorMessage ?? "请求失败"])
            KittenXError("配置请求失败，错误码: \(response.code), 错误信息: \(response.errorMessage ?? "")")
            failure(error)
            return
        }
        
        // 解析配置数据
        let configData = response.dataDictionary
        if configData.isEmpty {
            let error = NSError(domain: "AppConfigManager", code: -2, userInfo: [NSLocalizedDescriptionKey: "配置数据为空"])
            KittenXError("配置数据为空")
            failure(error)
            return
        }
        
        // 创建配置模型
        guard let configModel = AppConfigModel(dict: configData) else {
            let error = NSError(domain: "AppConfigManager", code: -3, userInfo: [NSLocalizedDescriptionKey: "配置模型创建失败"])
            KittenXError("配置模型创建失败，配置数据: \(configData)")
            failure(error)
            return
        }
        
        // 保存配置
        saveConfig(configModel)
        
        KittenXLog("应用配置获取成功: \(configModel.configDescription())")
        
        success(configModel)
    }
    
    // MARK: - 配置管理
    
    /// 清除配置缓存
    func clearConfigCache() {
        UserDefaults.standard.removeObject(forKey: kConfigKey)
        UserDefaults.standard.removeObject(forKey: kConfigUpdateTimeKey)
        UserDefaults.standard.synchronize()
        
        currentConfig = nil
        isConfigLoaded = false
        lastUpdateTime = nil
        
        KittenXLog("配置缓存已清除")
    }
    
    /// 检查配置是否需要更新
    /// - Returns: 是否需要更新
    func shouldUpdateConfig() -> Bool {
        guard let config = currentConfig, let updateTime = lastUpdateTime else {
            return true
        }
        
        // 检查缓存时间
        let timeSinceLastUpdate = Date().timeIntervalSince(updateTime)
        let cacheTime = TimeInterval(config.cacheTime ?? 0)
        let effectiveCacheTime = cacheTime > 0 ? cacheTime : defaultCacheTime
        
        return timeSinceLastUpdate > effectiveCacheTime
    }
    
    /// 获取缓存的配置
    /// - Returns: 缓存的配置，如果没有则返回nil
    func getCachedConfig() -> AppConfigModel? {
        return currentConfig
    }
    
    /// 检查是否应该使用缓存的配置
    private func shouldUseCachedConfig() -> Bool {
        return currentConfig != nil && !shouldUpdateConfig()
    }
    
    // MARK: - 配置信息获取
    
    /// 获取应用版本信息
    /// - Returns: 版本信息字典
    func getVersionInfo() -> [String: Any] {
        guard let config = currentConfig else {
            return [:]
        }
        
        return [
            "appVersion": config.appVersion ?? "",
            "latestVersion": config.latestVersion ?? "",
            "minVersion": config.minVersion ?? "",
            "needUpdate": config.needUpdate(),
            "forceUpdate": config.isForceUpdate(),
            "updateDescription": config.updateDescription ?? "",
            "downloadUrl": config.downloadUrl ?? ""
        ]
    }
    
    /// 获取客服信息
    /// - Returns: 客服信息字典
    func getCustomerServiceInfo() -> [String: Any] {
        guard let config = currentConfig else {
            return [:]
        }
        
        return [
            "phone": config.customerServicePhone ?? "",
            "email": config.customerServiceEmail ?? "",
            "website": config.officialWebsite ?? ""
        ]
    }
    
    /// 获取链接信息
    /// - Returns: 链接信息字典
    func getLinkInfo() -> [String: Any] {
        guard let config = currentConfig else {
            return [:]
        }
        
        return [
            "privacyPolicy": config.privacyPolicyUrl ?? "",
            "userAgreement": config.userAgreementUrl ?? "",
            "aboutUs": config.aboutUsUrl ?? "",
            "helpCenter": config.helpCenterUrl ?? "",
            "feedback": config.feedbackUrl ?? ""
        ]
    }
    
    /// 获取分享信息
    /// - Returns: 分享信息字典
    func getShareInfo() -> [String: Any] {
        guard let config = currentConfig else {
            return [:]
        }
        
        return [
            "url": config.shareUrl ?? "",
            "title": config.shareTitle ?? "",
            "description": config.shareDescription ?? "",
            "image": config.shareImage ?? ""
        ]
    }
    
    /// 获取调试信息
    /// - Returns: 调试信息字典
    func getDebugInfo() -> [String: Any] {
        guard let config = currentConfig else {
            return [:]
        }
        
        return [
            "debugMode": config.debugMode ?? false,
            "logEnabled": config.logEnabled ?? false,
            "logLevel": config.logLevel ?? 0,
            "cacheTime": config.cacheTime ?? 0
        ]
    }
    
    // MARK: - 私有方法
    
    /// 加载缓存的配置
    private func loadCachedConfig() {
        guard let configData = UserDefaults.standard.data(forKey: kConfigKey) else {
            return
        }
        
        do {
            guard let configDict = try JSONSerialization.jsonObject(with: configData, options: []) as? [String: Any],
                  let configModel = AppConfigModel(dict: configDict) else {
                KittenXError("缓存的配置数据格式不正确")
                return
            }
            
            currentConfig = configModel
            isConfigLoaded = true
        } catch {
            KittenXError("加载缓存的配置失败: \(error.localizedDescription)")
        }
        
        if let updateTime = UserDefaults.standard.object(forKey: kConfigUpdateTimeKey) as? Date {
            lastUpdateTime = updateTime
        }
    }
    
    /// 保存配置
    private func saveConfig(_ config: AppConfigModel) {
        currentConfig = config
        isConfigLoaded = true
        lastUpdateTime = Date()
        
        // 保存到本地
        let configDict = ModelHelper.toDictionary(config)
        do {
            let configData = try JSONSerialization.data(withJSONObject: configDict, options: [])
            UserDefaults.standard.set(configData, forKey: kConfigKey)
            UserDefaults.standard.set(lastUpdateTime, forKey: kConfigUpdateTimeKey)
            UserDefaults.standard.synchronize()
            
            KittenXLog("配置已保存到本地")
        } catch {
            KittenXError("配置保存到本地失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取解码错误的详细描述
    /// - Parameter error: DecodingError
    /// - Returns: 错误描述字符串
    private func getDecodingErrorMessage(_ error: DecodingError) -> String {
        switch error {
        case .typeMismatch(let type, let context):
            return "类型不匹配: 期望 \(type), 路径: \(context.codingPath.map { $0.stringValue }.joined(separator: "."))"
        case .valueNotFound(let type, let context):
            return "值未找到: 期望 \(type), 路径: \(context.codingPath.map { $0.stringValue }.joined(separator: "."))"
        case .keyNotFound(let key, let context):
            return "键未找到: \(key.stringValue), 路径: \(context.codingPath.map { $0.stringValue }.joined(separator: "."))"
        case .dataCorrupted(let context):
            return "数据损坏: \(context.debugDescription), 路径: \(context.codingPath.map { $0.stringValue }.joined(separator: "."))"
        @unknown default:
            return "未知解码错误: \(error.localizedDescription)"
        }
    }
}

