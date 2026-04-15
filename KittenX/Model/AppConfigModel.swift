//
//  AppConfigModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 应用配置模型
/// 用于处理服务器返回的应用配置信息
struct AppConfigModel: Codable, BaseModelProtocol {
    // MARK: - 基本配置
    
    /// 应用版本
    var appVersion: String?
    
    /// 最低支持版本
    var minVersion: String?
    
    /// 最新版本
    var latestVersion: String?
    
    /// 是否强制更新
    var forceUpdate: Bool?
    
    /// 更新描述
    var updateDescription: String?
    
    /// 下载链接
    var downloadUrl: String?
    
    /// 应用名称
    var appName: String?
    
    /// 应用描述
    var appDescription: String?
    
    // MARK: - 客服信息
    
    /// 客服电话
    var customerServicePhone: String?
    
    /// 客服邮箱
    var customerServiceEmail: String?
    
    /// 官方网站
    var officialWebsite: String?
    
    // MARK: - 链接信息
    
    /// 隐私政策链接
    var privacyPolicyUrl: String?
    
    /// 用户协议链接
    var userAgreementUrl: String?
    
    /// 关于我们链接
    var aboutUsUrl: String?
    
    /// 帮助中心链接
    var helpCenterUrl: String?
    
    /// 反馈链接
    var feedbackUrl: String?
    
    // MARK: - 分享信息
    
    /// 分享链接
    var shareUrl: String?
    
    /// 分享标题
    var shareTitle: String?
    
    /// 分享描述
    var shareDescription: String?
    
    /// 分享图片
    var shareImage: String?
    
    // MARK: - 调试信息
    
    /// 是否开启调试模式
    var debugMode: Bool?
    
    /// 是否开启日志记录
    var logEnabled: Bool?
    
    /// 日志级别
    var logLevel: Int?
    
    /// 缓存时间（秒）
    var cacheTime: Int?
    
    /// 配置更新时间
    var updateTime: String?
    
    // MARK: - 登录相关
    
    /// IMEI快速登录签名盐值
    var loginImeiSalt: String?
    
    // MARK: - 服务器配置字段
    
    /// 封面版本
    var coverVersion: String?
    
    /// 腾讯云点播配置
    var tencentVodConfig: String?
    
    /// iOS配置
    var iOS: [String: Any]?
    
    /// 投票抽奖URL
    var voteDrawUrl: String?
    
    /// Google客户端ID
    var googleClientId: String?
    
    /// 互动消息配置
    var interactMsg: String?
    
    /// 投票路径
    var votePath: String?
    
    /// 导航菜单
    var navigationMenu: [[String: Any]]?
    
    /// 是否可编辑性别
    var isEditSex: String?
    
    /// 直播通知标题
    var liveNotifyTitle: String?
    
    /// 服务器IP
    var serverIp: String?
    
    /// 购买协议URL
    var purchaseAgreementUrl: String?
    
    /// 站点服务器
    var siteServer: String?
    
    /// 系统消息配置
    var systemMsg: [String: Any]?
    
    /// H5服务器
    var h5Server: String?
    
    /// 微信客户端ID
    var weixinClientId: String?
    
    /// 助手消息配置
    var helperMsg: [String: Any]?
    
    /// 其他平台配置字段（保留此字段用于兼容）
    var android: [String: Any]?
    
    /// 信鸽配置
    var msgXingeConfig: String?
    
    /// TPNS App Key
    var tpnsAppKey: String?
    
    /// TPNS App ID
    var tpnsAppID: String?
    
    /// 推荐主播列表
    var recommendAnchorList: String?
    
    /// 图片服务器
    var imageServer: String?
    
    /// 直播返回提示
    var liveGoBackTips: String?
    
    /// 直播许可证URL
    var liveLicenceUrl: String?
    
    /// 直播通知粉丝消息
    var liveNotifyFansMsg: String?
    
    /// 用户注册消息
    var userRegisterMsg: String?
    
    /// OSS配置
    var ossConfig: [String: Any]?
    
    /// 默认头像URL
    var avatarDefaultUrl: String?
    
    /// 平台公告
    var platformNotice: String?
    
    /// ES索引
    var esIndex: String?
    
    /// 级联关注
    var cascadeFollow: String?
    
    /// 访客消息配置
    var visitorMsg: [String: Any]?
    
    /// 直播节目返回提示
    var liveProgramGoBackTips: String?
    
    /// TPNS Host
    var tpnsHost: String?
    
    /// VIP特权配置
    var vipPrivilegeConfig: String?
    
    /// TIM业务ID
    var timBusinessID: String?
    
    /// 设备最大登录数
    var deviceMaxLogin: String?
    
    /// 网站URL
    var websiteUrl: String?
    
    /// 直播节目首播标题
    var liveProgramPremiereTitle: String?
    
    /// 消息配置
    var msgConfig: String?
    
    /// 弹幕价格
    var barragePrice: String?
    
    /// 主播管理员数量
    var anchorAdminNumber: String?
    
