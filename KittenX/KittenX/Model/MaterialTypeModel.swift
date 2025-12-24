//
//  MaterialTypeModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 素材类型模型
struct MaterialTypeModel: Codable, BaseModelProtocol {
    var typeId: Int
    var typeNameRaw: String // JSON string
    var typeSexy: Int
    var sort: String
    var remark: String
    
    /// 显示名称（根据当前语言从typeNameRaw中解析）
    var displayName: String {
        guard !typeNameRaw.isEmpty else {
            return remark.isEmpty ? "" : remark
        }
        
        guard let data = typeNameRaw.data(using: .utf8),
              let map = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: String] else {
            return remark.isEmpty ? typeNameRaw : remark
        }
        
        // 获取当前语言
        let language = Locale.preferredLanguages.first ?? "zh-Hans"
        let key = language.hasPrefix("en") ? "en_US" : "zh_CN"
        
        if let name = map[key], !name.isEmpty {
            return name
        }
        
        return remark.isEmpty ? typeNameRaw : remark
    }
    
    /// 从API响应数组创建Model数组
    static func modelsFromResponse(_ array: [[String: Any]]) -> [MaterialTypeModel] {
        return array.compactMap { dict in
            guard let typeId = dict["typeId"] as? Int else {
                return nil
            }
            
            return MaterialTypeModel(
                typeId: typeId,
                typeNameRaw: dict["typeName"] as? String ?? "",
                typeSexy: dict["typeSexy"] as? Int ?? 0,
                sort: dict["sort"] as? String ?? "",
                remark: dict["remark"] as? String ?? ""
            )
        }
    }
    
    /// 验证方法
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if typeId <= 0 {
            errors.append("类型ID无效")
        }
        
        return errors
    }
}

