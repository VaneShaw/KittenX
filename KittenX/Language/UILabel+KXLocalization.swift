//
//  UILabel+KXLocalization.swift
//  KittenX
//
//  自动根据语言刷新 UILabel 文案
//

import UIKit
import ObjectiveC.runtime

private var kxLocalizedKeyKey: UInt8 = 0

extension UILabel {
    /// 本地化Key，设置后会自动根据当前语言设置 text 并在语言切换时刷新
    var kx_localizedKey: String? {
        get {
            return objc_getAssociatedObject(self, &kxLocalizedKeyKey) as? String
        }
        set {
            objc_setAssociatedObject(self, &kxLocalizedKeyKey, newValue, .OBJC_ASSOCIATION_COPY_NONATOMIC)
            
            // 设置key后立即更新text
            if let key = newValue {
                updateLocalizedText(key: key)
            }
            
            // 监听语言切换通知
            NotificationCenter.default.removeObserver(self, name: .languageDidChange, object: nil)
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(handleLanguageChange),
                name: .languageDidChange,
                object: nil
            )
        }
    }
    
    /// 更新本地化文本
    /// - Parameter key: 本地化key
    private func updateLocalizedText(key: String) {
        self.text = LocalString(key)
    }
    
    /// 处理语言切换通知
    @objc private func handleLanguageChange() {
        if let key = kx_localizedKey {
            updateLocalizedText(key: key)
        }
    }
    
    /// 移除观察者（在deinit时调用）
    func removeLocalizationObserver() {
        NotificationCenter.default.removeObserver(self, name: .languageDidChange, object: nil)
    }
}