    /// Facebook客户端ID
    var facebookClientId: String?
    
    /// TIM App ID
    var timAppID: String?
    
    /// 直播节目首播消息
    var liveProgramPremiereMsg: String?
    
    /// 直播许可证Key
    var liveLicenceKey: String?
    
    /// VIP折扣率
    var vipDiscountRate: String?
    
    /// 直播支付提示
    var livePayTips: String?
    
    /// 直播节目支付提示
    var liveProgramPayTips: String?
    
    /// 免责声明提示
    var disclaimerTips: String?
    
    /// IP最大登录数
    var ipMaxLogin: String?
    
    /// 订阅VIP提示
    var subscribeVipTips: String?
    
    /// VIP折扣提示
    var vipDiscountTips: String?
    
    /// AdMob应用ID
    var admobAppId: String?
    
    /// 新版本信息（new_app_info）
    var latestAppInfo: NewAppInfo?
    
    // MARK: - Codable 字段映射
    
    enum CodingKeys: String, CodingKey {
        case appVersion
        case minVersion
        case latestVersion
        case forceUpdate
        case updateDescription
        case downloadUrl
        case appName
        case appDescription
        case customerServicePhone
        case customerServiceEmail
        case officialWebsite
        case privacyPolicyUrl
        case userAgreementUrl
        case aboutUsUrl
        case helpCenterUrl
        case feedbackUrl
        case shareUrl
        case shareTitle
        case shareDescription
        case shareImage
        case debugMode
        case logEnabled
        case logLevel
        case cacheTime
        case updateTime
        case loginImeiSalt = "login_imei_salt"
        case coverVersion
        case tencentVodConfig = "tencent_vod_config"
        case iOS
        case voteDrawUrl = "vote_draw_url"
        case googleClientId
        case interactMsg = "interact_msg"
        case votePath = "vote_path"
        case navigationMenu = "navigation_menu"
        case isEditSex = "is_edit_sex"
        case liveNotifyTitle = "live_notify_title"
        case serverIp = "server_ip"
        case purchaseAgreementUrl = "purchase_agreement_url"
        case siteServer = "site_server"
        case systemMsg = "system_msg"
        case h5Server = "h5_server"
        case weixinClientId
        case helperMsg = "helper_msg"
        case android
        case msgXingeConfig = "msg_xinge_config"
        case tpnsAppKey
        case tpnsAppID
        case recommendAnchorList = "recommend_anchor_list"
        case imageServer = "image_server"
        case liveGoBackTips = "live_goBack_tips"
        case liveLicenceUrl = "live_licence_url"
        case liveNotifyFansMsg = "live_notify_fans_msg"
        case userRegisterMsg = "user_register_msg"
        case ossConfig
        case avatarDefaultUrl = "avatar_default_url"
        case platformNotice
        case esIndex = "es_index"
        case cascadeFollow = "cascade_follow"
        case visitorMsg = "visitor_msg"
        case liveProgramGoBackTips = "live_program_goBack_tips"
        case tpnsHost
        case vipPrivilegeConfig = "vip_privilege_config"
        case timBusinessID
        case deviceMaxLogin = "device_max_login"
        case websiteUrl = "website_url"
        case liveProgramPremiereTitle = "live_program_premiere_title"
        case msgConfig = "msg_config"
        case barragePrice = "barrage_price"
        case anchorAdminNumber = "anchor_admin_number"
        case facebookClientId
        case timAppID
        case liveProgramPremiereMsg = "live_program_premiere_msg"
        case liveLicenceKey = "live_licence_key"
        case vipDiscountRate = "vip_discount_rate"
        case livePayTips = "live_pay_tips"
        case liveProgramPayTips = "live_program_pay_tips"
        case disclaimerTips = "disclaimer_tips"
        case ipMaxLogin = "ip_max_login"
        case subscribeVipTips = "subscribe_vip_tips"
        case vipDiscountTips = "vip_discount_tips"
        case admobAppId
        case latestAppInfo = "new_app_info"
    }
    
    // MARK: - Codable 实现
    
    /// 自定义解码方法
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // 基本配置
        appVersion = try container.decodeIfPresent(String.self, forKey: .appVersion)
        minVersion = try container.decodeIfPresent(String.self, forKey: .minVersion)
        latestVersion = try container.decodeIfPresent(String.self, forKey: .latestVersion)
        forceUpdate = try container.decodeIfPresent(Bool.self, forKey: .forceUpdate)
        updateDescription = try container.decodeIfPresent(String.self, forKey: .updateDescription)
        downloadUrl = try container.decodeIfPresent(String.self, forKey: .downloadUrl)
        appName = try container.decodeIfPresent(String.self, forKey: .appName)
        appDescription = try container.decodeIfPresent(String.self, forKey: .appDescription)
        
        // 客服信息
        customerServicePhone = try container.decodeIfPresent(String.self, forKey: .customerServicePhone)
        customerServiceEmail = try container.decodeIfPresent(String.self, forKey: .customerServiceEmail)
        officialWebsite = try container.decodeIfPresent(String.self, forKey: .officialWebsite)
        
