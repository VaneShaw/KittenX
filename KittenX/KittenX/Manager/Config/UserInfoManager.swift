//
//  UserInfoManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 用户信息成功回调
typealias UserInfoSuccessBlock = (UserInfoModel) -> Void

/// 用户信息失败回调
typealias UserInfoFailureBlock = (Error) -> Void

/// 用户信息管理器
/// 负责管理UserInfoModel的获取、刷新和便捷访问方法
class UserInfoManager {
    
    /// 单例实例
    static let shared = UserInfoManager()
    
    /// 当前用户信息
    private var currentUserInfo: UserInfoModel?
    
    /// UserDefaults Key
    private let kCurrentUserInfoKey = "KittenXCurrentUserInfo"
    
    /// 私有初始化方法
    private init() {
        // 从本地加载用户信息
        loadUserInfoFromLocal()
    }
    
    // MARK: - Public Methods
    
    /// 获取当前用户信息
    /// - Returns: 当前用户信息，如果未登录返回nil
    func getCurrentUserInfo() -> UserInfoModel? {
        return currentUserInfo
    }
    
    /// 刷新用户信息
    /// - Parameters:
    ///   - account: 被查看人账号，自己则不传
    ///   - success: 成功回调
    ///   - failure: 失败回调
    func refreshUserInfo(account: String? = nil, success: @escaping UserInfoSuccessBlock, failure: @escaping UserInfoFailureBlock) {
        var parameters: [String: Any] = [:]
        if let account = account, !account.isEmpty {
            parameters["account"] = account
        }
        
        NetworkManager.shared.GET(UserAPI.userInfo, parameters: parameters.isEmpty ? nil : parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            KittenXLog("[UserInfoManager] 获取用户信息成功: \(responseObject)")
            
            // 解析用户信息
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0,
                  let data = dict["data"] as? [String: Any] else {
                let error = NSError(domain: "UserInfoError", code: -1001, userInfo: [NSLocalizedDescriptionKey: "用户信息解析失败"])
                failure(error)
                return
            }
            
            // 将字典转换为UserInfoModel
            guard let jsonData = try? JSONSerialization.data(withJSONObject: data, options: []),
                  let userInfo = try? JSONDecoder().decode(UserInfoModel.self, from: jsonData) else {
                let error = NSError(domain: "UserInfoError", code: -1002, userInfo: [NSLocalizedDescriptionKey: "用户信息解析失败"])
                failure(error)
                return
            }
            
            // 如果是当前用户，保存到本地
            if account == nil || account?.isEmpty == true {
                self.currentUserInfo = userInfo
                self.saveUserInfoToLocal(userInfo)
            }
            
            success(userInfo)
        }, failure: { error in
            KittenXError("[UserInfoManager] 获取用户信息失败: \(error.localizedDescription)")
            failure(error)
        })
    }
    
    /// 刷新当前用户信息
    /// - Parameters:
    ///   - success: 成功回调
    ///   - failure: 失败回调
    func refreshCurrentUserInfo(success: @escaping UserInfoSuccessBlock, failure: @escaping UserInfoFailureBlock) {
        refreshUserInfo(account: nil, success: success, failure: failure)
    }
    
    /// 清除用户信息
    func clearUserInfo() {
        currentUserInfo = nil
        UserDefaults.standard.removeObject(forKey: kCurrentUserInfoKey)
        UserDefaults.standard.synchronize()
        KittenXLog("[UserInfoManager] 清除用户信息成功")
    }
    
    // MARK: - Private Methods
    
    /// 从本地加载用户信息
    private func loadUserInfoFromLocal() {
        guard let userInfoData = UserDefaults.standard.object(forKey: kCurrentUserInfoKey) as? Data else {
            return
        }
        
        // 使用NSKeyedUnarchiver解码（兼容OC版本的存储格式）
        if let userInfoDict = try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(userInfoData) as? [String: Any] {
            // 将字典转换为UserInfoModel
            if let jsonData = try? JSONSerialization.data(withJSONObject: userInfoDict, options: []),
               let userInfo = try? JSONDecoder().decode(UserInfoModel.self, from: jsonData) {
                self.currentUserInfo = userInfo
                KittenXLog("[UserInfoManager] 从本地加载用户信息成功")
            }
        }
    }
    
    /// 保存用户信息到本地
    /// - Parameter userInfo: 用户信息模型
    private func saveUserInfoToLocal(_ userInfo: UserInfoModel) {
        // 将UserInfoModel转换为字典
        guard let jsonData = try? JSONEncoder().encode(userInfo),
              let userInfoDict = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] else {
            KittenXError("[UserInfoManager] 用户信息序列化失败")
            return
        }
        
        // 使用NSKeyedArchiver编码（兼容OC版本的存储格式）
        let userInfoData = try? NSKeyedArchiver.archivedData(withRootObject: userInfoDict, requiringSecureCoding: false)
        if let data = userInfoData {
            UserDefaults.standard.set(data, forKey: kCurrentUserInfoKey)
            UserDefaults.standard.synchronize()
            KittenXLog("[UserInfoManager] 保存用户信息到本地成功")
        }
    }
    
    // MARK: - 便捷访问方法
    
    // MARK: 基本信息
    
    /// 获取用户ID
    /// - Returns: 用户ID，如果为nil返回0
    func getUserId() -> Int {
        return currentUserInfo?.userId ?? 0
    }
    
    /// 获取账户名
    /// - Returns: 账户名，如果为nil返回空字符串
    func getAccount() -> String {
        return currentUserInfo?.account ?? ""
    }
    
    /// 获取昵称
    /// - Returns: 昵称，如果为nil返回空字符串
    func getNickname() -> String {
        return currentUserInfo?.nickname ?? ""
    }
    
    /// 获取头像URL
    /// - Returns: 头像URL，如果为nil返回空字符串
    func getAvatar() -> String {
        return currentUserInfo?.avatar ?? ""
    }
    
    /// 获取等级
    /// - Returns: 等级，如果为nil返回0
    func getLevel() -> Int {
        return currentUserInfo?.level ?? 0
    }
    
    /// 获取签名
    /// - Returns: 签名，如果为nil返回空字符串
    func getSignature() -> String {
        return currentUserInfo?.signature ?? ""
    }
    
    /// 获取角色名称
    /// - Returns: 角色名称，如果为nil返回空字符串
    func getRoleName() -> String {
        return currentUserInfo?.roleName ?? ""
    }
    
    /// 获取真实姓名
    /// - Returns: 真实姓名，如果为nil返回空字符串
    func getRealName() -> String {
        return currentUserInfo?.realName ?? ""
    }
    
    /// 获取城市
    /// - Returns: 城市，如果为nil返回空字符串
    func getCity() -> String {
        return currentUserInfo?.city ?? ""
    }
    
    /// 获取邀请码
    /// - Returns: 邀请码，如果为nil返回空字符串
    func getInviteCode() -> String {
        return currentUserInfo?.inviteCode ?? ""
    }
    
    // MARK: 社交信息
    
    /// 获取粉丝数
    /// - Returns: 粉丝数，如果为nil返回0
    func getFansNum() -> Int {
        return currentUserInfo?.fansNum ?? 0
    }
    
    /// 获取关注数
    /// - Returns: 关注数，如果为nil返回0
    func getFollowNum() -> Int {
        return currentUserInfo?.followNum ?? 0
    }
    
    /// 获取国家
    /// - Returns: 国家，如果为nil返回空字符串
    func getCountry() -> String {
        return currentUserInfo?.country ?? ""
    }
    
    /// 获取省份
    /// - Returns: 省份，如果为nil返回空字符串
    func getProvince() -> String {
        return currentUserInfo?.province ?? ""
    }
    
    /// 获取邀请数
    /// - Returns: 邀请数，如果为nil返回0
    func getInviteNum() -> Int {
        return currentUserInfo?.inviteNum ?? 0
    }
    
    /// 获取聊天数
    /// - Returns: 聊天数，如果为nil返回0
    func getChatNum() -> Int {
        return currentUserInfo?.chatNum ?? 0
    }
    
    // MARK: 消费信息
    
    /// 获取总消费
    /// - Returns: 总消费，如果为nil返回0
    func getTotalConsume() -> Int {
        return currentUserInfo?.totalConsume ?? 0
    }
    
    /// 获取总票数
    /// - Returns: 总票数，如果为nil返回0
    func getTotalTicket() -> Int {
        return currentUserInfo?.totalTicket ?? 0
    }
    
    /// 获取剩余钻石
    /// - Returns: 剩余钻石，如果为nil返回0
    func getSurplusDiamond() -> Int {
        return currentUserInfo?.surplusDiamond ?? 0
    }
    
    /// 获取剩余金币（MXD）
    /// - Returns: 剩余金币，如果为nil返回0
    func getSurplusMxdDiamond() -> Int {
        return currentUserInfo?.surplusMxdDiamond ?? 0
    }
    
    /// 获取剩余MXP钻石
    /// - Returns: 剩余MXP钻石，如果为nil返回0
    func getSurplusMxpDiamond() -> Int {
        return currentUserInfo?.surplusMxpDiamond ?? 0
    }
    
    // MARK: 状态信息
    
    /// 是否VIP
    /// - Returns: 是否VIP
    func isVip() -> Bool {
        return currentUserInfo?.isVip == true || currentUserInfo?.vip == true
    }
    
    /// 获取VIP截止时间
    /// - Returns: VIP截止时间，如果为nil返回0
    func getVipEndTime() -> Int {
        return currentUserInfo?.vipEndTime ?? 0
    }
    
    /// 获取邮箱
    /// - Returns: 邮箱，如果为nil返回空字符串
    func getEmail() -> String {
        return currentUserInfo?.email ?? ""
    }
    
    /// 是否黑名单
    /// - Returns: 是否黑名单
    func isBlack() -> Bool {
        return currentUserInfo?.isBlack == true
    }
    
    /// 是否白名单用户
    /// - Returns: 是否白名单用户
    func isWhiteUser() -> Bool {
        return currentUserInfo?.isWhiteUser == true
    }
    
    /// 是否完善信息
    /// - Returns: 是否完善信息
    func isPerfectInfo() -> Bool {
        return currentUserInfo?.isPerfectInfo == true || currentUserInfo?.perfectInfo == true
    }
    
    /// 获取职业
    /// - Returns: 职业，如果为nil返回空字符串
    func getCareer() -> String {
        return currentUserInfo?.career ?? ""
    }
    
    /// 获取星座
    /// - Returns: 星座，如果为nil返回空字符串
    func getConstellate() -> String {
        return currentUserInfo?.constellate ?? ""
    }
}

