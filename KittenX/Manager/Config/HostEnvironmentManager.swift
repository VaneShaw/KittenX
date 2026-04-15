//
//  HostEnvironmentManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 环境类型枚举
enum HostEnvironmentType: Int {
    case production = 0  // 正式环境
    case test = 1         // 测试环境
    case custom = 2      // 自定义环境
}

/// 环境切换通知名称
extension Notification.Name {
    static let hostEnvironmentDidChange = Notification.Name("KittenXHostEnvironmentDidChangeNotification")
}

/// 环境管理器
/// 用于管理应用的基础URL环境（正式/测试/自定义）
class HostEnvironmentManager {
    
    /// 单例实例
    static let shared = HostEnvironmentManager()
    
    /// 当前环境类型（只读）
    private(set) var currentEnvironment: HostEnvironmentType
    
    /// 当前基础URL（只读）
    var currentBaseURL: String {
        switch currentEnvironment {
        case .production:
            return Self.productionURL
        case .test:
            return Self.testURL
        case .custom:
            let customURL = sanitizedURL(customBaseURL)
            if !customURL.isEmpty {
                return customURL
            }
            return Self.testURL
        }
    }
    
    /// 自定义基础URL（只读）
    private(set) var customBaseURL: String
    
    /// 生产环境URL
    private static let productionURL = "https://appapi.kittenx.ai"
    
    /// 测试环境URL
    private static let testURL = "https://testappapi.kittenx.ai"
    
    /// UserDefaults存储key
    private let kHostEnvironmentKey = "KXHostEnvironmentKey"
    private let kHostCustomURLKey = "KXHostEnvironmentCustomURLKey"
    
    private init() {
        let defaults = UserDefaults.standard
        let storedEnv = defaults.integer(forKey: kHostEnvironmentKey)
        
        #if DEBUG
        let defaultEnv = HostEnvironmentType.test
        #else
        let defaultEnv = HostEnvironmentType.production
        #endif
        
        if storedEnv < HostEnvironmentType.production.rawValue || storedEnv > HostEnvironmentType.custom.rawValue {
            currentEnvironment = defaultEnv
        } else {
            currentEnvironment = HostEnvironmentType(rawValue: storedEnv) ?? defaultEnv
        }
        
        customBaseURL = defaults.string(forKey: kHostCustomURLKey) ?? ""
        customBaseURL = sanitizedURL(customBaseURL)
    }
    
    /// 切换到指定环境
    /// - Parameters:
    ///   - environment: 环境类型
    ///   - customURL: 自定义URL（仅在environment为.custom时有效）
    func switchToEnvironment(_ environment: HostEnvironmentType, customURL: String?) {
        if environment == .custom {
            let sanitized = sanitizedURL(customURL ?? "")
            if sanitized.isEmpty {
                KittenXLog("[HostEnvironmentManager] 自定义地址无效，保持原状")
                return
            }
            customBaseURL = sanitized
            UserDefaults.standard.set(sanitized, forKey: kHostCustomURLKey)
        }
        
        currentEnvironment = environment
        UserDefaults.standard.set(environment.rawValue, forKey: kHostEnvironmentKey)
        UserDefaults.standard.synchronize()
        
        // 切换环境时清除配置缓存，避免使用旧环境的配置（如版本升级提醒）
        AppConfigManager.shared.clearConfigCache()
        
        NotificationCenter.default.post(name: .hostEnvironmentDidChange, object: nil)
    }
    
    // MARK: - Helpers
    
    /// 清理和规范化URL字符串
    /// - Parameter urlString: 原始URL字符串
    /// - Returns: 规范化后的URL字符串
    private func sanitizedURL(_ urlString: String?) -> String {
        guard let urlString = urlString, !urlString.isEmpty else {
            return ""
        }
        
        var trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return ""
        }
        
        let lowercased = trimmed.lowercased()
        if !lowercased.hasPrefix("http://") && !lowercased.hasPrefix("https://") {
            trimmed = "https://" + trimmed
        }
        
        // 去掉结尾的 /
        while trimmed.hasSuffix("/") && trimmed.count > 8 {
            trimmed = String(trimmed.dropLast())
        }
        
        return trimmed
    }
}

