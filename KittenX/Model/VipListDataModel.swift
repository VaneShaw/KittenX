//
//  VipListDataModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// VIP列表数据模型
struct VipListDataModel: Codable, BaseModelProtocol {
    /// VIP列表
    var list: [VipItemModel]?
    
    /// 是否首次购买（用于显示限时优惠弹窗）
    var firstBuy: Bool = false
    
    /// 从API响应字典创建Model
    static func modelFromResponse(_ dict: [String: Any]) -> VipListDataModel? {
        var list: [VipItemModel]?
        
        if let listArray = dict["list"] as? [[String: Any]] {
            list = VipItemModel.modelsFromResponse(listArray)
        }
        
        // 解析firstBuy
        var firstBuy: Bool = false
        if let firstBuyValue = dict["firstBuy"] {
            if let boolValue = firstBuyValue as? Bool {
                firstBuy = boolValue
            } else if let intValue = firstBuyValue as? Int {
                firstBuy = intValue != 0
            } else if let stringValue = firstBuyValue as? String {
                firstBuy = (stringValue.lowercased() == "true" || stringValue == "1")
            }
        }
        
        return VipListDataModel(list: list, firstBuy: firstBuy)
    }
    
    /// 验证方法
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if let list = list, list.isEmpty {
            errors.append("VIP列表为空")
        }
        
        return errors
    }
    
    // MARK: - Codable
    
    enum CodingKeys: String, CodingKey {
        case list
        case firstBuy
    }
}

