//
//  NetworkMacros.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

// MARK: - API版本
struct APIVersion {
    static let version = "1.0"
    static let versionV2 = "v2"
}

// MARK: - API基础地址（需要从HostEnvironmentManager获取）
struct APIBaseURL {
    // 注意：实际URL需要从HostEnvironmentManager获取，这里先定义结构
    static func baseURL() -> String {
        // TODO: 从HostEnvironmentManager获取
        return "https://api.kittenx.ai"
    }
    
    static func baseURLV2() -> String {
        return "\(baseURL())/\(APIVersion.versionV2)"
    }
}

// MARK: - 用户相关接口
struct UserAPI {
    static let loginAccount = "\(APIBaseURL.baseURL())/user/login/account"
    static let loginQuick = "\(APIBaseURL.baseURL())/user/login/quick"
    static let loginApple = "\(APIBaseURL.baseURL())/user/login/apple"
    static let logout = "\(APIBaseURL.baseURL())/user/logout"
    static let refreshToken = "\(APIBaseURL.baseURL())/user/refresh/token"
    static let userInfo = "\(APIBaseURL.baseURL())/user/info"
    static let deleteUser = "\(APIBaseURL.baseURL())/user/del/user"
    static let getUserSignList = "\(APIBaseURL.baseURL())/user/task/getUserSignList"
    static let everydaySignIn = "\(APIBaseURL.baseURL())/user/task/everyday/signIn"
}

// MARK: - 服务器相关接口
struct ServerAPI {
    static let getAppConfig = "\(APIBaseURL.baseURL())/server/getAppConfig"
    static let getChannelByAdjust = "\(APIBaseURL.baseURL())/server/getChannelByAdjust"
    static let addAdjustEvent = "\(APIBaseURL.baseURL())/server/addAdjustEvent"
}

// MARK: - 素材广场相关接口
struct MaterialAPI {
    static let typeList = "\(APIBaseURL.baseURL())/aitool/getMaterialTypeList"
    static let list = "\(APIBaseURL.baseURL())/aitool/getMaterialList"
    static let detail = "\(APIBaseURL.baseURL())/aitool/getMaterialById"
    static let favoriteAdd = "\(APIBaseURL.baseURL())/aitool/favoriteMaterial"
    static let report = "\(APIBaseURL.baseURL())/aitool/reportMaterial"
    static let awsUpload = "\(APIBaseURL.baseURL())/oss/upload/aws"
    static let generateCreate = "\(APIBaseURL.baseURL())/aitool/generateCreate"
    static let taskList = "\(APIBaseURL.baseURL())/aitool/getCreateByIds"
    static let createList = "\(APIBaseURL.baseURL())/aitool/getCreateList"
    static let deleteCreate = "\(APIBaseURL.baseURL())/aitool/deleteCreate"
    static let favoriteList = "\(APIBaseURL.baseURL())/aitool/getFavoriteMaterialList"
    static let checkSurplusMxd = "\(APIBaseURL.baseURL())/aitool/checkSurplusMxd"
    static let workOrderSubmit = "\(APIBaseURL.baseURL())/workOrder/submit"
}

// MARK: - 支付相关接口
struct PayAPI {
    static let rechargeList = "\(APIBaseURL.baseURL())/pay/rechargeList"
    static let budgetList = "\(APIBaseURL.baseURL())/user/getUserBudgetList"
    static let vipList = "\(APIBaseURL.baseURL())/pay/vipList"
    static let buyVip = "\(APIBaseURL.baseURL())/pay/buy/vip"
    static let appleVerify = "\(APIBaseURL.baseURL())/pay/applePay/verify"
}

// MARK: - 网络请求参数
struct NetworkTimeout {
    static let request: TimeInterval = 30.0
    static let upload: TimeInterval = 60.0
    static let download: TimeInterval = 120.0
}

// MARK: - 请求头字段
struct HeaderField {
    static let contentType = "Content-Type"
    static let authorization = "Authorization"
    static let userAgent = "User-Agent"
    static let accept = "Accept"
    static let acceptLanguage = "Accept-Language"
    static let appVersion = "App-Version"
    static let systemName = "System-Name"
    static let systemVersion = "System-Version"
    static let deviceId = "Device-Id"
    static let deviceModel = "Device-Model"
    static let apiVersion = "Api-Version"
    static let channel = "channel"
    static let effectiveIMEI = "Effective-imei"
    static let equipmentBrand = "Equipment-brand"
    static let versionName = "versionName"
    static let versionCode = "versionCode"
    static let idfa = "idfa"
    static let adid = "adid"
}

// MARK: - 内容类型
struct ContentType {
    static let json = "application/json"
    static let form = "application/x-www-form-urlencoded"
    static let multipart = "multipart/form-data"
}

// MARK: - HTTP状态码
struct HTTPStatusCode {
    static let success = 200
    static let created = 201
    static let badRequest = 400
    static let unauthorized = 401
    static let forbidden = 403
    static let notFound = 404
    static let internalError = 500
}

// MARK: - 响应码
struct ResponseCode {
    static let success = 0
    static let error = -1
    static let tokenExpired = 1  // Token失效
}

// MARK: - 语言相关
struct LanguageCode {
    static let zhCN = "zh_CN"
    static let enUS = "en_US"
    static let zhTW = "zh_TW"
}

// MARK: - 系统信息
struct SystemInfo {
    static let systemName = "ios"
    static let equipmentBrand = "Apple"
    static let packageName = "kittenx"  // 与OC版本区分
}

