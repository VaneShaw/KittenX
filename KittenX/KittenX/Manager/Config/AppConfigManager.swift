//
//  AppConfigManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 应用配置成功回调
typealias AppConfigSuccessBlock = ([String: Any]) -> Void

/// 应用配置失败回调
typealias AppConfigFailureBlock = (Error) -> Void

/// 应用配置管理器
/// 负责获取和管理应用配置信息
class AppConfigManager {
    
    /// 单例实例
    static let shared = AppConfigManager()
    
    /// 当前应用配置
    private(set) var currentConfig: [String: Any]?
    
    /// 配置是否已加载
    private(set) var isConfigLoaded = false
    
    /// 配置最后更新时间
    private(set) var lastUpdateTime: Date?
    
    /// UserDefaults Key
    private let kConfigKey = "AppConfig"
    private let kConfigUpdateTimeKey = "AppConfigUpdateTime"
    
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
        guard let dict = responseObject as? [String: Any],
              let code = dict["code"] as? Int,
              code == 0,
              let data = dict["data"] as? [String: Any] else {
            let error = NSError(domain: "AppConfigManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "响应数据解析失败"])
            failure(error)
            return
        }
        
        // 保存配置
        saveConfig(data)
        
        KittenXLog("应用配置获取成功")
        
        success(data)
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
        
        // 检查缓存时间（默认30分钟）
        let timeSinceLastUpdate = Date().timeIntervalSince(updateTime)
        let cacheTime: TimeInterval = 1800  // 30分钟
        
        return timeSinceLastUpdate > cacheTime
    }
    
    /// 获取缓存的配置
    /// - Returns: 缓存的配置，如果没有则返回nil
    func getCachedConfig() -> [String: Any]? {
        return currentConfig
    }
    
    /// 检查是否应该使用缓存的配置
    private func shouldUseCachedConfig() -> Bool {
        return currentConfig != nil && !shouldUpdateConfig()
    }
    
    // MARK: - 私有方法
    
    /// 加载缓存的配置
    private func loadCachedConfig() {
        if let configData = UserDefaults.standard.data(forKey: kConfigKey),
           let configDict = try? JSONSerialization.jsonObject(with: configData, options: []) as? [String: Any] {
            currentConfig = configDict
            isConfigLoaded = true
        }
        
        if let updateTime = UserDefaults.standard.object(forKey: kConfigUpdateTimeKey) as? Date {
            lastUpdateTime = updateTime
        }
    }
    
    /// 保存配置
    private func saveConfig(_ config: [String: Any]) {
        currentConfig = config
        isConfigLoaded = true
        lastUpdateTime = Date()
        
        // 保存到本地
        if let configData = try? JSONSerialization.data(withJSONObject: config, options: []) {
            UserDefaults.standard.set(configData, forKey: kConfigKey)
            UserDefaults.standard.set(lastUpdateTime, forKey: kConfigUpdateTimeKey)
            UserDefaults.standard.synchronize()
            
            KittenXLog("配置已保存到本地")
        }
    }
}

