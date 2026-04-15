//
//  RechargeItemModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 充值项Model
struct RechargeItemModel: Codable, BaseModelProtocol {
    /// 充值项目ID
    var rechargeId: Int
    
    /// 支付代码（applePay或googlePay）
    var paymentCode: String
    
    /// 支付金额
    var payMoney: Double
    
    /// 充值金币数量
    var buyNum: Int
    
    /// 赠送数量
    var giveNum: Int
    
    /// 活动数量
    var eventNum: Int
    
    /// 活动说明
    var eventRemark: String?
    
    /// 币别
    var currency: String
    
    /// 第三方支付上的产品ID
    var productId: String
    
    /// 赠送MXD数量
    var giveMxdNum: Int
    
    /// 原价
    var originalPrice: Double?
    
    /// 仅首充（1表示仅首充）
    var onlyFirst: Int
    
    /// 类型说明
    var typeRemark: String?
    
    /// 价格说明
    var priceRemark: String?
    
    /// 折扣说明
    var discountRemark: String?
    
    /// 数量
    var num: Int
    
    /// 是否仅首充
    var isOnlyFirst: Bool {
        return onlyFirst == 1
    }
    
    /// 从API响应数组创建Model数组
    static func modelsFromResponse(_ array: [[String: Any]]) -> [RechargeItemModel] {
        return array.compactMap { dict in
            guard let rechargeId = dict["rechargeId"] as? Int else {
                return nil
            }
            
            return RechargeItemModel(
                rechargeId: rechargeId,
                paymentCode: dict["paymentCode"] as? String ?? "",
                payMoney: (dict["payMoney"] as? Double) ?? (dict["payMoney"] as? Int).map { Double($0) } ?? 0.0,
                buyNum: dict["buyNum"] as? Int ?? 0,
                giveNum: dict["giveNum"] as? Int ?? 0,
                eventNum: dict["eventNum"] as? Int ?? 0,
                eventRemark: dict["eventRemark"] as? String,
                currency: dict["currency"] as? String ?? "",
                productId: dict["productId"] as? String ?? "",
                giveMxdNum: dict["giveMxdNum"] as? Int ?? 0,
                originalPrice: (dict["originalPrice"] as? Double) ?? (dict["originalPrice"] as? Int).map { Double($0) },
                onlyFirst: dict["onlyFirst"] as? Int ?? 0,
                typeRemark: dict["typeRemark"] as? String,
                priceRemark: dict["priceRemark"] as? String,
                discountRemark: dict["discountRemark"] as? String,
                num: dict["num"] as? Int ?? 0
            )
        }
    }
    
    /// 验证方法
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if rechargeId <= 0 {
            errors.append("充值项目ID无效")
        }
        
        if productId.isEmpty {
            errors.append("产品ID为空")
        }
        
        return errors
    }
}

