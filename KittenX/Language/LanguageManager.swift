//
//  LanguageManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation
import UIKit

/// 支持的语言类型
enum LanguageType: Int {
    case chinese = 0  // 中文
    case english = 1  // 英文
}

/// 语言切换通知名称
extension Notification.Name {
    static let languageDidChange = Notification.Name("KittenXLanguageDidChangeNotification")
}

/// 语言管理器
/// 负责应用的语言切换和本地化字符串管理
class LanguageManager {
    
    /// 单例实例
    static let shared = LanguageManager()
    
    /// 当前语言类型
    private(set) var currentLanguage: LanguageType = .chinese
    
    /// 当前语言代码 (zh-Hans, en)
    private(set) var currentLanguageCode: String = "zh-Hans"
    
    /// 当前语言名称
    private(set) var currentLanguageName: String = "中文"
    
    /// 是否支持RTL (从右到左)
    private(set) var isRTL: Bool = false
    
    /// 用户偏好设置key
    private let kLanguageKey = "KittenXLanguage"
    
    private init() {
        setupManager()
    }
    
    // MARK: - 初始化设置
    
    private func setupManager() {
        let defaults = UserDefaults.standard
        
        // 检查用户是否在语言设置页面手动设置过语言
        if defaults.object(forKey: kLanguageKey) != nil {
            // 如果存在保存的语言设置，使用用户设置的语言
            let savedLanguage = defaults.integer(forKey: kLanguageKey)
            if let language = LanguageType(rawValue: savedLanguage) {
                setLanguage(language, save: false) // 已经保存过了，不需要再次保存
                return
            }
        }
        
        // 如果没有保存的语言设置，根据系统语言自动判断
        useSystemLanguageWithoutSaving()
    }
    
    // MARK: - 语言切换
    
    /// 设置应用语言
    /// - Parameter language: 语言类型
    func setLanguage(_ language: LanguageType, save: Bool = true) {
        if currentLanguage == language {
            return
        }
        
        // 在DEBUG模式下，切换语言时清除缓存以确保使用最新翻译
        #if DEBUG
        LocalizationFileManager.shared.clearTranslationCache()
        #endif
        
        currentLanguage = language
        
        // 更新语言代码和名称
        switch language {
        case .chinese:
            currentLanguageCode = "zh-Hans"
            currentLanguageName = "中文"
            isRTL = false
        case .english:
            currentLanguageCode = "en"
            currentLanguageName = "English"
            isRTL = false
        }
        
        // 保存到用户偏好设置
        if save {
            let defaults = UserDefaults.standard
            defaults.set(language.rawValue, forKey: kLanguageKey)
            // 按系统做法，写入 AppleLanguages 以让 NSLocalizedString 读取对应 .lproj
            if !currentLanguageCode.isEmpty {
                defaults.set([currentLanguageCode], forKey: "AppleLanguages")
            }
            defaults.synchronize()
        }
        
        // 发送语言切换通知
        NotificationCenter.default.post(name: .languageDidChange, object: nil)
        
        // 延迟更新网络请求头中的 Accept-Language，避免初始化顺序问题
        DispatchQueue.main.async {
            let networkManager = NetworkManager.shared
            networkManager.updateCommonHeaders()
        }
        
        KittenXLog("语言已切换到: \(currentLanguageName)")
        
        // 切换语言后重新获取配置，强制刷新以获取对应语言的配置
        DispatchQueue.main.async {
            let configManager = AppConfigManager.shared
            configManager.getAppConfig(forceRefresh: true, success: { _ in
                KittenXLog("语言切换后配置获取成功")
            }, failure: { error in
                KittenXError("语言切换后配置获取失败: \(error.localizedDescription)")
            })
        }
        
        // 立即重建根界面，使文案生效（无需逐控件 setTitle）
        rebuildRootInterface()
    }
    
    /// 设置应用语言（通过语言代码）
    /// - Parameter languageCode: 语言代码 (zh-Hans, en)
    func setLanguageWithCode(_ languageCode: String) {
        var language: LanguageType = .chinese // 默认中文
        
        if languageCode.hasPrefix("en") {
            language = .english
        } else if languageCode.hasPrefix("zh") {
            language = .chinese
        }
        
        setLanguage(language)
    }
    
    /// 获取本地化字符串
    /// - Parameter key: 中文key
    /// - Returns: 本地化字符串，如果没有找到则返回中文key
    func localizedString(forKey key: String) -> String {
        return localizedString(forKey: key, defaultValue: key)
    }
    
    /// 获取本地化字符串（带默认值）
    /// - Parameters:
    ///   - key: 中文key
    ///   - defaultValue: 默认值
    /// - Returns: 本地化字符串
    func localizedString(forKey key: String, defaultValue: String) -> String {
        if key.isEmpty {
            return defaultValue.isEmpty ? "" : defaultValue
        }
        
        // 使用LocalizationFileManager获取本地化字符串
        return getLocalizedString(forKey: key, language: currentLanguage)
    }
    
