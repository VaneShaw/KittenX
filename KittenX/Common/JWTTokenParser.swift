//
//  JWTTokenParser.swift
//  KittenX
//
//  Created for debugging Apple Sign In identityToken
//

import Foundation

// MARK: - 测试方法（用于调试）
extension JWTTokenParser {
    /// 测试对比两个 token（可以在调试时调用）
    static func testCompareTokens() {
        let token1 = "eyJraWQiOiJhVmVIRmFXeEFaIiwiYWxnIjoiUlMyNTYifQ.eyJpc3MiOiJodHRwczovL2FwcGxlaWQuYXBwbGUuY29tIiwiYXVkIjoiY29tLmJ1bm55eC5haSIsImV4cCI6MTc2OTMxMDU3NiwiaWF0IjoxNzY5MjI0MTc2LCJzdWIiOiIwMDExODYuMGJjODBiYmU3YmE3NDhiZjkwOWM3YTRiMzA2OTZjNTguMDMwOSIsImNfaGFzaCI6InIyOW44a0paNmtoQTJWNXdxTnZ5UmciLCJhdXRoX3RpbWUiOjE3NjkyMjQxNzYsInRyYW5zZmVyX3N1YiI6IjAwMTE4Ni5yMzA1NmY2Y2ViMzk0NDMyYTgzMmQwZWIwYzFjMTlmM2EiLCJub25jZV9zdXBwb3J0ZWQiOnRydWV9.RgWxLvGSa-LGdLUW7ggoD86Lkpmd-Cj87SWRCtOiDZWKvyEjB8DSFtvMLNIaUFqHTy9JTv91YQJWyxfBSHUtaasQITpqyVjxZnj0OLhLRToQdA6pYPupjvHaruOPxcmZoqg_c0ADdP495znTNlNGt4gV8Wn7kOa3idyr1o-hgXDcQm57nFgiyoFYFTsDejncqdAgt1wT2em-PTtGbrXXmX-WsRoqf2hTxLWWY7jX4d7tpKhQ96Qt2lf5uaH9uxutYKigl2CqGZPpiXf_ogvP6ZTbHDNLCZSwSkxxUcP4wJqONBcjQ781hWHIvcfLZSereH5jxRK7VtT77ich4JoNtg"
        let token2 = "eyJraWQiOiJhVmVIRmFXeEFaIiwiYWxnIjoiUlMyNTYifQ.eyJpc3MiOiJodHRwczovL2FwcGxlaWQuYXBwbGUuY29tIiwiYXVkIjoiY29tLmJ1bm55eC5haSIsImV4cCI6MTc2OTMxMDU3NiwiaWF0IjoxNzY5MjI0MTc2LCJzdWIiOiIwMDExODYuMGJjODBiYmU3YmE3NDhiZjkwOWM3YTRiMzA2OTZjNTguMDMwOSIsImNfaGFzaCI6InIyOW44a0paNmtoQTJWNXdxTnZ5UmciLCJhdXRoX3RpbWUiOjE3NjkyMjQxNzYsInRyYW5zZmVyX3N1YiI6IjAwMTE4Ni5yMzA1NmY2Y2ViMzk0NDMyYTgzMmQwZWIwYzFjMTlmM2EiLCJub25jZV9zdXBwb3J0ZWQiOnRydWV9.RgWxLvGSa-LGdLUW7ggoD86Lkpmd-Cj87SWRCtOiDZWKvyEjB8DSFtvMLNIaUFqHTy9JTv91YQJWyxfBSHUtaasQITpqyVjxZnj0OLhLRToQdA6pYPupjvHaruOPxcmZoqg_c0ADdP495znTNlNGt4gV8Wn7kOa3idyr1o-hgXDcQm57nFgiyoFYFTsDejncqdAgt1wT2em-PTtGbrXXmX-WsRoqf2hTxLWWY7jX4d7tpKhQ96Qt2lf5uaH9uxutYKigl2CqGZPpiXf_ogvP6ZTbHDNLCZSwSkxxUcP4wJqONBcjQ781hWHIvcfLZSereH5jxRK7VtT77ich4JoNtg"
        
        // 先检查字符串是否完全相同
        if token1 == token2 {
            KittenXLog("⚠️⚠️⚠️ 两个 token 字符串完全相同！")
        } else {
            KittenXLog("✅ 两个 token 字符串不同")
        }
        
        // 解析并对比
        let comparison = compare(token1, token2)
        KittenXLog(comparison)
    }
}

/// JWT Token 解析工具类
/// 用于解析和对比 Apple Sign In 返回的 identityToken
class JWTTokenParser {
    
    /// JWT Token 信息结构
    struct JWTInfo {
        let header: [String: Any]?
        let payload: [String: Any]?
        let signature: String?
        
        /// App ID (audience)
        var audience: String? {
            return payload?["aud"] as? String
        }
        
        /// 用户ID (subject)
        var subject: String? {
            return payload?["sub"] as? String
        }
        
        /// 发行者 (issuer)
        var issuer: String? {
            return payload?["iss"] as? String ?? "未知"
        }
        
