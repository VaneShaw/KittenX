//
//  AdMobManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

//import Foundation
//import UIKit
//import GoogleMobileAds
//import SVProgressHUD
//
///// 广告位枚举
//enum AdMobPlacement: Int {
//    case splash = 0    // 开屏广告
//    case signIn = 1    // 签到广告
//    case recharge = 2   // 充值广告
//}
//
///// 广告类型枚举
//enum AdMobType: Int {
//    case splash = 0         // 开屏广告
//    case rewarded = 1        // 激励广告
//}
//
///// AdMob配置模型（简化版）
//struct AdMobConfigModel {
//    let adPlacement: AdMobPlacement
//    let adType: AdMobType
//    let adUnitId: String
//    let rewardCoins: Int
//    let rewardMaxCount: Int
//    
//    init?(dict: [String: Any]) {
//        guard let placementRaw = dict["adPlacement"] as? Int,
//              let placement = AdMobPlacement(rawValue: placementRaw),
//              let typeRaw = dict["adType"] as? Int,
//              let type = AdMobType(rawValue: typeRaw),
//              let adUnitId = dict["adUnitId"] as? String,
//              !adUnitId.isEmpty else {
//            return nil
//        }
//        
//        self.adPlacement = placement
//        self.adType = type
//        self.adUnitId = adUnitId
//        self.rewardCoins = dict["rewardCoins"] as? Int ?? 0
//        self.rewardMaxCount = dict["rewardMaxCount"] as? Int ?? 0
//    }
//    
//    func isValid() -> Bool {
//        return !adUnitId.isEmpty
//    }
//}
//
///// AdMob广告管理器
//class AdMobManager: NSObject {
//    
//    /// 单例实例
//    static let shared = AdMobManager()
//    
//    /// 是否已初始化
//    private(set) var isInitialized = false
//    
//    /// 当前广告配置列表
//    private(set) var currentConfigs: [AdMobConfigModel] = []
//    
//    /// 开屏广告
//    private var appOpenAd: AppOpenAd?
//    private var appOpenAdLoadTime: Date?
//    private var isLoadingAppOpenAd = false
//    private var isShowingAppOpenAd = false
//    
//    /// 激励广告
//    private var rewardedAd: RewardedAd?
//    private var currentRewardedPlacement: AdMobPlacement = .signIn
//    private var isLoadingRewardedAd = false
//    
//    /// 剩余次数缓存
//    private var leftRewardCountCache: [Int: Int] = [:]
//    
//    /// 回调
//    private var rewardSuccessBlock: ((Int) -> Void)?
//    private var rewardFailureBlock: ((Error) -> Void)?
//    private var splashSuccessBlock: (() -> Void)?
//    private var splashFailureBlock: ((Error) -> Void)?
//    
//    /// 配置加载状态
//    private var isLoadingAdConfig = false
//    private var hasLoadedConfig = false
//    private var pendingConfigSuccessBlocks: [([AdMobConfigModel]) -> Void] = []
//    private var pendingConfigFailureBlocks: [(Error) -> Void] = []
//    
//    private override init() {
//        super.init()
//        currentConfigs = []
//        leftRewardCountCache = [:]
//        isLoadingAppOpenAd = false
//        isLoadingRewardedAd = false
//        isShowingAppOpenAd = false
//        isLoadingAdConfig = false
//        pendingConfigSuccessBlocks = []
//        pendingConfigFailureBlocks = []
//        hasLoadedConfig = false
//    }
//    
//    // MARK: - 初始化
//    
//    /// 初始化AdMob SDK
//    /// - Parameter appId: AdMob应用ID
//    func initialize(appId: String) {
//        if isInitialized {
//            KittenXLog("AdMob SDK已经初始化")
//            return
//        }
//        
//        guard !appId.isEmpty else {
//            KittenXError("AdMob App ID为空，无法初始化")
//            return
//        }
//        
//        KittenXLog("初始化AdMob SDK，App ID: \(appId)")
//        
//        // 初始化Google Mobile Ads SDK
//        MobileAds.shared.start { [weak self] (status: InitializationStatus) in
//            self?.isInitialized = true
//            KittenXLog("AdMob SDK初始化完成")
//        }
//    }
//    
//    // MARK: - 配置管理
//    
//    /// 加载广告配置
//    func loadAdConfig(success: @escaping ([AdMobConfigModel]) -> Void, failure: @escaping (Error) -> Void) {
//        // 检查用户登录状态
//        guard UserManager.shared.isUserLoggedIn() else {
//            KittenXLog("用户未登录，跳过广告配置加载")
//            let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "用户未登录"])
//            failure(error)
//            return
//        }
//        
//        // 如果已经加载过配置，直接返回缓存的配置
//        if hasLoadedConfig && !currentConfigs.isEmpty {
//            KittenXLog("使用已加载的AdMob配置，共\(currentConfigs.count)个配置")
//            success(currentConfigs)
//            return
//        }
//        
//        // 如果正在加载配置，将回调加入等待队列
//        if isLoadingAdConfig {
//            KittenXLog("AdMob配置正在加载中，将回调加入等待队列")
//            pendingConfigSuccessBlocks.append(success)
//            pendingConfigFailureBlocks.append(failure)
//            return
//        }
//        
//        // 开始加载配置
//        isLoadingAdConfig = true
//        pendingConfigSuccessBlocks.append(success)
//        pendingConfigFailureBlocks.append(failure)
//        
//        let url = "\(APIBaseURL.baseURL())/user/admob/getConfig"
//        
//        KittenXLog("请求AdMob配置: \(url)")
//        
//        NetworkManager.shared.GET(url, parameters: nil, success: { [weak self] responseObject in
//            guard let self = self else { return }
//            
//            self.isLoadingAdConfig = false
//            
//            if let dict = responseObject as? [String: Any] {
//                let code = (dict["code"] as? Int) ?? -1
//                
//                if code == 0 {
//                    if let dataArray = dict["data"] as? [[String: Any]] {
//                        var configs: [AdMobConfigModel] = []
//                        for dictItem in dataArray {
//                            if let config = AdMobConfigModel(dict: dictItem), config.isValid() {
//                                configs.append(config)
//                            }
//                        }
//                        self.currentConfigs = configs
//                        self.hasLoadedConfig = true
//                        KittenXLog("AdMob配置加载成功，共\(configs.count)个配置")
//                        
//                        // 配置加载成功后，预加载开屏广告和激励广告
//                        self.preloadAppOpenAdIfNeeded()
//                        self.preloadRewardedAdsIfNeeded()
//                        
//                        // 执行所有等待的成功回调
//                        let successBlocks = self.pendingConfigSuccessBlocks
//                        self.pendingConfigSuccessBlocks.removeAll()
//                        self.pendingConfigFailureBlocks.removeAll()
//                        
//                        for successBlock in successBlocks {
//                            successBlock(self.currentConfigs)
//                        }
//                    } else {
//                        self.currentConfigs = []
//                        self.hasLoadedConfig = true
//                        KittenXLog("AdMob配置数据格式错误，返回空配置")
//                        
//                        // 执行所有等待的成功回调（即使数据格式错误，也返回空配置）
//                        let successBlocks = self.pendingConfigSuccessBlocks
//                        self.pendingConfigSuccessBlocks.removeAll()
//                        self.pendingConfigFailureBlocks.removeAll()
//                        
//                        for successBlock in successBlocks {
//                            successBlock([])
//                        }
//                    }
//                } else {
//                    let message = (dict["message"] as? String) ?? "获取广告配置失败"
//                    let error = NSError(domain: "AdMobError", code: code, userInfo: [NSLocalizedDescriptionKey: message])
//                    KittenXError("获取AdMob配置失败: \(message)")
//                    
//                    // 执行所有等待的失败回调
//                    let failureBlocks = self.pendingConfigFailureBlocks
//                    self.pendingConfigSuccessBlocks.removeAll()
//                    self.pendingConfigFailureBlocks.removeAll()
//                    
//                    for failureBlock in failureBlocks {
//                        failureBlock(error)
//                    }
//                }
//            } else {
//                let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "响应格式错误"])
//                KittenXError("AdMob配置响应格式错误")
//                
//                // 执行所有等待的失败回调
//                let failureBlocks = self.pendingConfigFailureBlocks
//                self.pendingConfigSuccessBlocks.removeAll()
//                self.pendingConfigFailureBlocks.removeAll()
//                
//                for failureBlock in failureBlocks {
//                    failureBlock(error)
//                }
//            }
//        }, failure: { [weak self] error in
//            guard let self = self else { return }
//            
//            self.isLoadingAdConfig = false
//            KittenXError("获取AdMob配置失败: \(error.localizedDescription)")
//            
//            // 执行所有等待的失败回调
//            let failureBlocks = self.pendingConfigFailureBlocks
//            self.pendingConfigSuccessBlocks.removeAll()
//            self.pendingConfigFailureBlocks.removeAll()
//            
//            for failureBlock in failureBlocks {
//                failureBlock(error)
//            }
//        })
//    }
//    
//    /// 强制重新加载广告配置（忽略缓存）
//    /// 用于网络恢复后重新获取配置
//    func reloadAdConfig(success: @escaping ([AdMobConfigModel]) -> Void, failure: @escaping (Error) -> Void) {
//        KittenXLog("强制重新加载广告配置（忽略缓存）")
//        
//        // 清除所有状态，确保强制重新加载
//        hasLoadedConfig = false
//        isLoadingAdConfig = false
//        
//        // 清空等待队列（避免旧的回调干扰）
//        pendingConfigSuccessBlocks.removeAll()
//        pendingConfigFailureBlocks.removeAll()
//        
//        // 调用正常的加载方法（因为hasLoadedConfig和isLoadingAdConfig已清除，会立即重新请求）
//        loadAdConfig(success: success, failure: failure)
//    }
//    
//    /// 获取指定广告位的配置
//    func getConfig(placement: AdMobPlacement, adType: AdMobType) -> AdMobConfigModel? {
//        return currentConfigs.first { $0.adPlacement == placement && $0.adType == adType }
//    }
//    
//    // MARK: - 开屏广告
//    
//    /// 预加载开屏广告（如果需要）
//    private func preloadAppOpenAdIfNeeded() {
//        guard let config = getConfig(placement: .splash, adType: .splash),
//              !config.adUnitId.isEmpty else {
//            return
//        }
//        
//        // 如果已经有有效的广告，不需要重新加载
//        if isAppOpenAdAvailable() {
//            return
//        }
//        
//        // 如果正在加载，不需要重复加载
//        if isLoadingAppOpenAd {
//            return
//        }
//        
//        // 预加载开屏广告
//        loadAppOpenAd(adUnitId: config.adUnitId)
//    }
//    
//    /// 检查开屏广告是否可用
//    private func isAppOpenAdAvailable() -> Bool {
//        guard let ad = appOpenAd else {
//            return false
//        }
//        
//        // 检查广告是否过期（4小时）
//        if let loadTime = appOpenAdLoadTime {
//            let timeInterval = Date().timeIntervalSince(loadTime)
//            if timeInterval > 4 * 3600 {
//                KittenXLog("开屏广告已过期，需要重新加载")
//                appOpenAd = nil
//                appOpenAdLoadTime = nil
//                return false
//            }
//        }
//        
//        return true
//    }
//    
//    /// 加载开屏广告
//    private func loadAppOpenAd(adUnitId: String) {
//        // 如果正在加载，不重复加载
//        if isLoadingAppOpenAd {
//            KittenXLog("开屏广告正在加载中，跳过重复加载")
//            return
//        }
//        
//        isLoadingAppOpenAd = true
//        let request = Request()
//        AppOpenAd.load(with: adUnitId, request: request) { [weak self] ad, error in
//            guard let self = self else { return }
//            
//            self.isLoadingAppOpenAd = false
//            
//            if let error = error {
//                KittenXError("加载开屏广告失败: \(error.localizedDescription)")
//                if let failureBlock = self.splashFailureBlock {
//                    failureBlock(error)
//                }
//                self.splashSuccessBlock = nil
//                self.splashFailureBlock = nil
//                return
//            }
//            
//            self.appOpenAd = ad
//            self.appOpenAd?.fullScreenContentDelegate = self
//            self.appOpenAdLoadTime = Date()
//            
//            KittenXLog("开屏广告加载成功")
//            
//            // 如果有等待展示的回调，立即展示；否则只是预加载
//            if self.splashSuccessBlock != nil || self.splashFailureBlock != nil {
//                self.presentAppOpenAd()
//            }
//        }
//    }
//    
//    /// 展示开屏广告
//    func showSplashAd(success: @escaping () -> Void, failure: @escaping (Error) -> Void) {
//        guard let config = getConfig(placement: .splash, adType: .splash),
//              !config.adUnitId.isEmpty else {
//            KittenXLog("没有开屏广告配置，跳过展示")
//            let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "没有开屏广告配置"])
//            failure(error)
//            return
//        }
//        
//        // 如果正在展示，不重复展示
//        if isShowingAppOpenAd {
//            KittenXLog("开屏广告正在展示中，跳过重复展示")
//            let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "广告正在展示中"])
//            failure(error)
//            return
//        }
//        
//        splashSuccessBlock = success
//        splashFailureBlock = failure
//        
//        // 检查是否有有效的广告可用
//        if isAppOpenAdAvailable() {
//            presentAppOpenAd()
//            return
//        }
//        
//        // 如果没有可用广告，尝试加载
//        loadAppOpenAd(adUnitId: config.adUnitId)
//    }
//    
//    /// 展示开屏广告
//    private func presentAppOpenAd() {
//        guard isAppOpenAdAvailable(), let ad = appOpenAd else {
//            KittenXError("开屏广告不可用")
//            if let failureBlock = splashFailureBlock {
//                let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "开屏广告不可用"])
//                failureBlock(error)
//            }
//            splashSuccessBlock = nil
//            splashFailureBlock = nil
//            return
//        }
//        
//        guard let rootViewController = getRootViewController() else {
//            KittenXError("无法获取根视图控制器")
//            if let failureBlock = splashFailureBlock {
//                let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法获取根视图控制器"])
//                failureBlock(error)
//            }
//            splashSuccessBlock = nil
//            splashFailureBlock = nil
//            return
//        }
//        
//        // 在显示开屏广告前，先隐藏所有签到成功弹窗（但不销毁），确保开屏广告显示在最上层
//        SignSuccessDialog.hideAll()
//        
//        isShowingAppOpenAd = true
//        ad.present(from: rootViewController)
//    }
//    
//    // MARK: - 激励广告
//    
//    /// 预加载激励广告（如果需要）
//    private func preloadRewardedAdsIfNeeded() {
//        let placements: [AdMobPlacement] = [.signIn, .recharge]
//        for placement in placements {
//            preloadRewardedAd(placement: placement)
//        }
//    }
//    
//    /// 预加载指定广告位的激励广告
//    private func preloadRewardedAd(placement: AdMobPlacement) {
//        guard let config = getConfig(placement: placement, adType: .rewarded),
//              !config.adUnitId.isEmpty else {
//            return
//        }
//        
//        // 如果已经有广告且是当前广告位，不需要重新加载
//        if rewardedAd != nil && currentRewardedPlacement == placement {
//            return
//        }
//        
//        // 如果正在加载，不需要重复加载
//        if isLoadingRewardedAd {
//            return
//        }
//        
//        // 预加载激励广告（不设置回调，只是预加载）
//        loadRewardedAd(adUnitId: config.adUnitId, placement: placement)
//    }
//    
//    /// 加载激励广告
//    private func loadRewardedAd(adUnitId: String, placement: AdMobPlacement) {
//        // 如果正在加载，不重复加载
//        if isLoadingRewardedAd {
//            KittenXLog("激励广告正在加载中，跳过重复加载")
//            return
//        }
//        
//        isLoadingRewardedAd = true
//        currentRewardedPlacement = placement
//        
//        let request = Request()
//        RewardedAd.load(with: adUnitId, request: request) { [weak self] ad, error in
//            guard let self = self else { return }
//            
//            self.isLoadingRewardedAd = false
//            
//            if let error = error {
//                KittenXError("加载激励广告失败: \(error.localizedDescription)")
//                if let failureBlock = self.rewardFailureBlock {
//                    failureBlock(error)
//                }
//                self.rewardSuccessBlock = nil
//                self.rewardFailureBlock = nil
//                return
//            }
//            
//            self.rewardedAd = ad
//            self.rewardedAd?.fullScreenContentDelegate = self
//            
//            KittenXLog("激励广告加载成功，广告位: \(placement.rawValue)")
//            
//            // 如果有等待展示的回调，立即展示；否则只是预加载
//            if self.rewardSuccessBlock != nil || self.rewardFailureBlock != nil {
//                self.presentRewardedAd()
//            }
//        }
//    }
//    
//    /// 展示激励广告
//    func showRewardedAd(placement: AdMobPlacement, success: @escaping (Int) -> Void, failure: @escaping (Error) -> Void) {
//        guard let config = getConfig(placement: placement, adType: .rewarded),
//              !config.adUnitId.isEmpty else {
//            KittenXLog("没有激励广告配置，广告位: \(placement.rawValue)")
//            let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "没有激励广告配置"])
//            failure(error)
//            return
//        }
//        
//        // 检查是否可以展示（充值广告位需要检查剩余次数）
//        if placement == .recharge && !canShowRewardedAd(placement: placement) {
//            KittenXLog("充值广告位次数已用完")
//            let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "今日观看次数已用完"])
//            failure(error)
//            return
//        }
//        
//        currentRewardedPlacement = placement
//        rewardSuccessBlock = success
//        rewardFailureBlock = failure
//        
//        // 如果已经有加载好的广告且是当前广告位，直接展示
//        if rewardedAd != nil && currentRewardedPlacement == placement {
//            presentRewardedAd()
//            return
//        }
//        
//        // 如果没有可用广告或广告位不匹配，加载新的广告
//        loadRewardedAd(adUnitId: config.adUnitId, placement: placement)
//    }
//    
//    /// 展示激励广告
//    private func presentRewardedAd() {
//        guard let ad = rewardedAd else {
//            KittenXError("激励广告未加载")
//            if let failureBlock = rewardFailureBlock {
//                let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "激励广告未加载"])
//                failureBlock(error)
//            }
//            rewardSuccessBlock = nil
//            rewardFailureBlock = nil
//            return
//        }
//        
//        guard let rootViewController = getRootViewController() else {
//            KittenXError("无法获取根视图控制器")
//            if let failureBlock = rewardFailureBlock {
//                let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法获取根视图控制器"])
//                failureBlock(error)
//            }
//            rewardSuccessBlock = nil
//            rewardFailureBlock = nil
//            return
//        }
//        
//        ad.present(from: rootViewController, userDidEarnRewardHandler: { [weak self] in
//            // 用户看完广告，发放奖励
//            self?.handleRewardEarned()
//        })
//    }
//    
//    /// 处理奖励发放
//    private func handleRewardEarned() {
//        guard let config = getConfig(placement: currentRewardedPlacement, adType: .rewarded) else {
//            KittenXError("无法获取广告配置，无法发放奖励")
//            return
//        }
//        
//        let rewardCoins = config.rewardCoins
//        
//        // 调用服务器接口发放奖励
//        let url = "\(APIBaseURL.baseURL())/user/admob/addReward"
//        let params = [
//            "adPlacement": currentRewardedPlacement.rawValue,
//            "adType": AdMobType.rewarded.rawValue
//        ] as [String: Any]
//        
//        NetworkManager.shared.POST(url, parameters: params, success: { [weak self] responseObject in
//            guard let self = self else { return }
//            
//            if let dict = responseObject as? [String: Any] {
//                let code = (dict["code"] as? Int) ?? -1
//                
//                if code == 0 {
//                    if let actualReward = dict["data"] as? Int {
//                        KittenXLog("奖励发放成功，奖励金币: \(actualReward)")
//                        
//                        // 更新剩余次数缓存（如果是充值广告位）
//                        if self.currentRewardedPlacement == .recharge {
//                            self.refreshLeftRewardCountForPlacement(self.currentRewardedPlacement)
//                        }
//                        
//                        if let successBlock = self.rewardSuccessBlock {
//                            successBlock(actualReward)
//                        }
//                    } else {
//                        KittenXError("奖励响应格式错误")
//                        if let successBlock = self.rewardSuccessBlock {
//                            successBlock(rewardCoins)
//                        }
//                    }
//                } else {
//                    let message = (dict["message"] as? String) ?? "发放奖励失败"
//                    KittenXError("发放奖励失败: \(message)")
//                    if let successBlock = self.rewardSuccessBlock {
//                        // 即使服务器失败，也返回配置的奖励数量
//                        successBlock(rewardCoins)
//                    }
//                }
//            } else {
//                KittenXError("奖励响应格式错误")
//                if let successBlock = self.rewardSuccessBlock {
//                    successBlock(rewardCoins)
//                }
//            }
//            
//            self.rewardSuccessBlock = nil
//            self.rewardFailureBlock = nil
//        }, failure: { [weak self] error in
//            guard let self = self else { return }
//            
//            KittenXError("发放奖励失败: \(error.localizedDescription)")
//            // 即使网络失败，也返回配置的奖励数量
//            if let successBlock = self.rewardSuccessBlock {
//                successBlock(rewardCoins)
//            }
//            self.rewardSuccessBlock = nil
//            self.rewardFailureBlock = nil
//        })
//    }
//    
//    /// 检查指定广告位是否可以展示
//    func canShowRewardedAd(placement: AdMobPlacement) -> Bool {
//        guard let config = getConfig(placement: placement, adType: .rewarded) else {
//            return false
//        }
//        
//        // 只有充值广告位需要检查次数
//        if placement == .recharge && config.rewardMaxCount > 0 {
//            if let cachedCount = leftRewardCountCache[placement.rawValue] {
//                return cachedCount > 0
//            }
//            // 如果没有缓存，返回YES，实际展示时会检查
//            return true
//        }
//        
//        return true
//    }
//    
//    /// 获取指定广告位的剩余奖励次数
//    /// - Parameters:
//    ///   - placement: 广告位
//    ///   - success: 成功回调，返回剩余次数
//    ///   - failure: 失败回调
//    func getLeftRewardCount(placement: AdMobPlacement, success: @escaping (Int) -> Void, failure: @escaping (Error) -> Void) {
//        let url = "\(APIBaseURL.baseURL())/user/admob/getLeftRewardCount"
//        let params = [
//            "adPlacement": placement.rawValue,
//            "adType": AdMobType.rewarded.rawValue
//        ] as [String: Any]
//        
//        NetworkManager.shared.GET(url, parameters: params, success: { [weak self] responseObject in
//            guard let self = self else { return }
//            
//            if let dict = responseObject as? [String: Any] {
//                let code = (dict["code"] as? Int) ?? -1
//                
//                if code == 0 {
//                    if let leftCount = dict["data"] as? Int {
//                        // 更新缓存
//                        self.leftRewardCountCache[placement.rawValue] = leftCount
//                        KittenXLog("获取剩余次数成功，广告位: \(placement.rawValue), 剩余次数: \(leftCount)")
//                        success(leftCount)
//                    } else {
//                        let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "响应格式错误"])
//                        KittenXError("剩余次数响应格式错误")
//                        failure(error)
//                    }
//                } else {
//                    let message = (dict["message"] as? String) ?? "获取剩余次数失败"
//                    let error = NSError(domain: "AdMobError", code: code, userInfo: [NSLocalizedDescriptionKey: message])
//                    KittenXError("获取剩余次数失败: \(message)")
//                    failure(error)
//                }
//            } else {
//                let error = NSError(domain: "AdMobError", code: -1, userInfo: [NSLocalizedDescriptionKey: "响应格式错误"])
//                KittenXError("剩余次数响应格式错误")
//                failure(error)
//            }
//        }, failure: { error in
//            KittenXError("获取剩余次数失败: \(error.localizedDescription)")
//            failure(error)
//        })
//    }
//    
//    /// 刷新指定广告位的剩余奖励次数
//    private func refreshLeftRewardCountForPlacement(_ placement: AdMobPlacement) {
//        getLeftRewardCount(placement: placement, success: { leftCount in
//            KittenXLog("刷新剩余次数成功，广告位: \(placement.rawValue), 剩余次数: \(leftCount)")
//        }, failure: { error in
//            KittenXError("刷新剩余次数失败: \(error.localizedDescription)")
//        })
//    }
//    
//    // MARK: - 工具方法
//    
//    /// 获取根视图控制器
//    private func getRootViewController() -> UIViewController? {
//        var window: UIWindow?
//        
//        if #available(iOS 13.0, *) {
//            for scene in UIApplication.shared.connectedScenes {
//                if let windowScene = scene as? UIWindowScene,
//                   windowScene.activationState == .foregroundActive {
//                    window = windowScene.windows.first
//                    break
//                }
//            }
//        } else {
//            window = UIApplication.shared.delegate?.window ?? nil
//        }
//        
//        if window == nil {
//            window = UIApplication.shared.keyWindow
//        }
//        
//        var rootViewController = window?.rootViewController
//        while let presented = rootViewController?.presentedViewController {
//            rootViewController = presented
//        }
//        
//        return rootViewController
//    }
//}
//
//// MARK: - FullScreenContentDelegate
//
//extension AdMobManager: FullScreenContentDelegate {
//    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
//        KittenXError("广告展示失败: \(error.localizedDescription)")
//        
//        if ad as? AppOpenAd != nil {
//            isShowingAppOpenAd = false
//            if let failureBlock = splashFailureBlock {
//                failureBlock(error)
//            }
//            splashSuccessBlock = nil
//            splashFailureBlock = nil
//            appOpenAd = nil
//            appOpenAdLoadTime = nil
//            // 展示失败后，重新显示之前隐藏的签到弹窗
//            SignSuccessDialog.showAllHidden()
//            // 展示失败后，重新预加载下一个广告
//            preloadAppOpenAdIfNeeded()
//        } else if ad as? RewardedAd != nil {
//            let failedPlacement = currentRewardedPlacement
//            if let failureBlock = rewardFailureBlock {
//                failureBlock(error)
//            }
//            rewardSuccessBlock = nil
//            rewardFailureBlock = nil
//            rewardedAd = nil
//            // 展示失败后，重新预加载
//            preloadRewardedAd(placement: failedPlacement)
//        }
//    }
//    
//    func adWillPresentFullScreenContent(_ ad: FullScreenPresentingAd) {
//        KittenXLog("广告即将展示")
//    }
//    
//    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
//        KittenXLog("广告已关闭")
//        
//        if ad as? AppOpenAd != nil {
//            isShowingAppOpenAd = false
//            if let successBlock = splashSuccessBlock {
//                successBlock()
//            }
//            splashSuccessBlock = nil
//            splashFailureBlock = nil
//            appOpenAd = nil
//            appOpenAdLoadTime = nil
//            // 广告关闭后，重新显示之前隐藏的签到弹窗
//            SignSuccessDialog.showAllHidden()
//            // 广告关闭后，预加载下一个广告
//            preloadAppOpenAdIfNeeded()
//        } else if ad as? RewardedAd != nil {
//            // 激励广告关闭时不调用success，奖励在handleRewardEarned中处理
//            let closedPlacement = currentRewardedPlacement
//            rewardedAd = nil
//            // 广告关闭后，预加载下一个广告
//            preloadRewardedAd(placement: closedPlacement)
//        }
//    }
//}
//
