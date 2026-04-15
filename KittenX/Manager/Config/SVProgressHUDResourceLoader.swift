//
//  SVProgressHUDResourceLoader.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation
import UIKit
import SVProgressHUD
import ObjectiveC.runtime

/// SVProgressHUD 资源加载器
/// 用于解决 SVProgressHUD 资源包加载问题
class SVProgressHUDResourceLoader {
    
    /// 单例实例
    static let shared = SVProgressHUDResourceLoader()
    
    private init() {
        setupResourceLoader()
    }
    
    /// 设置资源加载器
    private func setupResourceLoader() {
        // 注意：由于SVProgressHUD是第三方库，Method Swizzling可能不稳定
        // 这里提供一个备用方案，直接提供资源加载方法
        // 如果需要使用Method Swizzling，需要在AppDelegate中调用
        KittenXLog("SVProgressHUDResourceLoader 已初始化")
    }
    
    /// 获取SVProgressHUD资源包
    /// - Returns: 资源包
    static func getSVProgressHUDBundle() -> Bundle {
        // 方式1: 从 SVProgressHUD 类获取
        let bundle = Bundle(for: SVProgressHUD.self)
        if let url = bundle.url(forResource: "SVProgressHUD", withExtension: "bundle"),
           let resourceBundle = Bundle(url: url) {
            KittenXLog("✅ 成功从 SVProgressHUD 类获取资源包")
            return resourceBundle
        }
        
        // 方式2: 从主包获取
        if let url = Bundle.main.url(forResource: "SVProgressHUD", withExtension: "bundle"),
           let resourceBundle = Bundle(url: url) {
            KittenXLog("✅ 成功从主包获取资源包")
            return resourceBundle
        }
        
        // 方式3: 使用文件系统路径
        if let bundlePath = Bundle.main.path(forResource: "SVProgressHUD", ofType: "bundle"),
           let bundle = Bundle(path: bundlePath) {
            KittenXLog("✅ 成功从文件系统路径获取资源包")
            return bundle
        }
        
        // 方式4: 尝试从 Pods 目录获取
        if let podsPath = Bundle.main.path(forResource: "SVProgressHUD", ofType: "bundle", inDirectory: "Pods/SVProgressHUD/SVProgressHUD"),
           let bundle = Bundle(path: podsPath) {
            KittenXLog("✅ 成功从 Pods 目录获取资源包")
            return bundle
        }
        
        // 方式5: 直接返回主包，避免 nil URL 问题
        KittenXLog("⚠️ 无法找到 SVProgressHUD.bundle，返回主包")
        return Bundle.main
    }
    
    /// 获取图片
    /// - Parameter name: 图片名称
    /// - Returns: 图片对象
    static func imageNamed(_ name: String) -> UIImage? {
        let bundle = getSVProgressHUDBundle()
        let image = UIImage(named: name, in: bundle, compatibleWith: nil)
        
        if image == nil {
            // 如果从资源包获取失败，尝试从主包获取
            let mainImage = UIImage(named: name)
            if mainImage != nil {
                KittenXLog("⚠️ 从主包获取图片: \(name)")
            } else {
                KittenXError("❌ 无法获取图片: \(name)")
            }
            return mainImage
        } else {
            KittenXLog("✅ 成功获取图片: \(name)")
        }
        
        return image
    }
}


