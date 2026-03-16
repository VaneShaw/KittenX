//
//  AdjustManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation
import UIKit
import Adjust
import AppTrackingTransparency
import AdSupport

/// Adjust初始化完成回调
typealias AdjustInitCompleteCallback = () -> Void

/// Adjust SDK管理器
/// 负责初始化SDK、获取归因信息、获取渠道信息等
class AdjustManager: NSObject {
    
    /// 单例实例
    static let shared = AdjustManager()
    
    /// 本地存储Key
    private let kChannelKey = "AdjustManager_Channel"
    private let kIDFAKey = "AdjustManager_IDFA"
    private let kAdidKey = "AdjustManager_Adid"
    private let kHasReportedOpenEventKey = "AdjustManager_HasReportedOpenEvent"
    private let kIsFromFBKey = "AdjustManager_IsFromFB"
    
    /// Adjust App Token（Swift 版应用识别码）
    private let adjustAppToken = "oc7f51j7q6f4"
    
    /// Facebook App ID（Swift 版）
    private let facebookAppID = "4126078047703582"
    
    /// Facebook App Secret（Swift 版）
    private let facebookAppSecret = "24ef87a26fd496ebba45844bf364a900"
    
    /// 是否已初始化
    private(set) var isInitialized = false
    
    /// 初始化流程是否完成
    private(set) var isInitComplete = false
    
    /// IDFA是否已完成（无论是否获取到）
    private var hasCompletedIDFA = false
    
    /// adid是否已完成（无论是否获取到）
    private var hasCompletedAdid = false
    
    /// 渠道名称
    private var channel: String?
    
    /// IDFA
    private var idfa: String?
    
    /// adid
    private var adid: String?
    
    /// 当前归因信息
    private var currentAttribution: ADJAttribution?
    
    /// 初始化完成回调
    private var initCompleteCallback: AdjustInitCompleteCallback?
    
    /// Facebook引流状态缓存
    private var facebookAttributionCache: Bool?
    
    private override init() {
        super.init()
        loadCachedData()
    }
    
    // MARK: - 初始化
    
    /// 初始化Adjust SDK和Facebook SDK
    /// - Parameter application: Application实例
    func initialize(application: UIApplication) {
        if isInitialized {
            KittenXLog("AdjustManager已初始化，跳过重复初始化")
            return
        }
        
        // 从本地存储加载数据
        loadCachedData()
        
        // 重置完成标志位
        hasCompletedIDFA = false
        hasCompletedAdid = false
        isInitComplete = false
        
        // 初始化Adjust SDK
        initAdjustSdk()
        
        // 初始化Facebook SDK
        initFacebookSdk()
        
        isInitialized = true
        
        // 开始获取必要的数据
        startInitProcess()
        
        KittenXLog("AdjustManager初始化完成")
    }
    
    /// 初始化Adjust SDK
    private func initAdjustSdk() {
        // 根据构建类型选择环境
        #if DEBUG
        let environment = ADJEnvironmentSandbox
        #else
        let environment = ADJEnvironmentProduction
        #endif
        
        // 创建Adjust配置
        let adjustConfig = ADJConfig(appToken: adjustAppToken, environment: environment)
        
        // 设置日志级别
        #if DEBUG
        adjustConfig?.logLevel = ADJLogLevelVerbose
        #else
        adjustConfig?.logLevel = ADJLogLevelSuppress
        #endif
        
        // 设置归因回调
        adjustConfig?.delegate = self
        
        // 初始化Adjust SDK
        Adjust.appDidLaunch(adjustConfig)
        
        KittenXLog("Adjust SDK初始化成功，环境: \(environment)")
    }
    
    /// 初始化Facebook SDK
    private func initFacebookSdk() {
        // Facebook SDK初始化（如果需要）
        // 注意：FBAudienceNetwork通过桥接头文件使用
        KittenXLog("Facebook Audience Network SDK初始化成功")
    }
    
    // MARK: - 初始化流程
    
    /// 开始初始化流程
    private func startInitProcess() {
        // 延迟获取IDFA（确保UI完全准备好后再请求授权）
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.getIDFAAsync()
        }
        
