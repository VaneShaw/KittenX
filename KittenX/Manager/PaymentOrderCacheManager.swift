//
//  PaymentOrderCacheManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 支付订单缓存管理器
/// 用于缓存支付成功但未完成验证的订单信息，防止应用闪退导致订单卡住
class PaymentOrderCacheManager {
    
    /// 单例
    static let shared = PaymentOrderCacheManager()
    
    // MARK: - Constants
    
    private let kPendingOrdersKey = "KittenXPendingPaymentOrders"
    private let kOrderTimestampKey = "KittenXPendingOrderTimestamp"
    private let kPendingOrdersByProductIdKey = "KittenXPendingPaymentOrdersByProductId" // productId -> orderSn
    private let kOrderTimestampsByProductIdKey = "KittenXPendingOrderTimestampByProductId" // productId -> timestamp
    private let kCacheValidTime: TimeInterval = 7 * 24 * 60 * 60 // 7天
    
    // MARK: - Properties
    
    /// transactionId -> orderSn
    private var pendingOrders: [String: String] = [:]
    
    /// transactionId -> timestamp
    private var orderTimestamps: [String: TimeInterval] = [:]
    
    /// productId -> orderSn
    private var pendingOrdersByProductId: [String: String] = [:]
    
    /// productId -> timestamp
    private var orderTimestampsByProductId: [String: TimeInterval] = [:]
    
    // MARK: - Initialization
    
    private init() {
        loadPendingOrders()
    }
    
    // MARK: - Load & Save
    
    private func loadPendingOrders() {
        let defaults = UserDefaults.standard
        
        if let savedOrders = defaults.dictionary(forKey: kPendingOrdersKey) as? [String: String] {
            pendingOrders = savedOrders
        } else {
            pendingOrders = [:]
        }
        
        // 时间戳需要从字典中转换（UserDefaults存储的是Any类型）
        if let savedTimestampsDict = defaults.dictionary(forKey: kOrderTimestampKey) {
            var timestamps: [String: TimeInterval] = [:]
            for (key, value) in savedTimestampsDict {
                if let number = value as? NSNumber {
                    timestamps[key] = number.doubleValue
                } else if let double = value as? Double {
                    timestamps[key] = double
                }
            }
            orderTimestamps = timestamps
        } else {
            orderTimestamps = [:]
        }
        
        if let savedOrdersByProductId = defaults.dictionary(forKey: kPendingOrdersByProductIdKey) as? [String: String] {
            pendingOrdersByProductId = savedOrdersByProductId
        } else {
            pendingOrdersByProductId = [:]
        }
        
        // 时间戳需要从字典中转换
        if let savedTimestampsByProductIdDict = defaults.dictionary(forKey: kOrderTimestampsByProductIdKey) {
            var timestamps: [String: TimeInterval] = [:]
            for (key, value) in savedTimestampsByProductIdDict {
                if let number = value as? NSNumber {
                    timestamps[key] = number.doubleValue
                } else if let double = value as? Double {
                    timestamps[key] = double
                }
            }
            orderTimestampsByProductId = timestamps
        } else {
            orderTimestampsByProductId = [:]
        }
        
        // 清理过期的订单
        cleanExpiredOrders()
    }
    
    private func savePendingOrders() {
        let defaults = UserDefaults.standard
        defaults.set(pendingOrders, forKey: kPendingOrdersKey)
        defaults.set(orderTimestamps, forKey: kOrderTimestampKey)
        defaults.set(pendingOrdersByProductId, forKey: kPendingOrdersByProductIdKey)
        defaults.set(orderTimestampsByProductId, forKey: kOrderTimestampsByProductIdKey)
        defaults.synchronize()
    }
    
    // MARK: - Public Methods
    
    /// 保存待验证的支付订单（通过productId，用于购买时保存，此时还没有transactionId）
    /// - Parameters:
    ///   - productId: 商品ID
    ///   - orderSn: 服务器订单号
    func savePendingOrder(productId: String, orderSn: String) {
        guard !productId.isEmpty && !orderSn.isEmpty else {
            KittenXError("PaymentOrderCacheManager: 保存订单失败，参数不完整")
            return
        }
        
        pendingOrdersByProductId[productId] = orderSn
        orderTimestampsByProductId[productId] = Date().timeIntervalSince1970
        
        savePendingOrders()
        
        KittenXLog("PaymentOrderCacheManager: 保存待验证订单成功（通过productId），productId: \(productId), orderSn: \(orderSn)")
    }
    