        // 链接信息
        privacyPolicyUrl = try container.decodeIfPresent(String.self, forKey: .privacyPolicyUrl)
        userAgreementUrl = try container.decodeIfPresent(String.self, forKey: .userAgreementUrl)
        aboutUsUrl = try container.decodeIfPresent(String.self, forKey: .aboutUsUrl)
        helpCenterUrl = try container.decodeIfPresent(String.self, forKey: .helpCenterUrl)
        feedbackUrl = try container.decodeIfPresent(String.self, forKey: .feedbackUrl)
        
        // 分享信息
        shareUrl = try container.decodeIfPresent(String.self, forKey: .shareUrl)
        shareTitle = try container.decodeIfPresent(String.self, forKey: .shareTitle)
        shareDescription = try container.decodeIfPresent(String.self, forKey: .shareDescription)
        shareImage = try container.decodeIfPresent(String.self, forKey: .shareImage)
        
        // 调试信息
        debugMode = try container.decodeIfPresent(Bool.self, forKey: .debugMode)
        logEnabled = try container.decodeIfPresent(Bool.self, forKey: .logEnabled)
        logLevel = try container.decodeIfPresent(Int.self, forKey: .logLevel)
        cacheTime = try container.decodeIfPresent(Int.self, forKey: .cacheTime)
        updateTime = try container.decodeIfPresent(String.self, forKey: .updateTime)
        
        // 登录相关
        loginImeiSalt = try container.decodeIfPresent(String.self, forKey: .loginImeiSalt)
        
        // 服务器配置字段
        coverVersion = try container.decodeIfPresent(String.self, forKey: .coverVersion)
        tencentVodConfig = try container.decodeIfPresent(String.self, forKey: .tencentVodConfig)
        voteDrawUrl = try container.decodeIfPresent(String.self, forKey: .voteDrawUrl)
        googleClientId = try container.decodeIfPresent(String.self, forKey: .googleClientId)
        interactMsg = try container.decodeIfPresent(String.self, forKey: .interactMsg)
        votePath = try container.decodeIfPresent(String.self, forKey: .votePath)
        isEditSex = try container.decodeIfPresent(String.self, forKey: .isEditSex)
        liveNotifyTitle = try container.decodeIfPresent(String.self, forKey: .liveNotifyTitle)
        serverIp = try container.decodeIfPresent(String.self, forKey: .serverIp)
        purchaseAgreementUrl = try container.decodeIfPresent(String.self, forKey: .purchaseAgreementUrl)
        siteServer = try container.decodeIfPresent(String.self, forKey: .siteServer)
        h5Server = try container.decodeIfPresent(String.self, forKey: .h5Server)
        weixinClientId = try container.decodeIfPresent(String.self, forKey: .weixinClientId)
        msgXingeConfig = try container.decodeIfPresent(String.self, forKey: .msgXingeConfig)
        tpnsAppKey = try container.decodeIfPresent(String.self, forKey: .tpnsAppKey)
        tpnsAppID = try container.decodeIfPresent(String.self, forKey: .tpnsAppID)
        recommendAnchorList = try container.decodeIfPresent(String.self, forKey: .recommendAnchorList)
        imageServer = try container.decodeIfPresent(String.self, forKey: .imageServer)
        liveGoBackTips = try container.decodeIfPresent(String.self, forKey: .liveGoBackTips)
        liveLicenceUrl = try container.decodeIfPresent(String.self, forKey: .liveLicenceUrl)
        liveNotifyFansMsg = try container.decodeIfPresent(String.self, forKey: .liveNotifyFansMsg)
        userRegisterMsg = try container.decodeIfPresent(String.self, forKey: .userRegisterMsg)
        avatarDefaultUrl = try container.decodeIfPresent(String.self, forKey: .avatarDefaultUrl)
        platformNotice = try container.decodeIfPresent(String.self, forKey: .platformNotice)
        esIndex = try container.decodeIfPresent(String.self, forKey: .esIndex)
        cascadeFollow = try container.decodeIfPresent(String.self, forKey: .cascadeFollow)
        liveProgramGoBackTips = try container.decodeIfPresent(String.self, forKey: .liveProgramGoBackTips)
        tpnsHost = try container.decodeIfPresent(String.self, forKey: .tpnsHost)
        vipPrivilegeConfig = try container.decodeIfPresent(String.self, forKey: .vipPrivilegeConfig)
        timBusinessID = try container.decodeIfPresent(String.self, forKey: .timBusinessID)
        deviceMaxLogin = try container.decodeIfPresent(String.self, forKey: .deviceMaxLogin)
        websiteUrl = try container.decodeIfPresent(String.self, forKey: .websiteUrl)
        liveProgramPremiereTitle = try container.decodeIfPresent(String.self, forKey: .liveProgramPremiereTitle)
        msgConfig = try container.decodeIfPresent(String.self, forKey: .msgConfig)
        barragePrice = try container.decodeIfPresent(String.self, forKey: .barragePrice)
        anchorAdminNumber = try container.decodeIfPresent(String.self, forKey: .anchorAdminNumber)
        facebookClientId = try container.decodeIfPresent(String.self, forKey: .facebookClientId)
        timAppID = try container.decodeIfPresent(String.self, forKey: .timAppID)
        liveProgramPremiereMsg = try container.decodeIfPresent(String.self, forKey: .liveProgramPremiereMsg)
        liveLicenceKey = try container.decodeIfPresent(String.self, forKey: .liveLicenceKey)
        vipDiscountRate = try container.decodeIfPresent(String.self, forKey: .vipDiscountRate)
        livePayTips = try container.decodeIfPresent(String.self, forKey: .livePayTips)
        liveProgramPayTips = try container.decodeIfPresent(String.self, forKey: .liveProgramPayTips)
        disclaimerTips = try container.decodeIfPresent(String.self, forKey: .disclaimerTips)
        ipMaxLogin = try container.decodeIfPresent(String.self, forKey: .ipMaxLogin)
        subscribeVipTips = try container.decodeIfPresent(String.self, forKey: .subscribeVipTips)
        vipDiscountTips = try container.decodeIfPresent(String.self, forKey: .vipDiscountTips)
        admobAppId = try container.decodeIfPresent(String.self, forKey: .admobAppId)
        latestAppInfo = try container.decodeIfPresent(NewAppInfo.self, forKey: .latestAppInfo)
        
