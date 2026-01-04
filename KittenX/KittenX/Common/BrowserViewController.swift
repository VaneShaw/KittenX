//
//  BrowserViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import WebKit
import SnapKit

/// 浏览器视图控制器
/// 用于显示网页内容，如用户协议、隐私政策等
class BrowserViewController: BaseViewController {
    
    /// WebView
    private lazy var webView: WKWebView = {
        let configuration = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        return webView
    }()
    
    /// URL地址
    private let urlString: String
    
    // MARK: - Initialization
    
    /// 初始化方法
    /// - Parameter url: URL地址字符串
    init(url: String) {
        self.urlString = url
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .clear
        
        // 使用BaseViewController的自定义返回按钮，确保图标是icon_login_account_back
        // BaseViewController已经在setupCustomBackButton中设置了icon_login_account_back图标
        
        setupUI()
        loadURL()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // BrowserViewController需要显示导航栏（因为是通过UINavigationController呈现的）
        // 但BaseViewController默认隐藏导航栏，所以需要覆盖这个方法
        if let navigationController = navigationController {
            let navigationBar = navigationController.navigationBar
            
            // 显示导航栏
            navigationController.setNavigationBarHidden(false, animated: animated)
            
            // 设置导航栏为黑色，不透明
            navigationBar.isTranslucent = false
            navigationBar.barTintColor = .black
            navigationBar.backgroundColor = .black
            
            // 设置导航栏标题颜色为白色
            navigationBar.titleTextAttributes = [
                .foregroundColor: UIColor.white
            ]
            
            // iOS 13+ 使用新的导航栏外观API
            if #available(iOS 13.0, *) {
                let appearance = UINavigationBarAppearance()
                appearance.configureWithOpaqueBackground()
                appearance.backgroundColor = .black
                appearance.shadowColor = .clear
                // 设置标题颜色为白色
                appearance.titleTextAttributes = [
                    .foregroundColor: UIColor.white
                ]
                navigationBar.standardAppearance = appearance
                navigationBar.scrollEdgeAppearance = appearance
            }
            
            // 设置导航栏返回按钮图标（使用icon_login_account_back，图片显示尺寸23*23）
            // 使用44x44的容器（iOS标准触摸区域），但图片显示为23x23
            let buttonContainer = UIView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
            buttonContainer.backgroundColor = .clear
            
            let backButton = UIButton(type: .custom)
            if let backImage = UIImage(named: "icon_login_account_back") {
                backButton.setImage(backImage, for: .normal)
            }
            backButton.addTarget(self, action: #selector(backButtonTapped(_:)), for: .touchUpInside)
            buttonContainer.addSubview(backButton)
            
            // 按钮填满容器，图片居中显示
            backButton.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
            
            // 设置按钮的图片内容模式，确保图片按23x23尺寸显示
            backButton.imageView?.contentMode = .scaleAspectFit
            backButton.contentHorizontalAlignment = .center
            backButton.contentVerticalAlignment = .center
            
            // 使用imageEdgeInsets来调整图片位置，使图片显示为23x23
            let imageSize: CGFloat = 23.0
            let containerSize: CGFloat = 44.0
            let inset = (containerSize - imageSize) / 2.0
            backButton.imageEdgeInsets = UIEdgeInsets(top: inset, left: inset, bottom: inset, right: inset)
            
            let backBarButtonItem = UIBarButtonItem(customView: buttonContainer)
            navigationItem.leftBarButtonItem = backBarButtonItem
            
            // 隐藏BaseViewController的自定义返回按钮（因为使用导航栏的返回按钮）
            showBackButton = false
        }
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // 添加WebView
        view.addSubview(webView)
        webView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    // MARK: - Actions
    
    @objc private func backButtonTapped(_ sender: UIButton) {
        // 返回按钮点击事件
        if let navigationController = navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else if presentingViewController != nil {
            dismiss(animated: true, completion: nil)
        }
    }
    
    // MARK: - Load URL
    
    private func loadURL() {
        guard !urlString.isEmpty, let url = URL(string: urlString) else {
            return
        }
        
        let request = URLRequest(url: url)
        webView.load(request)
    }
}

// MARK: - WKNavigationDelegate

extension BrowserViewController: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // 网页加载完成
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        // 网页加载失败
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        // 网页加载失败
    }
}