    /// 获取本地化字符串（私有方法，与OC版本一致）
    /// - Parameters:
    ///   - key: 中文key
    ///   - language: 语言类型
    /// - Returns: 本地化字符串
    private func getLocalizedString(forKey key: String, language: LanguageType) -> String {
        let fileManager = LocalizationFileManager.shared
        
        // 在DEBUG模式下，优先从文件加载以确保使用最新翻译
        #if DEBUG
        // 直接从文件加载，不使用缓存
        let fileTranslations = fileManager.loadTranslationsFromFile(for: language)
        if let translation = fileTranslations[key] {
            // 更新缓存
            fileManager.cacheTranslations(fileTranslations, for: language)
            return translation
        }
        #else
        // 首先尝试从缓存获取
        if let cachedTranslations = fileManager.getCachedTranslations(for: language),
           let translation = cachedTranslations[key] {
            return translation
        }
        
        // 如果缓存中没有，从文件加载
        let fileTranslations = fileManager.loadTranslationsFromFile(for: language)
        if let translation = fileTranslations[key] {
            // 缓存翻译数据
            fileManager.cacheTranslations(fileTranslations, for: language)
            return translation
        }
        #endif
        
        // 如果找不到翻译，直接返回 key 本身
        return key
    }
    
    // MARK: - 语言信息
    
    /// 获取所有支持的语言
    /// - Returns: 支持的语言数组
    func supportedLanguages() -> [[String: Any]] {
        return [
            [
                "type": LanguageType.chinese.rawValue,
                "code": "zh-Hans",
                "name": "中文",
                "displayName": "中文"
            ],
            [
                "type": LanguageType.english.rawValue,
                "code": "en",
                "name": "English",
                "displayName": "English"
            ]
        ]
    }
    
    /// 获取语言显示名称
    /// - Parameter language: 语言类型
    /// - Returns: 语言显示名称
    func displayName(for language: LanguageType) -> String {
        switch language {
        case .chinese:
            return "中文"
        case .english:
            return "English"
        }
    }
    
    /// 检查是否支持指定语言
    /// - Parameter languageCode: 语言代码
    /// - Returns: 是否支持
    func isLanguageSupported(_ languageCode: String) -> Bool {
        if languageCode.isEmpty {
            return false
        }
        return languageCode.hasPrefix("zh") || languageCode.hasPrefix("en")
    }
    
    // MARK: - 系统语言
    
    /// 获取系统语言
    /// - Returns: 系统语言类型
    func systemLanguage() -> LanguageType {
        let languages = UserDefaults.standard.object(forKey: "AppleLanguages") as? [String]
        let preferredLanguage = languages?.first ?? ""
        
        if preferredLanguage.hasPrefix("zh") {
            // 系统语言为中文，返回中文
            return .chinese
        }
        
        // 系统语言不是中文的，都默认返回英文
        return .english
    }
    
    /// 使用系统语言
    func useSystemLanguage() {
        let systemLanguage = self.systemLanguage()
        setLanguage(systemLanguage)
    }
    
    /// 使用系统语言但不保存到用户偏好设置（用于首次启动时的自动判断）
    private func useSystemLanguageWithoutSaving() {
        let systemLanguage = self.systemLanguage()
        
        // 直接设置语言属性，不保存到 UserDefaults
        currentLanguage = systemLanguage
        
        // 更新语言代码和名称
        switch systemLanguage {
        case .chinese:
            currentLanguageCode = "zh-Hans"
            currentLanguageName = "中文"
            isRTL = false
        case .english:
            currentLanguageCode = "en"
            currentLanguageName = "English"
            isRTL = false
        }
        
        // 按系统做法，写入 AppleLanguages 以让 NSLocalizedString 读取对应 .lproj
        if !currentLanguageCode.isEmpty {
            let defaults = UserDefaults.standard
            defaults.set([currentLanguageCode], forKey: "AppleLanguages")
            defaults.synchronize()
        }
        
        KittenXLog("根据系统语言自动设置为: \(currentLanguageName)")
    }
    
    // MARK: - 私有方法
    
    /// 获取当前语言的Bundle
    private func currentLanguageBundle() -> Bundle {
        if currentLanguageCode.isEmpty {
            return Bundle.main
        }
        
        guard let path = Bundle.main.path(forResource: currentLanguageCode, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return Bundle.main
        }
        
        return bundle
    }
    
    // MARK: - UI重建
    
    /// 重建根界面
    private func rebuildRootInterface() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            var targetWindow: UIWindow?
            
            if #available(iOS 13.0, *) {
                for scene in UIApplication.shared.connectedScenes {
                    if scene.activationState == .foregroundActive,
                       let windowScene = scene as? UIWindowScene {
                        targetWindow = windowScene.windows.first
                        break
                    }
                }
            } else {
                targetWindow = UIApplication.shared.keyWindow
            }
            
            guard let window = targetWindow else {
                return
            }
            
            // 重建根界面
            let root = MainTabBarController()
            window.rootViewController = root
            window.makeKeyAndVisible()
            
            // 添加淡入淡出动画
            let fade = CATransition()
            fade.type = CATransitionType.fade
            fade.duration = 0.2
            window.layer.add(fade, forKey: "kx.lang.fade")
        }
    }
}

// MARK: - 全局国际化函数（在KittenXMacros.swift中声明）
/// 全局国际化字符串获取函数
/// - Parameter key: 中文key
/// - Returns: 本地化字符串
func KXLocalizedString(_ key: String) -> String {
    return LanguageManager.shared.localizedString(forKey: key)
}