        // 处理 [String: Any] 类型的字段
        if let iOSValue = try? container.decodeIfPresent([String: AnyCodable].self, forKey: .iOS) {
            iOS = iOSValue.mapValues { $0.value }
        } else {
            iOS = nil
        }
        
        if let navigationMenuValue = try? container.decodeIfPresent([[String: AnyCodable]].self, forKey: .navigationMenu) {
            navigationMenu = navigationMenuValue.map { $0.mapValues { $0.value } }
        } else {
            navigationMenu = nil
        }
        
        if let systemMsgValue = try? container.decodeIfPresent([String: AnyCodable].self, forKey: .systemMsg) {
            systemMsg = systemMsgValue.mapValues { $0.value }
        } else {
            systemMsg = nil
        }
        
        if let helperMsgValue = try? container.decodeIfPresent([String: AnyCodable].self, forKey: .helperMsg) {
            helperMsg = helperMsgValue.mapValues { $0.value }
        } else {
            helperMsg = nil
        }
        
        if let androidValue = try? container.decodeIfPresent([String: AnyCodable].self, forKey: .android) {
            android = androidValue.mapValues { $0.value }
        } else {
            android = nil
        }
        
        if let ossConfigValue = try? container.decodeIfPresent([String: AnyCodable].self, forKey: .ossConfig) {
            ossConfig = ossConfigValue.mapValues { $0.value }
        } else {
            ossConfig = nil
        }
        
