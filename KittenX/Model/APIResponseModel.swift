//
//  APIResponseModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// API响应模型基类
/// 用于处理服务器返回的通用响应格式
struct APIResponseModel<T: Codable>: Codable {
    /// 响应码
    var code: Int
    
    /// 响应消息
    var message: String?
    
    /// 提示类型
    var promptType: String?
    
    /// 响应数据（泛型）
    var data: T?
    
    /// 时间戳
    var timestamp: String?
    
    /// 请求ID
    var requestId: String?
    
    /// 检查响应是否成功
    var isSuccess: Bool {
        return code == ResponseCode.success
    }
    
    /// 获取错误信息
    var errorMessage: String? {
        if isSuccess {
            return nil
        }
        
        if let message = message, !message.isEmpty {
            return message
        }
        
        // 根据错误码返回默认错误信息
        switch code {
        case ResponseCode.error:
            return "未知错误"
        case ResponseCode.tokenExpired:
            return "登录已过期，请重新登录"
        default:
            return "请求失败 (错误码: \(code))"
        }
    }
    
    /// 获取数据字典
    var dataDictionary: [String: Any] {
        guard let data = data else {
            return [:]
        }
        
        if let dict = data as? [String: Any] {
            return dict
        }
        
        // 尝试将Codable转换为字典
        return ModelHelper.toDictionary(data)
    }
    
    /// 获取数据数组
    var dataArray: [[String: Any]] {
        guard let data = data else {
            return []
        }
        
        if let array = data as? [[String: Any]] {
            return array
        }
        
        // 尝试将Codable数组转换为字典数组
        if let array = data as? [Any] {
            return array.compactMap { item in
                if let dict = item as? [String: Any] {
                    return dict
                }
                return nil
            }
        }
        
        return []
    }
    
    /// 获取数据字符串
    var dataString: String {
        guard let data = data else {
            return ""
        }
        
        if let string = data as? String {
            return string
        }
        
        return ""
    }
}

/// API响应模型（数据为Any类型，用于动态解析）
struct APIResponseAnyModel: Codable {
    /// 响应码
    var code: Int
    
    /// 响应消息
    var message: String?
    
    /// 提示类型
    var promptType: String?
    
    /// 响应数据（Any类型）
    var data: AnyCodable?
    
    /// 时间戳
    var timestamp: String?
    
    /// 请求ID
    var requestId: String?
    
    /// 检查响应是否成功
    var isSuccess: Bool {
        return code == ResponseCode.success
    }
    
    /// 获取错误信息
    var errorMessage: String? {
        if isSuccess {
            return nil
        }
        
        if let message = message, !message.isEmpty {
            return message
        }
        
        // 根据错误码返回默认错误信息
        switch code {
        case ResponseCode.error:
            return "未知错误"
        case ResponseCode.tokenExpired:
            return "登录已过期，请重新登录"
        default:
            return "请求失败 (错误码: \(code))"
        }
    }
    
    /// 获取数据字典
    var dataDictionary: [String: Any] {
        guard let data = data else {
            return [:]
        }
        // 处理 NSNull 情况
        if data.value is NSNull {
            return [:]
        }
        return data.value as? [String: Any] ?? [:]
    }
    
    /// 获取数据数组
    var dataArray: [[String: Any]] {
        guard let data = data else {
            return []
        }
        // 处理 NSNull 情况
        if data.value is NSNull {
            return []
        }
        if let array = data.value as? [[String: Any]] {
            return array
        }
        return []
    }
    
    /// 获取数据字符串
    var dataString: String {
        guard let data = data else {
            return ""
        }
        // 处理 NSNull 情况
        if data.value is NSNull {
            return ""
        }
        if let string = data.value as? String {
            return string
        }
        return ""
    }
}

/// AnyCodable：用于处理动态类型的JSON数据
struct AnyCodable: Codable {
    let value: Any
    
    init(_ value: Any) {
        self.value = value
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        // 首先检查是否为 nil (null)
        if container.decodeNil() {
            // 对于 nil 值，使用 NSNull 作为占位符
            // 注意：由于 value 是 Any 类型，不能直接存储 nil，所以使用 NSNull
            value = NSNull()
            return
        }
        
        if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let string = try? container.decode(String.self) {
            value = string
        } else if let array = try? container.decode([AnyCodable].self) {
            value = array.map { $0.value }
        } else if let dictionary = try? container.decode([String: AnyCodable].self) {
            value = dictionary.mapValues { $0.value }
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "AnyCodable value cannot be decoded")
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        // 处理 NSNull
        if value is NSNull {
            try container.encodeNil()
            return
        }
        
        switch value {
        case let bool as Bool:
            try container.encode(bool)
        case let int as Int:
            try container.encode(int)
        case let double as Double:
            try container.encode(double)
        case let string as String:
            try container.encode(string)
        case let array as [Any]:
            let codableArray = array.map { AnyCodable($0) }
            try container.encode(codableArray)
        case let dictionary as [String: Any]:
            let codableDictionary = dictionary.mapValues { AnyCodable($0) }
            try container.encode(codableDictionary)
        default:
            throw EncodingError.invalidValue(value, EncodingError.Context(codingPath: container.codingPath, debugDescription: "AnyCodable value cannot be encoded"))
        }
    }
}

