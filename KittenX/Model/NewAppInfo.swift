//
//  NewAppInfo.swift
//  KittenX
//
//  新版本信息模型（GetAppConfigApi.NewAppInfo）
//

import Foundation

/// 新版本信息模型（GetAppConfigApi.NewAppInfo）
struct NewAppInfo: Codable, BaseModelProtocol {
    /// 强制更新类型：1=强制更新，其他=非强制（forceType）
    var forceType: Int?
    
    /// 应用版本号（appVersion）
    var appVersion: String?
    
    /// 更新消息（updateMsg）
    var updateMsg: String?
    
    /// 应用下载URL（appUrl）
    var appUrl: String?
    
    /// 应用代码（平台标识）（appCode）
    var appCode: String?
    
    /// 应用大小（appSize）
    var appSize: String?
    
    // MARK: - Codable 字段映射
    
    enum CodingKeys: String, CodingKey {
        case forceType = "force_type"
        case appVersion = "app_version"
        case updateMsg = "update_msg"
        case appUrl = "app_url"
        case appCode = "app_code"
        case appSize = "app_size"
    }
    
    // MARK: - 初始化
    
    /// 通过字典初始化（支持驼峰和下划线格式）
    init?(dict: [String: Any]) {
        // 支持 forceType / force_type
        if let forceTypeValue = dict["forceType"] ?? dict["force_type"] {
            if let intValue = forceTypeValue as? Int {
                self.forceType = intValue
            } else if let strValue = forceTypeValue as? String, let intValue = Int(strValue) {
                self.forceType = intValue
            }
        }
        
        // 支持 appVersion / app_version
        if let appVersionValue = dict["appVersion"] ?? dict["app_version"] {
            if let strValue = appVersionValue as? String {
                self.appVersion = strValue
            } else {
                self.appVersion = "\(appVersionValue)"
            }
        }
        
        // 支持 updateMsg / update_msg
        if let updateMsgValue = dict["updateMsg"] ?? dict["update_msg"] {
            if let strValue = updateMsgValue as? String {
                self.updateMsg = strValue
            } else {
                self.updateMsg = "\(updateMsgValue)"
            }
        }
        
        // 支持 appUrl / app_url
        if let appUrlValue = dict["appUrl"] ?? dict["app_url"] {
            if let strValue = appUrlValue as? String {
                self.appUrl = strValue
            } else {
                self.appUrl = "\(appUrlValue)"
            }
        }
        
        // 支持 appCode / app_code
        if let appCodeValue = dict["appCode"] ?? dict["app_code"] {
            if let strValue = appCodeValue as? String {
                self.appCode = strValue
            } else {
                self.appCode = "\(appCodeValue)"
            }
        }
        
        // 支持 appSize / app_size
        if let appSizeValue = dict["appSize"] ?? dict["app_size"] {
            if let strValue = appSizeValue as? String {
                self.appSize = strValue
            } else {
                self.appSize = "\(appSizeValue)"
            }
        }
        
        KittenXLog("NewAppInfo手动解析完成:")
        KittenXLog("  forceType: \(forceType ?? 0)")
        KittenXLog("  appVersion: \(appVersion ?? "")")
        KittenXLog("  updateMsg: \(updateMsg ?? "")")
        KittenXLog("  appUrl: \(appUrl ?? "")")
        KittenXLog("  appCode: \(appCode ?? "")")
        KittenXLog("  appSize: \(appSize ?? "")")
    }
    
    // MARK: - BaseModelProtocol
    
    func validationErrors() -> [String] {
        var errors: [String] = []
        // 可以根据需要添加验证逻辑
        return errors
    }
}

