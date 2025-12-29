//
//  PaymentExceptionHandler.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation
import StoreKit

/// 支付异常处理器
/// 用于处理app启动时检测到的未完成交易（如用户付款后杀掉进程的情况）
class PaymentExceptionHandler: NSObject {
    
    /// 单例
    static let shared = PaymentExceptionHandler()
    
    /// 正在处理的交易ID集合
    private var processingTransactions: Set<String> = []
    
    // MARK: - Initialization
    
    private override init() {
        super.init()
        processingTransactions = []
    }
    
    /// 初始化支付异常处理（在app启动时调用）
    func initialize() {
        // 初始化ApplePayManager并添加自己为delegate
        let applePayManager = ApplePayManager.shared
        if !applePayManager.isInitialized {
            applePayManager.initialize(delegate: self)
            KittenXLog("PaymentExceptionHandler: ApplePayManager initialized for exception handling")
        } else {
            // 如果已经初始化，添加自己为delegate（支持多个delegate）
            applePayManager.addDelegate(self)
            KittenXLog("PaymentExceptionHandler: Added as delegate to existing ApplePayManager")
        }
    }
    
    // MARK: - Check Pending Orders
    
    /// 检查并恢复未完成的订单（在用户登录后调用，与安卓版本保持一致）
    func checkAndRecoverPendingOrder() {
        // 检查是否有待恢复的订单（与安卓版本保持一致）
        if !PaymentOrderCacheManager.shared.hasPendingOrder() {
            KittenXLog("PaymentExceptionHandler: 没有待恢复的订单")
            return
        }
        
        KittenXLog("PaymentExceptionHandler: 检测到有缓存的订单，开始主动检测未完成的交易")
        
        // 确保 ApplePayManager 已经初始化并添加为 observer
        let applePayManager = ApplePayManager.shared
        if !applePayManager.isInitialized {
            KittenXLog("PaymentExceptionHandler: ApplePayManager 未初始化，先初始化")
            applePayManager.initialize(delegate: self)
            // 初始化时会添加 observer，StoreKit 会自动回调未完成的交易
        } else {
            // 确保 PaymentExceptionHandler 是 delegate
            applePayManager.addDelegate(self)
            
            // 如果 ApplePayManager 已经初始化，StoreKit 可能已经回调过了
            // 但是，如果交易还没有被 finish，StoreKit 会在某些情况下再次回调
            // 为了确保能够检测到未完成的交易，我们尝试通过 restoreCompletedTransactions 触发检测
            // 注意：restoreCompletedTransactions 主要用于恢复已完成的购买，但可能会触发 StoreKit 重新检查未完成的交易
            KittenXLog("PaymentExceptionHandler: ApplePayManager 已初始化，尝试通过 restoreCompletedTransactions 触发 StoreKit 重新检查未完成的交易")
            SKPaymentQueue.default().restoreCompletedTransactions()
        }
        
        // 注意：实际的恢复处理会在 didPurchaseSuccessWithTransaction 中完成
        // StoreKit 会在适当时机自动回调未完成的交易给 ApplePayManager
        // ApplePayManager 会通过 delegate 通知 PaymentExceptionHandler
    }
    
    // MARK: - Private Methods
    
    /// 处理未完成的交易
    /// - Parameter transaction: 交易对象
    private func handleUnfinishedTransaction(_ transaction: SKPaymentTransaction) {
        guard let transaction = transaction as SKPaymentTransaction? else {
            return
        }
        
        let transactionId = transaction.transactionIdentifier ?? ""
        
        // 获取收据
        guard let receiptURL = Bundle.main.appStoreReceiptURL,
              let receiptData = try? Data(contentsOf: receiptURL) else {
            KittenXError("PaymentExceptionHandler: No receipt data for transaction \(transactionId)")
            processingTransactions.remove(transactionId)
            return
        }
        
        // Base64编码收据（Apple收据是二进制数据，必须使用Base64编码）
        let receiptString = receiptData.base64EncodedString(options: [])
        
        // 先尝试通过transactionIdentifier查询服务器订单信息
        // 如果服务器支持，可以通过token查询订单；如果不支持，直接使用收据验证
        verifyPaymentWithTransaction(transaction, receiptString: receiptString)
    }
    
