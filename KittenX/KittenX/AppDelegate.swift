//
//  AppDelegate.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
// import FirebaseCore  // 暂时注释掉 Firebase 初始化
import SDWebImage
import SDWebImageWebPCoder
import SVProgressHUD
import Adjust

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // 使用延迟初始化，避免在 dyld 加载时出现问题
        DispatchQueue.main.async { [weak self] in
            self?.setupThirdPartyLibraries()
        }
        
        // 重置订阅弹窗会话标记（每次app启动时重置）
        SubscriptionViewController.resetSessionDialogFlag()
        
        // 配置SVProgressHUD（延迟到主线程）
        DispatchQueue.main.async {
            SVProgressHUDConfig.configureSVProgressHUD()
        }
        
        // 初始化支付异常处理（处理未完成的交易）
        // 注意：iOS 13+ 在 SceneDelegate 中也会初始化，但这里初始化不会重复（单例模式）
        // 延迟初始化，避免在 dyld 加载时出现问题
        DispatchQueue.main.async {
            PaymentExceptionHandler.shared.initialize()
        }
        
        // 初始化 Firebase（必须在所有其他初始化之前）
//        FirebaseApp.configure()
        
        // 检查Firebase初始化状态
//        checkFirebaseInitialization()
        
        // 初始化 Adjust SDK 和 Facebook SDK
        // 注意：打开事件（eventName=open）会在 AdjustManager 初始化完成后自动通过 /server/addAdjustEvent 接口上报
//        AdjustManager.shared.initialize(application: application)
        
        // 只在iOS 12及以下版本中设置启动页
        if #available(iOS 13.0, *) {
            // iOS 13+ 由 SceneDelegate 处理
            // 初始化AdMob SDK（在获取到配置后）
//            initializeAdMobIfNeeded()
            return true
        } else {
            // iOS 12 及以下版本
            let launchViewController = LaunchViewController()
            
            // 设置启动页图片（您需要将图片添加到Assets.xcassets中）
            if let backgroundImage = UIImage(named: "launch_background") {
                launchViewController.setBackgroundImage(backgroundImage)
            }
            if let logoImage = UIImage(named: "launch_logo") {
                launchViewController.setLogoImage(logoImage)
            }
            
            // 设置完成回调：广告播放完成或超时后，执行后续导航逻辑
            launchViewController.setCompletionBlock { [weak self] in
                guard let self = self else { return }
                KittenXLog("开屏页完成，开始检查用户登录状态")
                self.checkUserLoginStatusAndNavigate()
            }
            
            // 设置根视图控制器为启动页
            self.window = UIWindow(frame: UIScreen.main.bounds)
            self.window?.rootViewController = launchViewController
            self.window?.makeKeyAndVisible()
        }
        
        // 初始化AdMob SDK（在获取到配置后）
//        initializeAdMobIfNeeded()
        
        return true
    }
    
//    // MARK: - Firebase初始化检查
//    
//    /// 检查Firebase SDK是否已成功初始化
//    /// Firebase SDK的FirebaseApp.configure()方法是同步的，没有提供回调。
//    /// 但可以通过检查FirebaseApp.app()是否为nil来判断初始化状态。
//    /// - Returns: true表示Firebase已初始化，false表示未初始化
//    private func isFirebaseInitialized() -> Bool {
//        return FirebaseApp.app() != nil
//    }
//    
//    /// 检查并记录Firebase初始化状态
//    private func checkFirebaseInitialization() {
//        if isFirebaseInitialized(), let app = FirebaseApp.app() {
//            KittenXLog("✅ Firebase SDK初始化成功")
//            KittenXLog("Firebase App名称: \(app.name)")
//            if let projectID = app.options.projectID {
//                KittenXLog("Firebase Project ID: \(projectID)")
//            }
//            KittenXLog("Firebase Analytics启用状态: \(app.isDataCollectionDefaultEnabled ? "已启用" : "已禁用")")
//        } else {
//            KittenXError("❌ Firebase SDK初始化失败或未初始化")
//        }
//    }
//    
//    // MARK: - AdMob初始化
//    
//    private func initializeAdMobIfNeeded() {
//        // 直接使用本地配置的AdMob应用ID
//        let admobAppId = AdMob.appId
//        if !admobAppId.isEmpty && admobAppId != "YOUR_ADMOB_APP_ID" {
//            // 初始化AdMob SDK
//            AdMobManager.shared.initialize(appId: admobAppId)
//            
//            // 加载广告配置
//            AdMobManager.shared.loadAdConfig(success: { configs in
//                KittenXLog("AdMob配置加载成功，共\(configs.count)个配置")
//            }, failure: { error in
//                KittenXError("AdMob配置加载失败: \(error.localizedDescription)")
//            })
//        } else {
//            KittenXLog("未配置AdMob App ID，跳过初始化")
//        }
//    }
    
    // MARK: - UISceneSession lifecycle
    
    @available(iOS 13.0, *)
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    @available(iOS 13.0, *)
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    // MARK: - Application Lifecycle (for Adjust SDK)
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Adjust SDK 需要在应用激活时调用（对应 Android 的 onResume）
        // 确保 Adjust SDK 已初始化后再调用
        // 暂时注释掉 Adjust 相关调用
//        if AdjustManager.shared.isInitialized {
//            Adjust.trackSubsessionStart()
//        }
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        // Adjust SDK 需要在应用失活时调用（对应 Android 的 onPause）
        // 确保 Adjust SDK 已初始化后再调用
        // 暂时注释掉 Adjust 相关调用
//        if AdjustManager.shared.isInitialized {
//            Adjust.trackSubsessionEnd()
//        }
    }
    
    // MARK: - Third Party Libraries Setup
    
    /// 设置第三方库（延迟初始化，避免 dyld crash）
    private func setupThirdPartyLibraries() {
        // 注册WebP解码器（支持webp格式图片）
        let webPCoder = SDImageWebPCoder.shared
        SDImageCodersManager.shared.addCoder(webPCoder)
        
        // 配置SDWebImage缓存策略，防止内存和CPU过载导致闪退
        let imageCache = SDImageCache.shared
        // 设置内存缓存限制：50MB（根据设备内存动态调整，避免内存溢出）
        // 对于大量WebP图片，需要限制内存缓存，防止内存爆满
        imageCache.config.maxMemoryCost = 50 * 1024 * 1024 // 50MB
        // 设置内存缓存图片数量限制：100张（防止图片数量过多）
        imageCache.config.maxMemoryCount = 100
        // 设置磁盘缓存限制：200MB
        imageCache.config.maxDiskAge = 7 * 24 * 60 * 60 // 7天
        imageCache.config.maxDiskSize = 200 * 1024 * 1024 // 200MB
        // 设置下载器最大并发数，避免同时解码过多WebP导致CPU过载
        let downloader = SDWebImageDownloader.shared
        downloader.config.maxConcurrentDownloads = 5 // 限制并发下载数为5，减少CPU压力
        
        KittenXLog("SDWebImage 配置完成")
    }
    
    // MARK: - iOS 12及以下版本的导航逻辑
    
    private func checkUserLoginStatusAndNavigate() {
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
        // 创建主界面
        let mainTabBarController = MainTabBarController()
        window?.rootViewController = mainTabBarController
        
        // 注意：开屏广告已在LaunchViewController中处理，这里不再展示
    }
    
    private func navigateToLoginPage() {
        // 创建登录页面
        let loginViewController = LoginViewController()
        window?.rootViewController = loginViewController
    }
}

