//
//  UserInfoModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 用户扩展信息
struct UserInfoExtend: Codable {
    var msgLimit: Int?
}

/// 用户信息模型
struct UserInfoModel: Codable, BaseModelProtocol {
    // 基本信息
    var userId: Int?
    var account: String?
    var nickname: String?
    var sex: Int?
    var avatar: String?
    var level: Int?
    var signature: String?
    var role: Int?
    var roleName: String?
    var isAnchor: Int?
    var isConnect: Int?
    var inviteLevel: Int?
    var parentId: Int?
    var realName: String?
    var city: String?
    var birthday: Int?
    var cid: String?
    var experience: Int?
    var inviteCode: String?
    var userState: Int?
    var addTime: Int?
    
    // 社交信息
    var fansNum: Int?
    var followNum: Int?
    var langName: String?
    var country: String?
    var countryId: String?
    var province: String?
    var provinceId: String?
    var cityId: String?
    var backGround: String?
    var channel: String?
    var tripartiteId: String?
    var isDel: Int?
    var alliance: Int?
    var allianceSort: Int?
    var openId: String?
    var isCanComment: Int?
    var inviteNum: Int?
    var chatNum: Int?
    var num: String?
    var equipmentBrand: String?
    var realCountry: String?
    var followState: Int?
    
    // 消费信息
    var totalConsume: Int?
    var totalTicket: Int?
    var surplusDiamond: Int?
    var surplusMxdDiamond: Int? // 金币数量余额
    var surplusMxpDiamond: Int?
    var isEditAccount: Bool?
    
    // 扩展信息
    var extend: UserInfoExtend?
    
    // 状态信息
    var isBlack: Bool?
    var subExp: String?
    var cancelApply: Int?
    var isBingEmail: Bool?
    var isWhiteUser: Bool?
    var isPerfectInfo: Bool?
    var career: String?
    var constellate: String?
    var email: String? // 邮箱
    var isVip: Bool? // 是否VIP
    var vipEndTime: Int? // VIP截止时间
    var fillInInviteCode: String?
    var presetInviteCode: String?
    var jwtToken: String?
    var isEnableExternalAdv: Int?
    var isEnableGoogleAdv: Int?
    var bingEmail: Bool?
    var showRtc: Bool?
    var perfectInfo: Bool?
    var vip: Bool?
    var recommend: Int?
    var identify: String?
    
    // MARK: - 便利方法
    
    /// 获取用户ID（如果为nil返回0）
    var userIdValue: Int {
        return userId ?? 0
    }
    
    /// 获取账户名（如果为nil返回空字符串）
    var accountValue: String {
        return account ?? ""
    }
    
    /// 获取昵称（如果为nil返回空字符串）
    var nicknameValue: String {
        return nickname ?? ""
    }
    
    /// 获取头像URL（如果为nil返回空字符串）
    var avatarValue: String {
        return avatar ?? ""
    }
    
    /// 获取金币余额（如果为nil返回0）
    var coinsBalance: Int {
        return surplusMxdDiamond ?? 0
    }
    
    /// 是否VIP用户
    var isVipUser: Bool {
        return isVip == true || vip == true
    }
    
    /// VIP是否过期
    var isVipExpired: Bool {
        guard let vipEndTime = vipEndTime, vipEndTime > 0 else {
            return true
        }
        
        // vipEndTime格式：yyyyMMdd（如20261029）
        let year = vipEndTime / 10000
        let month = (vipEndTime % 10000) / 100
        let day = vipEndTime % 100
        
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        
        let calendar = Calendar.current
        guard let endDate = calendar.date(from: components) else {
            return true
        }
        
        // 获取当前日期的开始时间（00:00:00）
        let today = calendar.startOfDay(for: Date())
        let endDateStart = calendar.startOfDay(for: endDate)
        
        // 如果结束日期大于等于今天，说明未过期
        return endDateStart < today
    }
    
    /// 验证方法
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if userId == nil || userId == 0 {
            errors.append("用户ID无效")
        }
        
        return errors
    }
}

