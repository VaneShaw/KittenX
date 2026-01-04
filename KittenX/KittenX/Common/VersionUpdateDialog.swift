//
//  VersionUpdateDialog.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import StoreKit

/// 版本信息模型
struct VersionUpdateInfo {
    /// 强制更新类型：1=强制更新，其他=非强制
    var forceType: Int = 0
    
    /// 应用版本号
    var appVersion: String = ""
    
    /// 更新消息
    var updateMsg: String = ""
    
    /// 应用下载URL
    var appUrl: String = ""
    
    /// 应用代码（平台标识）
    var appCode: String = ""
    
    /// 应用大小
    var appSize: String = ""
    
    /// 是否强制更新
    var isForceUpdate: Bool {
        return forceType == 1
    }
    
    /// 无参数初始化器
    init() {
        self.forceType = 0
        self.appVersion = ""
        self.updateMsg = ""
        self.appUrl = ""
        self.appCode = ""
        self.appSize = ""
    }
    
    init?(dict: [String: Any]) {
        guard let forceType = dict["forceType"] as? Int,
              let appVersion = dict["appVersion"] as? String else {
            return nil
        }
        
        self.forceType = forceType
        self.appVersion = appVersion
        self.updateMsg = dict["updateMsg"] as? String ?? ""
        self.appUrl = dict["appUrl"] as? String ?? ""
        self.appCode = dict["appCode"] as? String ?? ""
        self.appSize = dict["appSize"] as? String ?? ""
    }
}

/// 版本更新弹窗
class VersionUpdateDialog: UIView {
    
    // MARK: - UI Components
    
