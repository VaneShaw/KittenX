//
//  UserManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 用户管理器
/// 负责用户登录状态、Token管理、用户信息管理
class UserManager {
    
    /// 单例实例
    static let shared = UserManager()
    
    /// UserDefaults Key
    private let kAccessTokenKey = "KittenXAccessToken"
    private let kRefreshTokenKey = "KittenXRefreshToken"
    private let kTokenTypeKey = "KittenXTokenType"
    private let kTokenExpireTimeKey = "KittenXTokenExpireTime"
    private let kUserInfoKey = "KittenXUserInfo"
    
    private init() {
        // 初始化时不需要特殊处理
    }
    
    // MARK: - Token Management
    
    /// 保存用户token信息
    /// - Parameters:
    ///   - accessToken: 访问token
    ///   - refreshToken: 刷新token
    ///   - tokenType: token类型
    ///   - expiresIn: 过期时间（秒）
    func saveUserTokens(accessToken: String, refreshToken: String, tokenType: String, expiresIn: Int) {
        guard !accessToken.isEmpty && !refreshToken.isEmpty else {
            KittenXError("Token信息不完整，保存失败")
            return
        }
        
        let defaults = UserDefaults.standard
        
        // 保存访问token
        defaults.set(accessToken, forKey: kAccessTokenKey)
        
        // 保存刷新token
        defaults.set(refreshToken, forKey: kRefreshTokenKey)
        
        // 保存token类型
        defaults.set(tokenType.isEmpty ? "bearer" : tokenType, forKey: kTokenTypeKey)
        
        // 保存过期时间
        let expireTime = Date().timeIntervalSince1970 + Double(expiresIn)
        defaults.set(expireTime, forKey: kTokenExpireTimeKey)
        
        defaults.synchronize()
        KittenXLog("保存用户token信息成功")
    }
    
    /// 获取访问token
    /// - Returns: 访问token，如果不存在返回nil
    func getAccessToken() -> String? {
        let token = UserDefaults.standard.string(forKey: kAccessTokenKey)
        if let token = token, !token.isEmpty {
            KittenXLog("获取访问token成功")
            return token
        } else {
            KittenXLog("访问token不存在")
            return nil
        }
    }
    
    /// 获取刷新token
    /// - Returns: 刷新token，如果不存在返回nil
    func getRefreshToken() -> String? {
        let token = UserDefaults.standard.string(forKey: kRefreshTokenKey)
        if let token = token, !token.isEmpty {
            KittenXLog("获取刷新token成功")
            return token
        } else {
            KittenXLog("刷新token不存在")
            return nil
        }
    }
    
    /// 获取token类型
    /// - Returns: token类型，默认为bearer
    func getTokenType() -> String {
        return UserDefaults.standard.string(forKey: kTokenTypeKey) ?? "bearer"
    }
    
    /// 检查token是否过期
    /// - Returns: YES表示已过期，NO表示未过期
    func isTokenExpired() -> Bool {
        let expireTime = UserDefaults.standard.double(forKey: kTokenExpireTimeKey)
        let currentTime = Date().timeIntervalSince1970
        
        let expired = currentTime >= expireTime
        
        if expired {
            KittenXLog("Token已过期")
        } else {
            KittenXLog("Token未过期")
        }
        
        return expired
    }
    