        /// 过期时间
        var expirationDate: Date? {
            guard let exp = payload?["exp"] as? TimeInterval else { return nil }
            return Date(timeIntervalSince1970: exp)
        }
        
        /// 签发时间
        var issuedAtDate: Date? {
            guard let iat = payload?["iat"] as? TimeInterval else { return nil }
            return Date(timeIntervalSince1970: iat)
        }
        
        /// 是否已过期
        var isExpired: Bool {
            guard let expDate = expirationDate else { return false }
            return expDate < Date()
        }
        
        /// 格式化输出所有信息
        func formattedDescription() -> String {
            var desc = "=== JWT Token 信息 ===\n"
            
            if let aud = audience {
                desc += "App ID (aud): \(aud)\n"
            }
            
            if let sub = subject {
                desc += "用户ID (sub): \(sub)\n"
            }
            
            desc += "发行者 (iss): \(issuer)\n"
            
            if let expDate = expirationDate {
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                desc += "过期时间 (exp): \(formatter.string(from: expDate)) (\(expDate.timeIntervalSince1970))\n"
                desc += "是否已过期: \(isExpired ? "是" : "否")\n"
            }
            
            if let iatDate = issuedAtDate {
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                desc += "签发时间 (iat): \(formatter.string(from: iatDate)) (\(iatDate.timeIntervalSince1970))\n"
            }
            
            if let payload = payload {
                desc += "\n完整 Payload:\n"
                if let jsonData = try? JSONSerialization.data(withJSONObject: payload, options: .prettyPrinted),
                   let jsonString = String(data: jsonData, encoding: .utf8) {
                    desc += jsonString
                }
            }
            
            return desc
        }
    }
    
    /// 解析 JWT Token
    /// - Parameter token: JWT token 字符串
    /// - Returns: JWTInfo 对象，如果解析失败返回 nil
    static func parse(_ token: String) -> JWTInfo? {
        // JWT 格式：header.payload.signature
        let parts = token.components(separatedBy: ".")
        
        guard parts.count == 3 else {
            KittenXError("JWT Token 格式错误：应该有3部分，实际有\(parts.count)部分")
            return nil
        }
        
        let headerPart = parts[0]
        let payloadPart = parts[1]
        let signaturePart = parts[2]
        
        // 解析 Header
        var header: [String: Any]?
        if let headerData = base64URLDecode(headerPart),
           let headerDict = try? JSONSerialization.jsonObject(with: headerData) as? [String: Any] {
            header = headerDict
        }
        
        // 解析 Payload
        var payload: [String: Any]?
        if let payloadData = base64URLDecode(payloadPart),
           let payloadDict = try? JSONSerialization.jsonObject(with: payloadData) as? [String: Any] {
            payload = payloadDict
        }
        
        return JWTInfo(header: header, payload: payload, signature: signaturePart)
    }
    
    /// Base64 URL 解码（JWT 使用 URL-safe Base64）
    /// - Parameter string: Base64 URL 编码的字符串
    /// - Returns: 解码后的 Data
    static func base64URLDecode(_ string: String) -> Data? {
        // JWT 使用 URL-safe Base64，需要将 - 替换为 +，_ 替换为 /
        var base64 = string
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        
        // 添加必要的 padding
        let remainder = base64.count % 4
        if remainder > 0 {
            base64.append(String(repeating: "=", count: 4 - remainder))
        }
        
        return Data(base64Encoded: base64)
    }
    
    /// 对比两个 JWT Token
    /// - Parameters:
    ///   - token1: 第一个 token（通常是 KittenX）
    ///   - token2: 第二个 token（通常是 Bunnyx）
    /// - Returns: 对比结果描述
    static func compare(_ token1: String, _ token2: String) -> String {
        guard let info1 = parse(token1),
              let info2 = parse(token2) else {
            return "无法解析 token，无法对比"
        }
        
        var result = "=== JWT Token 对比结果 ===\n\n"
        
        // 对比 App ID (aud)
        if let aud1 = info1.audience, let aud2 = info2.audience {
            if aud1 == aud2 {
                result += "⚠️ App ID (aud) 相同: \(aud1)\n"
                result += "   这说明两个项目使用了相同的 App ID 配置！\n"
            } else {
                result += "✅ App ID (aud) 不同:\n"
                result += "   Token1: \(aud1)\n"
                result += "   Token2: \(aud2)\n"
            }
        }
        
        // 对比用户ID (sub)
        if let sub1 = info1.subject, let sub2 = info2.subject {
            if sub1 == sub2 {
                result += "✅ 用户ID (sub) 相同: \(sub1)（这是正常的，因为是同一个用户）\n"
            } else {
                result += "⚠️ 用户ID (sub) 不同:\n"
                result += "   Token1: \(sub1)\n"
                result += "   Token2: \(sub2)\n"
            }
        }
        
        // 对比发行者 (iss)
        if info1.issuer == info2.issuer {
            result += "✅ 发行者 (iss) 相同: \(info1.issuer)（这是正常的）\n"
        } else {
            result += "⚠️ 发行者 (iss) 不同:\n"
            result += "   Token1: \(info1.issuer)\n"
            result += "   Token2: \(info2.issuer)\n"
        }
        
        // 对比过期时间
        if let exp1 = info1.expirationDate, let exp2 = info2.expirationDate {
            if abs(exp1.timeIntervalSince(exp2)) < 60 {
                result += "✅ 过期时间 (exp) 相近（这是正常的）\n"
            } else {
                result += "⚠️ 过期时间 (exp) 差异较大:\n"
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                result += "   Token1: \(formatter.string(from: exp1))\n"
                result += "   Token2: \(formatter.string(from: exp2))\n"
            }
        }
        
        // 完整信息
        result += "\n=== Token1 详细信息 ===\n"
        result += info1.formattedDescription()
        result += "\n\n=== Token2 详细信息 ===\n"
        result += info2.formattedDescription()
        
        return result
    }
    
