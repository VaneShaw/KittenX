//
//  SubscriptionViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD
import StoreKit

/// 订阅页面视图控制器
class SubscriptionViewController: BaseViewController {
    
    // MARK: - UI Components
    
    /// ScrollView
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()
    
    /// ContentView
    private lazy var contentView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 标题图片
    private lazy var titleImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_title")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 特权容器
    private lazy var privilegeContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 特权1标签
    private lazy var privilege1Label: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(15)
        return label
    }()
    
    /// 特权2标签
    private lazy var privilege2Label: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(15)
        return label
    }()
    
    /// 特权3标签
    private lazy var privilege3Label: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(15)
        return label
    }()
    
    /// 特权4标签
    private lazy var privilege4Label: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(15)
        return label
    }()
    
    /// 特权5标签
    private lazy var privilege5Label: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(15)
        return label
    }()
    
    /// CollectionView
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(SubscribeVipCell.self, forCellWithReuseIdentifier: "SubscribeVipCell")
        return collectionView
    }()
    
    /// 订阅按钮（已隐藏）
    private lazy var subscribeButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("订阅按钮"))
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.bold(16)
        button.cornerRadius = 25
        button.buttonHeight = 50
        // 使用默认渐变色（紫色到粉色到橙色）
        button.addTarget(self, action: #selector(subscribeButtonTapped(_:)), for: .touchUpInside)
        button.isHidden = true
        return button
    }()
    
    /// Week订阅按钮
    private lazy var weekSubscribeButton: GradientButton = {
        let button = GradientButton.button(title: "")
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.bold(16)
        button.cornerRadius = 25
        button.buttonHeight = 50
        // 使用默认渐变色（紫色到粉色到橙色）
        button.addTarget(self, action: #selector(weekSubscribeButtonTapped(_:)), for: .touchUpInside)
        button.isHidden = true // 初始隐藏，数据加载后显示
        return button
    }()
    
    /// Year订阅按钮
    private lazy var yearSubscribeButton: GradientButton = {
        let button = GradientButton.button(title: "")
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.bold(16)
        button.cornerRadius = 25
        button.buttonHeight = 50
        // 使用默认渐变色（紫色到粉色到橙色）
        button.addTarget(self, action: #selector(yearSubscribeButtonTapped(_:)), for: .touchUpInside)
        button.isHidden = true // 初始隐藏，数据加载后显示
        return button
    }()
    
    /// 提示文字
    private lazy var tipsLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("订阅提示默认")
        label.textColor = UIColor(white: 0.6, alpha: 1.0)
        label.font = UIFont.regular(11)
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
    
    /// 底部链接容器
    private lazy var linksContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 隐私政策按钮
    private lazy var privacyPolicyButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("隐私政策"), for: .normal)
        button.setTitleColor(UIColor(white: 0.6, alpha: 1.0), for: .normal)
        button.titleLabel?.font = UIFont.regular(12)
        button.addTarget(self, action: #selector(privacyPolicyTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 用户协议按钮
    private lazy var userAgreementButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("用户协议"), for: .normal)
        button.setTitleColor(UIColor(white: 0.6, alpha: 1.0), for: .normal)
        button.titleLabel?.font = UIFont.regular(12)
        button.addTarget(self, action: #selector(userAgreementTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 订阅协议按钮
    private lazy var subscriptionAgreementButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("订阅协议"), for: .normal)
        button.setTitleColor(UIColor(white: 0.6, alpha: 1.0), for: .normal)
        button.titleLabel?.font = UIFont.regular(11)
        button.addTarget(self, action: #selector(subscriptionAgreementTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Data
    
    /// VIP数据
    private var vipData: VipListDataModel?
    
    /// VIP选项列表
    private var vipItems: [VipItemModel] = []
    
    /// 当前选中的索引
    private var selectedIndex: Int = 0
    
    /// Week套餐数据
    private var weekVipItem: VipItemModel?
    
    /// Year套餐数据
    private var yearVipItem: VipItemModel?
    
    /// ApplePay管理器
    private var applePayManager: ApplePayManager?
    
    /// 当前服务器订单号
    private var currentServerOrderSn: String?
    
    /// 当前充值ID
    private var currentRechargeId: Int = 0
    
    /// 弹窗标记（本次app启动是否已弹过）
    private var hasShownDialogThisSession: Bool = false
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .black
        selectedIndex = 0
        hasShownDialogThisSession = UserDefaults.standard.bool(forKey: "SubscribeHasShownDialogThisSession")
        
        setupUI()
        setupApplePay()
        loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        showBackButton = false
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // GradientButton会自动处理渐变层frame，无需手动更新
    }
    
    // MARK: - Class Methods
    
    /// 重置订阅弹窗会话标记（在App启动时调用）
    static func resetSessionDialogFlag() {
        // 在AppDelegate启动时调用此方法重置标记
        UserDefaults.standard.set(false, forKey: "SubscribeHasShownDialogThisSession")
        UserDefaults.standard.synchronize()
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        // ScrollView
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // ContentView
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
        
        // 标题图片
        contentView.addSubview(titleImageView)
        titleImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(SafeArea.top + SafeArea.navigationBarHeight)
            make.centerX.equalToSuperview()
            make.width.equalTo(190)
            make.height.equalTo(40)
        }
        
        // 特权容器
        contentView.addSubview(privilegeContainerView)
        privilegeContainerView.snp.makeConstraints { make in
            make.top.equalTo(titleImageView.snp.bottom).offset(30)
            make.left.right.equalToSuperview().inset(20)
        }
        
        // 特权项
        setupPrivilegeItems()
        
        // CollectionView（已隐藏）
        collectionView.register(SubscribeVipCell.self, forCellWithReuseIdentifier: "SubscribeVipCell")
        contentView.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.top.equalTo(privilegeContainerView.snp.bottom).offset(16)
            make.left.right.equalToSuperview()
            make.height.equalTo(200)
        }
        collectionView.isHidden = true
        
        // Week订阅按钮
        contentView.addSubview(weekSubscribeButton)
        weekSubscribeButton.snp.makeConstraints { make in
            make.top.equalTo(privilegeContainerView.snp.bottom).offset(22) // 向上移动25px: 47 - 25 = 22
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(50)
        }
        
        // Year订阅按钮
        contentView.addSubview(yearSubscribeButton)
        yearSubscribeButton.snp.makeConstraints { make in
            make.top.equalTo(weekSubscribeButton.snp.bottom).offset(15)
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(50)
        }
        
        // 订阅按钮（已隐藏）
        contentView.addSubview(subscribeButton)
        subscribeButton.snp.makeConstraints { make in
            make.top.equalTo(collectionView.snp.bottom).offset(30)
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(50)
        }
        
        // 底部链接（固定在底部，不受订阅按钮影响）
        setupBottomLinks()
        
        // 提示文字（固定在协议上方）
        contentView.addSubview(tipsLabel)
        tipsLabel.snp.makeConstraints { make in
            make.bottom.equalTo(linksContainerView.snp.top).offset(-20)
            make.left.right.equalToSuperview().inset(20)
        }
        
        // 设置contentView底部约束
        contentView.snp.makeConstraints { make in
            make.bottom.equalTo(linksContainerView.snp.bottom).offset(20)
        }
    }
    
    private func setupPrivilegeItems() {
        let privilegeTexts = [
            LocalString("免费金币"),  // 会动态更新
            LocalString("快速生成"),
            LocalString("解锁高级模型"),
            LocalString("高质量生成"),
            LocalString("双倍签到奖励")
        ]
        
        let labels = [
            privilege1Label,
            privilege2Label,
            privilege3Label,
            privilege4Label,
            privilege5Label
        ]
        
        let iconImage = UIImage(named: "tabbar_subscribe_right") ?? UIImage(systemName: "checkmark.circle.fill")
        
        var lastView: UIView?
        for i in 0..<labels.count {
            let label = labels[i]
            label.text = privilegeTexts[i]
            
            let iconView = UIImageView(image: iconImage)
            iconView.tintColor = .white
            iconView.contentMode = .scaleAspectFit
            
            let itemView = UIView()
            itemView.addSubview(iconView)
            itemView.addSubview(label)
            privilegeContainerView.addSubview(itemView)
            
            iconView.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(16)
                make.centerY.equalToSuperview()
                make.width.height.equalTo(20)
            }
            
            label.snp.makeConstraints { make in
                make.left.equalTo(iconView.snp.right).offset(12)
                make.right.equalToSuperview().offset(-16)
                make.top.bottom.equalToSuperview()
            }
            
            itemView.snp.makeConstraints { make in
                make.left.right.equalToSuperview()
                if let lastView = lastView {
                    make.top.equalTo(lastView.snp.bottom)
                } else {
                    make.top.equalToSuperview().offset(16)
                }
                make.height.equalTo(30)
                if i == labels.count - 1 {
                    make.bottom.equalToSuperview().offset(-16)
                }
            }
            
            lastView = itemView
        }
    }
    
    private func setupBottomLinks() {
        contentView.addSubview(linksContainerView)
        linksContainerView.snp.makeConstraints { make in
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-17)
            make.centerX.equalToSuperview()
            make.height.equalTo(20)
        }
        
        linksContainerView.addSubview(privacyPolicyButton)
        privacyPolicyButton.snp.makeConstraints { make in
            make.left.centerY.equalToSuperview()
        }
        
        let separator1 = UIView()
        separator1.backgroundColor = UIColor(white: 0.6, alpha: 1.0)
        linksContainerView.addSubview(separator1)
        separator1.snp.makeConstraints { make in
            make.left.equalTo(privacyPolicyButton.snp.right).offset(6)
            make.centerY.equalToSuperview()
            make.width.equalTo(1)
            make.height.equalTo(12)
        }
        
        linksContainerView.addSubview(userAgreementButton)
        userAgreementButton.snp.makeConstraints { make in
            make.left.equalTo(separator1.snp.right).offset(6)
            make.centerY.equalToSuperview()
        }
        
        let separator2 = UIView()
        separator2.backgroundColor = UIColor(white: 0.6, alpha: 1.0)
        linksContainerView.addSubview(separator2)
        separator2.snp.makeConstraints { make in
            make.left.equalTo(userAgreementButton.snp.right).offset(6)
            make.centerY.equalToSuperview()
            make.width.equalTo(1)
            make.height.equalTo(12)
        }
        
        linksContainerView.addSubview(subscriptionAgreementButton)
        subscriptionAgreementButton.snp.makeConstraints { make in
            make.left.equalTo(separator2.snp.right).offset(6)
            make.right.centerY.equalToSuperview()
        }
    }
    
    // MARK: - Setup ApplePay
    
    private func setupApplePay() {
        applePayManager = ApplePayManager.shared
        applePayManager?.initialize(delegate: self)
    }
    
    // MARK: - Data Loading
    
    private func loadData() {
        loadSubscribeTips()
        loadVipList()
    }
    
    private func loadSubscribeTips() {
        // 先尝试从缓存获取
        if let config = AppConfigManager.shared.getCachedConfig(),
           let tips = config.subscribeVipTips, !tips.isEmpty {
            tipsLabel.text = tips
            return
        }
        
        // 如果缓存没有，请求配置
        AppConfigManager.shared.getAppConfig(success: { [weak self] config in
            if let tips = config.subscribeVipTips, !tips.isEmpty {
                self?.tipsLabel.text = tips
            } else {
                self?.setDefaultSubscribeTips()
            }
        }, failure: { [weak self] _ in
            self?.setDefaultSubscribeTips()
        })
    }
    
    private func setDefaultSubscribeTips() {
        tipsLabel.text = LocalString("订阅提示默认")
    }
    
    private func loadVipList() {
        let params: [String: Any] = ["paymentCode": "applePay"]
        
        KittenXLog("开始加载VIP列表，URL: \(PayAPI.vipList), params: \(params)")
        
        NetworkManager.shared.GET(PayAPI.vipList, parameters: params, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            KittenXLog("VIP列表请求成功，响应: \(responseObject)")
            
            guard let dict = responseObject as? [String: Any] else {
                KittenXError("VIP列表响应格式错误，responseObject不是字典类型")
                return
            }
            
            guard let data = dict["data"] as? [String: Any] else {
                KittenXError("VIP列表数据格式错误，data不是字典类型或不存在")
                return
            }
            
            KittenXLog("VIP列表数据: \(data)")
            
            self.vipData = VipListDataModel.modelFromResponse(data)
            if let vipData = self.vipData, let list = vipData.list {
                self.vipItems = list
                KittenXLog("解析VIP列表成功，共 \(list.count) 个套餐")
                DispatchQueue.main.async {
                    self.collectionView.reloadData()
                    // 首次加载时，自动设置第一个item的值到privilege1
                    if self.vipItems.count > 0 {
                        self.updatePrivilege1Text(self.vipItems[0])
                    }
                    // 更新订阅按钮文案
                    self.updateSubscribeButtons()
                }
            } else {
                KittenXError("VIP列表解析失败，vipData或list为空")
            }
            // 检查是否需要弹出限时优惠弹窗
            self.checkAndShowFirstBuyDialog()
        }, failure: { error in
            KittenXError("加载VIP列表失败: \(error.localizedDescription)")
        })
    }
    
    // MARK: - Update Privilege Text
    
    private func updatePrivilege1Text(_ item: VipItemModel) {
        guard privilege1Label != nil else { return }
        let give = item.giveMxdNum
        let typeRemark = item.typeRemark ?? ""
        privilege1Label.text = String(format: LocalString("每%@免费%ld金币"), typeRemark, give)
    }
    
    // MARK: - Update Subscribe Buttons
    
    /// 更新订阅按钮文案
    private func updateSubscribeButtons() {
        // 查找Week和Year套餐
        weekVipItem = nil
        yearVipItem = nil
        
        for item in vipItems {
            if let typeRemark = item.typeRemark {
                let typeLower = typeRemark.lowercased()
                if typeLower == "week" && weekVipItem == nil {
                    weekVipItem = item
                } else if (typeLower == "year" || typeLower == "yearly") && yearVipItem == nil {
                    yearVipItem = item
                }
            }
        }
        
        // 更新Week按钮
        if let weekItem = weekVipItem {
            let priceText = String(format: "$ %.2f/Week", weekItem.payMoney)
            weekSubscribeButton.setTitle(priceText, for: .normal)
            weekSubscribeButton.isHidden = false
        } else {
            weekSubscribeButton.isHidden = true
        }
        
        // 更新Year按钮
        if let yearItem = yearVipItem {
            let priceText = String(format: "$ %.2f/Year", yearItem.payMoney)
            yearSubscribeButton.setTitle(priceText, for: .normal)
            yearSubscribeButton.isHidden = false
        } else {
            yearSubscribeButton.isHidden = true
        }
    }
    
    // MARK: - Check and Show First Buy Dialog
    
    private func checkAndShowFirstBuyDialog() {
        // 暂时隐藏限时优惠弹窗
        // TODO: 需要恢复时，取消下面的注释
        
        /*
        // 如果本次app启动已经弹过弹窗，不再弹出
        if hasShownDialogThisSession {
            return
        }
        
        // 检查用户是否是VIP，如果是VIP就不弹窗
        if UserInfoManager.shared.isVip() {
            return
        }
        
        // 检查是否是首次进入且firstBuy为true
        if let vipData = self.vipData, vipData.firstBuy, vipItems.count > 0 {
            // 优先选择Year套餐
            var selectedItem: VipItemModel?
            for item in vipItems {
                if let typeRemark = item.typeRemark, typeRemark == "Year" {
                    selectedItem = item
                    break
                }
            }
            if selectedItem == nil {
                selectedItem = vipItems[0]
            }
            
            guard let item = selectedItem else { return }
            
            // 弹出限时优惠弹窗
            SubscribeDialog.show(
                payMoney: String(format: "%.2f", item.payMoney),
                originalPrice: item.originalPrice != nil ? String(format: "%.2f", item.originalPrice!) : nil,
                typeRemark: item.typeRemark ?? "",
                firstBuy: vipData.firstBuy,
                rechargeId: item.rechargeId,
                applePayManager: applePayManager!,
                onSubscribe: {
                    // 已在弹窗内处理支付流程
                }
            )
            
            // 标记本次app启动已弹过弹窗
            hasShownDialogThisSession = true
            UserDefaults.standard.set(true, forKey: "SubscribeHasShownDialogThisSession")
            UserDefaults.standard.synchronize()
        }
        */
    }
    
    // MARK: - Actions
    
    @objc private func subscribeButtonTapped(_ sender: UIButton) {
        var selected: VipItemModel?
        if selectedIndex >= 0 && selectedIndex < vipItems.count {
            selected = vipItems[selectedIndex]
        } else if vipItems.count > 0 {
            selected = vipItems[0]
        }
        
        guard let selectedItem = selected else {
            SVProgressHUD.showError(withStatus: LocalString("请选择订阅套餐"))
            return
        }
        
        // 直接调起支付流程
        startDirectPayment(selectedItem)
    }
    
    /// Week订阅按钮点击
    @objc private func weekSubscribeButtonTapped(_ sender: UIButton) {
        guard let weekItem = weekVipItem else {
            SVProgressHUD.showError(withStatus: LocalString("订阅失败"))
            return
        }
        startDirectPayment(weekItem)
    }
    
    /// Year订阅按钮点击
    @objc private func yearSubscribeButtonTapped(_ sender: UIButton) {
        guard let yearItem = yearVipItem else {
            SVProgressHUD.showError(withStatus: LocalString("订阅失败"))
            return
        }
        startDirectPayment(yearItem)
    }
    
    private func startDirectPayment(_ selectedItem: VipItemModel) {
        guard let applePayManager = self.applePayManager else {
            SVProgressHUD.showError(withStatus: LocalString("支付服务未初始化"))
            return
        }
        
        // 创建VIP订单
        let params: [String: Any] = ["rechargeId": selectedItem.rechargeId]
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
                self.currentRechargeId = selectedItem.rechargeId
                let timestamp = String(format: "%lld", Int64(Date().timeIntervalSince1970 * 1000))
                // 调起Apple支付
                self.launchApplePayment(productId: productId, orderId: orderSn, timestamp: timestamp, rechargeId: selectedItem.rechargeId)
            } else {
                SVProgressHUD.showError(withStatus: LocalString("订阅失败"))
            }
        }, failure: { _ in
            // NetworkManager已经在基类中自动显示错误信息，这里不需要重复显示
        })
    }
    
    private func launchApplePayment(productId: String, orderId: String, timestamp: String, rechargeId: Int) {
        applePayManager?.purchaseProduct(productId: productId, orderId: orderId, timestamp: timestamp)
    }
    
    @objc private func privacyPolicyTapped(_ sender: UIButton) {
        openBrowserWithConfigKey("privacy_policy_url")
    }
    
    @objc private func userAgreementTapped(_ sender: UIButton) {
        openBrowserWithConfigKey("user_agreement_url")
    }
    
    @objc private func subscriptionAgreementTapped(_ sender: UIButton) {
        openBrowserWithConfigKey("purchase_agreement_url")
    }
    
    private func openBrowserWithConfigKey(_ configKey: String) {
        guard let config = AppConfigManager.shared.getCachedConfig() else {
            SVProgressHUD.showError(withStatus: LocalString("链接获取失败"))
            return
        }
        
        var url: String?
        
        // 根据configKey获取对应的URL
        if configKey == "privacy_policy_url" {
            url = config.privacyPolicyUrl
        } else if configKey == "user_agreement_url" {
            url = config.userAgreementUrl
        } else if configKey == "purchase_agreement_url" {
            url = config.purchaseAgreementUrl
        }
        
        if let urlString = url, !urlString.isEmpty {
            let browser = BrowserViewController(url: urlString)
            browser.hidesBottomBarWhenPushed = true
            navigationController?.pushViewController(browser, animated: true)
        } else {
            SVProgressHUD.showError(withStatus: LocalString("链接获取失败"))
        }
    }
}

