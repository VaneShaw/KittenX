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
    
    /// 加载指示器
    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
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
        
        setupUI()
        loadURL()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // 添加WebView
        view.addSubview(webView)
        webView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 添加加载指示器
        view.addSubview(activityIndicator)
        activityIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        // 确保返回按钮在最上层
        bringBackButtonToFront()
    }
    
    // MARK: - Load URL
    
    private func loadURL() {
        guard let url = URL(string: urlString) else {
            KittenXError("无效的URL: \(urlString)")
            return
        }
        
        let request = URLRequest(url: url)
        webView.load(request)
        activityIndicator.startAnimating()
    }
}

// MARK: - WKNavigationDelegate

extension BrowserViewController: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        activityIndicator.stopAnimating()
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        activityIndicator.stopAnimating()
        KittenXError("网页加载失败: \(error.localizedDescription)")
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        activityIndicator.stopAnimating()
        KittenXError("网页加载失败: \(error.localizedDescription)")
    }
}