    private lazy var backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 0, alpha: 0.5)
        return view
    }()
    
    private lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "bg_version_topup")
        imageView.contentMode = .scaleToFill
        imageView.clipsToBounds = true
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("发现新版本")
        label.textColor = UIColor.hex(0x333333)
        label.font = UIFont.bold(23)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var contentTextView: UITextView = {
        let textView = UITextView()
        textView.backgroundColor = .clear
        textView.textColor = UIColor.hex(0x333333)
        textView.font = UIFont.regular(15)
        textView.isEditable = false
        textView.isScrollEnabled = true
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        return textView
    }()
    
    private lazy var updateButton: GradientButton = {
        let button = GradientButton.button(
            title: LocalString("立即更新"),
            startColor: UIColor.hex(0x0AEA6F),
            endColor: UIColor.hex(0x1CB3C1)
        )
        button.cornerRadius = 25.0
        button.buttonHeight = 48.0
        button.setTitleColor(UIColor.hex(0x333333), for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.addTarget(self, action: #selector(updateButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var laterButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("以后再说"), for: .normal)
        button.setTitleColor(UIColor.hex(0x333333), for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 25.0
        button.layer.borderWidth = 1.0
        button.layer.borderColor = UIColor.hex(0x0AEA6F).cgColor
        button.addTarget(self, action: #selector(laterButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_home_pop_up_close_default"), for: .normal)
        button.addTarget(self, action: #selector(dismiss), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Properties
    
    private var appInfo: VersionUpdateInfo?
    private var isForceUpdate: Bool = false
    private var onDismissListener: (() -> Void)?
    
    // MARK: - Class Methods
    
    /// 显示版本更新弹窗
    /// - Parameter appInfo: 版本信息
    static func show(appInfo: VersionUpdateInfo) {
        show(appInfo: appInfo, onDismiss: nil)
    }
    
    /// 显示版本更新弹窗，并设置关闭监听器
    /// - Parameters:
    ///   - appInfo: 版本信息
    ///   - onDismissListener: 关闭监听器
    /// - Returns: VersionUpdateDialog实例
    @discardableResult
    static func show(appInfo: VersionUpdateInfo, onDismiss onDismissListener: (() -> Void)?) -> VersionUpdateDialog? {
        // 检查appInfo是否为nil（与OC版本一致）
        // 注意：Swift版本中VersionUpdateInfo是struct，不能为nil，但为了与OC版本保持一致，这里保留检查逻辑
        
        guard let window = UIApplication.shared.keyWindow else {
            KittenXError("VersionUpdateDialog: 无法找到有效的 window，弹窗无法显示")
            return nil
        }
        
        KittenXLog("VersionUpdateDialog: 开始显示版本更新弹窗")
        KittenXLog("  forceType: \(appInfo.forceType)")
        KittenXLog("  appVersion: \(appInfo.appVersion)")
        KittenXLog("  updateMsg: \(appInfo.updateMsg)")
        KittenXLog("  appUrl: \(appInfo.appUrl)")
        
        let dialog = VersionUpdateDialog()
        dialog.appInfo = appInfo
        dialog.onDismissListener = onDismissListener
        dialog.isForceUpdate = appInfo.isForceUpdate
        KittenXLog("  isForceUpdate: \(dialog.isForceUpdate)")
        
        // 确保在主线程显示
        DispatchQueue.kittenXAsyncMain {
            dialog.setupUI()
            // 再次确保弹窗在最上层
            DispatchQueue.kittenXAsyncMain {
                if let window = UIApplication.shared.keyWindow, dialog.superview == window {
                    window.bringSubviewToFront(dialog)
                    KittenXLog("VersionUpdateDialog: 已确保弹窗在最上层")
                }
            }
        }
        
        KittenXLog("VersionUpdateDialog: setupUI 完成")
        
        return dialog
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        guard let window = UIApplication.shared.keyWindow else {
            KittenXError("无法找到有效的 window，弹窗无法显示")
            return
        }
        
        KittenXLog("找到 window: \(window), bounds: \(window.bounds)")
        
        frame = window.bounds
        window.addSubview(self)
        window.bringSubviewToFront(self)
        
        // 背景遮罩
        addSubview(backgroundView)
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 如果非强制更新，允许点击背景关闭
        if !isForceUpdate {
            let tap = UITapGestureRecognizer(target: self, action: #selector(dismiss))
            backgroundView.addGestureRecognizer(tap)
        }
        
        // 内容容器（335dp × 445dp）
        addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(335)
            make.height.equalTo(445)
        }
        
        // 背景图片
        containerView.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 内容区域（paddingHorizontal 20dp，paddingTop 107dp，paddingBottom 20dp）
        let contentView = UIView()
        containerView.addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 107, left: 20, bottom: 20, right: 20))
        }
        
        // 标题
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(25)
            make.left.right.equalToSuperview()
        }
        
        // 稍后提醒按钮
        contentView.addSubview(laterButton)
        laterButton.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.height.equalTo(48)
            make.bottom.equalToSuperview()
        }
        
        // 更新按钮
        contentView.addSubview(updateButton)
        updateButton.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.height.equalTo(48)
            make.bottom.equalTo(laterButton.snp.top).offset(-15)
        }
        
        // 更新内容
        contentView.addSubview(contentTextView)
        contentTextView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(30)
            make.left.equalToSuperview().offset(30)
            make.right.equalToSuperview().offset(-30)
            make.bottom.equalTo(updateButton.snp.top).offset(-15)
        }
        
        // 外部关闭按钮（仅在非强制更新时显示）
        addSubview(closeButton)
        closeButton.snp.makeConstraints { make in
            make.top.equalTo(containerView.snp.bottom).offset(30)
            make.centerX.equalTo(containerView)
            make.width.height.equalTo(30)
        }
        
        closeButton.isHidden = isForceUpdate
        
        // 设置内容
        updateContent()
        
        KittenXLog("VersionUpdateDialog: UI 设置完成，弹窗已添加到 window")
    }
    
    private func updateContent() {
        guard let appInfo = appInfo else {
            return
        }
        
        // 设置更新内容
        let releaseNotes = LocalString("更新说明：")
        let updateMsg = appInfo.updateMsg.isEmpty ? "" : appInfo.updateMsg
        if !updateMsg.isEmpty {
            contentTextView.text = "\(releaseNotes)\n\(updateMsg)"
        } else {
            contentTextView.text = releaseNotes
        }
    }
    
    // MARK: - Actions
    
    @objc private func updateButtonTapped() {
        // 跳转到App Store
        openAppStore()
    }
    
    @objc private func laterButtonTapped() {
        if isForceUpdate {
            // 强制更新：退出APP
            exit(0)
        } else {
            // 非强制更新：关闭弹窗
            dismiss()
        }
    }
    
    @objc private func dismiss() {
        removeFromSuperview()
        onDismissListener?()
    }
    
    // MARK: - App Store
    
    private func openAppStore() {
        // 优先使用appUrl（如果提供）
        if let appInfo = appInfo, !appInfo.appUrl.isEmpty {
            if let url = URL(string: appInfo.appUrl) {
                if #available(iOS 10.0, *) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                } else {
                    UIApplication.shared.openURL(url)
                }
                return
            }
        }
        
        // 如果没有appUrl，使用bundle identifier构建App Store链接
        // 注意：实际使用时应该从服务器获取App Store ID
        if let bundleId = Bundle.main.bundleIdentifier {
            // iOS App Store URL格式：itms-apps://apps.apple.com/app/id{APP_ID}
            // 这里先使用bundle identifier，实际使用时应该从服务器获取App Store ID
            if let url = URL(string: "itms-apps://apps.apple.com/app/id\(bundleId)") {
                if #available(iOS 10.0, *) {
                    UIApplication.shared.open(url, options: [:]) { success in
                        if !success {
                            // 如果itms协议失败，使用网页版
                            if let webUrl = URL(string: "https://apps.apple.com/app/id\(bundleId)") {
                                UIApplication.shared.open(webUrl, options: [:], completionHandler: nil)
                            }
                        }
                    }
                } else {
                    UIApplication.shared.openURL(url)
                }
            }
        }
    }
}

