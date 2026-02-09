//
//  ApplePayManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation
import StoreKit

/// 购买结果回调协议
@objc protocol ApplePayManagerDelegate: AnyObject {
    
    /// 购买成功
    @objc optional func applePayManager(_ manager: ApplePayManager, didPurchaseSuccessWithTransaction transaction: SKPaymentTransaction, productId: String)
    
    /// 购买失败
    @objc optional func applePayManager(_ manager: ApplePayManager, didPurchaseFailWithError error: Error)
    
    /// 购买恢复成功
    @objc optional func applePayManager(_ manager: ApplePayManager, didRestoreSuccessWithTransactions transactions: [SKPaymentTransaction])
    
    /// 购买恢复失败
    @objc optional func applePayManager(_ manager: ApplePayManager, didRestoreFailWithError error: Error)
}

/// Apple内购管理器
class ApplePayManager: NSObject, SKPaymentTransactionObserver, SKProductsRequestDelegate {
    
    /// 单例
    static let shared = ApplePayManager()
    
    /// 代理（已废弃，使用addDelegate:和removeDelegate:）
    @available(*, deprecated, message: "Use addDelegate: and removeDelegate: instead")
    weak var delegate: ApplePayManagerDelegate?
    
    /// 是否已初始化
    private(set) var isInitialized: Bool = false
    
    /// 商品请求回调字典
    private var productRequestCallbacks: [String: (([SKProduct]?, Error?) -> Void)] = [:]
    
    /// 正在请求的商品ID集合
    private var pendingProductIds: Set<String> = []
    
    /// 请求到商品ID的映射
    private var requestToProductIds: [SKProductsRequest: Set<String>] = [:]
    
    /// 代理集合（支持多个代理）
    private var delegates = NSHashTable<AnyObject>.weakObjects()
    
    /// 临时存储 productId -> orderId 的映射，用于在 applicationUsername 丢失时恢复订单号
    private var productIdToOrderIdMap: [String: String] = [:]
    
    /// 正在处理的交易ID集合，用于去重（防止同一交易被重复处理）
    private var processingTransactionIds: Set<String> = []
    
    // MARK: - Initialization
    
    private override init() {
        super.init()
        isInitialized = false
        productRequestCallbacks = [:]
        pendingProductIds = []
        requestToProductIds = [:]
        delegates = NSHashTable<AnyObject>.weakObjects()
        productIdToOrderIdMap = [:]
        processingTransactionIds = []
    }
    
    /// 初始化内购
    /// - Parameter delegate: 代理
    func initialize(delegate: ApplePayManagerDelegate?) {
        if isInitialized {
            KittenXLog("ApplePayManager already initialized")
            // 如果已经初始化，仍然添加delegate
            if let delegate = delegate {
                addDelegate(delegate)
            }
            return
        }
        
        // 添加交易观察者
        SKPaymentQueue.default().add(self)
        
        isInitialized = true
        
        // 添加delegate
        if let delegate = delegate {
            addDelegate(delegate)
        }
        
        KittenXLog("ApplePayManager initialized successfully")
    }
    
    /// 添加代理（支持多个代理）
    /// - Parameter delegate: 代理
    func addDelegate(_ delegate: ApplePayManagerDelegate) {
        if !delegates.contains(delegate) {
            delegates.add(delegate)
            KittenXLog("ApplePayManager: Added delegate")
        }
    }
    
    /// 移除代理
    /// - Parameter delegate: 代理
    func removeDelegate(_ delegate: ApplePayManagerDelegate) {
        delegates.remove(delegate)
        KittenXLog("ApplePayManager: Removed delegate")
    }
    
    // MARK: - Delegate Notification Helpers
    
    private func notifyDelegatesPurchaseSuccess(_ transaction: SKPaymentTransaction, productId: String) {
        // 兼容旧的delegate属性
        if let delegate = delegate {
            delegate.applePayManager?(self, didPurchaseSuccessWithTransaction: transaction, productId: productId)
        }
        
        // 通知所有delegates
        // 注意：PaymentExceptionHandler 会在重启时确保订单完成（即使跳过了重复处理）
        // 业务层delegate（如 SubscriptionViewController）会在用户进入页面时处理订单完成
        for delegate in delegates.allObjects {
            if let delegate = delegate as? ApplePayManagerDelegate {
                delegate.applePayManager?(self, didPurchaseSuccessWithTransaction: transaction, productId: productId)
            }
        }
    }
    
