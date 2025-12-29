//
//  MainTabBarController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// 主TabBar控制器
class MainTabBarController: UITabBarController {
    
    /// 之前选中的索引
    private var previousSelectedIndex: Int = 0
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTabBarAppearance()
        setupViewControllers()
        
        delegate = self
        previousSelectedIndex = 0
        
        // 检查版本更新和签到弹窗
        checkVersionUpdateAndMaybeShowSign()
    }
    
    // MARK: - Setup
    
    private func setupTabBarAppearance() {
        // 设置TabBar背景色为黑色
        tabBar.backgroundColor = .black
        
        // 设置选中和未选中的文字颜色
        tabBar.tintColor = UIColor(red: 0.0, green: 0.7, blue: 0.3, alpha: 1.0) // 绿色
        tabBar.unselectedItemTintColor = UIColor(white: 0.6, alpha: 1.0) // 浅灰色
        
        // 设置TabBar样式
        if #available(iOS 13.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .black
            
            // 设置选中状态的文字颜色
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(red: 0.0, green: 0.7, blue: 0.3, alpha: 1.0)
            ]
            
            // 设置未选中状态的文字颜色
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor(white: 0.6, alpha: 1.0)
            ]
            
            tabBar.standardAppearance = appearance
            if #available(iOS 15.0, *) {
                tabBar.scrollEdgeAppearance = appearance
            }
        }
    }
    
    private func setupViewControllers() {
        // 创建首页控制器并包裹导航
        let homeVC = HomeViewController()
        let homeNav = UINavigationController(rootViewController: homeVC)
        homeNav.setNavigationBarHidden(true, animated: false)
        let homeDefaultImage = UIImage(named: "tabbar_home_default")?.withRenderingMode(.alwaysOriginal)
        let homeSelectedImage = UIImage(named: "tabbar_home_selected")?.withRenderingMode(.alwaysOriginal)
        homeNav.tabBarItem = UITabBarItem(title: nil, image: resizeTabBarImage(homeDefaultImage), selectedImage: resizeTabBarImage(homeSelectedImage))
        
        // 创建热门控制器并包裹导航
        let hotVC = HotViewController()
        let hotNav = UINavigationController(rootViewController: hotVC)
        hotNav.setNavigationBarHidden(true, animated: false)
        let hotDefaultImage = UIImage(named: "tabbar_hot_default")?.withRenderingMode(.alwaysOriginal)
        let hotSelectedImage = UIImage(named: "tabbar_hot_selected")?.withRenderingMode(.alwaysOriginal)
        hotNav.tabBarItem = UITabBarItem(title: nil, image: resizeTabBarImage(hotDefaultImage), selectedImage: resizeTabBarImage(hotSelectedImage))
        
        // 创建订阅控制器并包裹导航
        let subscriptionVC = SubscriptionViewController()
        let subNav = UINavigationController(rootViewController: subscriptionVC)
        subNav.setNavigationBarHidden(true, animated: false)
        let subDefaultImage = UIImage(named: "tabbar_Subscribe_default")?.withRenderingMode(.alwaysOriginal)
        let subSelectedImage = UIImage(named: "tabbar_Subscribe_selected")?.withRenderingMode(.alwaysOriginal)
        subNav.tabBarItem = UITabBarItem(title: nil, image: resizeTabBarImage(subDefaultImage), selectedImage: resizeTabBarImage(subSelectedImage))
        
        // TODO: 创建以下ViewController后取消注释
        
        // 创建我的控制器并包裹导航
        // let profileVC = ProfileViewController()
        // let profileNav = UINavigationController(rootViewController: profileVC)
        // profileNav.setNavigationBarHidden(true, animated: false)
        // let mineDefaultImage = UIImage(named: "tabbar_mine_default")?.withRenderingMode(.alwaysOriginal)
        // let mineSelectedImage = UIImage(named: "tabbar_mine_selected")?.withRenderingMode(.alwaysOriginal)
        // profileNav.tabBarItem = UITabBarItem(title: nil, image: resizeTabBarImage(mineDefaultImage), selectedImage: resizeTabBarImage(mineSelectedImage))
        
        // 创建我的控制器并包裹导航
        let profileVC = ProfileViewController()
        let profileNav = UINavigationController(rootViewController: profileVC)
        profileNav.setNavigationBarHidden(true, animated: false)
        let mineDefaultImage = UIImage(named: "tabbar_mine_default")?.withRenderingMode(.alwaysOriginal)
        let mineSelectedImage = UIImage(named: "tabbar_mine_selected")?.withRenderingMode(.alwaysOriginal)
        profileNav.tabBarItem = UITabBarItem(title: nil, image: resizeTabBarImage(mineDefaultImage), selectedImage: resizeTabBarImage(mineSelectedImage))
        
        // 设置视图控制器数组（所有Tab页面）
        viewControllers = [homeNav, hotNav, subNav, profileNav]
        
        // 默认选中首页
        selectedIndex = 0
    }
    
    /// 调整TabBar图标大小
    private func resizeTabBarImage(_ image: UIImage?) -> UIImage? {
        guard let image = image else {
            return nil
        }
        
        // UITabBarItem图标推荐大小：25x25pt
        let targetSize: CGFloat = 25.0
        let scale = UIScreen.main.scale
        
        // 如果图片已经是指定大小，直接返回（允许1pt的误差）
        if abs(image.size.width - targetSize) < 1.0 && abs(image.size.height - targetSize) < 1.0 {
            return image
        }
        
        // 调整图片大小，保持原始scale
        UIGraphicsBeginImageContextWithOptions(CGSize(width: targetSize, height: targetSize), false, scale)
        image.draw(in: CGRect(x: 0, y: 0, width: targetSize, height: targetSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        // 保持原始渲染模式
        return resizedImage?.withRenderingMode(.alwaysOriginal)
    }
    
    // MARK: - Version Update and Sign In
    
    /// 检查版本更新信息，如果有版本更新则先显示版本更新弹窗，关闭后再显示签到弹窗
    private func checkVersionUpdateAndMaybeShowSign() {
        // 获取应用配置
        guard let config = AppConfigManager.shared.getCachedConfig(),
              let appInfo = config["latest_app_info"] as? [String: Any],
              appInfo["app_version"] != nil else {
            // 没有版本更新，直接显示签到弹窗
            requestSignInfoAndMaybeShow()
            return
        }
        
        // TODO: 创建VersionUpdateDialog后实现版本更新弹窗
        // 有版本更新信息，先显示版本更新弹窗，等关闭后再显示签到弹窗
        // VersionUpdateDialog.show(appInfo: appInfo) { [weak self] in
        //     self?.requestSignInfoAndMaybeShow()
        // }
        
        // 暂时直接显示签到弹窗
        requestSignInfoAndMaybeShow()
    }
    
    /// 请求签到信息并可能显示签到弹窗
    private func requestSignInfoAndMaybeShow() {
        // TODO: 创建SignInDialog后实现签到弹窗
        // SignInDialog.show()
    }
}

// MARK: - UITabBarControllerDelegate

extension MainTabBarController: UITabBarControllerDelegate {
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        // 检查是否从订阅页（index 2）切换到我的页面（index 3）
        if previousSelectedIndex == 2 && tabBarController.selectedIndex == 3 {
            // TODO: 创建PaymentExceptionHandler后实现内购检测
            // PaymentExceptionHandler.shared.initialize()
            // PaymentExceptionHandler.shared.checkAndRecoverPendingOrder()
        }
        
        // 更新previousSelectedIndex
        previousSelectedIndex = tabBarController.selectedIndex
    }
}

