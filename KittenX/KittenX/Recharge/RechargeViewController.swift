//
//  RechargeViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import StoreKit
import SVProgressHUD
import QuartzCore
import ObjectiveC

/// 渐变背景视图
class GradientView: UIView {
    private var gradientLayer: CAGradientLayer?
    
    func setupGradient(colors: [UIColor], startPoint: CGPoint, endPoint: CGPoint) {
        gradientLayer?.removeFromSuperlayer()
        
        let layer = CAGradientLayer()
        layer.colors = colors.map { $0.cgColor }
        layer.startPoint = startPoint
        layer.endPoint = endPoint
        self.layer.insertSublayer(layer, at: 0)
        gradientLayer = layer
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer?.frame = bounds
    }
}

/// 充值页面
class RechargeViewController: BaseViewController {
    
    // MARK: - UI Components
    
    /// 标题Label
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("Coins")
        label.font = UIFont.bold(20)
        label.textColor = .white
        return label
    }()
    
    /// Details按钮
    private lazy var detailsButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("Details"), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.addTarget(self, action: #selector(detailsButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 余额显示区域
    private lazy var balanceView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 金币图标
    private lazy var coinIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_mine_coin_default")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 余额数字
    private lazy var balanceLabel: UILabel = {
        let label = UILabel()
        label.text = "0"
        label.font = UIFont.bold(36)
        label.textColor = .white
        return label
    }()
    
    /// ScrollView
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.backgroundColor = .clear
        return scrollView
    }()
    
    /// 套餐容器视图
    private lazy var packagesContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 购买按钮
    private lazy var buyButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("Buy"))
        button.cornerRadius = 25
        button.buttonHeight = 50
        button.setTitleColor(.white, for: .normal)
        button.addTarget(self, action: #selector(buyButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 看广告按钮
    private var watchAdButton: GradientButton?
    
    // MARK: - Properties
    
    /// 套餐视图数组
    private var packageViews: [UIView] = []
    
    /// 充值列表
    private var rechargeList: [RechargeItemModel] = []
    
    /// 选中的套餐
    private var selectedItem: RechargeItemModel?
    
    /// 支付管理器
    private var applePayManager: ApplePayManager?
    
    /// 当前服务器订单号
    private var currentServerOrderSn: String?
    
    /// 当前充值ID
    private var currentRechargeId: Int = 0
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        KittenXLog("RechargeViewController viewDidLoad")
        
        setupUI()
        setupApplePay()
        loadRechargeList()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // 更新余额显示
        updateBalance()
        
        // 更新看广告按钮状态
        if watchAdButton != nil {
            updateWatchAdButtonState()
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // 更新折扣标签的圆角mask和边框状态
        for (index, packageView) in packageViews.enumerated() {
            // 更新折扣标签圆角
            for subview in packageView.subviews {
                if needsMaskUpdate(subview) && subview.bounds.size.width > 0 && subview.bounds.size.height > 0 {
                    updateDiscountBadgeMask(subview)
                }
            }
            
            // 确保边框状态正确（优先使用associated object，如果失败则通过tag查找）
            var backgroundView: UIView? = objc_getAssociatedObject(packageView, "backgroundView") as? UIView
            if backgroundView == nil {
                backgroundView = packageView.viewWithTag(1001)
            }
            
            guard let backgroundView = backgroundView else {
                continue
            }
            
            // 确保backgroundView的bounds已设置
            if backgroundView.bounds.size.width > 0 && backgroundView.bounds.size.height > 0 {
                if index < rechargeList.count {
                    let item = rechargeList[index]
                    let shouldShowBorder = (item.rechargeId == selectedItem?.rechargeId)
                    if shouldShowBorder {
                        backgroundView.layer.borderWidth = 2
                        backgroundView.layer.borderColor = UIColor.hex(0xEA89DE).cgColor
                        // 强制刷新
                        backgroundView.layer.setNeedsDisplay()
                    } else {
                        backgroundView.layer.borderWidth = 0
                        backgroundView.layer.borderColor = UIColor.clear.cgColor
                    }
                }
            }
        }
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        // 设置背景渐变
        setupGradientBackground()
        
        // 设置标题栏
        setupTitleBar()
        
        // 设置余额显示
        setupBalanceView()
        
        // 设置充值套餐容器
        setupPackagesContainer()
        
        // 设置购买按钮
        setupBuyButton()
        
        // 设置看广告按钮
        setupWatchAdButton()
    }
    
    private func setupGradientBackground() {
        // 使用背景图片（如果有）或黑色背景
        view.backgroundColor = .black
        
        // 如果有充值页面背景图，可以在这里添加
        // let bgImageView = UIImageView(image: UIImage(named: "bg_recharge"))
        // bgImageView.contentMode = .scaleAspectFill
        // view.insertSubview(bgImageView, at: 0)
        // bgImageView.snp.makeConstraints { make in
        //     make.edges.equalToSuperview()
        // }
    }
    
    private func setupTitleBar() {
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(customBackButton.snp.right).offset(15)
            make.centerY.equalTo(customBackButton)
        }
        
        view.addSubview(detailsButton)
        detailsButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-20)
            make.centerY.equalTo(customBackButton)
            make.height.equalTo(30)
        }
    }
    
    private func setupBalanceView() {
        view.addSubview(balanceView)
        balanceView.snp.makeConstraints { make in
            make.top.equalTo(customBackButton.snp.bottom).offset(30)
            make.left.right.equalToSuperview()
            make.height.equalTo(75)
        }
        
        // 背景图片
        let bgImageView = UIImageView()
        bgImageView.image = UIImage(named: "bg_coin_pro")
        bgImageView.contentMode = .scaleToFill
        balanceView.addSubview(bgImageView)
        balanceView.sendSubviewToBack(bgImageView)
        bgImageView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview()
            make.width.equalToSuperview()
            make.height.equalTo(100)
        }
        
        // Coins标签
        let coinsTitleLabel = UILabel()
        coinsTitleLabel.text = "\(LocalString("Coins")):"
        coinsTitleLabel.font = UIFont.regular(16)
        coinsTitleLabel.textColor = .white
        balanceView.addSubview(coinsTitleLabel)
        coinsTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(15)
            make.left.equalToSuperview().offset(30)
        }
        
        // 余额数字
        balanceView.addSubview(balanceLabel)
        balanceLabel.snp.makeConstraints { make in
            make.left.equalTo(coinsTitleLabel)
            make.top.equalTo(coinsTitleLabel.snp.bottom).offset(0)
        }
    }
    
    private func setupPackagesContainer() {
        packageViews = []
        
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(balanceView.snp.bottom).offset(30)
            make.left.right.equalToSuperview()
            make.height.equalTo(330)
        }
        
        scrollView.addSubview(packagesContainerView)
        packagesContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
            make.height.greaterThanOrEqualTo(100)
        }
    }
    
    private func setupBuyButton() {
        view.addSubview(buyButton)
        buyButton.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(20)
            make.top.equalTo(scrollView.snp.bottom).offset(40)
            make.height.equalTo(50)
        }
    }
    
    private func setupWatchAdButton() {
        // Google 激励广告（AdMob）已关闭，这里不再创建“看广告得金币”按钮
//        // 检查是否有充值广告配置
//        guard let adConfig = AdMobManager.shared.getConfig(placement: .recharge, adType: .rewarded),
//              !adConfig.adUnitId.isEmpty else {
//            return
//        }
//
//        // 检查剩余次数并创建按钮
//        AdMobManager.shared.getLeftRewardCount(placement: .recharge, success: { [weak self] leftCount in
//            DispatchQueue.main.async {
//                guard let self = self else { return }
//
//                // 渐变颜色：如果剩余次数为0则颜色#EAEDE4且不可点击，否则使用默认三色渐变
//                let isEnabled = leftCount > 0
//
//                // 分两行显示：第一行 "Watch ads and get coins"，第二行 "for free(3 times)"
//                let buttonTitle = String(format: LocalString("watch_ads_and_get_coins_for_free"), leftCount)
//
//                let button: GradientButton
//                if isEnabled {
//                    button = GradientButton.button(title: buttonTitle)
//                } else {
//                    button = GradientButton.button(title: buttonTitle, startColor: UIColor.hex(0xEAEDE4), endColor: UIColor.hex(0xEAEDE4))
//                }
//                button.cornerRadius = self.buyButton.cornerRadius
//                button.buttonHeight = 50
//                button.setTitleColor(UIColor.hex(0x333333), for: .normal)
//                button.titleLabel?.font = UIFont.regular(17)
//                button.titleLabel?.numberOfLines = 0
//                button.titleLabel?.textAlignment = .center
//                button.titleLabel?.lineBreakMode = .byWordWrapping
//                button.isEnabled = isEnabled
//                button.addTarget(self, action: #selector(self.watchAdButtonTapped), for: .touchUpInside)
//                self.view.addSubview(button)
//
//                button.snp.makeConstraints { make in
//                    make.left.right.equalToSuperview().inset(20)
//                    make.bottom.equalTo(self.view.safeAreaLayoutGuide).offset(-20)
//                    make.height.equalTo(50)
//                }
//
//                // 更新购买按钮约束
//                self.buyButton.snp.remakeConstraints { make in
//                    make.bottom.equalTo(button.snp.top).offset(-15)
//                    // 把原来给 buyButton 写的其他约束一并写上
//                    make.left.right.equalToSuperview().inset(20)
////                    make.top.equalTo(scrollView.snp.bottom).offset(40)
//                    make.height.equalTo(50)
//                }
//
//                self.watchAdButton = button
//            }
//        }, failure: { error in
//            // 获取次数失败，不显示看广告按钮
//        })
    }
    
    private func updateWatchAdButtonState() {
        // Google 激励广告已关闭，这里不再更新广告按钮状态
//        AdMobManager.shared.getLeftRewardCount(placement: .recharge, success: { [weak self] leftCount in
//            DispatchQueue.main.async {
//                guard let self = self, let button = self.watchAdButton else {
//                    return
//                }
//
//                // 更新按钮状态和样式
//                let isEnabled = leftCount > 0
//
//                if isEnabled {
//                    // 使用默认三色渐变
//                    button.gradientColors = [
//                        UIColor.hex(0x8809F4),
//                        UIColor.hex(0xEE22FD),
//                        UIColor.hex(0xFFB28A)
//                    ]
//                } else {
//                    // 禁用状态使用灰色
//                    button.gradientStartColor = UIColor.hex(0xEAEDE4)
//                    button.gradientEndColor = UIColor.hex(0xEAEDE4)
//                }
//                button.isEnabled = isEnabled
//
//                // 更新标题显示剩余次数
//                let buttonTitle = String(format: LocalString("watch_ads_and_get_coins_for_free"), leftCount)
//                button.setTitle(buttonTitle, for: .normal)
//            }
//        }, failure: { error in
//            // 获取次数失败，保持按钮可用
//        })
    }
    
    // MARK: - Setup Apple Pay
    
    private func setupApplePay() {
        applePayManager = ApplePayManager.shared
        applePayManager?.initialize(delegate: self)
    }
    
    // MARK: - Data Loading
    
    private func loadRechargeList() {
        // iOS平台使用applePay
        let paymentCode = "applePay"
        
        KittenXLog("开始加载充值列表，paymentCode: \(paymentCode)")
        SVProgressHUD.show(withStatus: LocalString("加载中"))
        
        let parameters: [String: Any] = [
            "paymentCode": paymentCode
        ]
        
        NetworkManager.shared.GET(PayAPI.rechargeList, parameters: parameters, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            
            guard let self = self else { return }
            
            KittenXLog("充值列表请求成功，响应: \(responseObject)")
            
            guard let dict = responseObject as? [String: Any],
                  let dataArray = dict["data"] as? [[String: Any]] else {
                KittenXError("充值列表数据格式错误，data不是数组类型")
                DispatchQueue.main.async {
                    SVProgressHUD.showError(withStatus: LocalString("数据加载失败"))
                }
                return
            }
            
            self.rechargeList = RechargeItemModel.modelsFromResponse(dataArray)
            KittenXLog("解析充值列表成功，共 \(self.rechargeList.count) 个套餐")
            
            // 主线程更新UI
            DispatchQueue.main.async {
                self.updatePackagesUI()
            }
        }, failure: { error in
            KittenXError("加载充值列表失败: \(error.localizedDescription)")
            // 错误提示由 NetworkManager 自动显示
        })
    }
    
    // MARK: - Update UI
    
    private func updateBalance() {
        let coinsValue = UserInfoManager.shared.getSurplusMxdDiamond()
        balanceLabel.text = "\(coinsValue)"
    }
    
    private func updatePackagesUI() {
        KittenXLog("开始更新充值套餐UI，套餐数量: \(rechargeList.count)")
        
        // 清除旧的套餐视图
        for view in packageViews {
            view.removeFromSuperview()
        }
        packageViews.removeAll()
        
        if rechargeList.isEmpty {
            KittenXError("充值列表为空，无法显示套餐")
            return
        }
        
        if selectedItem == nil {
            selectedItem = rechargeList.first
        }
        
        // 计算布局参数（paddingHorizontal 20dp，itemSpacing 15dp，3列）
        let screenWidth = Screen.width
        let margin: CGFloat = 20
        let itemSpacing: CGFloat = 15
        let itemsPerRow = 3
        let itemWidth = (screenWidth - margin * 2 - itemSpacing * CGFloat(itemsPerRow - 1)) / CGFloat(itemsPerRow)
        let itemHeight: CGFloat = 139.5 // 127 + 12.5
        
        KittenXLog("布局参数 - 屏幕宽度: \(screenWidth), 每个卡片宽度: \(itemWidth), 高度: \(itemHeight)")
        
        // 创建套餐卡片
        for (index, item) in rechargeList.enumerated() {
            let row = index / itemsPerRow
            let col = index % itemsPerRow
            
            let packageView = createPackageView(with: item)
            packagesContainerView.addSubview(packageView)
            packageViews.append(packageView)
            
            packageView.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(margin + CGFloat(col) * (itemWidth + itemSpacing))
                make.top.equalToSuperview().offset(20 + CGFloat(row) * (itemHeight + 5))
                make.width.equalTo(itemWidth)
                make.height.equalTo(itemHeight)
            }
            
            // 添加点击手势
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(packageTapped(_:)))
            packageView.addGestureRecognizer(tapGesture)
            packageView.tag = index
            packageView.isUserInteractionEnabled = true
            
            KittenXLog("创建套餐卡片 \(index) - 金币: \(item.buyNum), 价格: \(item.payMoney), 位置: 行\(row) 列\(col)")
        }
        
        // 更新容器高度
        let totalRows = (rechargeList.count + itemsPerRow - 1) / itemsPerRow
        let containerHeight = 20 * 2 + CGFloat(totalRows) * itemHeight + CGFloat(totalRows - 1) * 5
        
        packagesContainerView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
            make.height.equalTo(containerHeight)
        }
        
        // 强制更新布局
        view.setNeedsLayout()
        view.layoutIfNeeded()
        
        // 更新选中状态
        updateSelectedPackage()
        
        // 确保折扣标签圆角正确应用
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            for packageView in self.packageViews {
                for subview in packageView.subviews {
                    if self.needsMaskUpdate(subview) && subview.bounds.size.width > 0 && subview.bounds.size.height > 0 {
                        self.updateDiscountBadgeMask(subview)
                    }
                }
            }
        }
        
        KittenXLog("套餐UI更新完成，容器高度: \(containerHeight)")
    }
    
    private func createPackageView(with item: RechargeItemModel) -> UIView {
        // 套餐卡片容器
        let packageView = UIView()
        packageView.backgroundColor = .clear
        packageView.clipsToBounds = false // 确保不裁剪子view的边框
        
        // 背景view（显示背景色）
        let backgroundView = UIView()
        backgroundView.tag = 1001 // 使用tag来标识背景view
        backgroundView.backgroundColor = UIColor.hex(0x292830)
        backgroundView.layer.cornerRadius = 12
        backgroundView.layer.masksToBounds = false
        backgroundView.layer.borderWidth = 0
        backgroundView.layer.borderColor = UIColor.hex(0xEA89DE).cgColor
        // 确保layer能正确渲染边框
        backgroundView.layer.shouldRasterize = false
        backgroundView.layer.rasterizationScale = UIScreen.main.scale
        // 确保不透明
        backgroundView.isOpaque = false
        backgroundView.layer.isOpaque = false
        packageView.addSubview(backgroundView)
        
        backgroundView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(12.5)
            make.height.equalTo(127)
        }
        
        // 保存背景view引用，用于边框设置（使用tag作为备用方案）
        objc_setAssociatedObject(packageView, "backgroundView", backgroundView, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        
        // 确保背景view在正确的层级（在折扣标签下方）
        packageView.sendSubviewToBack(backgroundView)
        
        // 折扣标签（如果有）- 与item顶部对齐
        if let discountRemark = item.discountRemark, !discountRemark.isEmpty {
            let discountBadge = GradientView()
            discountBadge.clipsToBounds = true
            packageView.addSubview(discountBadge)
            
            // 折扣标签渐变背景（从左到右：#C2BEE6到#EA89DE）
            discountBadge.setupGradient(
                colors: [UIColor.hex(0xC2BEE6), UIColor.hex(0xEA89DE)],
                startPoint: CGPoint(x: 0, y: 0.5),
                endPoint: CGPoint(x: 1, y: 0.5)
            )
            
            let discountLabel = UILabel()
            discountLabel.text = discountRemark
            discountLabel.font = UIFont.bold(10)
            discountLabel.textColor = UIColor.hex(0x333333)
            discountLabel.textAlignment = .center
            discountBadge.addSubview(discountLabel)
            
            discountBadge.snp.makeConstraints { make in
                make.top.right.equalToSuperview()
                make.height.equalTo(25)
            }
            
            discountLabel.snp.makeConstraints { make in
                make.edges.equalToSuperview().inset(UIEdgeInsets(top: 3, left: 8, bottom: 3, right: 8))
            }
            
            // 标记需要更新mask
            objc_setAssociatedObject(discountBadge, "needsMaskUpdate", true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            
            // 延迟设置圆角mask，确保bounds已计算
            DispatchQueue.main.async {
                if discountBadge.bounds.size.width > 0 && discountBadge.bounds.size.height > 0 {
                    self.updateDiscountBadgeMask(discountBadge)
                }
            }
        }
        
        // 金币图标 - 在背景view中
        let coinIcon = UIImageView()
        coinIcon.image = UIImage(named: "icon_mine_coin_default")
        coinIcon.contentMode = .scaleAspectFit
        backgroundView.addSubview(coinIcon)
        
        coinIcon.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(20)
            make.width.height.equalTo(28)
        }
        
        // 金币数量 - 在背景view中
        let coinsLabel = UILabel()
        coinsLabel.text = "\(item.buyNum)"
        coinsLabel.font = UIFont.bold(20)
        coinsLabel.textColor = UIColor.hex(0xEB1FFD)
        coinsLabel.textAlignment = .center
        backgroundView.addSubview(coinsLabel)
        
        coinsLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(coinIcon.snp.bottom).offset(10)
            make.left.right.equalToSuperview().inset(5)
        }
        
        // 价格 - 在背景view中
        let priceLabel = UILabel()
        priceLabel.text = String(format: "$ %.2f", item.payMoney)
        priceLabel.font = UIFont.regular(14)
        priceLabel.textColor = UIColor.hex(0x999999)
        priceLabel.textAlignment = .center
        backgroundView.addSubview(priceLabel)
        
        priceLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-15)
            make.left.right.equalToSuperview().inset(5)
        }
        
        return packageView
    }
    
    private func updateSelectedPackage() {
        // 更新所有套餐视图的选中状态
        for (index, packageView) in packageViews.enumerated() {
            // 获取背景view（优先使用associated object，如果失败则通过tag查找）
            var backgroundView: UIView? = objc_getAssociatedObject(packageView, "backgroundView") as? UIView
            if backgroundView == nil {
                // 如果associated object失败，通过tag查找
                backgroundView = packageView.viewWithTag(1001)
            }
            
            guard let backgroundView = backgroundView else {
                KittenXLog("无法找到backgroundView - index: \(index)")
                continue
            }
            
            // 确保背景色为 #292830
            backgroundView.backgroundColor = UIColor.hex(0x292830)
            
            if index < rechargeList.count {
                let item = rechargeList[index]
                let isSelected = (item.rechargeId == selectedItem?.rechargeId)
                
                if isSelected {
                    // 选中状态：显示边框
                    backgroundView.layer.borderWidth = 2
                    backgroundView.layer.borderColor = UIColor.hex(0xEA89DE).cgColor
                    // 强制刷新layer
                    backgroundView.layer.setNeedsDisplay()
                    backgroundView.setNeedsDisplay()
                    if let borderColor = backgroundView.layer.borderColor {
                        let uiColor = UIColor(cgColor: borderColor)
                        KittenXLog("设置边框 - item: \(item.rechargeId), borderWidth: \(backgroundView.layer.borderWidth), borderColor: \(uiColor)")
                    } else {
                        KittenXLog("设置边框 - item: \(item.rechargeId), borderWidth: \(backgroundView.layer.borderWidth), borderColor: nil")
                    }
                } else {
                    // 未选中状态：隐藏边框
                    backgroundView.layer.borderWidth = 0
                    backgroundView.layer.borderColor = UIColor.clear.cgColor
                }
            }
            
            // 强制更新布局
            packageView.setNeedsLayout()
            packageView.layoutIfNeeded()
            backgroundView.setNeedsLayout()
            backgroundView.layoutIfNeeded()
        }
        
        // 延迟再次设置边框，确保不会被 layoutSubviews 覆盖
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            for (index, packageView) in self.packageViews.enumerated() {
                // 获取背景view（优先使用associated object，如果失败则通过tag查找）
                var backgroundView: UIView? = objc_getAssociatedObject(packageView, "backgroundView") as? UIView
                if backgroundView == nil {
                    backgroundView = packageView.viewWithTag(1001)
                }
                
                guard let backgroundView = backgroundView else {
                    continue
                }
                
                if index < self.rechargeList.count {
                    let item = self.rechargeList[index]
                    if item.rechargeId == self.selectedItem?.rechargeId {
                        backgroundView.layer.borderWidth = 2
                        backgroundView.layer.borderColor = UIColor.hex(0xEA89DE).cgColor
                        backgroundView.layer.setNeedsDisplay()
                        backgroundView.setNeedsDisplay()
                        // 强制刷新
                        CATransaction.flush()
                        KittenXLog("延迟设置边框 - item: \(item.rechargeId), bounds: \(backgroundView.bounds)")
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func getGradientLayer(from view: UIView) -> CAGradientLayer? {
        return objc_getAssociatedObject(view, "gradientLayer") as? CAGradientLayer
    }
    
    private func needsMaskUpdate(_ view: UIView) -> Bool {
        return objc_getAssociatedObject(view, "needsMaskUpdate") as? Bool ?? false
    }
    
    private func updateDiscountBadgeMask(_ badge: UIView) {
        let cornerRadius: CGFloat = 12.5
        let maskPath = UIBezierPath(
            roundedRect: badge.bounds,
            byRoundingCorners: [.topLeft, .topRight, .bottomLeft],
            cornerRadii: CGSize(width: cornerRadius, height: cornerRadius)
        )
        let maskLayer = CAShapeLayer()
        maskLayer.frame = badge.bounds
        maskLayer.path = maskPath.cgPath
        badge.layer.mask = maskLayer
    }
    
    // MARK: - Actions
    
    @objc private func detailsButtonTapped(_ sender: UIButton) {
        KittenXLog("Details按钮被点击")
        // 跳转到充值详情页面
        let detailsVC = RechargeDetailsViewController()
        navigationController?.pushViewController(detailsVC, animated: true)
    }
    
    @objc private func packageTapped(_ gesture: UITapGestureRecognizer) {
        guard let view = gesture.view else { return }
        let index = view.tag
        if index >= 0 && index < rechargeList.count {
            selectedItem = rechargeList[index]
            updateSelectedPackage()
            KittenXLog("选中充值套餐: \(selectedItem?.buyNum ?? 0) coins, $\(selectedItem?.payMoney ?? 0)")
        }
    }
    
    @objc private func buyButtonTapped(_ sender: UIButton) {
        guard let item = selectedItem else {
            SVProgressHUD.showError(withStatus: LocalString("请选择充值套餐"))
            return
        }
        
        KittenXLog("购买按钮被点击，选中套餐ID: \(item.rechargeId)")
        startPurchase(with: item)
    }
    
    @objc private func watchAdButtonTapped() {
        // Google 激励广告已关闭，这里不再展示广告
//        AdMobManager.shared.showRewardedAd(placement: .recharge, success: { [weak self] coins in
//            // 奖励发放成功，更新用户信息和余额显示
//            UserInfoManager.shared.refreshCurrentUserInfo(success: { userInfo in
//                DispatchQueue.main.async {
//                    self?.updateBalance()
//                    self?.updateWatchAdButtonState()
//                    SignSuccessDialog.show(reward: coins, title: LocalString("get_coins_success_title"))
//                }
//            }, failure: { _ in })
//        }, failure: { error in
//            KittenXError("展示激励广告失败: \(error.localizedDescription)")
//        })
    }
    
    // MARK: - Purchase Flow
    
    private func startPurchase(with item: RechargeItemModel) {
        guard let manager = applePayManager else {
            SVProgressHUD.showError(withStatus: LocalString("支付服务未初始化"))
            return
        }
        
        let params: [String: Any] = ["rechargeId": item.rechargeId]
        SVProgressHUD.show()
        
        NetworkManager.shared.POST(PayAPI.buyVip, parameters: params, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [String: Any],
                  let productId = data["product_id"] as? String,
                  !productId.isEmpty,
                  let orderSn = data["order_sn"] as? String,
                  !orderSn.isEmpty else {
                KittenXError("创建订单失败：响应数据格式错误，rechargeId: \(item.rechargeId)")
                SVProgressHUD.showError(withStatus: LocalString("充值失败"))
                return
            }
            
            KittenXLog("创建订单成功，rechargeId: \(item.rechargeId), productId: \(productId), orderSn: \(orderSn)")
            
            self.currentServerOrderSn = orderSn
            self.currentRechargeId = item.rechargeId
            let timestamp = String(format: "%lld", Int64(Date().timeIntervalSince1970 * 1000))
            self.launchApplePayment(productId: productId, orderId: orderSn, timestamp: timestamp, rechargeId: item.rechargeId)
        }, failure: { _ in
            // NetworkManager已经在基类中自动显示错误信息，这里不需要重复显示
        })
    }
    
    private func launchApplePayment(productId: String, orderId: String, timestamp: String, rechargeId: Int) {
        KittenXLog("发起Apple支付，productId: \(productId), orderId: \(orderId), rechargeId: \(rechargeId)")
        applePayManager?.purchaseProduct(productId: productId, orderId: orderId, timestamp: timestamp)
    }
    
    private func refreshUserInfoAndBalance() {
        UserInfoManager.shared.refreshCurrentUserInfo(success: { [weak self] userInfo in
            DispatchQueue.main.async {
                self?.updateBalance()
            }
        }, failure: { error in
            DispatchQueue.main.async {
                // 即使失败也更新余额（使用本地缓存）
                // self?.updateBalance()
            }
        })
    }
}

// MARK: - ApplePayManagerDelegate

extension RechargeViewController: ApplePayManagerDelegate {
    
    func applePayManager(_ manager: ApplePayManager, didPurchaseSuccessWithTransaction transaction: SKPaymentTransaction, productId: String) {
        // ApplePayManager 已经在内部验证了收据，这里只需要完成交易和刷新用户信息
        // 完成交易（消耗型商品需要调用此方法）
        applePayManager?.finishTransaction(transaction)
        
        // 显示成功提示
        SVProgressHUD.showSuccess(withStatus: LocalString("充值成功"))
        
        // 刷新用户信息和余额
        refreshUserInfoAndBalance()
        
        // 清除缓存的订单信息（如果存在）
        if let transactionId = transaction.transactionIdentifier {
            PaymentOrderCacheManager.shared.clearPendingOrder(transactionId: transactionId)
        }
    }
    
    func applePayManager(_ manager: ApplePayManager, didPurchaseFailWithError error: Error) {
        let message = error.localizedDescription.isEmpty ? LocalString("充值失败") : error.localizedDescription
        SVProgressHUD.showError(withStatus: message)
    }
}