    private func notifyDelegatesPurchaseFail(_ error: Error) {
        // 兼容旧的delegate属性
        if let delegate = delegate {
            delegate.applePayManager?(self, didPurchaseFailWithError: error)
        }
        
        // 通知所有delegates
        for delegate in delegates.allObjects {
            if let delegate = delegate as? ApplePayManagerDelegate {
                delegate.applePayManager?(self, didPurchaseFailWithError: error)
            }
        }
    }
    
    private func notifyDelegatesRestoreSuccess(_ transactions: [SKPaymentTransaction]) {
        // 兼容旧的delegate属性
        if let delegate = delegate {
            delegate.applePayManager?(self, didRestoreSuccessWithTransactions: transactions)
        }
        
        // 通知所有delegates
        for delegate in delegates.allObjects {
            if let delegate = delegate as? ApplePayManagerDelegate {
                delegate.applePayManager?(self, didRestoreSuccessWithTransactions: transactions)
            }
        }
    }
    
    private func notifyDelegatesRestoreFail(_ error: Error) {
        // 兼容旧的delegate属性
        if let delegate = delegate {
            delegate.applePayManager?(self, didRestoreFailWithError: error)
        }
        
        // 通知所有delegates
        for delegate in delegates.allObjects {
            if let delegate = delegate as? ApplePayManagerDelegate {
                delegate.applePayManager?(self, didRestoreFailWithError: error)
            }
        }
    }
    
    // MARK: - Public Methods
    
    /// 查询商品信息
    /// - Parameters:
    ///   - productIds: 商品ID数组
    ///   - completion: 完成回调，返回商品信息数组
    func requestProducts(productIds: [String], completion: @escaping ([SKProduct]?, Error?) -> Void) {
        guard !productIds.isEmpty else {
            let error = NSError(domain: "ApplePayManager", code: -1001, userInfo: [NSLocalizedDescriptionKey: "商品ID列表为空"])
            completion(nil, error)
            return
        }
        
        // 检查是否有正在进行的请求
        let requestingIds = Set(productIds)
        if !pendingProductIds.isDisjoint(with: requestingIds) {
            KittenXLog("Product request already in progress for some IDs")
            // 可以合并回调或返回错误
            let error = NSError(domain: "ApplePayManager", code: -1002, userInfo: [NSLocalizedDescriptionKey: "商品请求正在进行中"])
            completion(nil, error)
            return
        }
        
        // 创建请求
        let request = SKProductsRequest(productIdentifiers: requestingIds)
        request.delegate = self
        
        // 保存回调和产品ID映射
        let key = productIds.joined(separator: ",")
        productRequestCallbacks[key] = completion
        requestToProductIds[request] = requestingIds
        pendingProductIds.formUnion(productIds)
        
        // 发起请求
        request.start()
        KittenXLog("Requesting products: \(productIds)")
    }
    
    /// 购买商品
    /// - Parameters:
    ///   - productId: 商品ID
    ///   - orderId: 订单ID（可选，用于服务器验证）
    ///   - timestamp: 时间戳（可选，用于服务器验证）
    func purchaseProduct(productId: String, orderId: String?, timestamp: String?) {
        guard !productId.isEmpty else {
            KittenXError("Product ID is empty")
            let error = NSError(domain: "ApplePayManager", code: -1003, userInfo: [NSLocalizedDescriptionKey: "商品ID为空"])
            notifyDelegatesPurchaseFail(error)
            return
        }
        
        // 先查询商品信息
        requestProducts(productIds: [productId]) { [weak self] products, error in
            guard let self = self else { return }
            
            if let error = error, products == nil || products!.isEmpty {
                KittenXError("Failed to get product info: \(error.localizedDescription)")
                let purchaseError = error
                self.notifyDelegatesPurchaseFail(purchaseError)
                return
            }
            
            guard let product = products?.first else {
                let purchaseError = NSError(domain: "ApplePayManager", code: -1004, userInfo: [NSLocalizedDescriptionKey: "获取商品信息失败"])
                self.notifyDelegatesPurchaseFail(purchaseError)
                return
            }
            
            // 使用 SKMutablePayment 以便设置 applicationUsername（订单号）
            let payment = SKMutablePayment(product: product)
            // 将订单号设置到 applicationUsername 中，以便在交易回调中获取
            if let orderId = orderId, !orderId.isEmpty {
                payment.applicationUsername = orderId
                // 同时保存到临时映射中，以防 applicationUsername 丢失（iOS StoreKit 的已知问题）
                self.productIdToOrderIdMap[productId] = orderId
                // 在购买时就保存到持久化缓存（通过productId），防止用户杀掉应用导致订单丢失
                // 注意：此时还没有transactionId，所以先用productId保存，等有transactionId后再更新
                PaymentOrderCacheManager.shared.savePendingOrder(productId: productId, orderSn: orderId)
                KittenXLog("Set applicationUsername (orderId) to payment: \(orderId), and saved to map and persistent cache")
            }
            SKPaymentQueue.default().add(payment)
            
            KittenXLog("Added payment to queue for product: \(productId)")
        }
    }
    
