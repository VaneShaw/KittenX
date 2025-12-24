//
//  MaterialDetailModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 素材详情模型（继承MaterialItemModel的所有字段）
struct MaterialDetailModel: Codable, BaseModelProtocol {
    // 继承MaterialItemModel的所有字段
    var materialId: Int
    var materialUrl: String
    var materialMode: Int
    var materialFormat: String
    var materialSexy: Int
    var generatePrice: Int
    var materialType: Int
    var isFavorite: Bool
    var favoriteQty: Int?
    var onlyVip: Int
    
    // 子类特有字段
    var addDate: String
    var lastSyncTime: String
    var isEnable: Int
    var favoriteDate: String
    
    /// 是否仅VIP可用
    var isOnlyVip: Bool {
        return onlyVip == 1
    }
    
    /// 是否启用
    var isEnabled: Bool {
        return isEnable == 1
    }
    
    /// 从API响应字典创建Model
    static func modelFromResponse(_ dict: [String: Any]) -> MaterialDetailModel? {
        guard let materialId = dict["materialId"] as? Int else {
            return nil
        }
        
        return MaterialDetailModel(
            materialId: materialId,
            materialUrl: dict["materialUrl"] as? String ?? "",
            materialMode: dict["materialMode"] as? Int ?? 0,
            materialFormat: dict["materialFormat"] as? String ?? "",
            materialSexy: dict["materialSexy"] as? Int ?? 0,
            generatePrice: dict["generatePrice"] as? Int ?? 0,
            materialType: dict["materialType"] as? Int ?? 0,
            isFavorite: dict["isFavorite"] as? Bool ?? false,
            favoriteQty: dict["favoriteQty"] as? Int,
            onlyVip: dict["onlyVip"] as? Int ?? 0,
            addDate: dict["addDate"] as? String ?? "",
            lastSyncTime: dict["lastSyncTime"] as? String ?? "",
            isEnable: dict["isEnable"] as? Int ?? 0,
            favoriteDate: dict["favoriteDate"] as? String ?? ""
        )
    }
    
    /// 验证方法
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if materialId <= 0 {
            errors.append("素材ID无效")
        }
        
        if materialUrl.isEmpty {
            errors.append("素材URL为空")
        }
        
        return errors
    }
}

