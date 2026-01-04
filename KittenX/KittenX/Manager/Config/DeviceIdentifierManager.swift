//
//  DeviceIdentifierManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation
import UIKit
import Security

/// 设备标识管理器
/// 负责管理设备唯一标识符（UUID）
class DeviceIdentifierManager {
    
    /// 单例实例
    static let shared = DeviceIdentifierManager()
    
    /// UUID Key
    private let uuidKey = "KittenXDeviceUUID"
    
    private init() {
        // 初始化时确保UUID存在
        _ = getDeviceUUID()
    }
    
    // MARK: - Public Methods
    
    /// 获取设备唯一标识符
    /// 使用Keychain存储，卸载重装后保持一致
    /// - Returns: 设备唯一标识符
    func getDeviceUUID() -> String {
        // 先从Keychain中获取
        if let uuid = getValueFromKeychain(forKey: uuidKey), !uuid.isEmpty {
            KittenXLog("从Keychain获取设备UUID: \(uuid)")
            return uuid
        }
        
        // 如果Keychain中没有，生成新的UUID
        let uuid = UUID().uuidString
        
        // 保存到Keychain
        if saveValueToKeychain(uuid, forKey: uuidKey) {
            KittenXLog("生成新的设备UUID: \(uuid)")
        } else {
            KittenXError("保存UUID到Keychain失败")
        }
        
        return uuid
    }
    
    /// 获取IDFV (Identifier for Vendor)
    /// 同一开发者的应用间保持一致
    /// - Returns: IDFV字符串
    func getIDFV() -> String {
        let idfv = UIDevice.current.identifierForVendor?.uuidString ?? ""
        KittenXLog("IDFV: \(idfv)")
        return idfv
    }
    
    /// 获取设备信息
    /// - Returns: 设备信息字典
    func getDeviceInfo() -> [String: Any] {
        let device = UIDevice.current
        
        var deviceInfo: [String: Any] = [:]
        deviceInfo["uuid"] = getDeviceUUID()
        deviceInfo["idfv"] = getIDFV()
        deviceInfo["model"] = device.model
        deviceInfo["name"] = device.name
        deviceInfo["systemName"] = device.systemName
        deviceInfo["systemVersion"] = device.systemVersion
        deviceInfo["batteryLevel"] = device.batteryLevel
        deviceInfo["batteryState"] = device.batteryState.rawValue
        
        // 屏幕信息
        let screen = UIScreen.main
        deviceInfo["screenScale"] = screen.scale
        deviceInfo["screenBounds"] = NSCoder.string(for: screen.bounds)
        
        // 应用信息
        let bundle = Bundle.main
        deviceInfo["appVersion"] = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        deviceInfo["buildVersion"] = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        deviceInfo["bundleIdentifier"] = bundle.bundleIdentifier ?? ""
        
        KittenXLog("设备信息: \(deviceInfo)")
        return deviceInfo
    }
    
    // MARK: - Keychain Methods
    
    /// 获取Bundle Identifier作为Keychain Service标识符
    private func keychainService() -> String {
        let bundle = Bundle.main
        if let bundleId = bundle.bundleIdentifier, !bundleId.isEmpty {
            return bundleId
        }
        // 如果Bundle Identifier为空，使用固定值
        return "com.kittenx.ai"
    }
    
    /// 从Keychain获取值
    private func getValueFromKeychain(forKey key: String) -> String? {
        let service = keychainService()
        
        // 首先尝试使用Service读取（新版本方式）
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess, let data = result as? Data,
           let value = String(data: data, encoding: .utf8) {
            KittenXLog("从Keychain成功读取: \(key), Service: \(service)")
            return value
        }
        
        // 如果使用Service读取失败，尝试不使用Service读取（兼容旧版本）
        KittenXLog("使用Service读取失败，尝试兼容旧版本方式读取: \(key), 错误码: \(status)")
        
        let legacyQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        result = nil
        let legacyStatus = SecItemCopyMatching(legacyQuery as CFDictionary, &result)
        
        if legacyStatus == errSecSuccess, let data = result as? Data,
           let value = String(data: data, encoding: .utf8) {
            KittenXLog("从Keychain成功读取（兼容旧版本）: \(key)")
            
            // 如果从旧版本读取成功，使用新方式重新保存
            _ = saveValueToKeychain(value, forKey: key)
            KittenXLog("已将旧版本数据迁移到新格式: \(key)")
            
            return value
        } else {
            KittenXLog("从Keychain读取失败: \(key), 错误码: \(legacyStatus)")
        }
        
        return nil
    }
    
    /// 保存值到Keychain
    private func saveValueToKeychain(_ value: String, forKey key: String) -> Bool {
        let service = keychainService()
        
        // 先删除已存在的项
        _ = deleteValueFromKeychain(forKey: key)
        
        guard let data = value.data(using: .utf8) else {
            return false
        }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status == errSecSuccess {
            KittenXLog("成功保存到Keychain: \(key), Service: \(service)")
            return true
        } else {
            KittenXError("保存到Keychain失败: \(key), Service: \(service), 错误码: \(status)")
            return false
        }
    }
    
    /// 从Keychain删除值
    private func deleteValueFromKeychain(forKey key: String) -> Bool {
        let service = keychainService()
        var success = true
        
        // 先尝试删除新版本格式的数据（使用Service）
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        if status != errSecSuccess && status != errSecItemNotFound {
            KittenXError("删除新版本格式失败: \(key), Service: \(service), 错误码: \(status)")
            success = false
        }
        
        // 再尝试删除旧版本格式的数据（不使用Service，兼容旧版本）
        let legacyQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        let legacyStatus = SecItemDelete(legacyQuery as CFDictionary)
        if legacyStatus != errSecSuccess && legacyStatus != errSecItemNotFound {
            KittenXError("删除旧版本格式失败: \(key), 错误码: \(legacyStatus)")
            success = false
        }
        
        return success
    }
}