    /// 恢复购买
    func restorePurchases() {
        SKPaymentQueue.default().restoreCompletedTransactions()
        KittenXLog("Restoring purchases...")
    }
    
    /// 验证收据
    /// - Parameters:
    ///   - receiptData: 收据数据
    ///   - completion: 完成回调
    func verifyReceipt(_ receiptData: Data, completion: @escaping (Bool, [String: Any]?, Error?) -> Void) {
        verifyReceipt(receiptData, orderSn: nil, completion: completion)
    }
    
    /// 验证收据（带订单号）
    /// - Parameters:
    ///   - receiptData: 收据数据
    ///   - orderSn: 订单号（可选，如果为nil则传空字符串）
    ///   - completion: 完成回调
    func verifyReceipt(_ receiptData: Data, orderSn: String?, completion: @escaping (Bool, [String: Any]?, Error?) -> Void) {
        guard !receiptData.isEmpty else {
            let error = NSError(domain: "ApplePayManager", code: -1005, userInfo: [NSLocalizedDescriptionKey: "收据数据为空"])
            completion(false, nil, error)
            return
        }
        
        // Base64编码收据（Apple收据是二进制数据，必须使用Base64编码）
        let receiptString = receiptData.base64EncodedString(options: [])
        
        // 如果orderSn为空，尝试从缓存获取（需要transactionId，但这里没有，所以传空字符串）
        let finalOrderSn = orderSn ?? ""
        
        // 发送到服务器验证
        let parameters: [String: Any] = [
            "appleReceipt": receiptString, // 苹果支付凭据（Base64编码的收据）
            "orderSn": finalOrderSn // 订单号
        ]
        
        NetworkManager.shared.POST(PayAPI.appleVerify, parameters: parameters, success: { responseObject in
            KittenXLog("Receipt verification success: \(responseObject)")
            completion(true, responseObject as? [String: Any], nil)
        }, failure: { error in
            KittenXError("Receipt verification failed: \(error.localizedDescription)")
            completion(false, nil, error)
        })
    }
    
    /// 完成交易（消耗型商品需要调用此方法）
    /// - Parameter transaction: 交易对象
    func finishTransaction(_ transaction: SKPaymentTransaction) {
        SKPaymentQueue.default().finishTransaction(transaction)
        KittenXLog("Finished transaction: \(transaction.transactionIdentifier ?? "")")
    }
    
    /// 检查某个交易是否正在处理中（用于避免重复处理）
    /// - Parameter transactionId: 交易ID
    /// - Returns: 是否正在处理
    func isProcessingTransaction(_ transactionId: String) -> Bool {
        guard !transactionId.isEmpty else {
            return false
        }
        return processingTransactionIds.contains(transactionId)
    }
    
    /// 销毁管理器
    func destroy() {
        SKPaymentQueue.default().remove(self)
        isInitialized = false
        productRequestCallbacks.removeAll()
        pendingProductIds.removeAll()
        requestToProductIds.removeAll()
        processingTransactionIds.removeAll()
        productIdToOrderIdMap.removeAll()
        KittenXLog("ApplePayManager destroyed")
    }
    
    // MARK: - SKProductsRequestDelegate
    
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        let products = response.products
        let invalidProductIds = response.invalidProductIdentifiers
        
        KittenXLog("Received products response: \(products.count) products, \(invalidProductIds.count) invalid")
        
        // 查找对应的回调
        guard let requestedIds = requestToProductIds[request] else {
            KittenXError("Could not find product IDs for request")
            return
        }
        
        let key = requestedIds.sorted().joined(separator: ",")
        guard let completion = productRequestCallbacks[key] else {
            return
        }
        
        // 记录详细的商品ID信息
        KittenXLog("请求的商品ID: \(requestedIds)")
        if !invalidProductIds.isEmpty {
            KittenXError("无效的商品ID: \(invalidProductIds)")
        }
        if !products.isEmpty {
            let validProductIds = products.map { $0.productIdentifier }
            KittenXLog("有效的商品ID: \(validProductIds)")
        }
        
