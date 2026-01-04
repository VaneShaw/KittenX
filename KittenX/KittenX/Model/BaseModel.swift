//
//  BaseModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 模型基类协议
/// 提供JSON序列化、字典转换等基础功能
protocol BaseModelProtocol: Codable {
    /// 验证模型数据是否有效
    func isValid() -> Bool
    
    /// 获取验证错误信息
    func validationErrors() -> [String]
}

/// 模型基类扩展
extension BaseModelProtocol {
    /// 默认验证实现
    func isValid() -> Bool {
        return validationErrors().isEmpty
    }
    
    /// 默认验证错误实现
    func validationErrors() -> [String] {
        return []
    }
}

/// 模型工具类
struct ModelHelper {
    /// 通过字典初始化模型
    /// - Parameters:
    ///   - type: 模型类型
    ///   - dictionary: 字典数据
    /// - Returns: 模型实例
    static func model<T: Decodable>(_ type: T.Type, from dictionary: [String: Any]) -> T? {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: dictionary, options: []) else {
            KittenXError("Invalid dictionary for model initialization")
            return nil
        }
        
        return model(type, from: jsonData)
    }
    
    /// 通过JSON字符串初始化模型
    /// - Parameters:
    ///   - type: 模型类型
    ///   - jsonString: JSON字符串
    /// - Returns: 模型实例
    static func model<T: Decodable>(_ type: T.Type, from jsonString: String) -> T? {
        guard let jsonData = jsonString.data(using: .utf8) else {
            KittenXError("Empty JSON string for model initialization")
            return nil
        }
        
        return model(type, from: jsonData)
    }
    
    /// 通过JSON数据初始化模型
    /// - Parameters:
    ///   - type: 模型类型
    ///   - jsonData: JSON数据
    /// - Returns: 模型实例
    static func model<T: Decodable>(_ type: T.Type, from jsonData: Data) -> T? {
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(type, from: jsonData)
        } catch {
            KittenXError("Failed to decode model: \(error.localizedDescription)")
            return nil
        }
    }
    
    /// 转换为字典
    /// - Parameter model: 模型实例
    /// - Returns: 字典对象
    static func toDictionary<T: Encodable>(_ model: T) -> [String: Any] {
        do {
            let jsonData = try JSONEncoder().encode(model)
            guard let dictionary = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] else {
                KittenXError("模型转换为字典失败：JSON对象不是字典类型")
                return [:]
            }
            return dictionary
        } catch {
            KittenXError("模型转换为字典失败: \(error.localizedDescription)")
            return [:]
        }
    }
    
    /// 转换为JSON字符串
    /// - Parameter model: 模型实例
    /// - Returns: JSON字符串
    static func toJSONString<T: Encodable>(_ model: T) -> String {
        guard let jsonData = try? JSONEncoder().encode(model),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            return "{}"
        }
        return jsonString
    }
    
    /// 转换为JSON数据
    /// - Parameter model: 模型实例
    /// - Returns: JSON数据
    static func toJSONData<T: Encodable>(_ model: T) -> Data {
        return (try? JSONEncoder().encode(model)) ?? Data()
    }
    
    /// 字典数组转模型数组
    /// - Parameters:
    ///   - type: 模型类型
    ///   - dictionaryArray: 字典数组
    /// - Returns: 模型数组
    static func modelArray<T: Decodable>(_ type: T.Type, from dictionaryArray: [[String: Any]]) -> [T] {
        return dictionaryArray.compactMap { model(type, from: $0) }
    }
    
    /// 模型数组转字典数组
    /// - Parameter modelArray: 模型数组
    /// - Returns: 字典数组
    static func dictionaryArray<T: Encodable>(from modelArray: [T]) -> [[String: Any]] {
        return modelArray.map { toDictionary($0) }
    }
    
    /// 模型数组转JSON字符串
    /// - Parameter modelArray: 模型数组
    /// - Returns: JSON字符串
    static func jsonString<T: Encodable>(from modelArray: [T]) -> String {
        guard let jsonData = try? JSONEncoder().encode(modelArray),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            return "[]"
        }
        return jsonString
    }
}