// MARK: - UICollectionViewDataSource

extension SubscriptionViewController: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return vipItems.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SubscribeVipCell", for: indexPath) as! SubscribeVipCell
        guard indexPath.item < vipItems.count else {
            KittenXError("SubscriptionViewController: indexPath.item(\(indexPath.item))超出数组范围(\(vipItems.count))")
            return cell
        }
        let item = vipItems[indexPath.item]
        cell.configure(vipItem: item, selected: indexPath.item == selectedIndex)
        cell.delegate = self
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension SubscriptionViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (view.bounds.width - 40 - 10) / 2.0
        return CGSize(width: width, height: 120)
    }
}

// MARK: - UICollectionViewDelegate

extension SubscriptionViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // 通过didSelectItemAt处理选择（SubscribeVipCellDelegate也会触发）
        guard indexPath.item != selectedIndex else { return }
        selectedIndex = indexPath.item
        collectionView.reloadData()
        // 更新权益1文本
        if selectedIndex < vipItems.count {
            updatePrivilege1Text(vipItems[selectedIndex])
        }
    }
}

// MARK: - ApplePayManagerDelegate

extension SubscriptionViewController: ApplePayManagerDelegate {
    
    func applePayManager(_ manager: ApplePayManager, didPurchaseSuccessWithTransaction transaction: SKPaymentTransaction, productId: String) {
        // ApplePayManager 已经在内部验证了收据，这里只需要完成交易和刷新用户信息
        // 完成交易（消耗型商品需要调用此方法）
        applePayManager?.finishTransaction(transaction)
        
        // 显示成功提示
        SVProgressHUD.showSuccess(withStatus: LocalString("订阅成功"))
        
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

// MARK: - SubscribeVipCellDelegate

extension SubscriptionViewController: SubscribeVipCellDelegate {
    
    func subscribeVipCell(_ cell: SubscribeVipCell, didSelectItem item: VipItemModel) {
        if let index = vipItems.firstIndex(where: { $0.rechargeId == item.rechargeId }) {
            selectedIndex = index
            collectionView.reloadData()
            // 更新权益1文本
            updatePrivilege1Text(item)
        }
    }
}
