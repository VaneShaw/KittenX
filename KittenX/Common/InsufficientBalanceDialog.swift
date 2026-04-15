//
//  InsufficientBalanceDialog.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// 余额不足弹窗
class InsufficientBalanceDialog: UIView {
    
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
        imageView.contentMode = .scaleToFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 20
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0x333333)
        label.font = UIFont.regular(18)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("取消"), for: .normal)
        button.setTitleColor(UIColor.hex(0x333333), for: .normal)
        button.titleLabel?.font = UIFont.regular(17)
        button.layer.masksToBounds = true
        button.layer.cornerRadius = 25
        button.layer.borderColor = UIColor.hex(0x1AB8B9).cgColor
        button.layer.borderWidth = 1
        button.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var confirmButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("去充值"))
        button.cornerRadius = 25
        button.buttonHeight = 50
        button.setTitleColor(UIColor.hex(0x333333), for: .normal)
        button.titleLabel?.font = UIFont.regular(17)
        button.addTarget(self, action: #selector(confirmButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var watchAdButton: GradientButton? = {
        guard canShowAd else {
            return nil
        }
        
        let isEnabled = leftCount > 0
        
        let buttonTitle = String(format: LocalString("watch_ads_and_get_coins_for_free"), leftCount)
        
        let button: GradientButton
        if isEnabled {
            button = GradientButton.button(title: buttonTitle)
        } else {
            button = GradientButton.button(title: buttonTitle, startColor: UIColor.hex(0xEAEDE4), endColor: UIColor.hex(0xEAEDE4))
        }
        button.cornerRadius = 20
        button.buttonHeight = 50
        button.setTitleColor(UIColor.hex(0x333333), for: .normal)
        button.titleLabel?.font = UIFont.regular(17)
        button.titleLabel?.numberOfLines = 0
        button.titleLabel?.textAlignment = .center
        button.titleLabel?.lineBreakMode = .byWordWrapping
        button.isEnabled = isEnabled
        button.addTarget(self, action: #selector(watchAdButtonTapped), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Properties
    
    private var title: String = ""
    private var canShowAd: Bool = false
    private var leftCount: Int = 0
    private var cancelBlock: (() -> Void)?
    private var confirmBlock: (() -> Void)?
    private var watchAdBlock: (() -> Void)?
    
    // MARK: - Class Methods
    
    /// 显示余额不足弹窗
    /// - Parameters:
    ///   - title: 标题
    ///   - canShowAd: 是否有广告配置（决定是否显示看广告按钮和背景图）
    ///   - leftCount: 剩余看广告次数（如果canShowAd为NO则此参数无效）
    ///   - cancelBlock: 取消按钮回调
    ///   - confirmBlock: 确认按钮回调
    ///   - watchAdBlock: 看广告按钮回调（如果canShowAd为NO则此参数无效）
    static func show(title: String,
                    canShowAd: Bool,
                    leftCount: Int,
                    cancelBlock: (() -> Void)?,
                    confirmBlock: (() -> Void)?,
                    watchAdBlock: (() -> Void)?) {
        let dialog = InsufficientBalanceDialog()
        dialog.title = title
        dialog.canShowAd = canShowAd
        dialog.leftCount = leftCount
        dialog.cancelBlock = cancelBlock
        dialog.confirmBlock = confirmBlock
        dialog.watchAdBlock = watchAdBlock
        dialog.setupUI()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        guard let window = UIApplication.shared.keyWindow else {
            return
        }
        
        frame = window.bounds
        window.addSubview(self)
        
        // 背景遮罩
        addSubview(backgroundView)
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismiss))
        backgroundView.addGestureRecognizer(tap)
        
        // 内容容器
        addSubview(containerView)
        
        // 根据是否有广告配置决定容器高度
        let containerHeight: CGFloat = canShowAd ? 300 : 234
        
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(290)
            make.height.equalTo(containerHeight)
        }
        
        // 背景图片（根据是否有广告配置选择不同的背景图）
        let backgroundImageName = canShowAd ? "bg_topup_2" : "bg_topup"
        backgroundImageView.image = UIImage(named: backgroundImageName)
        containerView.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 标题
        titleLabel.text = title
        containerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalToSuperview().offset(100)
        }
        
        // 取消按钮
        containerView.addSubview(cancelButton)
        cancelButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(18)
            make.top.equalTo(titleLabel.snp.bottom).offset(24)
            make.height.equalTo(50)
            make.width.equalTo(118)
        }
        
        // 确认按钮
        containerView.addSubview(confirmButton)
        confirmButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-18)
            make.left.equalTo(cancelButton.snp.right).offset(18)
            make.top.equalTo(cancelButton)
            make.width.equalTo(cancelButton)
            make.height.equalTo(50)
        }
        
        // 看广告按钮（如果有广告配置）
        if let watchAdButton = watchAdButton {
            containerView.addSubview(watchAdButton)
            watchAdButton.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(15)
                make.right.equalToSuperview().offset(-15)
                make.top.equalTo(confirmButton.snp.bottom).offset(15)
                make.height.equalTo(50)
            }
        }
    }
    
    // MARK: - Actions
    
    @objc private func cancelButtonTapped() {
        dismiss()
        cancelBlock?()
    }
    
    @objc private func confirmButtonTapped() {
        dismiss()
        confirmBlock?()
    }
    
    @objc private func watchAdButtonTapped() {
        if watchAdButton?.isEnabled == true, let watchAdBlock = watchAdBlock {
            dismiss()
            watchAdBlock()
        }
    }
    
    @objc private func dismiss() {
        removeFromSuperview()
    }
}