        if let visitorMsgValue = try? container.decodeIfPresent([String: AnyCodable].self, forKey: .visitorMsg) {
            visitorMsg = visitorMsgValue.mapValues { $0.value }
        } else {
            visitorMsg = nil
        }
    }
    
    /// 自定义编码方法
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        // 基本配置
        try container.encodeIfPresent(appVersion, forKey: .appVersion)
        try container.encodeIfPresent(minVersion, forKey: .minVersion)
        try container.encodeIfPresent(latestVersion, forKey: .latestVersion)
        try container.encodeIfPresent(forceUpdate, forKey: .forceUpdate)
        try container.encodeIfPresent(updateDescription, forKey: .updateDescription)
        try container.encodeIfPresent(downloadUrl, forKey: .downloadUrl)
        try container.encodeIfPresent(appName, forKey: .appName)
        try container.encodeIfPresent(appDescription, forKey: .appDescription)
        
        // 客服信息
        try container.encodeIfPresent(customerServicePhone, forKey: .customerServicePhone)
        try container.encodeIfPresent(customerServiceEmail, forKey: .customerServiceEmail)
        try container.encodeIfPresent(officialWebsite, forKey: .officialWebsite)
        
        // 链接信息
        try container.encodeIfPresent(privacyPolicyUrl, forKey: .privacyPolicyUrl)
        try container.encodeIfPresent(userAgreementUrl, forKey: .userAgreementUrl)
        try container.encodeIfPresent(aboutUsUrl, forKey: .aboutUsUrl)
        try container.encodeIfPresent(helpCenterUrl, forKey: .helpCenterUrl)
        try container.encodeIfPresent(feedbackUrl, forKey: .feedbackUrl)
        
        // 分享信息
        try container.encodeIfPresent(shareUrl, forKey: .shareUrl)
        try container.encodeIfPresent(shareTitle, forKey: .shareTitle)
        try container.encodeIfPresent(shareDescription, forKey: .shareDescription)
        try container.encodeIfPresent(shareImage, forKey: .shareImage)
        
        // 调试信息
        try container.encodeIfPresent(debugMode, forKey: .debugMode)
        try container.encodeIfPresent(logEnabled, forKey: .logEnabled)
        try container.encodeIfPresent(logLevel, forKey: .logLevel)
        try container.encodeIfPresent(cacheTime, forKey: .cacheTime)
        try container.encodeIfPresent(updateTime, forKey: .updateTime)
        
        // 登录相关
        try container.encodeIfPresent(loginImeiSalt, forKey: .loginImeiSalt)
        
        // 服务器配置字段
        try container.encodeIfPresent(coverVersion, forKey: .coverVersion)
        try container.encodeIfPresent(tencentVodConfig, forKey: .tencentVodConfig)
        try container.encodeIfPresent(voteDrawUrl, forKey: .voteDrawUrl)
        try container.encodeIfPresent(googleClientId, forKey: .googleClientId)
        try container.encodeIfPresent(interactMsg, forKey: .interactMsg)
        try container.encodeIfPresent(votePath, forKey: .votePath)
        try container.encodeIfPresent(isEditSex, forKey: .isEditSex)
        try container.encodeIfPresent(liveNotifyTitle, forKey: .liveNotifyTitle)
        try container.encodeIfPresent(serverIp, forKey: .serverIp)
        try container.encodeIfPresent(purchaseAgreementUrl, forKey: .purchaseAgreementUrl)
        try container.encodeIfPresent(siteServer, forKey: .siteServer)
        try container.encodeIfPresent(h5Server, forKey: .h5Server)
        try container.encodeIfPresent(weixinClientId, forKey: .weixinClientId)
        try container.encodeIfPresent(msgXingeConfig, forKey: .msgXingeConfig)
        try container.encodeIfPresent(tpnsAppKey, forKey: .tpnsAppKey)
        try container.encodeIfPresent(tpnsAppID, forKey: .tpnsAppID)
        try container.encodeIfPresent(recommendAnchorList, forKey: .recommendAnchorList)
        try container.encodeIfPresent(imageServer, forKey: .imageServer)
        try container.encodeIfPresent(liveGoBackTips, forKey: .liveGoBackTips)
        try container.encodeIfPresent(liveLicenceUrl, forKey: .liveLicenceUrl)
        try container.encodeIfPresent(liveNotifyFansMsg, forKey: .liveNotifyFansMsg)
        try container.encodeIfPresent(userRegisterMsg, forKey: .userRegisterMsg)
        try container.encodeIfPresent(avatarDefaultUrl, forKey: .avatarDefaultUrl)
        try container.encodeIfPresent(platformNotice, forKey: .platformNotice)
        try container.encodeIfPresent(esIndex, forKey: .esIndex)
        try container.encodeIfPresent(cascadeFollow, forKey: .cascadeFollow)
        try container.encodeIfPresent(liveProgramGoBackTips, forKey: .liveProgramGoBackTips)
        try container.encodeIfPresent(tpnsHost, forKey: .tpnsHost)
        try container.encodeIfPresent(vipPrivilegeConfig, forKey: .vipPrivilegeConfig)
        try container.encodeIfPresent(timBusinessID, forKey: .timBusinessID)
        try container.encodeIfPresent(deviceMaxLogin, forKey: .deviceMaxLogin)
        try container.encodeIfPresent(websiteUrl, forKey: .websiteUrl)
        try container.encodeIfPresent(liveProgramPremiereTitle, forKey: .liveProgramPremiereTitle)
        try container.encodeIfPresent(msgConfig, forKey: .msgConfig)
        try container.encodeIfPresent(barragePrice, forKey: .barragePrice)
        try container.encodeIfPresent(anchorAdminNumber, forKey: .anchorAdminNumber)
        try container.encodeIfPresent(facebookClientId, forKey: .facebookClientId)
        try container.encodeIfPresent(timAppID, forKey: .timAppID)
        try container.encodeIfPresent(liveProgramPremiereMsg, forKey: .liveProgramPremiereMsg)
        try container.encodeIfPresent(liveLicenceKey, forKey: .liveLicenceKey)
        try container.encodeIfPresent(vipDiscountRate, forKey: .vipDiscountRate)
        try container.encodeIfPresent(livePayTips, forKey: .livePayTips)
        try container.encodeIfPresent(liveProgramPayTips, forKey: .liveProgramPayTips)
        try container.encodeIfPresent(disclaimerTips, forKey: .disclaimerTips)
        try container.encodeIfPresent(ipMaxLogin, forKey: .ipMaxLogin)
        try container.encodeIfPresent(subscribeVipTips, forKey: .subscribeVipTips)
        try container.encodeIfPresent(vipDiscountTips, forKey: .vipDiscountTips)
        try container.encodeIfPresent(admobAppId, forKey: .admobAppId)
        try container.encodeIfPresent(latestAppInfo, forKey: .latestAppInfo)
        
        // 处理 [String: Any] 类型的字段
        if let iOSValue = iOS {
            try container.encodeIfPresent(iOSValue.mapValues { AnyCodable($0) }, forKey: .iOS)
        }
        
        if let navigationMenuValue = navigationMenu {
            try container.encodeIfPresent(navigationMenuValue.map { $0.mapValues { AnyCodable($0) } }, forKey: .navigationMenu)
        }
        
        if let systemMsgValue = systemMsg {
            try container.encodeIfPresent(systemMsgValue.mapValues { AnyCodable($0) }, forKey: .systemMsg)
        }
        
        if let helperMsgValue = helperMsg {
            try container.encodeIfPresent(helperMsgValue.mapValues { AnyCodable($0) }, forKey: .helperMsg)
        }
        
        if let androidValue = android {
            try container.encodeIfPresent(androidValue.mapValues { AnyCodable($0) }, forKey: .android)
        }
        
        if let ossConfigValue = ossConfig {
            try container.encodeIfPresent(ossConfigValue.mapValues { AnyCodable($0) }, forKey: .ossConfig)
        }
        
        if let visitorMsgValue = visitorMsg {
            try container.encodeIfPresent(visitorMsgValue.mapValues { AnyCodable($0) }, forKey: .visitorMsg)
        }
    }
    
    // MARK: - 初始化
    
    /// 通过字典初始化
    init?(dict: [String: Any]) {
        // 基本配置
        self.appVersion = dict["appVersion"] as? String
        self.minVersion = dict["minVersion"] as? String
        self.latestVersion = dict["latestVersion"] as? String
        self.forceUpdate = dict["forceUpdate"] as? Bool
        self.updateDescription = dict["updateDescription"] as? String
        self.downloadUrl = dict["downloadUrl"] as? String
        self.appName = dict["appName"] as? String
        self.appDescription = dict["appDescription"] as? String
        
        // 客服信息
        self.customerServicePhone = dict["customerServicePhone"] as? String
        self.customerServiceEmail = dict["customerServiceEmail"] as? String
        self.officialWebsite = dict["officialWebsite"] as? String
        
        // 链接信息
        self.privacyPolicyUrl = dict["privacyPolicyUrl"] as? String ?? dict["privacy_policy_url"] as? String
        self.userAgreementUrl = dict["userAgreementUrl"] as? String ?? dict["user_agreement_url"] as? String
        self.aboutUsUrl = dict["aboutUsUrl"] as? String
        self.helpCenterUrl = dict["helpCenterUrl"] as? String
        self.feedbackUrl = dict["feedbackUrl"] as? String ?? dict["feedback_url"] as? String
        
        // 分享信息
        self.shareUrl = dict["shareUrl"] as? String
        self.shareTitle = dict["shareTitle"] as? String
        self.shareDescription = dict["shareDescription"] as? String
        self.shareImage = dict["shareImage"] as? String
        
        // 调试信息
        self.debugMode = dict["debugMode"] as? Bool
        self.logEnabled = dict["logEnabled"] as? Bool
        self.logLevel = dict["logLevel"] as? Int
        self.cacheTime = dict["cacheTime"] as? Int
        self.updateTime = dict["updateTime"] as? String
        
        // 登录相关
        self.loginImeiSalt = dict["loginImeiSalt"] as? String ?? dict["login_imei_salt"] as? String
        
        // 服务器配置字段（使用下划线格式）
        self.coverVersion = dict["coverVersion"] as? String
        self.tencentVodConfig = dict["tencentVodConfig"] as? String ?? dict["tencent_vod_config"] as? String
        self.iOS = dict["iOS"] as? [String: Any]
        self.voteDrawUrl = dict["voteDrawUrl"] as? String ?? dict["vote_draw_url"] as? String
        self.googleClientId = dict["googleClientId"] as? String
        self.interactMsg = dict["interactMsg"] as? String ?? dict["interact_msg"] as? String
        self.votePath = dict["votePath"] as? String ?? dict["vote_path"] as? String
        self.navigationMenu = dict["navigationMenu"] as? [[String: Any]] ?? dict["navigation_menu"] as? [[String: Any]]
        self.isEditSex = dict["isEditSex"] as? String ?? dict["is_edit_sex"] as? String
        self.liveNotifyTitle = dict["liveNotifyTitle"] as? String ?? dict["live_notify_title"] as? String
        self.serverIp = dict["serverIp"] as? String ?? dict["server_ip"] as? String
        self.purchaseAgreementUrl = dict["purchaseAgreementUrl"] as? String ?? dict["purchase_agreement_url"] as? String
        self.siteServer = dict["siteServer"] as? String ?? dict["site_server"] as? String
        self.systemMsg = dict["systemMsg"] as? [String: Any] ?? dict["system_msg"] as? [String: Any]
        self.h5Server = dict["h5Server"] as? String ?? dict["h5_server"] as? String
        self.weixinClientId = dict["weixinClientId"] as? String
        self.helperMsg = dict["helperMsg"] as? [String: Any] ?? dict["helper_msg"] as? [String: Any]
        self.android = dict["android"] as? [String: Any]
        self.msgXingeConfig = dict["msgXingeConfig"] as? String ?? dict["msg_xinge_config"] as? String
        self.tpnsAppKey = dict["tpnsAppKey"] as? String
        self.tpnsAppID = dict["tpnsAppID"] as? String
        self.recommendAnchorList = dict["recommendAnchorList"] as? String ?? dict["recommend_anchor_list"] as? String
        self.imageServer = dict["imageServer"] as? String ?? dict["image_server"] as? String
        self.liveGoBackTips = dict["liveGoBackTips"] as? String ?? dict["live_goBack_tips"] as? String
        self.liveLicenceUrl = dict["liveLicenceUrl"] as? String ?? dict["live_licence_url"] as? String
        self.liveNotifyFansMsg = dict["liveNotifyFansMsg"] as? String ?? dict["live_notify_fans_msg"] as? String
        self.userRegisterMsg = dict["userRegisterMsg"] as? String ?? dict["user_register_msg"] as? String
        self.ossConfig = dict["ossConfig"] as? [String: Any]
        self.avatarDefaultUrl = dict["avatarDefaultUrl"] as? String ?? dict["avatar_default_url"] as? String
        self.platformNotice = dict["platformNotice"] as? String
        self.esIndex = dict["esIndex"] as? String ?? dict["es_index"] as? String
        self.cascadeFollow = dict["cascadeFollow"] as? String ?? dict["cascade_follow"] as? String
        self.visitorMsg = dict["visitorMsg"] as? [String: Any] ?? dict["visitor_msg"] as? [String: Any]
        self.liveProgramGoBackTips = dict["liveProgramGoBackTips"] as? String ?? dict["live_program_goBack_tips"] as? String
        self.tpnsHost = dict["tpnsHost"] as? String
        self.vipPrivilegeConfig = dict["vipPrivilegeConfig"] as? String ?? dict["vip_privilege_config"] as? String
        self.timBusinessID = dict["timBusinessID"] as? String
        self.deviceMaxLogin = dict["deviceMaxLogin"] as? String ?? dict["device_max_login"] as? String
        self.websiteUrl = dict["websiteUrl"] as? String ?? dict["website_url"] as? String
        self.liveProgramPremiereTitle = dict["liveProgramPremiereTitle"] as? String ?? dict["live_program_premiere_title"] as? String
        self.msgConfig = dict["msgConfig"] as? String ?? dict["msg_config"] as? String
        self.barragePrice = dict["barragePrice"] as? String ?? dict["barrage_price"] as? String
        self.anchorAdminNumber = dict["anchorAdminNumber"] as? String ?? dict["anchor_admin_number"] as? String
        self.facebookClientId = dict["facebookClientId"] as? String
        self.timAppID = dict["timAppID"] as? String
        self.liveProgramPremiereMsg = dict["liveProgramPremiereMsg"] as? String ?? dict["live_program_premiere_msg"] as? String
        self.liveLicenceKey = dict["liveLicenceKey"] as? String ?? dict["live_licence_key"] as? String
        self.vipDiscountRate = dict["vipDiscountRate"] as? String ?? dict["vip_discount_rate"] as? String
        self.livePayTips = dict["livePayTips"] as? String ?? dict["live_pay_tips"] as? String
        self.liveProgramPayTips = dict["liveProgramPayTips"] as? String ?? dict["live_program_pay_tips"] as? String
        self.disclaimerTips = dict["disclaimerTips"] as? String ?? dict["disclaimer_tips"] as? String
        self.ipMaxLogin = dict["ipMaxLogin"] as? String ?? dict["ip_max_login"] as? String
        self.subscribeVipTips = dict["subscribeVipTips"] as? String ?? dict["subscribe_vip_tips"] as? String
        self.vipDiscountTips = dict["vipDiscountTips"] as? String ?? dict["vip_discount_tips"] as? String
        self.admobAppId = dict["admobAppId"] as? String
        
        // 手动解析new_app_info字段
        if let newAppInfoData = dict["new_app_info"] as? [String: Any] {
            KittenXLog("new_app_info原始数据: \(newAppInfoData)")
            self.latestAppInfo = NewAppInfo(dict: newAppInfoData)
            if let latestAppInfo = self.latestAppInfo {
                KittenXLog("成功解析new_app_info:")
                KittenXLog("  forceType: \(latestAppInfo.forceType ?? 0)")
                KittenXLog("  appVersion: \(latestAppInfo.appVersion ?? "")")
                KittenXLog("  updateMsg: \(latestAppInfo.updateMsg ?? "")")
                KittenXLog("  appUrl: \(latestAppInfo.appUrl ?? "")")
                KittenXLog("  appCode: \(latestAppInfo.appCode ?? "")")
                KittenXLog("  appSize: \(latestAppInfo.appSize ?? "")")
            } else {
                KittenXError("NewAppInfo解析失败，原始数据: \(newAppInfoData)")
            }
        } else if dict["new_app_info"] == nil || (dict["new_app_info"] as? NSNull) != nil {
            self.latestAppInfo = nil
            KittenXLog("new_app_info字段为空或NSNull")
        } else {
            KittenXError("new_app_info字段类型错误")
            self.latestAppInfo = nil
        }
    }
    
    // MARK: - 便利方法
    
    /// 检查是否需要更新
    /// - Returns: 是否需要更新
    func needUpdate() -> Bool {
        return versionCompareResult() > 0
    }
    
    /// 检查是否强制更新
    /// - Returns: 是否强制更新
    func isForceUpdate() -> Bool {
        return (forceUpdate ?? false) && needUpdate()
    }
    
    /// 获取版本比较结果
    /// - Returns: 版本比较结果 (1:需要更新, 0:最新版本, -1:版本过低)
    func versionCompareResult() -> Int {
        guard let appVersion = appVersion, !appVersion.isEmpty,
              let latestVersion = latestVersion, !latestVersion.isEmpty else {
            return 0
        }
        
        return compareVersion(appVersion, withVersion: latestVersion)
    }
    
    /// 获取配置描述信息
    /// - Returns: 配置描述字符串
    func configDescription() -> String {
        var description = ""
        description += "应用名称: \(appName ?? "")\n"
        description += "应用版本: \(appVersion ?? "")\n"
        description += "最新版本: \(latestVersion ?? "")\n"
        description += "最低版本: \(minVersion ?? "")\n"
        description += "是否需要更新: \(needUpdate() ? "是" : "否")\n"
        description += "是否强制更新: \(isForceUpdate() ? "是" : "否")\n"
        description += "调试模式: \((debugMode ?? false) ? "开启" : "关闭")\n"
        description += "日志记录: \((logEnabled ?? false) ? "开启" : "关闭")\n"
        description += "配置更新时间: \(updateTime ?? "")"
        return description
    }
    
    // MARK: - 私有方法
    
    /// 比较版本号
    /// - Parameters:
    ///   - version1: 版本1
    ///   - version2: 版本2
    /// - Returns: 比较结果 (-1: version1 > version2, 1: version1 < version2, 0: 相等)
    private func compareVersion(_ version1: String, withVersion version2: String) -> Int {
        guard !version1.isEmpty, !version2.isEmpty else {
            return 0
        }
        
        let components1 = version1.components(separatedBy: ".")
        let components2 = version2.components(separatedBy: ".")
        
        let maxCount = max(components1.count, components2.count)
        
        for i in 0..<maxCount {
            let value1 = i < components1.count ? (Int(components1[i]) ?? 0) : 0
            let value2 = i < components2.count ? (Int(components2[i]) ?? 0) : 0
            
            if value1 > value2 {
                return -1 // version1 > version2
            } else if value1 < value2 {
                return 1  // version1 < version2
            }
        }
        
        return 0 // 相等
    }
    
    // MARK: - BaseModelProtocol
    
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        // 验证应用版本
        if appVersion?.isEmpty ?? true {
            errors.append("应用版本不能为空")
        }
        
        // 验证最新版本
        if latestVersion?.isEmpty ?? true {
            errors.append("最新版本不能为空")
        }
        
        // 验证最低版本
        if minVersion?.isEmpty ?? true {
            errors.append("最低版本不能为空")
        }
        
        // 验证版本号格式
        if let appVersion = appVersion, !isValidVersion(appVersion) {
            errors.append("应用版本格式不正确")
        }
        
        if let latestVersion = latestVersion, !isValidVersion(latestVersion) {
            errors.append("最新版本格式不正确")
        }
        
        if let minVersion = minVersion, !isValidVersion(minVersion) {
            errors.append("最低版本格式不正确")
        }
        
        // 验证客服电话格式
        if let phone = customerServicePhone, !phone.isEmpty {
            let phoneRegex = "^1[3-9]\\d{9}$"
            if !NSPredicate(format: "SELF MATCHES %@", phoneRegex).evaluate(with: phone) {
                errors.append("客服电话格式不正确")
            }
        }
        
        // 验证客服邮箱格式
        if let email = customerServiceEmail, !email.isEmpty {
            let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
            if !NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email) {
                errors.append("客服邮箱格式不正确")
            }
        }
        
        // 验证缓存时间
        if let cacheTime = cacheTime, cacheTime < 0 {
            errors.append("缓存时间不能为负数")
        }
        
        // 验证日志级别
        if let logLevel = logLevel, logLevel < 0 || logLevel > 5 {
            errors.append("日志级别必须在0-5之间")
        }
        
        return errors
    }
    
    /// 验证版本号格式
    /// - Parameter version: 版本号
    /// - Returns: 是否有效
    private func isValidVersion(_ version: String) -> Bool {
        guard !version.isEmpty else {
            return false
        }
        
        // 版本号格式: x.y.z 或 x.y
        let versionRegex = "^\\d+(\\.\\d+){1,2}$"
        return NSPredicate(format: "SELF MATCHES %@", versionRegex).evaluate(with: version)
    }
}