    /// 刷新token
    /// - Parameters:
    ///   - success: 成功回调
    ///   - failure: 失败回调
    func refreshToken(success: @escaping () -> Void, failure: @escaping (Error) -> Void) {
        guard let refreshToken = getRefreshToken() else {
            let error = NSError(domain: "TokenError", code: -1001, userInfo: [NSLocalizedDescriptionKey: "刷新token不存在"])
            failure(error)
            return
        }
        
        // 刷新token时使用Basic认证
        NetworkManager.shared.setBasicAuth()
        
        let parameters = ["refresh_token": refreshToken]
        
        NetworkManager.shared.POST(UserAPI.refreshToken, parameters: parameters, success: { responseObject in
            KittenXLog("刷新token成功: \(responseObject)")
            
            // 解析新的token信息
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [String: Any],
                  let newAccessToken = data["access_token"] as? String,
                  let newRefreshToken = data["refresh_token"] as? String else {
                let error = NSError(domain: "TokenError", code: -1002, userInfo: [NSLocalizedDescriptionKey: "刷新token响应格式错误"])
                failure(error)
                return
            }
            
            let tokenType = data["token_type"] as? String ?? "bearer"
            let expiresIn = data["expires_in"] as? Int ?? 3600
            
            // 保存新的token信息
            self.saveUserTokens(accessToken: newAccessToken, refreshToken: newRefreshToken, tokenType: tokenType, expiresIn: expiresIn)
            
            // 设置新的Bearer认证
            NetworkManager.shared.setBearerAuthWithToken(newAccessToken)
            
            success()
        }, failure: { error in
            KittenXError("刷新token失败: \(error.localizedDescription)")
            failure(error)
        })
    }
    
