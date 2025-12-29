//
//  SVProgressHUDConfig.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SVProgressHUD

/// SVProgressHUD配置类
class SVProgressHUDConfig {
    
    /// 配置SVProgressHUD的基本设置
    static func configureSVProgressHUD() {
        // 配置SVProgressHUD的基本设置
        SVProgressHUD.setDefaultStyle(.dark)
        SVProgressHUD.setDefaultMaskType(.none)
        SVProgressHUD.setMinimumDismissTimeInterval(1.0)
        SVProgressHUD.setDefaultAnimationType(.flat)
        SVProgressHUD.setRingThickness(2.0)
        SVProgressHUD.setRingRadius(18.0)
        SVProgressHUD.setRingNoTextRadius(24.0)
        
        // 设置字体
        SVProgressHUD.setFont(UIFont.systemFont(ofSize: 16))
        
        // 设置颜色
        SVProgressHUD.setForegroundColor(.white)
        SVProgressHUD.setBackgroundColor(UIColor(white: 0.0, alpha: 0.8))
        
        KittenXLog("SVProgressHUD 配置完成")
    }
    
    /// 测试SVProgressHUD是否能正常工作
    static func testSVProgressHUD() {
        // 测试SVProgressHUD是否能正常工作
        DispatchQueue.main.async {
            SVProgressHUD.show(withStatus: "测试中...")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                SVProgressHUD.dismiss()
                KittenXLog("SVProgressHUD 测试完成")
            }
        }
    }
}