    /// 验证支付
    /// - Parameters:
    ///   - transaction: 交易对象
    ///   - receiptString: Base64编码的收据字符串
    private func verifyPaymentWithTransaction(_ transaction: SKPaymentTransaction, receiptString: String) {
        let transactionId = transaction.transactionIdentifier ?? ""
        
        // 尝试从缓存中获取orderSn
        guard let orderSn = PaymentOrderCacheManager.shared.getOrderSn(transactionId: transactionId),
              !orderSn.isEmpty else {
            KittenXError("PaymentExceptionHandler: 无法获取订单号，transactionId: \(transactionId)")
            processingTransactions.remove(transactionId)
            return
        }
        
        // 构建验证参数（根据接口文档）
        let params: [String: Any] = [
            "appleReceipt": receiptString, // 苹果支付凭据
            "orderSn": orderSn // 订单号
        ]
        
        KittenXLog("PaymentExceptionHandler: Verifying payment for transaction \(transactionId)")
        
        NetworkManager.shared.POST(PayAPI.appleVerify, parameters: params, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int else {
                KittenXError("PaymentExceptionHandler: Payment verification response format error for transaction \(transactionId)")
                self.processingTransactions.remove(transactionId)
                return
            }
            
            if code == 0 {
                // 验证通过，完成交易
                KittenXLog("PaymentExceptionHandler: Payment verified successfully for transaction \(transactionId)")
                ApplePayManager.shared.finishTransaction(transaction)
                
                // 清除缓存的订单信息
                PaymentOrderCacheManager.shared.clearPendingOrder(transactionId: transactionId)
                
                // 刷新用户信息
                UserInfoManager.shared.refreshCurrentUserInfo(success: { _ in
                    KittenXLog("PaymentExceptionHandler: User info refreshed after payment verification")
                }, failure: { error in
                    KittenXError("PaymentExceptionHandler: Failed to refresh user info: \(error.localizedDescription)")
                })
            } else {
                let message = dict["message"] as? String ?? LocalString("支付验证失败")
                KittenXError("PaymentExceptionHandler: Payment verification failed for transaction \(transactionId): \(message)")
            }
            
            // 移除处理标记
            self.processingTransactions.remove(transactionId)
        }, failure: { [weak self] error in
            guard let self = self else { return }
            KittenXError("PaymentExceptionHandler: Payment verification request failed for transaction \(transactionId): \(error.localizedDescription)")
            
            // 移除处理标记
            self.processingTransactions.remove(transactionId)
        })
    }
}

// MARK: - ApplePayManagerDelegate

extension PaymentExceptionHandler: ApplePayManagerDelegate {
    
    /// 购买成功
    func applePayManager(_ manager: ApplePayManager, didPurchaseSuccessWithTransaction transaction: SKPaymentTransaction, productId: String) {
        let transactionId = transaction.transactionIdentifier ?? ""
        
        // 检查是否正在处理此交易
        if processingTransactions.contains(transactionId) {
            KittenXLog("PaymentExceptionHandler: Transaction \(transactionId) is already being processed")
            return
        }
        
        // 检查 ApplePayManager 是否正在处理此交易（避免重复调用接口）
        // 如果 ApplePayManager 正在处理，说明它会调用验证接口，PaymentExceptionHandler 不需要再处理
        // 注意：这里检查的是"正在处理"，如果 ApplePayManager 已经处理完成（成功或失败），
        // processingTransactionIds 会被移除，此时 PaymentExceptionHandler 可以作为兜底处理
        if !transactionId.isEmpty && manager.isProcessingTransaction(transactionId) {
            KittenXLog("PaymentExceptionHandler: Transaction \(transactionId) is being processed by ApplePayManager, skip exception handling to avoid duplicate API call")
            // 即使跳过了异常恢复处理，也要确保订单完成（调用 finishTransaction）
            // 因为重启时业务层delegate可能还没添加，需要确保订单流程闭环
            manager.finishTransaction(transaction)
            // 清除缓存的订单信息
            PaymentOrderCacheManager.shared.clearPendingOrder(transactionId: transactionId)
            return
        }
        
        // 检查缓存中是否有订单号（只有缓存中有订单号时才需要异常恢复处理）
        guard let orderSn = PaymentOrderCacheManager.shared.getOrderSn(transactionId: transactionId),
              !orderSn.isEmpty else {
            KittenXLog("PaymentExceptionHandler: Transaction \(transactionId) has no cached orderSn, skip exception handling")
            return
        }
        
        // 标记为正在处理
        processingTransactions.insert(transactionId)
        
        KittenXLog("PaymentExceptionHandler: Detected unfinished transaction: \(transactionId), productId: \(productId), orderSn: \(orderSn)")
        
        // 处理未完成的交易
        handleUnfinishedTransaction(transaction)
    }
    
    /// 购买失败
    func applePayManager(_ manager: ApplePayManager, didPurchaseFailWithError error: Error) {
        KittenXError("PaymentExceptionHandler: Purchase failed: \(error.localizedDescription)")
        // 支付失败不需要特殊处理，错误已经记录
    }
}

