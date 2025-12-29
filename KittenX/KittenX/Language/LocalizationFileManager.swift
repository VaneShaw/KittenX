//
//  LocalizationFileManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 本地化文件管理器
/// 负责从本地文件或服务器加载翻译数据
class LocalizationFileManager {
    
    /// 单例实例
    static let shared = LocalizationFileManager()
    
    /// 翻译缓存
    private var translationCache: [String: [String: String]] = [:]
    
    /// UserDefaults
    private let userDefaults = UserDefaults.standard
    
    /// 私有初始化方法
    private init() {
        setupManager()
    }
    
    // MARK: - 初始化设置
    
    private func setupManager() {
        translationCache = [:]
        createLocalizationFiles()
    }
    
    // MARK: - 文件加载
    
    /// 从本地文件加载翻译数据
    /// - Parameter language: 语言类型
    /// - Returns: 翻译字典
    func loadTranslationsFromFile(for language: LanguageType) -> [String: String] {
        // 直接从 .strings 文件加载翻译
        return getDefaultTranslations(for: language)
    }
    
    /// 从服务器加载翻译数据
    /// - Parameters:
    ///   - language: 语言类型
    ///   - completion: 完成回调
    func loadTranslationsFromServer(for language: LanguageType, completion: @escaping ([String: String]?, Error?) -> Void) {
        let languageCode = getLanguageCode(for: language)
        let baseURL = HostEnvironmentManager.shared.currentBaseURL
        let url = "\(baseURL)/localization/\(languageCode)"
        
        KittenXLog("从服务器加载翻译: \(url)")
        
        NetworkManager.shared.GET(url, parameters: nil, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            if let translations = responseObject as? [String: String] {
                // 缓存翻译数据
                self.cacheTranslations(translations, for: language)
                
                // 更新本地文件
                self.updateLocalizationFile(translations, for: language)
                
                completion(translations, nil)
            } else {
                let error = NSError(domain: "LocalizationFileManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "服务器返回数据格式错误"])
                completion(nil, error)
            }
        }, failure: { [weak self] error in
            guard let self = self else { return }
            
            KittenXError("从服务器加载翻译失败: \(error.localizedDescription)")
            
            // 如果服务器加载失败，尝试从本地文件加载
            let localTranslations = self.loadTranslationsFromFile(for: language)
            completion(localTranslations, error)
        })
    }
    
    // MARK: - 缓存管理
    
    /// 缓存翻译数据
    /// - Parameters:
    ///   - translations: 翻译字典
    ///   - language: 语言类型
    func cacheTranslations(_ translations: [String: String], for language: LanguageType) {
        let key = "translations_\(language.rawValue)"
        translationCache[key] = translations
        
        // 保存到用户偏好设置
        if let data = try? NSKeyedArchiver.archivedData(withRootObject: translations, requiringSecureCoding: false) {
            userDefaults.set(data, forKey: key)
            userDefaults.synchronize()
        }
        
        KittenXLog("翻译数据已缓存: \(getLanguageName(for: language))")
    }
    
    /// 获取缓存的翻译数据
    /// - Parameter language: 语言类型
    /// - Returns: 缓存的翻译字典
    func getCachedTranslations(for language: LanguageType) -> [String: String]? {
        let key = "translations_\(language.rawValue)"
        
        // 先从内存缓存获取
        if let cachedTranslations = translationCache[key] {
            return cachedTranslations
        }
        
        // 从用户偏好设置获取
        if let data = userDefaults.object(forKey: key) as? Data {
            if let translations = try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(data) as? [String: String] {
                translationCache[key] = translations
                return translations
            }
        }
        
        return nil
    }
    
    /// 清除翻译缓存
    func clearTranslationCache() {
        translationCache.removeAll()
        
        // 清除用户偏好设置中的缓存
        let keys = ["translations_0", "translations_1"]
        for key in keys {
            userDefaults.removeObject(forKey: key)
        }
        userDefaults.synchronize()
        
        KittenXLog("翻译缓存已清除")
    }
    
    // MARK: - 文件管理
    
    /// 创建本地化文件
    func createLocalizationFiles() {
        // 不再需要创建本地化文件，直接使用 .strings 文件
        KittenXLog("使用 .strings 文件进行本地化")
    }
    
    /// 更新本地化文件
    /// - Parameters:
    ///   - translations: 翻译字典
    ///   - language: 语言类型
    func updateLocalizationFile(_ translations: [String: String], for language: LanguageType) {
        // 不再需要更新本地化文件，直接使用 .strings 文件
        KittenXLog("使用 .strings 文件，无需更新本地化文件")
    }
    
    // MARK: - 私有方法
    
    /// 获取语言代码
    /// - Parameter language: 语言类型
    /// - Returns: 语言代码
    private func getLanguageCode(for language: LanguageType) -> String {
        switch language {
        case .chinese:
            return "zh-Hans"
        case .english:
            return "en"
        }
    }
    
    /// 获取语言名称
    /// - Parameter language: 语言类型
    /// - Returns: 语言名称
    private func getLanguageName(for language: LanguageType) -> String {
        switch language {
        case .chinese:
            return "中文"
        case .english:
            return "English"
        }
    }
    
    /// 获取默认翻译（从 .strings 文件加载）
    /// - Parameter language: 语言类型
    /// - Returns: 翻译字典
    private func getDefaultTranslations(for language: LanguageType) -> [String: String] {
        // 从 .strings 文件加载翻译
        let languageCode = getLanguageCode(for: language)
        
        guard let path = Bundle.main.path(forResource: languageCode, ofType: "lproj") else {
            // Fallback to main bundle if lproj not found
            KittenXError("无法找到语言包: \(languageCode)")
            return getEmptyTranslations()
        }
        
        guard let languageBundle = Bundle(path: path) else {
            KittenXError("无法找到语言包: \(languageCode)")
            return getEmptyTranslations()
        }
        
        // 加载 Localizable.strings 文件
        guard let stringsPath = languageBundle.path(forResource: "Localizable", ofType: "strings") else {
            KittenXError("无法找到 Localizable.strings 文件: \(languageCode)")
            return getEmptyTranslations()
        }
        
        if let translations = NSDictionary(contentsOfFile: stringsPath) as? [String: String],
           !translations.isEmpty {
            KittenXLog("成功从 .strings 文件加载翻译: \(languageCode) (\(translations.count) 条)")
            return translations
        } else {
            KittenXError("从 .strings 文件加载翻译失败: \(languageCode)")
            return getEmptyTranslations()
        }
    }
    
    /// 获取空翻译字典
    /// - Returns: 空字典，让 LanguageManager 直接使用 key 作为显示内容
    private func getEmptyTranslations() -> [String: String] {
        return [:]
    }
}

