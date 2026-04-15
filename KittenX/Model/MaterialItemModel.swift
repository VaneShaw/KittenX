//
//  MaterialItemModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 素材项模型
struct MaterialItemModel: Codable, BaseModelProtocol {
    var materialId: Int
    var materialUrl: String
    var materialMode: Int // 0换脸 1换衣 2视频
    var materialFormat: String
    var materialSexy: Int
    var generatePrice: Int
    var materialType: Int
    var isFavorite: Bool
    var favoriteQty: Int? // 可能为null
    var onlyVip: Int // 是否仅VIP，1表示是，0表示否
    
    /// 是否仅VIP可用
    var isOnlyVip: Bool {
        return onlyVip == 1
    }
    
    /// 从API响应数组创建Model数组
    static func modelsFromResponse(_ array: [[String: Any]]) -> [MaterialItemModel] {
        return array.compactMap { dict in
            guard let materialId = dict["materialId"] as? Int else {
                return nil
            }
            
            return MaterialItemModel(
                materialId: materialId,
                materialUrl: dict["materialUrl"] as? String ?? "",
                materialMode: dict["materialMode"] as? Int ?? 0,
                materialFormat: dict["materialFormat"] as? String ?? "",
                materialSexy: dict["materialSexy"] as? Int ?? 0,
                generatePrice: dict["generatePrice"] as? Int ?? 0,
                materialType: dict["materialType"] as? Int ?? 0,
                isFavorite: dict["isFavorite"] as? Bool ?? false,
                favoriteQty: dict["favoriteQty"] as? Int,
                onlyVip: dict["onlyVip"] as? Int ?? 0
            )
        }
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

