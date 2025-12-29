//
//  RechargeRecordModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 充值记录模型（UserBudget模型）
struct RechargeRecordModel: BaseModelProtocol {
    
    // MARK: - UserBudget 模型字段
    
    /// 收支金额(金币数量)
    var budgetNum: Int
    
    /// 收支类型(1支出2收入)
    var budgetType: Int
    
    /// 时间戳
    var addTime: TimeInterval
    
    /// 收支代号
    var budgetCode: String
    
    /// 状态
    var state: String
    
    /// 备注
    var remarks: String
    
    // MARK: - 兼容旧字段（用于显示）
    
    /// 订单ID
    var orderId: String
    
    /// 金额
    var amount: CGFloat
    
    /// 金币数量
    var coins: Int
    
    /// 状态
    var status: String
    
    /// 创建时间（格式化后的字符串）
    var createTime: String
    
    /// 支付方式
    var paymentMethod: String
    
    // MARK: - Computed Properties
    
    /// 是否收入
    var isIncome: Bool {
        return budgetType == 2
    }
    
    /// 是否支出
    var isExpense: Bool {
        return budgetType == 1
    }
    
    // MARK: - Initialization
    
    init(budgetNum: Int = 0,
         budgetType: Int = 0,
         addTime: TimeInterval = 0,
         budgetCode: String = "",
         state: String = "",
         remarks: String = "",
         orderId: String = "",
         amount: CGFloat = 0,
         coins: Int = 0,
         status: String = "",
         createTime: String = "",
         paymentMethod: String = "") {
        self.budgetNum = budgetNum
        self.budgetType = budgetType
        self.addTime = addTime
        self.budgetCode = budgetCode
        self.state = state
        self.remarks = remarks
        self.orderId = orderId
        self.amount = amount
        self.coins = coins
        self.status = status
        self.createTime = createTime
        self.paymentMethod = paymentMethod
    }
    
    // MARK: - Static Methods
    
    /// 安全地从字典中获取字符串值，处理NSNull情况
    private static func safeString(from dict: [String: Any], forKey key: String) -> String {
        guard let value = dict[key] else {
            return ""
        }
        
        if value is NSNull {
            return ""
        }
        
        if let stringValue = value as? String {
            return stringValue
        }
        
        if let numberValue = value as? NSNumber {
            return numberValue.stringValue
        }
        
        return ""
    }
    
    /// 从API响应数组创建Model数组
    static func modelsFromResponse(_ array: [[String: Any]]) -> [RechargeRecordModel] {
        return array.compactMap { dict in
            var model = RechargeRecordModel()
            
            // UserBudget 字段映射
            model.budgetNum = dict["budgetNum"] as? Int ?? 0
            model.budgetType = dict["budgetType"] as? Int ?? 0
            model.budgetCode = safeString(from: dict, forKey: "budgetCode")
            model.state = safeString(from: dict, forKey: "state")
            model.remarks = safeString(from: dict, forKey: "remarks")
            
            // 时间处理（addTime 可能是时间戳或压缩格式 yyyyMMddHHmmss）
            if let addTimeValue = dict["addTime"] {
                if let numberValue = addTimeValue as? NSNumber {
                    let timeString = numberValue.stringValue
                    model.addTime = numberValue.doubleValue
                    
                    // 处理压缩格式：yyyyMMddHHmmss (例如：20251207140425)
                    if timeString.count == 14 && timeString.allSatisfy({ $0.isNumber }) {
                        let year = String(timeString.prefix(4))
                        let month = String(timeString.dropFirst(4).prefix(2))
                        let day = String(timeString.dropFirst(6).prefix(2))
                        let hour = String(timeString.dropFirst(8).prefix(2))
                        let minute = String(timeString.dropFirst(10).prefix(2))
                        let second = String(timeString.dropFirst(12).prefix(2))
                        model.createTime = "\(year)-\(month)-\(day) \(hour):\(minute):\(second)"
                    } else if model.addTime > 0 {
                        // 处理时间戳格式
                        let date: Date
                        if model.addTime < 10000000000 {
                            // 秒级时间戳
                            date = Date(timeIntervalSince1970: model.addTime)
                        } else {
                            // 毫秒级时间戳
                            date = Date(timeIntervalSince1970: model.addTime / 1000.0)
                        }
                        let formatter = DateFormatter()
                        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                        model.createTime = formatter.string(from: date)
                    }
                } else if let stringValue = addTimeValue as? String {
                    model.addTime = Double(stringValue) ?? 0
                    // 处理压缩格式
                    if stringValue.count == 14 && stringValue.allSatisfy({ $0.isNumber }) {
                        let year = String(stringValue.prefix(4))
                        let month = String(stringValue.dropFirst(4).prefix(2))
                        let day = String(stringValue.dropFirst(6).prefix(2))
                        let hour = String(stringValue.dropFirst(8).prefix(2))
                        let minute = String(stringValue.dropFirst(10).prefix(2))
                        let second = String(stringValue.dropFirst(12).prefix(2))
                        model.createTime = "\(year)-\(month)-\(day) \(hour):\(minute):\(second)"
                    } else if model.addTime > 0 {
                        let date: Date
                        if model.addTime < 10000000000 {
                            date = Date(timeIntervalSince1970: model.addTime)
                        } else {
                            date = Date(timeIntervalSince1970: model.addTime / 1000.0)
                        }
                        let formatter = DateFormatter()
                        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                        model.createTime = formatter.string(from: date)
                    }
                }
            }
            
            // 兼容旧字段
            model.orderId = safeString(from: dict, forKey: "orderId")
            if model.orderId.isEmpty {
                model.orderId = safeString(from: dict, forKey: "order_id")
            }
            
            model.amount = (dict["amount"] as? CGFloat) ?? (dict["amount"] as? Double).map { CGFloat($0) } ?? 0
            
            model.coins = model.budgetNum > 0 ? model.budgetNum : (dict["coins"] as? Int ?? dict["buyNum"] as? Int ?? 0)
            
            // 安全处理status字段
            let stateValue = model.state.isEmpty ? safeString(from: dict, forKey: "status") : model.state
            model.status = stateValue
            
            model.paymentMethod = safeString(from: dict, forKey: "paymentMethod")
            if model.paymentMethod.isEmpty {
                model.paymentMethod = safeString(from: dict, forKey: "payment_method")
            }
            
            // 如果createTime还未设置，尝试从其他字段获取
            if model.createTime.isEmpty {
                var timeStr = safeString(from: dict, forKey: "createTime")
                if timeStr.isEmpty {
                    timeStr = safeString(from: dict, forKey: "create_time")
                }
                if timeStr.isEmpty {
                    timeStr = safeString(from: dict, forKey: "createdAt")
                }
                
                if !timeStr.isEmpty {
                    if timeStr.contains(".") || (Int(timeStr) ?? 0) > 1000000000 {
                        // 可能是时间戳
                        if let timestamp = Double(timeStr) {
                            let date = Date(timeIntervalSince1970: timestamp)
                            let formatter = DateFormatter()
                            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                            model.createTime = formatter.string(from: date)
                        } else {
                            model.createTime = timeStr
                        }
                    } else {
                        model.createTime = timeStr
                    }
                }
            }
            
            return model
        }
    }
    
    // MARK: - BaseModelProtocol
    
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if budgetNum == 0 && coins == 0 {
            errors.append("金额和金币数量都为0")
        }
        
        return errors
    }
}

