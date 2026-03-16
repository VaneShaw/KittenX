//
//  LaunchViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// 启动页完成后的回调
typealias LaunchViewControllerCompletionBlock = () -> Void

/// 启动页视图控制器
class LaunchViewController: UIViewController {
    
    /// 背景图片视图
    lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()
    
    /// Logo图片视图
    lazy var logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 完成回调
    private var completionBlock: LaunchViewControllerCompletionBlock?
    
    /// 是否已经完成（防止重复调用）
    private var hasCompleted = false
    
    /// 10秒超时定时器
    private var timeoutTimer: Timer?
    
    /// 开始时间，用于计算是否超时
    private var startTime: Date?
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        startLaunchAnimation()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 在视图显示后开始加载和展示开屏广告
        startSplashAdFlow()
    }
    
    deinit {
        timeoutTimer?.invalidate()
        timeoutTimer = nil
        // 清理完成回调，避免循环引用
        completionBlock = nil
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        // 设置背景图片，与LaunchScreen.storyboard保持一致
        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 优先使用传入的背景图片，否则使用默认的launch_background
        if backgroundImageView.image == nil {
            backgroundImageView.image = UIImage(named: "launch_background")
        }
        
        if backgroundImageView.image == nil {
            // 如果都没有，使用默认背景色
            view.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0)
        }
        
        // 设置Logo，与LaunchScreen.storyboard保持一致
        view.addSubview(logoImageView)
        logoImageView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        
        // 优先使用传入的Logo图片，否则使用默认的launch_logo
        if logoImageView.image == nil {
            logoImageView.image = UIImage(named: "launch_logo")
        }
    }
    
    // MARK: - Launch Animation
    
    private func startLaunchAnimation() {
        // Logo直接以正常大小显示，不进行放大动画
        logoImageView.alpha = 1.0
        logoImageView.transform = .identity // 直接设置为正常大小，不进行缩放动画
        
        // 动画完成，不自动跳转，等待外部控制
        KittenXLog("启动动画完成")
    }
    
    // MARK: - Public Methods
    
    /// 设置背景图片
    func setBackgroundImage(_ backgroundImage: UIImage?) {
        if let image = backgroundImage {
            KittenXLog("设置背景图片")
            backgroundImageView.image = image
            KittenXLog("背景图片视图frame: \(backgroundImageView.frame)")
        } else {
            KittenXLog("背景图片为nil")
        }
    }
    
    /// 设置Logo图片
    func setLogoImage(_ logoImage: UIImage?) {
        if let image = logoImage {
            logoImageView.image = image
        }
    }
    
    /// 设置完成后的回调（广告播放完成或超时后调用）
    func setCompletionBlock(_ block: @escaping LaunchViewControllerCompletionBlock) {
        completionBlock = block
    }
    
    /// 开始加载和展示开屏广告
    func startSplashAdFlow() {
        KittenXLog("开始开屏广告流程")
        
        // 重置状态
        hasCompleted = false
        startTime = Date()
        
        // 启动10秒超时定时器
        startTimeoutTimer()
        
        // 先确保广告配置已加载，然后再检查是否有开屏广告配置
        ensureAdConfigLoadedAndShowAd()
    }
    
    // MARK: - Private Methods
    
    /// 确保广告配置已加载并展示广告
    private func ensureAdConfigLoadedAndShowAd() {
        // 检查用户登录状态，未登录时不调用广告配置接口
        guard UserManager.shared.isUserLoggedIn() else {
            KittenXLog("用户未登录，跳过广告配置加载，直接进入app")
            completeLaunchFlow()
            return
        }
        
        // 先检查当前是否已有配置
        let config = AdMobManager.shared.getConfig(placement: .splash, adType: .splash)
        
        // 如果已有配置，直接展示广告
        if let config = config, !config.adUnitId.isEmpty {
            KittenXLog("已有开屏广告配置，开始展示广告")
            showSplashAd()
            return
        }
        
        // 如果没有配置，先从接口获取广告配置
        KittenXLog("没有开屏广告配置，先从接口获取广告配置")
        AdMobManager.shared.loadAdConfig(success: { [weak self] configs in
            guard let self = self, !self.hasCompleted else {
                return
            }
            
            KittenXLog("广告配置加载成功，共\(configs.count)个配置")
            
            // 配置加载完成后，再次检查是否有开屏广告配置
            let splashConfig = AdMobManager.shared.getConfig(placement: .splash, adType: .splash)
            if let splashConfig = splashConfig, !splashConfig.adUnitId.isEmpty {
                KittenXLog("获取到开屏广告配置，开始展示广告")
                self.showSplashAd()
            } else {
                KittenXLog("接口返回的配置中没有开屏广告配置，直接进入app")
                // 没有开屏广告配置，直接完成
                self.completeLaunchFlow()
            }
        }, failure: { [weak self] error in
            guard let self = self, !self.hasCompleted else {
                return
            }
            
            KittenXLog("获取广告配置失败: \(error.localizedDescription)，直接进入app")
            // 获取配置失败，直接完成
            self.completeLaunchFlow()
        })
    }
    
    /// 展示开屏广告
    private func showSplashAd() {
        // 使用AdMobManager的showSplashAd方法
        // 这个方法会自动检查是否有可用广告，如果没有则加载，加载完成后立即展示
        KittenXLog("开始加载和展示开屏广告")
        AdMobManager.shared.showSplashAd(success: { [weak self] in
            guard let self = self else { return }
            KittenXLog("开屏广告展示完成")
            self.completeLaunchFlow()
        }, failure: { [weak self] error in
            guard let self = self else { return }
            KittenXLog("开屏广告展示失败或未配置: \(error.localizedDescription)")
            // 广告加载失败或展示失败，直接完成
            self.completeLaunchFlow()
        })
    }
    
    /// 启动10秒超时定时器
    private func startTimeoutTimer() {
        // 取消之前的定时器
        timeoutTimer?.invalidate()
        
        // 创建10秒超时定时器
        timeoutTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: false) { [weak self] _ in
            guard let self = self, !self.hasCompleted else {
                return
            }
            
            let elapsed = Date().timeIntervalSince(self.startTime ?? Date())
            KittenXLog("10秒超时（已过去\(String(format: "%.2f", elapsed))秒），广告未加载完成并开始播放，直接进入app")
            // 10秒超时，无论广告状态如何，直接完成
            self.completeLaunchFlow()
        }
    }
    
    /// 完成启动流程
    private func completeLaunchFlow() {
        guard !hasCompleted else {
            return
        }
        
        hasCompleted = true
        
        // 取消超时定时器
        timeoutTimer?.invalidate()
        timeoutTimer = nil
        
        KittenXLog("开屏页流程完成，执行后续逻辑")
        
        // 执行完成回调，执行后立即清空避免循环引用
        let block = completionBlock
        completionBlock = nil // 先清空，避免在执行回调时被重复调用
        
        block?()
    }
}
