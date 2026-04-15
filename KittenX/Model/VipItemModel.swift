//
//  VipItemModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// VIP订阅项Model
struct VipItemModel: Codable, BaseModelProtocol {
    /// 订阅项目ID
    var rechargeId: Int
    
    /// 支付代码（applePay或googlePay）
    var paymentCode: String
    
    /// 支付金额
    var payMoney: Double
    
    /// 原价（可选）
    var originalPrice: Double?
    
    /// 类型说明（如：week, month）
    var typeRemark: String?
    
    /// 第三方支付上的产品ID
    var productId: String
    
    /// 赠送MXD数量（金币数量）
    var giveMxdNum: Int
    
    /// 价格说明
    var priceRemark: String?
    
    /// 折扣说明
    var discountRemark: String?
    
    /// 是否选中（用于UI显示，不参与API解析）
    var isSelected: Bool = false
    
    /// 从API响应数组创建Model数组
    static func modelsFromResponse(_ array: [[String: Any]]) -> [VipItemModel] {
        return array.compactMap { dict in
            guard let rechargeId = dict["rechargeId"] as? Int else {
                return nil
            }
            
            return VipItemModel(
                rechargeId: rechargeId,
                paymentCode: dict["paymentCode"] as? String ?? "",
                payMoney: (dict["payMoney"] as? Double) ?? (dict["payMoney"] as? Int).map { Double($0) } ?? 0.0,
                originalPrice: (dict["originalPrice"] as? Double) ?? (dict["originalPrice"] as? Int).map { Double($0) },
                typeRemark: dict["typeRemark"] as? String,
                productId: dict["productId"] as? String ?? "",
                giveMxdNum: dict["giveMxdNum"] as? Int ?? 0,
                priceRemark: dict["priceRemark"] as? String,
                discountRemark: dict["discountRemark"] as? String
            )
        }
    }
    
    /// 验证方法
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if rechargeId <= 0 {
            errors.append("订阅项目ID无效")
        }
        
        if productId.isEmpty {
            errors.append("产品ID为空")
        }
        
        return errors
    }
    
    // MARK: - Codable
    
    enum CodingKeys: String, CodingKey {
        case rechargeId
        case paymentCode
        case payMoney
        case originalPrice
        case typeRemark
        case productId
        case giveMxdNum
        case priceRemark
        case discountRemark
        // isSelected 不参与编码/解码
    }
}