    /// 清除用户token
    func clearUserToken() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: kAccessTokenKey)
        defaults.removeObject(forKey: kRefreshTokenKey)
        defaults.removeObject(forKey: kTokenTypeKey)
        defaults.removeObject(forKey: kTokenExpireTimeKey)
        defaults.synchronize()
        KittenXLog("清除用户token成功")
    }
    
    /// 检查用户是否已登录
    /// - Returns: YES表示已登录，NO表示未登录
    func isUserLoggedIn() -> Bool {
        if let accessToken = getAccessToken(), !accessToken.isEmpty {
            return true
        }
        return false
    }
    
    // MARK: - User Info Management
    
    /// 保存用户信息
    /// - Parameter userInfo: 用户信息字典
    func saveUserInfo(_ userInfo: [String: Any]) {
        guard !userInfo.isEmpty else {
            KittenXError("用户信息为空或格式错误，保存失败")
            return
        }
        
        // 使用JSON序列化保存
        if let userInfoData = try? JSONSerialization.data(withJSONObject: userInfo, options: []) {
            UserDefaults.standard.set(userInfoData, forKey: kUserInfoKey)
            UserDefaults.standard.synchronize()
            KittenXLog("保存用户信息成功: \(userInfo)")
        } else {
            KittenXError("用户信息序列化失败")
        }
    }
    
    /// 获取用户信息
    /// - Returns: 用户信息字典
    func getUserInfo() -> [String: Any]? {
        guard let userInfoData = UserDefaults.standard.data(forKey: kUserInfoKey) else {
            KittenXLog("用户信息不存在")
            return nil
        }
        
        if let userInfo = try? JSONSerialization.jsonObject(with: userInfoData, options: []) as? [String: Any] {
            KittenXLog("获取用户信息成功")
            return userInfo
        } else {
            KittenXError("用户信息格式错误")
            return nil
        }
    }
    
    /// 清除用户信息
    func clearUserInfo() {
        UserDefaults.standard.removeObject(forKey: kUserInfoKey)
        UserDefaults.standard.synchronize()
        KittenXLog("清除用户信息成功")
    }
    
    /// 用户登出
    /// 清除所有用户信息和token，并清除网络认证
    func logout() {
        // 清除token
        clearUserToken()
        
        // 清除用户信息
        clearUserInfo()
        
        // 清除网络认证
        NetworkManager.shared.clearAuth()
        
        KittenXLog("用户登出完成")
    }
    
    /// 用户登出（调用后端接口）
    /// 先调用退出登录接口，然后清除所有用户信息和token
    /// - Parameters:
    ///   - success: 成功回调
    ///   - failure: 失败回调（接口调用失败时回调，但本地数据仍会清除）
    func logoutWithSuccess(_ success: @escaping () -> Void, failure: @escaping (Error) -> Void) {
        // 先调用退出登录接口
        NetworkManager.shared.POST(UserAPI.logout, parameters: nil, success: { responseObject in
            KittenXLog("退出登录接口调用成功: \(responseObject)")
            
            // 只有接口调用成功，才清除本地数据
            self.logout()
            
            success()
        }, failure: { error in
            KittenXError("退出登录接口调用失败: \(error.localizedDescription)")
            
            // 接口调用失败，不清除本地数据，只回调失败
            failure(error)
        })
    }
    
    /// 快速登录（IMEI登录）
    /// - Parameters:
    ///   - username: IMEI（设备UUID）
    ///   - signature: 签名（IMEI + login_imei_salt 的 Base64 编码）
    ///   - success: 成功回调，返回token信息
    ///   - failure: 失败回调
    func quickLogin(username: String, signature: String, success: @escaping ([String: Any]) -> Void, failure: @escaping (Error) -> Void) {
        // 构建请求参数
        var parameters: [String: Any] = [:]
        if !username.isEmpty {
            parameters["username"] = username
        }
        if !signature.isEmpty {
            parameters["signature"] = signature
        }
        
        // 快速登录接口使用Basic认证
        NetworkManager.shared.setBasicAuth()
        
        KittenXLog("快速登录请求参数: \(parameters)")
        
        NetworkManager.shared.POST(UserAPI.loginQuick, parameters: parameters, success: { responseObject in
            KittenXLog("快速登录成功: \(responseObject)")
            
            // 解析token信息
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [String: Any] else {
                let error = NSError(domain: "QuickLoginError", code: -1001, userInfo: [NSLocalizedDescriptionKey: "登录响应数据格式错误"])
                failure(error)
                return
            }
            
            success(data)
        }, failure: { error in
            KittenXError("快速登录失败: \(error.localizedDescription)")
            failure(error)
        })
    }
    
    // MARK: - Current User Info
    
    /// 获取当前用户信息（UserInfoModel）
    /// - Returns: 用户信息模型，如果不存在返回nil
    func getCurrentUserInfo() -> UserInfoModel? {
        guard let userInfoDict = getUserInfo() else {
            return nil
        }
        
        // 将字典转换为UserInfoModel
        // 由于UserInfoModel实现了Codable，我们可以使用JSONDecoder
        guard let jsonData = try? JSONSerialization.data(withJSONObject: userInfoDict, options: []),
              let userInfo = try? JSONDecoder().decode(UserInfoModel.self, from: jsonData) else {
            KittenXError("用户信息解析失败")
            return nil
        }
        
        return userInfo
    }
    
    /// 刷新当前用户信息
    /// - Parameters:
    ///   - success: 成功回调，返回UserInfoModel
    ///   - failure: 失败回调
    func refreshCurrentUserInfo(success: @escaping (UserInfoModel) -> Void, failure: ((Error) -> Void)?) {
        NetworkManager.shared.GET(UserAPI.userInfo, parameters: nil, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0,
                  let data = dict["data"] as? [String: Any] else {
                let error = NSError(domain: "UserInfoError", code: -1001, userInfo: [NSLocalizedDescriptionKey: "获取用户信息失败"])
                failure?(error)
                return
            }
            
            // 保存用户信息
            self.saveUserInfo(data)
            
            // 解析为UserInfoModel
            guard let jsonData = try? JSONSerialization.data(withJSONObject: data, options: []),
                  let userInfo = try? JSONDecoder().decode(UserInfoModel.self, from: jsonData) else {
                let error = NSError(domain: "UserInfoError", code: -1002, userInfo: [NSLocalizedDescriptionKey: "用户信息解析失败"])
                failure?(error)
                return
            }
            
            KittenXLog("刷新用户信息成功")
            success(userInfo)
        }, failure: { error in
            KittenXError("刷新用户信息失败: \(error.localizedDescription)")
            failure?(error)
        })
    }
}