    /// 打印 JWT Token 的详细信息（用于调试）
    /// - Parameter token: JWT token 字符串
    static func printDetails(_ token: String, prefix: String = "") {
        // 先检查 token 格式
        let parts = token.components(separatedBy: ".")
        KittenXLog("\(prefix)JWT Token 部分数量: \(parts.count)")
        
        guard parts.count == 3 else {
            KittenXError("\(prefix)JWT Token 格式错误：应该有3部分，实际有\(parts.count)部分")
            KittenXError("\(prefix)Token 前100字符: \(token.prefix(100))")
            return
        }
        
        // 尝试解析
        guard let info = parse(token) else {
            KittenXError("\(prefix)无法解析 JWT Token")
            // 尝试手动解码 payload 部分用于调试
            let payloadPart = parts[1]
            KittenXLog("\(prefix)Payload 部分长度: \(payloadPart.count)")
            KittenXLog("\(prefix)Payload 前50字符: \(payloadPart.prefix(50))")
            
            // 尝试多种解码方式
            if let data1 = base64URLDecode(payloadPart) {
                KittenXLog("\(prefix)Base64URL 解码成功，数据长度: \(data1.count)")
                if let str = String(data: data1, encoding: .utf8) {
                    KittenXLog("\(prefix)Payload 字符串: \(str)")
                }
            } else {
                KittenXError("\(prefix)Base64URL 解码失败")
            }
            
            // 尝试标准 Base64 解码
            if let data2 = Data(base64Encoded: payloadPart) {
                KittenXLog("\(prefix)标准 Base64 解码成功，数据长度: \(data2.count)")
                if let str = String(data: data2, encoding: .utf8) {
                    KittenXLog("\(prefix)Payload 字符串（标准Base64）: \(str)")
                }
            }
            
            return
        }
        
        KittenXLog("\(prefix)=== JWT Token 详细信息 ===")
        
        // 检查 payload 是否存在
        if info.payload == nil {
            KittenXError("\(prefix)⚠️ Payload 解析失败，无法获取信息")
        } else {
            KittenXLog("\(prefix)✅ Payload 解析成功")
        }
        
        // 打印 aud
        if let aud = info.audience {
            KittenXLog("\(prefix)✅ App ID (aud): \(aud)")
        } else {
            KittenXError("\(prefix)⚠️ App ID (aud) 不存在或解析失败")
            if let payload = info.payload {
                KittenXLog("\(prefix)Payload 中的所有键: \(payload.keys.joined(separator: ", "))")
            }
        }
        
        // 打印 sub
        if let sub = info.subject {
            KittenXLog("\(prefix)✅ 用户ID (sub): \(sub)")
        } else {
            KittenXLog("\(prefix)⚠️ 用户ID (sub) 不存在")
        }
        
        KittenXLog("\(prefix)发行者 (iss): \(info.issuer)")
        
        if let expDate = info.expirationDate {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            KittenXLog("\(prefix)过期时间 (exp): \(formatter.string(from: expDate))")
            KittenXLog("\(prefix)是否已过期: \(info.isExpired ? "是" : "否")")
        } else {
            KittenXLog("\(prefix)⚠️ 过期时间 (exp) 不存在")
        }
        
        if let iatDate = info.issuedAtDate {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            KittenXLog("\(prefix)签发时间 (iat): \(formatter.string(from: iatDate))")
        } else {
            KittenXLog("\(prefix)⚠️ 签发时间 (iat) 不存在")
        }
        
        // 打印完整 payload
        if let payload = info.payload {
            KittenXLog("\(prefix)完整 Payload 键值对:")
            for (key, value) in payload {
                KittenXLog("\(prefix)  \(key): \(value)")
            }
            
            // 也打印格式化的 JSON
            if let jsonData = try? JSONSerialization.data(withJSONObject: payload, options: .prettyPrinted),
               let jsonString = String(data: jsonData, encoding: .utf8) {
                KittenXLog("\(prefix)完整 Payload (JSON格式):\n\(jsonString)")
            }
        } else {
            KittenXError("\(prefix)⚠️ 无法获取 Payload 数据")
        }
    }
}
