//
//  SceneDelegate.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import Adjust

@available(iOS 13.0, *)
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    private var hasScheduledNavigation = false
    
    /// 是否正在导航中（防止循环调用）
    private var isNavigating = false
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        
        // 重置订阅弹窗会话标记（每次app启动时重置）
        SubscriptionViewController.resetSessionDialogFlag()
        
        // 延迟初始化，避免在 dyld 加载时出现问题
        // 初始化支付异常处理（处理未完成的交易）
        DispatchQueue.main.async {
            PaymentExceptionHandler.shared.initialize()
        }
        
        // 初始化 Adjust SDK 和 Facebook SDK（如果还没初始化）
        // 注意：打开事件（eventName=open）会在 AdjustManager 初始化完成后自动通过 /server/addAdjustEvent 接口上报
        // 注意：延迟初始化，避免在 dyld 加载时出现问题
        DispatchQueue.main.async {
            if !AdjustManager.shared.isInitialized {
                let application = UIApplication.shared
                AdjustManager.shared.initialize(application: application)
            }
        }
        
        // 创建窗口并设置启动页
        guard let windowScene = scene as? UIWindowScene else {
            KittenXError("SceneDelegate: 无法将scene转换为UIWindowScene")
            return
        }
        
        self.window = UIWindow(windowScene: windowScene)
        
        // 确保window已创建
        guard self.window != nil else {
            KittenXError("SceneDelegate: 无法创建UIWindow")
            return
        }
        
        // 先显示启动页
        showLaunchScreen()
        
        // 显示窗口
        self.window?.makeKeyAndVisible()
        
        // 启动页请求应用配置，控制跳转时机
        loadAppConfigAndNavigate()
    }
    
    private func showLaunchScreen() {
        KittenXLog("显示启动页")
        
        // 确保window存在
        guard let window = self.window else {
            KittenXError("SceneDelegate: window为nil，无法显示启动页")
            return
        }
        
        // 创建启动页控制器
        let launchViewController = LaunchViewController()
        
        // 设置启动页图片（您需要将图片添加到Assets.xcassets中）
        let backgroundImage = UIImage(named: "launch_background")
        let logoImage = UIImage(named: "launch_logo")
        
        KittenXLog("背景图片加载状态: \(backgroundImage != nil ? "成功" : "失败")")
        KittenXLog("Logo图片加载状态: \(logoImage != nil ? "成功" : "失败")")
        
        if let backgroundImage = backgroundImage {
            launchViewController.setBackgroundImage(backgroundImage)
        }
        if let logoImage = logoImage {
            launchViewController.setLogoImage(logoImage)
        }
        
        // 设置完成回调：广告播放完成或超时后，执行后续导航逻辑
        launchViewController.setCompletionBlock { [weak self] in
            guard let self = self else { return }
            KittenXLog("开屏页完成，开始检查用户登录状态")
            self.checkUserLoginStatusAndNavigate()
        }
        
        window.rootViewController = launchViewController
        KittenXLog("启动页设置完成")
    }
    
    private func checkUserLoginStatusAndNavigate() {
        // 防止循环调用（仅在启动流程中生效）
        // 如果当前已经不是启动页，说明已经导航过了，不需要重复检查
        if let currentVC = window?.rootViewController, !(currentVC is LaunchViewController) {
            KittenXLog("当前不是启动页（已是\(type(of: currentVC))），跳过重复检查")
            return
        }
        
        // 如果正在导航中，跳过（防止启动页完成回调被多次触发）
        if isNavigating {
            KittenXLog("正在导航中，跳过重复检查")
            return
        }
        
        KittenXLog("检查用户登录状态")
        let isLoggedIn = UserManager.shared.isUserLoggedIn()
        KittenXLog("用户登录状态: \(isLoggedIn ? "已登录" : "未登录")")
        
        if isLoggedIn {
            // 已登录，跳转到主页
            KittenXLog("跳转到主页")
            navigateToMainInterface()
        } else {
            // 未登录，跳转到登录页
            KittenXLog("跳转到登录页")
            navigateToLoginPage()
        }
    }
    
    private func navigateToMainInterface() {
        // 防止循环调用（仅在启动流程中生效）
        // 如果当前已经是主界面，则不需要重复跳转
        if let currentVC = window?.rootViewController, currentVC is MainTabBarController {
            KittenXLog("当前已经是主界面，跳过重复跳转")
            return
        }
        
        // 如果正在导航中，且当前不是主界面，则允许跳转
        if isNavigating {
            KittenXLog("正在导航中，但允许跳转到主界面")
        }
        
        // 确保window存在
        guard let window = self.window else {
            KittenXError("SceneDelegate: window为nil，无法跳转到主界面")
            return
        }
        
        // 设置导航标志（防止启动流程中的循环调用）
        isNavigating = true
        
        // 创建主界面
        let mainTabBarController = MainTabBarController()
        window.rootViewController = mainTabBarController
        
        // 设置用户认证
        setupUserAuthentication()
        
        // 注意：开屏广告已在LaunchViewController中处理，这里不再展示
        
        // 立即重置导航标志（导航已完成，rootViewController已设置）
        DispatchQueue.main.async {
            self.isNavigating = false
        }
    }
    
    private func setupUserAuthentication() {
        // 已登录用户，设置认证
        guard let accessToken = UserManager.shared.getAccessToken() else {
            KittenXLog("访问token不存在，清除登录状态")
            UserManager.shared.logout()
            return
        }
        
        // 检查token是否过期
        if UserManager.shared.isTokenExpired() {
            KittenXLog("Token已过期，尝试刷新")
            refreshTokenIfNeeded()
        } else {
            // 设置Bearer认证
            NetworkManager.shared.setBearerAuthWithToken(accessToken)
            KittenXLog("自动设置Bearer认证成功")
            
            // 检查并恢复未完成的订单（与安卓版本保持一致）
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                PaymentExceptionHandler.shared.checkAndRecoverPendingOrder()
            }
            
            // 刷新用户信息
            refreshUserInfoIfNeeded()
        }
    }
    
    private func refreshTokenIfNeeded() {
        UserManager.shared.refreshToken(success: { [weak self] in
            KittenXLog("Token刷新成功")
            // 刷新用户信息
            self?.refreshUserInfoIfNeeded()
        }, failure: { [weak self] error in
            KittenXLog("Token刷新失败: \(error.localizedDescription)")
            // Token刷新失败，清除登录状态并跳转到登录页
            UserManager.shared.logout()
            self?.navigateToLoginPage()
        })
    }
    
    private func navigateToLoginPage() {
        // 防止循环调用（仅在启动流程中生效）
        // 如果当前已经是登录页，则不需要重复跳转
        if let currentVC = window?.rootViewController, currentVC is LoginViewController {
            KittenXLog("当前已经是登录页，跳过重复跳转")
            return
        }
        
        // 如果正在导航中，且当前不是登录页，则允许跳转（可能是从其他页面跳转过来）
        if isNavigating {
            KittenXLog("正在导航中，但允许跳转到登录页（可能是token刷新失败等情况）")
        }
        
        // 确保window存在
        guard let window = self.window else {
            KittenXError("SceneDelegate: window为nil，无法跳转到登录页")
            return
        }
        
        // 设置导航标志（防止启动流程中的循环调用）
        isNavigating = true
        
        // 直接创建登录页面，不使用字符串查找（避免在某些设备上找不到类的问题）
        let loginViewController = LoginViewController()
        window.rootViewController = loginViewController
        
        KittenXLog("成功跳转到登录页")
        
        // 登录页显示后，延迟请求 IDFA 授权（确保UI完全稳定）
        // 如果之前没有成功请求，这里会再次尝试
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let adjustManager = AdjustManager.shared
            if adjustManager.isInitialized, adjustManager.getIDFA() == nil {
                // 请求授权（如果状态是 NotDetermined 会弹窗）
                adjustManager.requestIDFAAuthorizationIfNeeded()
            }
        }
        
        // 立即重置导航标志（导航已完成，rootViewController已设置）
        // 使用异步确保UI更新完成后再重置
        DispatchQueue.main.async {
            self.isNavigating = false
        }
    }
    
    private func refreshUserInfoIfNeeded() {
        // 检查本地是否有用户信息，如果没有则刷新
        let userInfo = UserInfoManager.shared.getCurrentUserInfo()
        if userInfo == nil {
            KittenXLog("[SceneDelegate] 本地无用户信息，开始刷新")
            UserInfoManager.shared.refreshCurrentUserInfo(success: { userInfo in
                KittenXLog("[SceneDelegate] 刷新用户信息成功: \(userInfo.nickname ?? "")")
            }, failure: { error in
                KittenXError("[SceneDelegate] 刷新用户信息失败: \(error.localizedDescription)")
            })
        } else {
            KittenXLog("[SceneDelegate] 本地已有用户信息: \(userInfo?.nickname ?? "")")
        }
    }
    
    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
        
        // Adjust SDK 需要在场景激活时调用（对应 Android 的 onResume）
        // 确保 Adjust SDK 已初始化后再调用
        if AdjustManager.shared.isInitialized {
            Adjust.trackSubsessionStart()
        }
        
        // 延迟请求 IDFA 授权（确保 UI 完全准备好后再请求，ATT 弹窗需要在可见界面时显示）
        // 只在首次激活时请求，避免重复请求
        struct Static {
            static var onceToken: Int = 0
        }
        
        if Static.onceToken == 0 {
            Static.onceToken = 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                // 如果还没有获取到 IDFA，尝试再次请求授权
                let adjustManager = AdjustManager.shared
                if adjustManager.isInitialized, adjustManager.getIDFA() == nil {
                    // 请求授权（如果状态是 NotDetermined 会弹窗）
                    adjustManager.requestIDFAAuthorizationIfNeeded()
                }
            }
        }
    }
    
    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }
    
    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }
    
    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }
    
    private func loadAppConfigAndNavigate() {
        AppConfigManager.shared.getAppConfig(forceRefresh: true, success: { [weak self] _ in
            // Google AdMob 已关闭，这里不再初始化或加载配置
//            // 初始化AdMob SDK（如果还没初始化）
//            self?.initializeAdMobIfNeeded()
//            // 注意：不再调用scheduleNavigationAfterDelay，导航逻辑由LaunchViewController的完成回调触发
        }, failure: { [weak self] error in
            // Google AdMob 已关闭，这里不再初始化或加载配置
//            // 即使获取配置失败，也初始化AdMob
//            self?.initializeAdMobIfNeeded()
//            // 注意：不再调用scheduleNavigationAfterDelay，导航逻辑由LaunchViewController的完成回调触发
        })
    }
    
    private func initializeAdMobIfNeeded() {
        // Google AdMob 已关闭，此方法保留但不再执行任何初始化逻辑
//        // 直接使用本地配置的AdMob应用ID
//        let admobAppId = AdMob.appId
//        if !admobAppId.isEmpty && admobAppId != "YOUR_ADMOB_APP_ID" {
//            // 初始化AdMob SDK
//            AdMobManager.shared.initialize(appId: admobAppId)
//
//            // 只在已登录时加载广告配置
//            let isLoggedIn = UserManager.shared.isUserLoggedIn()
//            if isLoggedIn {
//                KittenXLog("用户已登录，开始加载AdMob配置")
//                AdMobManager.shared.loadAdConfig(success: { configs in
//                    KittenXLog("AdMob配置加载成功，共\(configs.count)个配置")
//                }, failure: { error in
//                    KittenXError("AdMob配置加载失败: \(error.localizedDescription)")
//                })
//            } else {
//                KittenXLog("用户未登录，跳过AdMob配置加载")
//            }
//        } else {
//            KittenXLog("未配置AdMob App ID，跳过初始化")
//        }
    }
    
    // 注意：scheduleNavigationAfterDelay方法已不再使用
    // 导航逻辑现在由LaunchViewController的完成回调触发
    // 保留此方法以防其他地方调用，但实际不会执行导航
    private func scheduleNavigationAfterDelay(_ delay: TimeInterval) {
        // 此方法已废弃，导航逻辑由LaunchViewController的完成回调触发
        KittenXLog("scheduleNavigationAfterDelay已废弃，导航逻辑由LaunchViewController的完成回调触发")
    }
}

