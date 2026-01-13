//
//  SubscribeDialog.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD
import StoreKit

/// 订阅回调
typealias OnSubscribeListener = () -> Void

/// 订阅弹窗
class SubscribeDialog: UIView {
    
    // MARK: - Constants
    
    private static let kCountdownDuration: Int = 5400 // 1小时30分钟 = 5400秒
    
    // MARK: - Properties
    
    private var currentTransaction: SKPaymentTransaction?
    private lazy var backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 0, alpha: 0.5)
        return view
    }()
    
    private lazy var dialogView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 20
        view.layer.masksToBounds = true
        return view
    }()
    
    private lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleToFill
        imageView.clipsToBounds = true
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("限时优惠")
        label.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        label.font = UIFont.bold(23)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var countdownContainer: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var hourTensLabel: UILabel = {
        return createCountdownLabel()
    }()
    
    private lazy var hourOnesLabel: UILabel = {
        return createCountdownLabel()
    }()
    
    private lazy var minuteTensLabel: UILabel = {
        return createCountdownLabel()
    }()
    
    private lazy var minuteOnesLabel: UILabel = {
        return createCountdownLabel()
    }()
    
    private lazy var secondTensLabel: UILabel = {
        return createCountdownLabel()
    }()
    
    private lazy var secondOnesLabel: UILabel = {
        return createCountdownLabel()
    }()
    
    private lazy var priceCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 10
        view.layer.masksToBounds = true
        return view
    }()
    
    private lazy var priceMainLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        label.font = UIFont.bold(26)
        return label
    }()
    
    private lazy var priceSubLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0) // #999999
        label.font = UIFont.regular(14)
        return label
    }()
    
    private lazy var typeTitleLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        label.font = UIFont.bold(26)
        return label
    }()
    
    private lazy var typeSubLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0) // #999999
        label.font = UIFont.regular(14)
        return label
    }()
    
    private lazy var bottomDescLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0) // #999999
        label.font = UIFont.regular(11)
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
    
    private lazy var subscribeButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("订阅按钮"))
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.bold(16)
        button.cornerRadius = 12
        button.buttonHeight = 48
        button.addTarget(self, action: #selector(subscribeButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    private lazy var thinkAboutItButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("我再想想"), for: .normal)
        button.setTitleColor(UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0), for: .normal)
        button.titleLabel?.font = UIFont.regular(17)
        button.addTarget(self, action: #selector(thinkAboutItTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    private var priceCardGradientLayer: CAGradientLayer?
    
    private var remainingSeconds: Int = SubscribeDialog.kCountdownDuration
    private var countdownTimer: Timer?
    
    private var payMoney: String?
    private var originalPrice: String?
    private var typeRemark: String?
    private var firstBuy: Bool = false
    private var rechargeId: Int = 0
    private var applePayManager: ApplePayManager?
    private var onSubscribeListener: OnSubscribeListener?
    private var currentServerOrderSn: String?
    
    // MARK: - Class Methods
    
    /// 显示订阅弹窗
    /// - Parameters:
    ///   - payMoney: 支付金额
    ///   - originalPrice: 原价（可选）
    ///   - typeRemark: 类型说明
    ///   - firstBuy: 是否首次购买
    ///   - rechargeId: 充值ID
    ///   - applePayManager: ApplePay管理器
    ///   - onSubscribe: 订阅回调
    static func show(payMoney: String, originalPrice: String?, typeRemark: String, firstBuy: Bool, rechargeId: Int, applePayManager: ApplePayManager, onSubscribe: @escaping OnSubscribeListener) {
        let dialog = SubscribeDialog()
        dialog.payMoney = payMoney
        dialog.originalPrice = originalPrice
        dialog.typeRemark = typeRemark
        dialog.firstBuy = firstBuy
        dialog.rechargeId = rechargeId
        dialog.applePayManager = applePayManager
        dialog.onSubscribeListener = onSubscribe
        
        dialog.setupUI()
        dialog.show()
    }
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        remainingSeconds = Self.kCountdownDuration
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Helper Methods
    
    /// 安全地获取当前 key window
    private func getKeyWindow() -> UIWindow? {
        var window: UIWindow?
        
        if #available(iOS 13.0, *) {
            // iOS 13+ 从所有connectedScenes中查找window
            for scene in UIApplication.shared.connectedScenes {
                if let windowScene = scene as? UIWindowScene {
                    // 优先查找激活的scene
                    if windowScene.activationState == .foregroundActive {
                        window = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
                        if window != nil {
                            break
                        }
                    }
                }
            }
            
            // 如果还没找到，尝试从所有scene中查找
            if window == nil {
                for scene in UIApplication.shared.connectedScenes {
                    if let windowScene = scene as? UIWindowScene {
                        window = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
                        if window != nil {
                            break
                        }
                    }
                }
            }
        } else {
            // iOS 12及以下版本
            window = UIApplication.shared.delegate?.window ?? nil
            if window == nil {
                window = UIApplication.shared.windows.first(where: { $0.isKeyWindow })
            }
        }
        
        return window
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        guard let window = getKeyWindow() else {
            return
        }
        frame = window.bounds
        window.addSubview(self)
        window.bringSubviewToFront(self)
        
        // 背景遮罩
        addSubview(backgroundView)
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismiss))
        backgroundView.addGestureRecognizer(tap)
        
        // 对话框
        addSubview(dialogView)
        dialogView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(500)
        }
        
        // 背景图片（如果有）
        if let bgImage = UIImage(named: "bg_subscribe_topup") {
            backgroundImageView.image = bgImage
            dialogView.addSubview(backgroundImageView)
            backgroundImageView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
        }
        
        // 标题
        dialogView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.centerX.equalToSuperview()
        }
        
        // 倒计时
        setupCountdown()
        
        // 价格卡片
        setupPriceCard()
        
        // 底部描述
        setupBottomDesc()
        
        // 订阅按钮
        dialogView.addSubview(subscribeButton)
        subscribeButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-63)
            make.left.right.equalToSuperview().inset(24)
            make.height.equalTo(48)
        }
        
        // 再想想按钮
        dialogView.addSubview(thinkAboutItButton)
        thinkAboutItButton.snp.makeConstraints { make in
            make.top.equalTo(subscribeButton.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-16)
        }
        
        // 更新价格和类型
        updatePriceAndType()
        updateFirstBuyDisplay()
        
        // 强制布局一次，确保渐变层frame正确
        setNeedsLayout()
        layoutIfNeeded()
    }
    
    private func setupCountdown() {
        dialogView.addSubview(countdownContainer)
        countdownContainer.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(40)
            make.centerX.equalToSuperview()
            make.height.equalTo(45)
        }
        
        // 小时十位
        countdownContainer.addSubview(hourTensLabel)
        
        // 小时个位
        countdownContainer.addSubview(hourOnesLabel)
        
        // 冒号1
        let colon1 = UILabel()
        colon1.text = ":"
        colon1.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        colon1.font = UIFont.bold(30)
        countdownContainer.addSubview(colon1)
        
        // 分钟十位
        countdownContainer.addSubview(minuteTensLabel)
        
        // 分钟个位
        countdownContainer.addSubview(minuteOnesLabel)
        
        // 冒号2
        let colon2 = UILabel()
        colon2.text = ":"
        colon2.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        colon2.font = UIFont.bold(30)
        countdownContainer.addSubview(colon2)
        
        // 秒十位
        countdownContainer.addSubview(secondTensLabel)
        
        // 秒个位
        countdownContainer.addSubview(secondOnesLabel)
        
        // 布局
        hourTensLabel.snp.makeConstraints { make in
            make.left.centerY.equalToSuperview()
            make.width.equalTo(35)
            make.height.equalTo(45)
        }
        
        hourOnesLabel.snp.makeConstraints { make in
            make.left.equalTo(hourTensLabel.snp.right).offset(4)
            make.centerY.equalToSuperview()
            make.width.equalTo(35)
            make.height.equalTo(45)
        }
        
        colon1.snp.makeConstraints { make in
            make.left.equalTo(hourOnesLabel.snp.right).offset(5)
            make.centerY.equalToSuperview()
        }
        
        minuteTensLabel.snp.makeConstraints { make in
            make.left.equalTo(colon1.snp.right).offset(5)
            make.centerY.equalToSuperview()
            make.width.equalTo(35)
            make.height.equalTo(45)
        }
        
        minuteOnesLabel.snp.makeConstraints { make in
            make.left.equalTo(minuteTensLabel.snp.right).offset(4)
            make.centerY.equalToSuperview()
            make.width.equalTo(35)
            make.height.equalTo(45)
        }
        
        colon2.snp.makeConstraints { make in
            make.left.equalTo(minuteOnesLabel.snp.right).offset(5)
            make.centerY.equalToSuperview()
        }
        
        secondTensLabel.snp.makeConstraints { make in
            make.left.equalTo(colon2.snp.right).offset(5)
            make.centerY.equalToSuperview()
            make.width.equalTo(35)
            make.height.equalTo(45)
        }
        
        secondOnesLabel.snp.makeConstraints { make in
            make.left.equalTo(secondTensLabel.snp.right).offset(4)
            make.centerY.equalToSuperview()
            make.width.equalTo(35)
            make.height.equalTo(45)
            make.right.equalToSuperview()
        }
    }
    
    private func createCountdownLabel() -> UILabel {
        let label = UILabel()
        label.backgroundColor = UIColor(red: 1.0, green: 0.95, blue: 0.13, alpha: 1.0) // #FFF621
        label.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        label.font = UIFont.bold(30)
        label.textAlignment = .center
        label.layer.cornerRadius = 10
        label.layer.masksToBounds = true
        label.text = "0"
        return label
    }
    
    private func setupPriceCard() {
        dialogView.addSubview(priceCardView)
        priceCardView.snp.makeConstraints { make in
            make.top.equalTo(countdownContainer.snp.bottom).offset(35)
            make.left.right.equalToSuperview().inset(24)
        }
        
        // 渐变背景 - 从左往右渐变
        // 使用默认三色渐变：#8809F4 -> #EE22FD -> #FFB28A
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.hex(0x8809F4).cgColor,
            UIColor.hex(0xEE22FD).cgColor,
            UIColor.hex(0xFFB28A).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0.5) // 左边中间（从左往右）
        gradient.endPoint = CGPoint(x: 1, y: 0.5) // 右边中间（从左往右）
        gradient.locations = [0.0, 0.5, 1.0]
        gradient.cornerRadius = 10
        // 设置初始frame（即使可能不准确，会在layoutSubviews中更新）
        gradient.frame = CGRect(x: 0, y: 0, width: 300, height: 80)
        priceCardView.layer.insertSublayer(gradient, at: 0)
        priceCardGradientLayer = gradient
        
        // 价格主标签容器（左侧）
        let priceContainer = UIView()
        priceCardView.addSubview(priceContainer)
        
        // 价格符号和主价格在同一行
        let priceMainContainer = UIView()
        priceContainer.addSubview(priceMainContainer)
        
        let priceSymbol = UILabel()
        priceSymbol.text = "$"
        priceSymbol.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        priceSymbol.font = UIFont.bold(20)
        priceMainContainer.addSubview(priceSymbol)
        
        priceMainContainer.addSubview(priceMainLabel)
        
        priceContainer.addSubview(priceSubLabel)
        
        // 价格主容器布局（符号+价格）
        priceSymbol.snp.makeConstraints { make in
            make.left.top.bottom.equalToSuperview()
        }
        
        priceMainLabel.snp.makeConstraints { make in
            make.left.equalTo(priceSymbol.snp.right).offset(2)
            make.top.bottom.equalToSuperview()
            make.right.equalToSuperview()
        }
        
        priceMainContainer.snp.makeConstraints { make in
            make.left.top.equalToSuperview()
        }
        
        priceSubLabel.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.top.equalTo(priceMainContainer.snp.bottom).offset(4)
            make.bottom.equalToSuperview()
        }
        
        // 类型标签容器（右侧）
        let typeContainer = UIView()
        priceCardView.addSubview(typeContainer)
        
        typeContainer.addSubview(typeTitleLabel)
        typeContainer.addSubview(typeSubLabel)
        
        typeTitleLabel.snp.makeConstraints { make in
            make.top.right.equalToSuperview()
        }
        
        typeSubLabel.snp.makeConstraints { make in
            make.top.equalTo(typeTitleLabel.snp.bottom).offset(4)
            make.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        // 类型容器布局（右侧，占一半空间）
        typeContainer.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16)
            make.top.equalToSuperview().offset(16)
            make.bottom.equalToSuperview().offset(-16)
        }
        
        // 价格容器布局（左侧，占一半空间）
        priceContainer.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.top.equalToSuperview().offset(16)
            make.bottom.equalToSuperview().offset(-16)
            make.right.equalTo(typeContainer.snp.left)
            make.width.equalTo(typeContainer)
        }
    }
    
    private func setupBottomDesc() {
        dialogView.addSubview(bottomDescLabel)
        bottomDescLabel.snp.makeConstraints { make in
            make.top.equalTo(priceCardView.snp.bottom).offset(20)
            make.left.right.equalToSuperview().inset(24)
        }
        
        applyBottomDescText(LocalString("订阅提示默认"))
        // 加载VIP折扣提示
        loadVipDiscountTips()
    }
    
    private func loadVipDiscountTips() {
        // 先尝试从缓存获取
        if let config = AppConfigManager.shared.getCachedConfig(),
           updateVipDiscountTips(config: config) {
            return
        }
        
        // 如果本地配置不存在或解析失败，尝试从服务器获取最新配置
        AppConfigManager.shared.getAppConfig(success: { [weak self] config in
            if !(self?.updateVipDiscountTips(config: config) ?? true) {
                self?.applyBottomDescText(LocalString("订阅提示默认"))
            }
        }, failure: { [weak self] _ in
            self?.applyBottomDescText(LocalString("订阅提示默认"))
        })
    }
    
    private func updateVipDiscountTips(config: AppConfigModel) -> Bool {
        guard let vipDiscountTips = config.vipDiscountTips, !vipDiscountTips.isEmpty else {
            return false
        }
        
        // 尝试解析JSON（支持多语言）
        guard let jsonData = vipDiscountTips.data(using: .utf8) else {
            // 如果不是JSON格式或解析失败，直接使用原字符串
            // 可能是普通字符串格式，直接使用
            applyBottomDescText(vipDiscountTips)
            return true
        }
        
        do {
            if let dict = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                // 是JSON格式，根据语言选择对应文本
                let langCode = LanguageManager.shared.currentLanguageCode
                var text: String?
                // 尝试匹配当前语言代码
                if let langText = dict[langCode] as? String {
                    text = langText
                } else if langCode.hasPrefix("zh") {
                    // 中文变体，尝试 zh_CN
                    if let zhText = dict["zh_CN"] as? String {
                        text = zhText
                    } else if let zhText = dict["zh-Hans"] as? String {
                        text = zhText
                    }
                } else if langCode.hasPrefix("en") {
                    // 英文变体，尝试 en_US
                    if let enText = dict["en_US"] as? String {
                        text = enText
                    } else if let enText = dict["en"] as? String {
                        text = enText
                    }
                }
                // 如果还是没找到，尝试默认值
                if text == nil {
                    if let zhText = dict["zh_CN"] as? String {
                        text = zhText
                    } else if let enText = dict["en_US"] as? String {
                        text = enText
                    }
                }
                if let text = text, !text.isEmpty {
                    applyBottomDescText(text)
                    return true
                }
            }
        } catch {
            // JSON解析失败，直接使用原字符串
        }
        
        // 如果不是JSON格式或解析失败，直接使用原字符串
        // 可能是普通字符串格式，直接使用
        applyBottomDescText(vipDiscountTips)
        return true
    }
    
    private func applyBottomDescText(_ text: String) {
        let displayText = text.isEmpty ? LocalString("订阅提示默认") : text
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        style.lineSpacing = 4.0
        let attributes: [NSAttributedString.Key: Any] = [
            .font: bottomDescLabel.font ?? UIFont.regular(11),
            .foregroundColor: bottomDescLabel.textColor ?? UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0),
            .paragraphStyle: style
        ]
        bottomDescLabel.attributedText = NSAttributedString(string: displayText, attributes: attributes)
    }
    
    private func updatePriceAndType() {
        if let payMoney = payMoney {
            priceMainLabel.text = payMoney
        }
        if let originalPrice = originalPrice {
            let attrStr = NSMutableAttributedString(string: "$\(originalPrice)")
            attrStr.addAttribute(.strikethroughStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 0, length: attrStr.length))
            priceSubLabel.attributedText = attrStr
        }
        if let typeRemark = typeRemark {
            typeSubLabel.text = typeRemark
        }
    }
    
    private func updateFirstBuyDisplay() {
        if firstBuy {
            typeTitleLabel.text = LocalString("首年")
            typeTitleLabel.isHidden = false
        } else {
            typeTitleLabel.isHidden = true
        }
    }
    
    // MARK: - Show & Dismiss
    
    private func show() {
        alpha = 0
        UIView.animate(withDuration: 0.3) {
            self.alpha = 1
        }
        startCountdown()
        
        // 确保渐变层frame正确更新
        DispatchQueue.main.async {
            self.setNeedsLayout()
            self.layoutIfNeeded()
        }
    }
    
    @objc private func dismiss() {
        stopCountdown()
        UIView.animate(withDuration: 0.3, animations: {
            self.alpha = 0
        }) { _ in
            self.removeFromSuperview()
        }
    }
    
    // MARK: - Countdown
    
    private func startCountdown() {
        remainingSeconds = Self.kCountdownDuration
        updateCountdownDisplay()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.countdownTick()
        }
    }
    
    private func stopCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }
    
    @objc private func countdownTick() {
        if remainingSeconds > 0 {
            remainingSeconds -= 1
            updateCountdownDisplay()
        } else {
            stopCountdown()
            dismiss()
        }
    }
    
    private func updateCountdownDisplay() {
        let hours = remainingSeconds / 3600
        let minutes = (remainingSeconds % 3600) / 60
        let seconds = remainingSeconds % 60
        
        hourTensLabel.text = "\(hours / 10)"
        hourOnesLabel.text = "\(hours % 10)"
        minuteTensLabel.text = "\(minutes / 10)"
        minuteOnesLabel.text = "\(minutes % 10)"
        secondTensLabel.text = "\(seconds / 10)"
        secondOnesLabel.text = "\(seconds % 10)"
    }
    
    // MARK: - Actions
    
    @objc private func subscribeButtonTapped(_ sender: UIButton) {
        guard let applePayManager = applePayManager, rechargeId > 0 else {
            onSubscribeListener?()
            return
        }
        createVipOrderAndPay()
    }
    
    @objc private func thinkAboutItTapped(_ sender: UIButton) {
        dismiss()
    }
    
    private func createVipOrderAndPay() {
        let params: [String: Any] = ["rechargeId": rechargeId]
        SVProgressHUD.show()
        NetworkManager.shared.POST(PayAPI.buyVip, parameters: params, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            guard let self = self else { return }
            
            // NetworkManager已经在基类中处理了code != 0的情况并显示错误信息，这里不需要重复处理
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [String: Any] else {
                return
            }
            
            if let productId = data["product_id"] as? String, !productId.isEmpty,
               let orderSn = data["order_sn"] as? String, !orderSn.isEmpty {
                self.currentServerOrderSn = orderSn
                let timestamp = String(format: "%lld", Int64(Date().timeIntervalSince1970 * 1000))
                self.startPurchase(productId: productId, orderId: orderSn, timestamp: timestamp)
            } else {
                SVProgressHUD.showError(withStatus: LocalString("订阅失败"))
            }
        }, failure: { _ in
            // NetworkManager已经在基类中自动显示错误信息，这里不需要重复显示
        })
    }
    
    private func startPurchase(productId: String, orderId: String, timestamp: String) {
        // 设置代理
        applePayManager?.addDelegate(self)
        applePayManager?.purchaseProduct(productId: productId, orderId: orderId, timestamp: timestamp)
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // 更新价格卡片渐变层frame，确保完全对齐
        if let gradientLayer = priceCardGradientLayer, !priceCardView.bounds.isEmpty {
            // 确保渐变层的frame完全等于bounds，origin也要是(0,0)
            gradientLayer.frame = CGRect(x: 0, y: 0, width: priceCardView.bounds.width, height: priceCardView.bounds.height)
        }
    }
    
    deinit {
        stopCountdown()
    }
}

// MARK: - ApplePayManagerDelegate

extension SubscribeDialog: ApplePayManagerDelegate {
    
    func applePayManager(_ manager: ApplePayManager, didPurchaseSuccessWithTransaction transaction: SKPaymentTransaction, productId: String) {
        // ApplePayManager 已经在内部验证了收据，这里只需要完成交易和刷新用户信息
        // 完成交易（消耗型商品需要调用此方法）
        applePayManager?.finishTransaction(transaction)
        
        // 显示成功提示
        SVProgressHUD.showSuccess(withStatus: LocalString("订阅成功"))
        
        // 关闭对话框
        dismiss()
        
        // 刷新用户信息
        UserInfoManager.shared.refreshCurrentUserInfo(success: { _ in
            // 刷新完成
        }, failure: { _ in })
        
        // 清除缓存的订单信息（如果存在）
        if let transactionId = transaction.transactionIdentifier {
            PaymentOrderCacheManager.shared.clearPendingOrder(transactionId: transactionId)
        }
    }
    
    func applePayManager(_ manager: ApplePayManager, didPurchaseFailWithError error: Error) {
        SVProgressHUD.showError(withStatus: error.localizedDescription.isEmpty ? LocalString("订阅失败") : error.localizedDescription)
    }
}