        if !products.isEmpty {
            completion(products, nil)
        } else {
            // 构建详细的错误信息
            var errorMessage = "未找到有效商品"
            if !invalidProductIds.isEmpty {
                errorMessage += "，无效的商品ID: \(invalidProductIds.joined(separator: ", "))"
            } else if !requestedIds.isEmpty {
                errorMessage += "，请求的商品ID: \(requestedIds.joined(separator: ", "))"
            }
            
            KittenXError("商品查询失败: \(errorMessage)")
            let error = NSError(domain: "ApplePayManager", code: -1006, userInfo: [NSLocalizedDescriptionKey: errorMessage])
            completion(nil, error)
        }
        productRequestCallbacks.removeValue(forKey: key)
        
        // 移除pending IDs和请求映射
        pendingProductIds.subtract(requestedIds)
        requestToProductIds.removeValue(forKey: request)
    }
    
    func request(_ request: SKRequest, didFailWithError error: Error) {
        KittenXError("Product request failed: \(error.localizedDescription)")
        
        // 查找对应的回调
        if let productRequest = request as? SKProductsRequest {
            guard let requestedIds = requestToProductIds[productRequest] else {
                return
            }
            
            let key = requestedIds.sorted().joined(separator: ",")
            if let completion = productRequestCallbacks[key] {
                completion(nil, error)
                productRequestCallbacks.removeValue(forKey: key)
            }
            
            // 移除pending IDs和请求映射
            pendingProductIds.subtract(requestedIds)
            requestToProductIds.removeValue(forKey: productRequest)
        }
    }
    
    // MARK: - SKPaymentTransactionObserver
    
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        KittenXLog("ApplePayManager: 收到 \(transactions.count) 笔交易更新")
        
        for transaction in transactions {
            let transactionId = transaction.transactionIdentifier ?? ""
            
            switch transaction.transactionState {
            case .purchased:
                KittenXLog("Transaction purchased: \(transactionId)")
                
                // 检查是否正在处理此交易（去重机制，防止重复处理）
                if !transactionId.isEmpty && processingTransactionIds.contains(transactionId) {
                    KittenXLog("ApplePayManager: 交易 \(transactionId) 正在处理中，跳过重复处理")
                    break
                }
                
                // 标记为正在处理
                if !transactionId.isEmpty {
                    processingTransactionIds.insert(transactionId)
                }
                
                // 获取收据
                guard let receiptURL = Bundle.main.appStoreReceiptURL,
                      let receiptData = try? Data(contentsOf: receiptURL) else {
                    // 没有收据，直接通知成功（可能是测试环境）
                    notifyDelegatesPurchaseSuccess(transaction, productId: transaction.payment.productIdentifier)
                    
                    // 移除处理标记
                    if !transactionId.isEmpty {
                        processingTransactionIds.remove(transactionId)
                    }
                    break
                }
                
                // 优先从 applicationUsername 获取订单号（购买时设置）
                var orderSn = transaction.payment.applicationUsername
                let productId = transaction.payment.productIdentifier
                var needSaveToCache = false // 标记是否需要保存到缓存
                
                // 如果 applicationUsername 为空（iOS StoreKit 的已知问题，可能丢失），尝试从临时映射中获取
                if orderSn == nil || orderSn!.isEmpty {
                    if !productId.isEmpty {
                        orderSn = productIdToOrderIdMap[productId]
                        if let orderSn = orderSn, !orderSn.isEmpty {
                            KittenXLog("ApplePayManager: applicationUsername 丢失，从临时映射获取订单号，productId: \(productId), orderSn: \(orderSn)")
                            needSaveToCache = true // 从临时映射获取的，需要保存到持久化缓存
                        }
                    }
                } else {
                    KittenXLog("ApplePayManager: 从 applicationUsername 获取订单号: \(orderSn!)")
                    needSaveToCache = true // 从 applicationUsername 获取的，需要保存到持久化缓存
                }
                
                // 如果仍然为空，尝试从缓存中获取（兼容旧逻辑和异常恢复场景）
                if orderSn == nil || orderSn!.isEmpty {
                    // 先尝试通过 transactionId 获取
                    if !transactionId.isEmpty {
                        orderSn = PaymentOrderCacheManager.shared.getOrderSn(transactionId: transactionId)
                        if let orderSn = orderSn, !orderSn.isEmpty {
                            KittenXLog("ApplePayManager: 从缓存获取订单号（通过transactionId），transactionId: \(transactionId), orderSn: \(orderSn)")
                            // 从缓存获取的，不需要再次保存（已经存在，业务层验证成功后会清除）
                            needSaveToCache = false
                        }
                    }
                    // 如果还是为空，尝试通过 productId 获取（购买时保存的）
                    if (orderSn == nil || orderSn!.isEmpty) && !productId.isEmpty {
                        orderSn = PaymentOrderCacheManager.shared.getOrderSn(productId: productId)
                        if let orderSn = orderSn, !orderSn.isEmpty {
                            KittenXLog("ApplePayManager: 从缓存获取订单号（通过productId），productId: \(productId), orderSn: \(orderSn)")
                            needSaveToCache = true // 从productId缓存获取的，需要更新为transactionId映射
                        } else {
                            KittenXLog("ApplePayManager: 未找到订单号，transactionId: \(transactionId), productId: \(productId)，将使用空字符串")
                        }
                    }
                }
                
                // 如果获取到订单号且有 transactionId，保存到持久化缓存（通过transactionId）
                // 这样可以更新之前通过productId保存的映射，同时清除productId的缓存
                if let orderSn = orderSn, !orderSn.isEmpty && !transactionId.isEmpty {
                    if needSaveToCache {
                        PaymentOrderCacheManager.shared.savePendingOrder(transactionId: transactionId, orderSn: orderSn)
                        KittenXLog("ApplePayManager: 保存订单号到持久化缓存（通过transactionId），transactionId: \(transactionId), orderSn: \(orderSn)")
                    }
                    // 清除productId的缓存（因为已经有transactionId了）
                    if !productId.isEmpty {
                        PaymentOrderCacheManager.shared.clearPendingOrder(productId: productId)
                    }
                }
                
                // 验证收据（传递订单号）
                verifyReceipt(receiptData, orderSn: orderSn) { [weak self] success, response, error in
                    guard let self = self else { return }
                    
                    if success {
                        // 通知代理购买成功
                        self.notifyDelegatesPurchaseSuccess(transaction, productId: transaction.payment.productIdentifier)
                    } else {
                        // 验证失败，但仍通知代理（由业务层决定如何处理）
                        let verifyError = error ?? NSError(domain: "ApplePayManager", code: -1007, userInfo: [NSLocalizedDescriptionKey: "收据验证失败"])
                        self.notifyDelegatesPurchaseFail(verifyError)
                    }
                    
                    // 验证完成后，移除处理标记（无论成功或失败）
                    if !transactionId.isEmpty {
                        self.processingTransactionIds.remove(transactionId)
                    }
                    
                    // 验证完成后，清理临时映射（延迟清理，确保所有交易都能获取到订单号）
                    // 注意：如果多笔交易有相同的 productId，只有在所有交易都处理完后才清理
                    // 这里使用延迟清理，给其他交易留出时间从临时映射获取订单号
                    if !productId.isEmpty {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            self.productIdToOrderIdMap.removeValue(forKey: productId)
                            KittenXLog("ApplePayManager: 延迟清理临时映射，productId: \(productId)")
                        }
                    }
                }
                
                // 注意：不要在这里finishTransaction，应该在业务层验证成功后调用
                break
                
            case .failed:
                KittenXError("Transaction failed: \(transactionId), error: \(transaction.error?.localizedDescription ?? "")")
                
                let error = transaction.error ?? NSError(domain: "ApplePayManager", code: -1008, userInfo: [NSLocalizedDescriptionKey: "购买失败"])
                notifyDelegatesPurchaseFail(error)
                
                // 失败时完成交易
                finishTransaction(transaction)
                break
                
            case .restored:
                KittenXLog("Transaction restored: \(transactionId)")
                
                notifyDelegatesPurchaseSuccess(transaction, productId: transaction.payment.productIdentifier)
                
                finishTransaction(transaction)
                break
                
            case .deferred:
                KittenXLog("Transaction deferred: \(transactionId)")
                break
                
            case .purchasing:
                KittenXLog("Transaction purchasing: \(transactionId)")
                break
                
            @unknown default:
                break
            }
        }
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, restoreCompletedTransactionsFailedWithError error: Error) {
        KittenXError("Restore purchases failed: \(error.localizedDescription)")
        notifyDelegatesRestoreFail(error)
    }
    
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
        KittenXLog("Restore purchases completed")
        notifyDelegatesRestoreSuccess(Array(queue.transactions))
    }
}