    /// 保存待验证的支付订单
    /// - Parameters:
    ///   - transactionId: 交易ID（transactionIdentifier）
    ///   - orderSn: 服务器订单号
    func savePendingOrder(transactionId: String, orderSn: String) {
        guard !transactionId.isEmpty && !orderSn.isEmpty else {
            KittenXError("PaymentOrderCacheManager: 保存订单失败，参数不完整")
            return
        }
        
        pendingOrders[transactionId] = orderSn
        orderTimestamps[transactionId] = Date().timeIntervalSince1970
        
        savePendingOrders()
        
        KittenXLog("PaymentOrderCacheManager: 保存待验证订单成功，transactionId: \(transactionId), orderSn: \(orderSn)")
    }
    
    /// 获取待验证订单的服务器订单号（通过productId）
    /// - Parameter productId: 商品ID
    /// - Returns: 服务器订单号，如果不存在则返回nil
    func getOrderSn(productId: String) -> String? {
        guard !productId.isEmpty else {
            return nil
        }
        
        // 检查是否过期
        if let timestamp = orderTimestampsByProductId[productId] {
            let timeSinceSaved = Date().timeIntervalSince1970 - timestamp
            if timeSinceSaved > kCacheValidTime {
                KittenXLog("PaymentOrderCacheManager: 订单缓存已过期，自动清除，productId: \(productId)")
                pendingOrdersByProductId.removeValue(forKey: productId)
                orderTimestampsByProductId.removeValue(forKey: productId)
                savePendingOrders()
                return nil
            }
        }
        
        let orderSn = pendingOrdersByProductId[productId]
        if let orderSn = orderSn {
            KittenXLog("PaymentOrderCacheManager: 获取待验证订单成功（通过productId），productId: \(productId), orderSn: \(orderSn)")
        }
        
        return orderSn
    }
    
    /// 获取待验证订单的服务器订单号
    /// - Parameter transactionId: 交易ID
    /// - Returns: 服务器订单号，如果不存在则返回nil
    func getOrderSn(transactionId: String) -> String? {
        guard !transactionId.isEmpty else {
            return nil
        }
        
        // 检查是否过期
        if let timestamp = orderTimestamps[transactionId] {
            let timeSinceSaved = Date().timeIntervalSince1970 - timestamp
            if timeSinceSaved > kCacheValidTime {
                KittenXLog("PaymentOrderCacheManager: 订单缓存已过期，自动清除，transactionId: \(transactionId)")
                clearPendingOrder(transactionId: transactionId)
                return nil
            }
        }
        
        let orderSn = pendingOrders[transactionId]
        if let orderSn = orderSn {
            KittenXLog("PaymentOrderCacheManager: 获取待验证订单成功，transactionId: \(transactionId), orderSn: \(orderSn)")
        }
        
        return orderSn
    }
    
    /// 清除待验证的支付订单
    /// - Parameter transactionId: 交易ID
    func clearPendingOrder(transactionId: String) {
        guard !transactionId.isEmpty else {
            return
        }
        
        pendingOrders.removeValue(forKey: transactionId)
        orderTimestamps.removeValue(forKey: transactionId)
        
        savePendingOrders()
        
        KittenXLog("PaymentOrderCacheManager: 清除待验证订单，transactionId: \(transactionId)")
    }
    
    /// 清除待验证的支付订单（通过productId）
    /// - Parameter productId: 商品ID
    func clearPendingOrder(productId: String) {
        guard !productId.isEmpty else {
            return
        }
        
        pendingOrdersByProductId.removeValue(forKey: productId)
        orderTimestampsByProductId.removeValue(forKey: productId)
        
        savePendingOrders()
        
        KittenXLog("PaymentOrderCacheManager: 清除待验证订单（通过productId），productId: \(productId)")
    }
    
    /// 检查是否有待验证的订单
    /// - Returns: 是否有待验证的订单
    func hasPendingOrder() -> Bool {
        cleanExpiredOrders()
        // 检查是否有通过 transactionId 或 productId 保存的待恢复订单
        return !pendingOrders.isEmpty || !pendingOrdersByProductId.isEmpty
    }
    
    // MARK: - Private Methods
    
    private func cleanExpiredOrders() {
        var expiredTransactionIds: [String] = []
        let currentTime = Date().timeIntervalSince1970
        
        for (transactionId, timestamp) in orderTimestamps {
            let timeSinceSaved = currentTime - timestamp
            if timeSinceSaved > kCacheValidTime {
                expiredTransactionIds.append(transactionId)
            }
        }
        
        for transactionId in expiredTransactionIds {
            pendingOrders.removeValue(forKey: transactionId)
            orderTimestamps.removeValue(forKey: transactionId)
        }
        
        if !expiredTransactionIds.isEmpty {
            savePendingOrders()
            KittenXLog("PaymentOrderCacheManager: 清理了 \(expiredTransactionIds.count) 个过期订单")
        }
    }
}

