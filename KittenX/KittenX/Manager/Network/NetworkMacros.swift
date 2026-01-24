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

// MARK: - API基础地址（从HostEnvironmentManager获取）
struct APIBaseURL {
    /// 获取基础URL
    static func baseURL() -> String {
        return HostEnvironmentManager.shared.currentBaseURL
    }
    
    /// 获取V2版本的基础URL
    static func baseURLV2() -> String {
        return "\(baseURL())/\(APIVersion.versionV2)"
    }
}

// MARK: - 用户相关接口
struct UserAPI {
    static var loginAccount: String {
        return "\(APIBaseURL.baseURL())/user/login/account"
    }
    static var loginQuick: String {
        return "\(APIBaseURL.baseURL())/user/login/quick"
    }
    static var loginApple: String {
        return "\(APIBaseURL.baseURL())/user/login/apple"
    }
    static var logout: String {
        return "\(APIBaseURL.baseURL())/user/logout"
    }
    static var refreshToken: String {
        return "\(APIBaseURL.baseURL())/user/refresh/token"
    }
    static var userInfo: String {
        return "\(APIBaseURL.baseURL())/user/info"
    }
    static var deleteUser: String {
        return "\(APIBaseURL.baseURL())/user/del/user"
    }
    static var getUserSignList: String {
        return "\(APIBaseURL.baseURL())/user/task/getUserSignList"
    }
    static var everydaySignIn: String {
        return "\(APIBaseURL.baseURL())/user/task/everyday/signIn"
    }
}

// MARK: - 服务器相关接口
struct ServerAPI {
    static var getAppConfig: String {
        return "\(APIBaseURL.baseURL())/server/getAppConfig"
    }
    static var getChannelByAdjust: String {
        return "\(APIBaseURL.baseURL())/server/getChannelByAdjust"
    }
    static var addAdjustEvent: String {
        return "\(APIBaseURL.baseURL())/server/addAdjustEvent"
    }
}

// MARK: - 素材广场相关接口
struct MaterialAPI {
    static var typeList: String {
        return "\(APIBaseURL.baseURL())/aitool/getMaterialTypeList"
    }
    static var list: String {
        return "\(APIBaseURL.baseURL())/aitool/getMaterialList"
    }
    static var detail: String {
        return "\(APIBaseURL.baseURL())/aitool/getMaterialById"
    }
    static var favoriteAdd: String {
        return "\(APIBaseURL.baseURL())/aitool/favoriteMaterial"
    }
    static var report: String {
        return "\(APIBaseURL.baseURL())/aitool/reportMaterial"
    }
    static var awsUpload: String {
        return "\(APIBaseURL.baseURL())/oss/upload/aws"
    }
    static var generateCreate: String {
        return "\(APIBaseURL.baseURL())/aitool/generateCreate"
    }
    static var taskList: String {
        return "\(APIBaseURL.baseURL())/aitool/getCreateByIds"
    }
    static var createList: String {
        return "\(APIBaseURL.baseURL())/aitool/getCreateList"
    }
    static var deleteCreate: String {
        return "\(APIBaseURL.baseURL())/aitool/deleteCreate"
    }
    static var favoriteList: String {
        return "\(APIBaseURL.baseURL())/aitool/getFavoriteMaterialList"
    }
    static var checkSurplusMxd: String {
        return "\(APIBaseURL.baseURL())/aitool/checkSurplusMxd"
    }
    static var workOrderSubmit: String {
        return "\(APIBaseURL.baseURL())/workOrder/submit"
    }
}

// MARK: - 支付相关接口
struct PayAPI {
    static var rechargeList: String {
        return "\(APIBaseURL.baseURL())/pay/rechargeList"
    }
    static var budgetList: String {
        return "\(APIBaseURL.baseURL())/user/getUserBudgetList"
    }
    static var vipList: String {
        return "\(APIBaseURL.baseURL())/pay/vipList"
    }
    static var buyVip: String {
        return "\(APIBaseURL.baseURL())/pay/buy/vip"
    }
    static var appleVerify: String {
        return "\(APIBaseURL.baseURL())/pay/applePay/verify"
    }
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

