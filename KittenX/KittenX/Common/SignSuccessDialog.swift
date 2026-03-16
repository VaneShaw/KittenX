//
//  SignSuccessDialog.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD

/// 签到成功弹窗
class SignSuccessDialog: UIView {
    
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
        imageView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0x333333)
        label.font = UIFont.bold(23)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var coinImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_mine_coin_default")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private lazy var rewardLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0xEB1FFD)
        label.font = UIFont.bold(36)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var okButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("sign_ok"))
        button.cornerRadius = 25
        button.buttonHeight = 50
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.bold(16)
        button.addTarget(self, action: #selector(okButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var watchAdButton: GradientButton? = {
        // Google 激励广告（签到）已关闭，这里不再创建“看广告获得更多金币”按钮
//        guard let adConfig = AdMobManager.shared.getConfig(placement: .signIn, adType: .rewarded),
//              !adConfig.adUnitId.isEmpty else {
//            return nil
//        }
//
//        let button = GradientButton.button(title: LocalString("watch_ads_for_more_coins"))
//        button.cornerRadius = 25
//        button.buttonHeight = 50
//        button.setTitleColor(UIColor.hex(0x000033), for: .normal)
//        button.titleLabel?.font = UIFont.regular(14)
//        button.addTarget(self, action: #selector(watchAdButtonTapped), for: .touchUpInside)
//        return button
        return nil
    }()
    
    // MARK: - Properties
    
    private var reward: Int = 0
    private var customTitle: String?
    private var showWatchAdButton: Bool = false
    private var isDialogHidden: Bool = false
    
    // 静态变量：保存所有显示的弹窗实例
    private static var allDialogs: [SignSuccessDialog] = []
    
    // MARK: - Class Methods
    
    /// 显示签到成功弹窗
    /// - Parameter reward: 奖励金币数量
    static func show(reward: Int) {
        let dialog = SignSuccessDialog()
        dialog.reward = reward
        dialog.customTitle = nil
        dialog.showWatchAdButton = true
        allDialogs.append(dialog)
        dialog.setupUI()
    }
    
    /// 显示获得金币弹窗（支持自定义标题）
    /// - Parameters:
    ///   - reward: 奖励金币数量
    ///   - title: 弹窗标题（如果为nil，使用默认标题）
    static func show(reward: Int, title: String?) {
        let dialog = SignSuccessDialog()
        dialog.reward = reward
        dialog.customTitle = title
        dialog.showWatchAdButton = false
        allDialogs.append(dialog)
        dialog.setupUI()
    }
    
    /// 关闭所有显示的签到成功弹窗
    static func dismissAll() {
        let dialogs = allDialogs
        for dialog in dialogs {
            dialog.dismiss()
        }
    }
    
    /// 隐藏所有显示的签到成功弹窗（但不销毁，用于开屏广告显示时）
    static func hideAll() {
        for dialog in allDialogs {
            if !dialog.isDialogHidden {
                dialog.isDialogHidden = true
                dialog.isHidden = true
            }
        }
    }
    
    /// 重新显示所有隐藏的签到成功弹窗（用于开屏广告关闭后）
    static func showAllHidden() {
        for dialog in allDialogs {
            if dialog.isDialogHidden {
                dialog.isDialogHidden = false
                dialog.isHidden = false
            }
        }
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
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(okButtonTapped))
        backgroundView.addGestureRecognizer(tap)
        
        // 内容容器
        addSubview(containerView)
        
        // 根据是否有看广告按钮决定容器高度
        let containerHeight: CGFloat = watchAdButton != nil ? 335 + 56 : 335
        
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(290)
            make.height.equalTo(containerHeight)
        }
        
        // 背景图片（根据是否有看广告按钮选择不同的背景图）
        let backgroundImageName = showWatchAdButton ? "bg_sign_success_topup_2" : "bg_sign_success_topup"
        backgroundImageView.image = UIImage(named: backgroundImageName)
        containerView.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 标题
        if let customTitle = customTitle {
            titleLabel.text = customTitle
        } else {
            titleLabel.text = LocalString("sign_success_title")
        }
        containerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(100)
        }
        
        // 金币图标
        containerView.addSubview(coinImageView)
        coinImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.height.equalTo(55)
            make.top.equalTo(titleLabel.snp.bottom).offset(14)
        }
        
        // 奖励文本
        rewardLabel.text = "+\(reward)"
        containerView.addSubview(rewardLabel)
        rewardLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(coinImageView.snp.bottom).offset(6)
        }
        
        // OK按钮
        containerView.addSubview(okButton)
        okButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().offset(-16)
            make.top.equalTo(rewardLabel.snp.bottom).offset(16)
            make.height.equalTo(50)
        }
        
        // 看广告按钮（只有签到成功时显示）
        if let watchAdButton = watchAdButton {
            containerView.addSubview(watchAdButton)
            watchAdButton.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(16)
                make.right.equalToSuperview().offset(-16)
                make.top.equalTo(okButton.snp.bottom).offset(12)
                make.height.equalTo(50)
            }
            
            // 移除渐变层，设置透明背景和边框
            // 移除所有渐变层
            watchAdButton.layer.sublayers?.forEach { layer in
                if layer is CAGradientLayer {
                    layer.removeFromSuperlayer()
                }
            }
            watchAdButton.backgroundColor = .clear
            watchAdButton.layer.borderWidth = 1
            watchAdButton.layer.borderColor = UIColor.hex(0x333333).cgColor
        }
    }
    
    // MARK: - Actions
    
    @objc private func okButtonTapped() {
        dismiss()
    }
    
    @objc private func watchAdButtonTapped() {
        // Google 激励广告已关闭，这里不再展示广告
//        // 点击看广告按钮时，先隐藏当前弹窗
//        isDialogHidden = true
//        isHidden = true
//
//        // 展示激励广告
//        AdMobManager.shared.showRewardedAd(placement: .signIn, success: { [weak self] coins in
//            // 奖励发放成功，更新用户信息并显示新弹窗（显示获得金币弹窗）
//            UserInfoManager.shared.refreshCurrentUserInfo(success: { _ in
//                // 先关闭当前弹窗
//                self?.dismiss()
//                // 显示获得金币弹窗
//                SignSuccessDialog.show(reward: coins, title: LocalString("get_coins_success_title"))
//            }, failure: { _ in })
//        }, failure: { [weak self] error in
//            KittenXLog("展示激励广告失败: \(error.localizedDescription)")
//            // 广告展示失败，重新显示弹窗
//            self?.isDialogHidden = false
//            self?.isHidden = false
//        })
    }
    
    private func dismiss() {
        removeFromSuperview()
        SignSuccessDialog.allDialogs.removeAll { $0 == self }
    }
}

