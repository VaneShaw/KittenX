//
//  BaseViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage

/// 基础视图控制器
/// 所有有返回按钮的页面都应继承此类
class BaseViewController: UIViewController {
    
    /// 背景图片视图
    lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    /// 自定义返回按钮
    lazy var customBackButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_login_account_back"), for: .normal)
        button.addTarget(self, action: #selector(customBackButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 是否显示返回按钮，默认为true
    var showBackButton: Bool = true {
        didSet {
            customBackButton.isHidden = !showBackButton
        }
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置全屏显示
        setupFullScreenDisplay()
        // 设置背景
        setupBackground()
        // 设置自定义返回按钮
        setupCustomBackButton()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // 隐藏导航栏
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        // 如果下一个页面需要导航栏，可以在这里恢复
        // navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        // 确保返回按钮在最上层
        bringBackButtonToFront()
    }
    
    // MARK: - Setup Methods
    
    /// 设置全屏显示
    private func setupFullScreenDisplay() {
        // 设置视图背景色
        view.backgroundColor = .black
        
        // 确保视图控制器占满整个屏幕
        edgesForExtendedLayout = .all
        extendedLayoutIncludesOpaqueBars = true
        
        // 设置状态栏样式
        if #available(iOS 13.0, *) {
            // iOS 13+ 使用新的状态栏管理方式
            overrideUserInterfaceStyle = .dark
        } else {
            // iOS 13 以下使用旧的方式
            UIApplication.shared.statusBarStyle = .lightContent
        }
    }
    
    /// 设置背景
    private func setupBackground() {
        view.backgroundColor = UIColor(red: 0.0, green: 0.3, blue: 0.2, alpha: 1.0)
        backgroundImageView.image = UIImage(named: "bg_login_account")
        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    /// 设置自定义返回按钮
    private func setupCustomBackButton() {
        // 默认显示返回按钮
        showBackButton = true
        
        // 添加到视图
        view.addSubview(customBackButton)
        
        // 设置约束
        customBackButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
            make.width.height.equalTo(45)
        }
        
        // 根据showBackButton属性控制显示/隐藏
        customBackButton.isHidden = !showBackButton
    }
    
    // MARK: - Helper Methods
    
    /// 创建一个默认的返回箭头图标
    private func createDefaultBackImage() -> UIImage? {
        // 创建一个默认的返回箭头图标
        let size = CGSize(width: 20, height: 20)
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        
        guard let context = UIGraphicsGetCurrentContext() else {
            return nil
        }
        
        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(2.0)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        
        // 绘制返回箭头
        context.move(to: CGPoint(x: 12, y: 6))
        context.addLine(to: CGPoint(x: 6, y: 10))
        context.addLine(to: CGPoint(x: 12, y: 14))
        
        context.strokePath()
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image
    }
    
    // MARK: - Public Methods
    
    /// 将返回按钮移到最上层，确保不被其他视图遮挡
    /// 建议在子类的 viewDidAppear 或页面布局完成后调用此方法
    func bringBackButtonToFront() {
        if customBackButton.superview != nil {
            view.bringSubviewToFront(customBackButton)
        }
    }
    
    // MARK: - Button Actions
    
    /// 返回按钮点击事件，子类可以重写此方法来自定义返回逻辑
    @objc func customBackButtonTapped(_ sender: UIButton) {
        KittenXLog("自定义返回按钮被点击")
        performBackAction()
    }
    
    /// 默认的返回操作，子类可以重写此方法
    @objc func performBackAction() {
        // 默认的返回逻辑
        if let navigationController = navigationController, navigationController.viewControllers.count > 1 {
            // 如果有导航控制器且不是根视图控制器，则pop
            navigationController.popViewController(animated: true)
        } else if presentingViewController != nil {
            // 如果是模态呈现的，则dismiss
            dismiss(animated: true, completion: nil)
        } else {
            // 其他情况，尝试从window中移除
            if let window = UIApplication.shared.delegate?.window,
               let window = window,
               window.rootViewController == self {
                // 如果是根视图控制器，可能需要特殊处理
                KittenXError("警告：尝试从根视图控制器返回")
            }
        }
    }
    
    // MARK: - Interface Orientation
    
    /// 只支持竖屏
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    /// 禁止自动旋转
    override var shouldAutorotate: Bool {
        return false
    }
    
    // MARK: - Status Bar
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    override var prefersStatusBarHidden: Bool {
        return false
    }
    
    // MARK: - Deinitialization
    
    nonisolated deinit {
        // Base deinit - 子类可以重写
    }
    
    // MARK: - Memory Warning
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        
        // 当收到内存警告时，清理SDWebImage的内存缓存，防止闪退
        // 这是处理大量WebP图片导致内存过载的关键措施
        SDImageCache.shared.clearMemory()
        
        // 清理预加载器
        SDWebImagePrefetcher.shared.cancelPrefetching()
    }
}