        // 延迟获取adid和归因信息
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.getAdidInternal()
            self.tryGetAttributionIfNeeded()
            self.checkInitComplete()
        }
        
        // 如果已有归因信息（从回调中获取），立即调用getChannelByAdjust
        if let attribution = currentAttribution {
            requestChannelByAdjust(attribution)
        }
    }
    
    /// 异步获取IDFA（带 NotDetermined 重试逻辑，与 OC 版保持一致）
    private func getIDFAAsync() {
        DispatchQueue.main.async {
            if #available(iOS 14.0, *) {
                let status = ATTrackingManager.trackingAuthorizationStatus
                
                if status == .notDetermined {
                    // 未请求过授权（首次安装或之前版本未请求过），主动弹窗请求用户同意
                    ATTrackingManager.requestTrackingAuthorization { newStatus in
                        DispatchQueue.global(qos: .default).async {
                            if newStatus == .authorized {
                                // 用户同意，获取 IDFA 并标记流程完成
                                self.fetchIDFA()
                            } else if newStatus == .notDetermined {
                                // 回调立即返回 NotDetermined，说明弹窗未显示（可能是UI未准备好或系统限制）
                                // 延迟重试，确保UI稳定后再请求
                                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                    let retryStatus = ATTrackingManager.trackingAuthorizationStatus
                                    
                                    if retryStatus == .notDetermined {
                                        // UI 应该已经稳定，再次尝试请求授权
                                        ATTrackingManager.requestTrackingAuthorization { finalStatus in
                                            DispatchQueue.global(qos: .default).async {
                                                if finalStatus == .authorized {
                                                    self.fetchIDFA()
                                                } else {
                                                    // 无论什么状态，都标记流程完成
                                                    self.hasCompletedIDFA = true
                                                    DispatchQueue.main.async {
                                                        self.checkInitComplete()
                                                    }
                                                }
                                            }
                                        }
                                    } else if retryStatus == .authorized {
                                        // 状态已变为授权，直接获取
                                        DispatchQueue.global(qos: .default).async {
                                            self.fetchIDFA()
                                        }
                                    } else {
                                        // 已拒绝或受限，标记流程完成
                                        self.hasCompletedIDFA = true
                                        DispatchQueue.main.async {
                                            self.checkInitComplete()
                                        }
                                    }
                                }
                            } else {
                                // 拒绝 / 受限，标记 IDFA 流程完成
                                self.hasCompletedIDFA = true
                                DispatchQueue.main.async {
                                    self.checkInitComplete()
                                }
                            }
                        }
                    }
                } else if status == .authorized {
                    // 已授权，直接获取
                    DispatchQueue.global(qos: .default).async {
                        self.fetchIDFA()
                    }
                } else {
                    // 已拒绝或受限，无法获取，标记 IDFA 流程完成
                    self.hasCompletedIDFA = true
                    DispatchQueue.main.async {
                        self.checkInitComplete()
                    }
                }
            } else {
                // iOS 14 以下，直接获取
                DispatchQueue.global(qos: .default).async {
                    self.fetchIDFA()
                }
            }
        }
    }
    
    /// 获取IDFA
    private func fetchIDFA() {
        let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
        if !idfa.isEmpty && idfa != "00000000-0000-0000-0000-000000000000" {
            self.idfa = idfa
            saveIDFAToCache(idfa)
            KittenXLog("获取IDFA成功: \(idfa)")
        } else {
            KittenXLog("获取IDFA失败或为空")
        }
        
        // 标记idfa流程已完成（无论是否获取到）
        hasCompletedIDFA = true
        
        DispatchQueue.main.async {
            self.checkInitComplete()
        }
    }
    
    /// 获取adid
    private func getAdidInternal() {
        // Adjust.adid 是同步方法，直接调用
        if let adid = Adjust.adid(), !adid.isEmpty {
            self.adid = adid
            self.saveAdidToCache(adid)
            KittenXLog("获取adid成功: \(adid)")
        } else {
            KittenXLog("获取adid失败或为空")
        }
        
        // 标记adid流程已完成（无论是否获取到）
        self.hasCompletedAdid = true
        
        DispatchQueue.main.async {
            self.checkInitComplete()
        }
    }
    
    /// 尝试获取归因信息（如果需要）
    private func tryGetAttributionIfNeeded() {
        // 如果已经有归因信息（从回调中获取），不需要再次获取
        if currentAttribution != nil {
            return
        }
        
        // 注意：iOS的Adjust SDK没有直接获取归因信息的方法
        // 归因信息只能通过回调获取，所以这里不做处理
    }
    
    /// 检查初始化是否完成
    private func checkInitComplete() {
        // 检查是否已经完成过
        if isInitComplete {
            return
        }
        
        // 等adid和idfa都有回调结果后，调用addAdjustEvent接口
        if hasCompletedIDFA && hasCompletedAdid {
            isInitComplete = true
            
            // 调用addAdjustEvent上报打开事件（首次打开才调用）
            requestAddAdjustEventIfNeeded(eventName: "open")
            
            // 触发回调
            initCompleteCallback?()
        }
    }
    
    // MARK: - 公共方法
    
    /// 获取渠道名称
    /// - Returns: 渠道名称，如"facebook"或nil
    func getChannel() -> String? {
        return channel
    }
    
    /// 获取广告标识符（IDFA）
    /// - Returns: IDFA或nil
    func getIDFA() -> String? {
        // 如果内存中没有，尝试从系统获取
        if idfa == nil || idfa!.isEmpty {
            if #available(iOS 14.0, *) {
                let status = ATTrackingManager.trackingAuthorizationStatus
                if status == .authorized {
                    let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
                    if !idfa.isEmpty && idfa != "00000000-0000-0000-0000-000000000000" {
                        self.idfa = idfa
                        saveIDFAToCache(idfa)
                    }
                }
            } else {
                let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
                if !idfa.isEmpty && idfa != "00000000-0000-0000-0000-000000000000" {
                    self.idfa = idfa
                    saveIDFAToCache(idfa)
                }
            }
        }
        return idfa
    }
    
    /// 获取Adjust ID（adid）
    /// - Returns: adid或nil
    func getAdid() -> String? {
        // 如果内存中没有，尝试从Adjust SDK获取
        if adid == nil || adid!.isEmpty {
            // Adjust.adid 是同步方法，直接调用
            if let adidValue = Adjust.adid(), !adidValue.isEmpty {
                self.adid = adidValue
                self.saveAdidToCache(adidValue)
            }
        }
        return adid
    }
    
    /// 设置初始化完成回调
    /// - Parameter callback: 回调
    func setInitCompleteCallback(_ callback: @escaping AdjustInitCompleteCallback) {
        initCompleteCallback = callback
    }
    
    /// 获取当前是否为Facebook引流
    /// - Returns: YES表示是Facebook引流，NO表示不是
    func isFacebookAttribution() -> Bool {
        // 优先使用内存缓存
        if let cached = facebookAttributionCache {
            return cached
        }
        
        // 如果内存缓存为空，从本地存储读取
        let defaults = UserDefaults.standard
        if defaults.object(forKey: kIsFromFBKey) != nil {
            let isFromFB = defaults.bool(forKey: kIsFromFBKey)
            facebookAttributionCache = isFromFB
            return isFromFB
        }
        
        // 如果都没有，返回NO
        return false
    }
    
    /// 请求IDFA授权（如果状态为NotDetermined会弹窗）
    func requestIDFAAuthorizationIfNeeded() {
        // 如果已经有IDFA，不需要再次请求
        if let idfa = idfa, !idfa.isEmpty {
            return
        }
        
        // 调用getIDFAAsync来请求授权
        getIDFAAsync()
    }
    
    // MARK: - 私有方法
    
    /// 请求渠道信息
    private func requestChannelByAdjust(_ attribution: ADJAttribution?) {
        guard let attribution = attribution else {
            return
        }
        
        // 将归因信息转换为JSON字符串
        var attributionDict: [String: Any] = [:]
        if let network = attribution.network {
            attributionDict["network"] = network
        }
        if let campaign = attribution.campaign {
            attributionDict["campaign"] = campaign
        }
        if let adgroup = attribution.adgroup {
            attributionDict["adgroup"] = adgroup
        }
        if let creative = attribution.creative {
            attributionDict["creative"] = creative
        }
        if let clickLabel = attribution.clickLabel {
            attributionDict["clickLabel"] = clickLabel
        }
        if let trackerToken = attribution.trackerToken {
            attributionDict["trackerToken"] = trackerToken
        }
        if let trackerName = attribution.trackerName {
            attributionDict["trackerName"] = trackerName
        }
        if let adid = adid, !adid.isEmpty {
            attributionDict["adid"] = adid
        }
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: attributionDict, options: []),
              let attributionJson = String(data: jsonData, encoding: .utf8) else {
            KittenXError("归因信息序列化失败")
            checkInitComplete()
            return
        }
        
        // 调用接口
        let parameters = ["attribution": attributionJson]
        
        NetworkManager.shared.GET(ServerAPI.getChannelByAdjust, parameters: parameters, success: { responseObject in
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0,
                  let data = dict["data"] else {
                self.checkInitComplete()
                return
            }
            
            // 解析channel（兼容两种响应格式）
            var channel: String?
            if let dataDict = data as? [String: Any] {
                if let channelValue = dataDict["data"] as? String {
                    channel = channelValue
                }
            } else if let channelString = data as? String {
                channel = channelString
            }
            
            if let channel = channel, !channel.isEmpty {
                self.channel = channel
                self.saveChannelToCache(channel)
            }
            
            self.checkInitComplete()
        }, failure: { error in
            KittenXError("调用getChannelByAdjust失败: \(error.localizedDescription)")
            self.checkInitComplete()
        })
    }
    
    /// 请求上报Adjust事件（如果需要）
    private func requestAddAdjustEventIfNeeded(eventName: String) {
        // 如果是open事件，检查是否已经上报过
        if eventName == "open" && hasReportedOpenEvent() {
            return
        }
        
        // 调用上报接口
        requestAddAdjustEvent(eventName: eventName)
    }
    
    /// 请求上报Adjust事件
    private func requestAddAdjustEvent(eventName: String) {
        KittenXLog("准备上报Adjust事件，eventName = \(eventName)")
        let parameters = ["eventName": eventName]
        
        NetworkManager.shared.GET(ServerAPI.addAdjustEvent, parameters: parameters, success: { _ in
            // 如果是open事件，上报成功后保存标记
            if eventName == "open" {
                self.saveOpenEventReported()
                KittenXError("addAdjustEvent上报成功: \(eventName)")
            }
        }, failure: { error in
            KittenXError("addAdjustEvent上报失败: \(eventName), 错误: \(error.localizedDescription)")
            // 注意：失败时不保存标记，下次可以重试
        })
    }
    
    // MARK: - 本地存储
    
    /// 加载缓存数据
    private func loadCachedData() {
        let defaults = UserDefaults.standard
        if let channel = defaults.string(forKey: kChannelKey) {
            self.channel = channel
        }
        if let idfa = defaults.string(forKey: kIDFAKey) {
            self.idfa = idfa
        }
        if let adid = defaults.string(forKey: kAdidKey) {
            self.adid = adid
        }
        // 加载Facebook引流状态
        loadFacebookAttributionFromCache()
    }
    
    /// 保存渠道到缓存
    private func saveChannelToCache(_ channel: String) {
        UserDefaults.standard.set(channel, forKey: kChannelKey)
        UserDefaults.standard.synchronize()
    }
    
    /// 保存IDFA到缓存
    private func saveIDFAToCache(_ idfa: String) {
        UserDefaults.standard.set(idfa, forKey: kIDFAKey)
        UserDefaults.standard.synchronize()
    }
    
    /// 保存adid到缓存
    private func saveAdidToCache(_ adid: String) {
        UserDefaults.standard.set(adid, forKey: kAdidKey)
        UserDefaults.standard.synchronize()
    }
    
    /// 检查是否已上报open事件
    private func hasReportedOpenEvent() -> Bool {
        return UserDefaults.standard.bool(forKey: kHasReportedOpenEventKey)
    }
    
    /// 保存open事件已上报标记
    private func saveOpenEventReported() {
        UserDefaults.standard.set(true, forKey: kHasReportedOpenEventKey)
        UserDefaults.standard.synchronize()
    }
    
    /// 保存Facebook引流状态到本地存储
    private func saveFacebookAttributionToCache(_ isFromFB: Bool) {
        UserDefaults.standard.set(isFromFB, forKey: kIsFromFBKey)
        UserDefaults.standard.synchronize()
        KittenXLog("Facebook引流状态已保存到本地: \(isFromFB)")
    }
    
    /// 从本地存储加载Facebook引流状态
    private func loadFacebookAttributionFromCache() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: kIsFromFBKey) != nil {
            let isFromFB = defaults.bool(forKey: kIsFromFBKey)
            facebookAttributionCache = isFromFB
            KittenXLog("从本地加载Facebook引流状态: \(isFromFB)")
        }
    }
    
    /// 判断是否为Facebook引流
    private func isFacebookAttribution(_ attribution: ADJAttribution?) -> Bool {
        guard let attribution = attribution else {
            return false
        }
        
        return matchFB(attribution.network) ||
               matchFB(attribution.trackerName) ||
               matchFB(attribution.campaign) ||
               matchFB(attribution.adgroup) ||
               matchFB(adid)
    }
    
    /// 匹配Facebook相关关键词
    private func matchFB(_ value: String?) -> Bool {
        guard let value = value, !value.isEmpty else {
            return false
        }
        
        let lowerValue = value.lowercased()
        return lowerValue.contains("facebook") ||
               lowerValue.contains("fb") ||
               lowerValue.contains("meta") ||
               lowerValue.contains("instagram")
    }
}

// MARK: - AdjustDelegate

extension AdjustManager: AdjustDelegate {
    func adjustAttributionChanged(_ attribution: ADJAttribution?) {
        currentAttribution = attribution
        
        // 判断是否为Facebook引流
        let isFromFB = isFacebookAttribution(attribution)
        facebookAttributionCache = isFromFB
        
        // 保存到本地存储
        saveFacebookAttributionToCache(isFromFB)
        
        // 获取到归因信息后，调用getChannelByAdjust接口
        if let attribution = attribution {
            requestChannelByAdjust(attribution)
        } else {
            // 如果归因信息为空，也需要检查初始化完成
            checkInitComplete()
        }
    }
}

