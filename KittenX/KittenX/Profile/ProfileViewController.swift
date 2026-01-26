//
//  ProfileViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage
import SVProgressHUD
import JXPagingView

/// 个人中心视图控制器
class ProfileViewController: UIViewController {
    
    /// 背景图片
    lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "bg_mine")
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()
    
    /// 顶部区域
    lazy var headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 设置按钮
    lazy var settingsButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_mine_set_default"), for: .normal)
        button.accessibilityLabel = LocalString("设置")
        button.addTarget(self, action: #selector(onSettingsClick), for: .touchUpInside)
        return button
    }()
    
    /// 服务按钮
    lazy var serviceButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_mine_service_default"), for: .normal)
        button.accessibilityLabel = LocalString("客服")
        button.addTarget(self, action: #selector(onServiceClick), for: .touchUpInside)
        return button
    }()
    
    /// 头像
    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 37.5
        imageView.layer.masksToBounds = true
        imageView.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(onAvatarImageTapped))
        imageView.addGestureRecognizer(tap)
        return imageView
    }()
    
    /// 昵称
    lazy var nicknameLabel: UILabel = {
        let label = UILabel()
        label.text = ""
        label.textColor = .white
        label.font = UIFont.regular(18)
        return label
    }()
    
    /// 用户ID
    lazy var userIdLabel: UILabel = {
        let label = UILabel()
        label.text = String(format: LocalString("ID:%@"), "")
        label.textColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0) // #999999
        label.font = UIFont.regular(13)
        label.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(onUserIdClick))
        label.addGestureRecognizer(tap)
        return label
    }()
    
    /// VIP容器
    lazy var vipContainerView: UIView = {
        let view = UIView()
        // 设置背景图片
        if let vipBgImage = UIImage(named: "bg_mine_pro") {
            let bgImageView = UIImageView(image: vipBgImage)
            view.insertSubview(bgImageView, at: 0)
            bgImageView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
        }
        return view
    }()
    
    /// Logo
    lazy var logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_mine_logo")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 订阅按钮
    lazy var subscribeButton: GradientButton = {
        let button = GradientButton.button(
            title: LocalString("订阅"),
            startColor: UIColor.hex(0xF76E8C),  // #F76E8C
            endColor: UIColor.hex(0xFABDA9)     // #FABDA9
        )
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.bold(17)
        button.layer.cornerRadius = 14
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(onSubscribeClick), for: .touchUpInside)
        return button
    }()
    
    /// 金币容器
    lazy var coinContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.05) // #FFFFFF 5%不透明度
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        
        // 设置背景图片
        if let coinBgImage = UIImage(named: "bg_mine_coin") {
            let bgImageView = UIImageView(image: coinBgImage)
            bgImageView.contentMode = .scaleAspectFill
            bgImageView.clipsToBounds = true
            bgImageView.layer.cornerRadius = 12
            view.insertSubview(bgImageView, at: 0)
            bgImageView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
        }
        
        view.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(onCoinsClick))
        view.addGestureRecognizer(tap)
        return view
    }()
    
    /// 金币图标
    lazy var coinIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_mine_coin_default")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 金币数量
    lazy var coinsLabel: UILabel = {
        let label = UILabel()
        label.text = String(format: LocalString("%d Coins"), 0)
        label.textColor = .white
        label.font = UIFont.regular(17)
        return label
    }()
    
    /// 箭头
    lazy var arrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_mine_enter_default")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// Tab容器（外层容器，透明无背景）
    lazy var tabContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear // 透明，无背景色
        return view
    }()
    
    /// Tab背景容器（内层容器，带背景和圆角）
    private lazy var tabBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.05) // #FFFFFF 5%不透明度
        view.layer.cornerRadius = 22.5
        view.layer.masksToBounds = true
        return view
    }()
    
    /// 生成Tab按钮
    lazy var generateTabButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("生成"), for: .normal)
        button.setTitleColor(.white, for: .normal) // 默认选中状态，白色文字
        button.titleLabel?.font = UIFont.regular(17)
        button.backgroundColor = .clear // 确保按钮背景透明
        button.addTarget(self, action: #selector(onGenerateTabClick), for: .touchUpInside)
        return button
    }()
    
    /// 点赞Tab按钮
    lazy var likeTabButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("点赞"), for: .normal)
        button.setTitleColor(UIColor.hex(0x515062), for: .normal) // 默认未选中状态
        button.titleLabel?.font = UIFont.regular(17)
        button.backgroundColor = .clear // 确保按钮背景透明
        button.addTarget(self, action: #selector(onLikeTabClick), for: .touchUpInside)
        return button
    }()
    
    /// 选中状态背景视图（用于生成按钮）
    private lazy var generateSelectedBgView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.1) // 白色10%不透明度
        view.layer.cornerRadius = 19.5
        view.layer.masksToBounds = true
        view.isHidden = false // 默认生成按钮选中
        return view
    }()
    
    /// 选中状态背景视图（用于点赞按钮）
    private lazy var likeSelectedBgView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.1) // 白色10%不透明度
        view.layer.cornerRadius = 19.5
        view.layer.masksToBounds = true
        view.isHidden = true // 默认点赞按钮未选中
        return view
    }()
    
    /// JXPagerView (使用 JXPagingListRefreshView 支持子列表下拉刷新)
    lazy var pagerView: JXPagingListRefreshView = {
        return JXPagingListRefreshView(delegate: self)
    }()
    
    /// 生成列表视图控制器
    lazy var generateListVC: GenerateListViewController = {
        return GenerateListViewController()
    }()
    
    /// 点赞列表视图控制器
    lazy var likeListVC: LikeListViewController = {
        return LikeListViewController()
    }()
    
    /// 当前Tab索引
    private var currentTabIndex: Int = 0
    
    /// 用户信息
    private var userInfo: UserInfoModel?
    
    /// 头像点击次数（Debug功能）
    private var avatarTapCount: Int = 0
    
    /// 头像点击定时器
    private var avatarTapTimer: Timer?
    
    /// 标记是否从充值页面返回
    private var shouldCheckPaymentAfterRecharge: Bool = false
    
    /// 订阅按钮宽度约束
    private var subscribeButtonWidthConstraint: Constraint?
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor.hex(0x1A1830) // #1A1830
        currentTabIndex = 0
        
        setupUI()
        setupJXPagerView()
        
        // 监听环境切换通知
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(hostEnvironmentDidChange),
            name: .hostEnvironmentDidChange,
            object: nil
        )
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // 每次进入页面都刷新用户信息
        refreshUserInfo()
        
        // 注意：不在viewWillAppear中刷新列表数据，让listDidAppear来处理
        // 这样可以避免第一个tab初始化时的问题
        
        // 如果从充值页面返回，调用内购检测
        if shouldCheckPaymentAfterRecharge {
            shouldCheckPaymentAfterRecharge = false
            // 调用内购检测
            PaymentExceptionHandler.shared.initialize()
            PaymentExceptionHandler.shared.checkAndRecoverPendingOrder()
        }
    }
    
    
    deinit {
        avatarTapTimer?.invalidate()
        avatarTapTimer = nil
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        // 设置背景图片
        setupBackgroundImage()
        
        // 创建顶部区域
        setupHeaderView()
        
        // 创建Tab区域
        setupTabView()
    }
    
    private func setupBackgroundImage() {
        view.addSubview(backgroundImageView)
        view.sendSubviewToBack(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.right.equalToSuperview()
            // 高度自适应，保持图片宽高比
            if let image = UIImage(named: "bg_mine") {
                let aspectRatio = image.size.height / image.size.width
                make.height.equalTo(backgroundImageView.snp.width).multipliedBy(aspectRatio)
            }
        }
    }
    
    private func setupHeaderView() {
        // 顶部容器视图
        view.addSubview(headerView)
        headerView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
            make.left.right.equalToSuperview()
        }
        
        // 顶部按钮容器
        let topButtonContainer = UIView()
        headerView.addSubview(topButtonContainer)
        topButtonContainer.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(SafeArea.top + 44)
        }
        
        // 设置按钮
        topButtonContainer.addSubview(settingsButton)
        settingsButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16)
            make.width.height.equalTo(30)
            make.top.equalToSuperview().offset(SafeArea.top + 8)
        }
        
        // 服务按钮
        topButtonContainer.addSubview(serviceButton)
        serviceButton.snp.makeConstraints { make in
            make.right.equalTo(settingsButton.snp.left).offset(-12)
            make.centerY.equalTo(settingsButton)
            make.width.height.equalTo(30)
        }
        
        // 用户信息区域
        let userInfoContainer = UIView()
        headerView.addSubview(userInfoContainer)
        userInfoContainer.snp.makeConstraints { make in
            make.top.equalTo(topButtonContainer.snp.bottom).offset(10)
            make.left.right.equalToSuperview()
            make.height.equalTo(75)
        }
        
        // 头像
        userInfoContainer.addSubview(avatarImageView)
        avatarImageView.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-20)
            make.top.equalToSuperview()
            make.width.height.equalTo(75)
        }
        
        // 昵称
        userInfoContainer.addSubview(nicknameLabel)
        nicknameLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.top.equalTo(avatarImageView).offset(16)
            make.right.lessThanOrEqualTo(avatarImageView.snp.left).offset(-10)
        }
        
        // ID
        userInfoContainer.addSubview(userIdLabel)
        userIdLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.top.equalTo(nicknameLabel.snp.bottom).offset(5)
            make.right.lessThanOrEqualTo(avatarImageView.snp.left).offset(-10)
        }
        
        // 会员状态区域
        headerView.addSubview(vipContainerView)
        vipContainerView.snp.makeConstraints { make in
            make.top.equalTo(userInfoContainer.snp.bottom).offset(10)
            make.left.right.equalToSuperview().inset(16)
            make.height.equalTo(113)
        }
        
        // Logo
        vipContainerView.addSubview(logoImageView)
        logoImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(66)
            make.top.equalToSuperview().offset(13)
            make.width.equalTo(120)
            make.height.equalTo(22)
        }
        
        // 订阅按钮
        vipContainerView.addSubview(subscribeButton)
        subscribeButton.snp.makeConstraints { make in
            make.centerX.equalTo(logoImageView)
            make.top.equalTo(logoImageView.snp.bottom).offset(15)
            make.height.equalTo(28)
            subscribeButtonWidthConstraint = make.width.equalTo(100).constraint
        }
        
        // 金币区域
        headerView.addSubview(coinContainerView)
        coinContainerView.snp.makeConstraints { make in
            make.top.equalTo(vipContainerView.snp.bottom).offset(10)
            make.left.right.equalToSuperview().inset(16)
            make.bottom.equalToSuperview()
            make.height.equalTo(56)
        }
        
        // 金币图标
        coinContainerView.addSubview(coinIconImageView)
        coinIconImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24)
        }
        
        // 金币数量
        coinContainerView.addSubview(coinsLabel)
        coinsLabel.snp.makeConstraints { make in
            make.left.equalTo(coinIconImageView.snp.right).offset(12)
            make.centerY.equalToSuperview()
        }
        
        // 箭头
        coinContainerView.addSubview(arrowImageView)
        arrowImageView.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24)
        }
    }
    
    private func setupTabView() {
        // Tab区域不直接添加到view，而是作为pinSectionHeader
        // 注意：Tab区域不直接添加到view，而是作为pinSectionHeader
        
        // 设置外层容器尺寸
        tabContainerView.frame = CGRect(x: 0, y: 0, width: 255, height: 45)
        
        // 添加内层背景容器（255*45，圆角22.5）
        tabContainerView.addSubview(tabBackgroundView)
        tabBackgroundView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(255)
            make.height.equalTo(45)
        }
        
        // 在背景容器上添加选中状态背景视图（在底层）
        tabBackgroundView.addSubview(generateSelectedBgView)
        generateSelectedBgView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(3) // 与按钮对齐，左边边距3
            make.centerY.equalToSuperview()
            make.width.equalTo(123)
            make.height.equalTo(39)
        }
        
        tabBackgroundView.addSubview(likeSelectedBgView)
        likeSelectedBgView.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-3) // 与按钮对齐，右边边距3
            make.centerY.equalToSuperview()
            make.width.equalTo(123)
            make.height.equalTo(39)
        }
        
        // 在背景容器上添加按钮（在上层，确保可以点击和显示文字）
        tabBackgroundView.addSubview(generateTabButton)
        generateTabButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(3) // 左边边距3
            make.centerY.equalToSuperview()
            make.width.equalTo(123)
            make.height.equalTo(45)
        }
        
        tabBackgroundView.addSubview(likeTabButton)
        likeTabButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-3) // 右边边距3
            make.centerY.equalToSuperview()
            make.width.equalTo(123)
            make.height.equalTo(45)
        }
        
        // 确保按钮在背景视图之上
        tabBackgroundView.bringSubviewToFront(generateTabButton)
        tabBackgroundView.bringSubviewToFront(likeTabButton)
        
        // 初始化按钮状态
        updateTabState()
    }
    
    private func setupJXPagerView() {
        // 创建列表视图控制器
        // generateListVC和likeListVC已经在lazy var中初始化
        
        // 设置mainTableView的gestureDelegate
        pagerView.mainTableView.gestureDelegate = self
        pagerView.mainTableView.backgroundColor = .clear
        // 设置 contentInsetAdjustmentBehavior，确保在嵌套滚动中刷新能正常工作
        if #available(iOS 11.0, *) {
            pagerView.mainTableView.contentInsetAdjustmentBehavior = .never
        }
        view.addSubview(pagerView)
        
        pagerView.snp.makeConstraints { make in
            make.top.equalTo(view)
            make.left.right.bottom.equalToSuperview()
        }
        
        // 嵌套联动已经通过JXPagingViewListViewDelegate的listViewDidScrollCallback实现
        // Tab状态同步在Tab点击时已经更新，用户滑动切换列表时可以通过currentIndex获取
        // 如果需要实时同步Tab状态，可以在适当的时机检查pagerView.listContainerView.currentIndex
    }
    
    // MARK: - Public Methods
    
    /// 刷新用户信息（每次进入页面时调用）
    func refreshUserInfo() {
        UserInfoManager.shared.refreshCurrentUserInfo(success: { [weak self] userInfo in
            guard let self = self else { return }
            self.userInfo = userInfo
            self.updateUserInfoUI()
        }, failure: { error in
            KittenXLog("刷新用户信息失败: \(error.localizedDescription)")
        })
    }
    
    // MARK: - Notification Handlers
    
    /// 环境切换通知处理
    @objc private func hostEnvironmentDidChange() {
        // 当环境切换后，刷新用户信息
        refreshUserInfo()
    }
    
    // MARK: - Update UI
    
    private func updateUserInfoUI() {
        guard let userInfo = userInfo else {
            // 没有用户信息时的默认显示
            avatarImageView.image = nil
            nicknameLabel.text = ""
            userIdLabel.text = String(format: LocalString("ID:%@"), "")
            coinsLabel.text = String(format: LocalString("%d Coins"), 0)
            subscribeButton.setTitle(LocalString("订阅"), for: .normal)
            return
        }
        
        // 设置头像
        let avatar = userInfo.avatarValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if !avatar.isEmpty, let url = URL(string: avatar) {
            avatarImageView.sd_setImage(with: url, placeholderImage: nil) { [weak self] image, error, cacheType, imageURL in
                if error != nil {
                    self?.avatarImageView.image = nil
                }
            }
        } else {
            avatarImageView.image = nil
        }
        
        // 设置昵称
        let nickname = userInfo.nicknameValue.trimmingCharacters(in: .whitespacesAndNewlines)
        nicknameLabel.text = nickname
        
        // 设置用户ID
        let account = userInfo.accountValue.trimmingCharacters(in: .whitespacesAndNewlines)
        userIdLabel.text = String(format: LocalString("ID:%@"), account)
        
        // 设置金币数量
        let coinsValue = userInfo.coinsBalance
        coinsLabel.text = String(format: LocalString("%d Coins"), coinsValue)
        
        // 设置会员状态
        updateVipStatus()
    }
    
    private func updateVipStatus() {
        guard let userInfo = userInfo else {
            // 恢复订阅按钮样式
            subscribeButton.setTitle(LocalString("订阅"), for: .normal)
            subscribeButton.setTitleColor(.white, for: .normal)
            subscribeButton.titleLabel?.font = UIFont.bold(17)
            subscribeButton.gradientStartColor = UIColor.hex(0xF76E8C)
            subscribeButton.gradientEndColor = UIColor.hex(0xFABDA9)
            subscribeButton.layer.cornerRadius = 14
            subscribeButton.backgroundColor = .clear
            subscribeButton.setBackgroundImage(nil, for: .normal)
            subscribeButton.isHidden = false
            return
        }
        
        // 根据VIP状态更新UI（对齐OC版本：isVip && vipEndTime && vipEndTime > 0）
        let isVip = userInfo.isVipUser
        let vipEndTime = userInfo.vipEndTime
        
        if isVip, let vipEndTime = vipEndTime, vipEndTime > 0 {
            // VIP用户，显示VIP有效期
            let formattedDate = formatVipEndTime(vipEndTime)
            let title = String(format: LocalString("有效期至: %@"), formattedDate)
            subscribeButton.setTitle(title, for: .normal)
            subscribeButton.setTitleColor(.white, for: .normal)
            subscribeButton.titleLabel?.font = UIFont.regular(14)
            // 隐藏渐变层，使用白色30%不透明度背景
            subscribeButton.gradientColors = []
            subscribeButton.backgroundColor = UIColor.white.withAlphaComponent(0.3) // #FFFFFF 30%不透明度
            subscribeButton.setBackgroundImage(nil, for: .normal)
            subscribeButton.isHidden = false
            
            // 更新按钮宽度：按文案长度左右各空15自适应
            // 先设置title和font，然后计算文本宽度
            subscribeButton.layoutIfNeeded() // 确保titleLabel已更新
            if let titleText = subscribeButton.title(for: .normal) {
                let font = UIFont.regular(14)
                let attributes = [NSAttributedString.Key.font: font]
                let textSize = (titleText as NSString).boundingRect(
                    with: CGSize(width: CGFloat.greatestFiniteMagnitude, height: 28),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    attributes: attributes,
                    context: nil
                ).size
                let buttonWidth = ceil(textSize.width) + 30 // 左右各15，共30，使用ceil向上取整
                subscribeButtonWidthConstraint?.update(offset: buttonWidth)
            }
        } else {
            // 非VIP用户，显示订阅按钮（渐变背景）
            subscribeButton.setTitle(LocalString("订阅"), for: .normal)
            subscribeButton.setTitleColor(.white, for: .normal)
            subscribeButton.titleLabel?.font = UIFont.bold(17)
            // 恢复渐变背景
            subscribeButton.gradientStartColor = UIColor.hex(0xF76E8C)
            subscribeButton.gradientEndColor = UIColor.hex(0xFABDA9)
            subscribeButton.layer.cornerRadius = 14
            subscribeButton.backgroundColor = .clear
            subscribeButton.setBackgroundImage(nil, for: .normal)
            subscribeButton.isHidden = false
            
            // 恢复按钮宽度为固定100
            subscribeButtonWidthConstraint?.update(offset: 100)
        }
    }
    
    /// 格式化VIP截止时间
    /// - Parameter vipEndTime: VIP截止时间（格式：yyyyMMdd，如20261029）
    /// - Returns: 格式化后的日期字符串
    private func formatVipEndTime(_ vipEndTime: Int) -> String {
        // 后端返回形如 20261029（yyyyMMdd）
        let year = vipEndTime / 10000
        let month = (vipEndTime % 10000) / 100
        let day = vipEndTime % 100
        
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        
        let calendar = Calendar.current
        if let date = calendar.date(from: components) {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
            
            // 使用应用当前语言设置，而不是系统语言（对齐OC版本）
            let languageCode = LanguageManager.shared.currentLanguageCode
            let appLocale = Locale(identifier: languageCode)
            formatter.locale = appLocale
            
            return formatter.string(from: date)
        } else {
            // 兜底处理
            let raw = String(vipEndTime)
            if raw.count == 8 {
                let y = String(raw.prefix(4))
                let m = String(raw.dropFirst(4).prefix(2))
                let d = String(raw.dropFirst(6).prefix(2))
                return "\(y)-\(m)-\(d)"
            }
            return raw
        }
    }
    
    // MARK: - Tab Actions
    
    @objc private func onGenerateTabClick() {
        guard currentTabIndex != 0 else { return }
        
        // 先触发初始化，确保视图控制器被加载
        pagerView.listContainerView.didClickSelectedItem(at: 0)
        // 更新状态
        currentTabIndex = 0
        updateTabState()
        // 滚动到对应位置
        pagerView.listContainerView.scrollView.setContentOffset(CGPoint(x: 0, y: 0), animated: true)
    }
    
    @objc private func onLikeTabClick() {
        guard currentTabIndex != 1 else { return }
        
        // 先触发初始化，确保视图控制器被加载
        pagerView.listContainerView.didClickSelectedItem(at: 1)
        // 更新状态
        currentTabIndex = 1
        updateTabState()
        // 滚动到对应位置
        pagerView.listContainerView.scrollView.setContentOffset(CGPoint(x: Screen.width, y: 0), animated: true)
    }
    
    private func updateTabState() {
        if currentTabIndex == 0 {
            // 生成Tab选中
            generateTabButton.setTitleColor(.white, for: .normal)
            likeTabButton.setTitleColor(UIColor.hex(0x515062), for: .normal)
            
            // 显示生成按钮的背景，隐藏点赞按钮的背景
            generateSelectedBgView.isHidden = false
            likeSelectedBgView.isHidden = true
            
            // 更新背景视图位置
            generateSelectedBgView.snp.remakeConstraints { make in
                make.left.equalToSuperview().offset(3) // 与按钮对齐，左边边距3
                make.centerY.equalToSuperview()
                make.width.equalTo(123)
                make.height.equalTo(39)
            }
        } else {
            // 点赞Tab选中
            likeTabButton.setTitleColor(.white, for: .normal)
            generateTabButton.setTitleColor(UIColor.hex(0x515062), for: .normal)
            
            // 显示点赞按钮的背景，隐藏生成按钮的背景
            likeSelectedBgView.isHidden = false
            generateSelectedBgView.isHidden = true
            
            // 更新背景视图位置
            likeSelectedBgView.snp.remakeConstraints { make in
                make.right.equalToSuperview().offset(-3) // 与按钮对齐，右边边距3
                make.centerY.equalToSuperview()
                make.width.equalTo(123)
                make.height.equalTo(39)
            }
        }
        
        UIView.animate(withDuration: 0.3) {
            self.tabContainerView.layoutIfNeeded()
        }
    }
    
    // MARK: - Button Actions
    
    @objc private func onServiceClick() {
        let vc = ContactUsViewController()
        vc.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc private func onSettingsClick() {
        let vc = SettingsViewController()
        vc.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc private func onSubscribeClick() {
        // 跳转到订阅页面（第三个tab）
        if let tabBarController = tabBarController, let viewControllers = tabBarController.viewControllers, viewControllers.count > 2 {
            tabBarController.selectedIndex = 2
        }
    }
    
    @objc private func onCoinsClick() {
        // 设置标记，表示即将进入充值页面
        shouldCheckPaymentAfterRecharge = true
        
        let vc = RechargeViewController()
        vc.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc private func onUserIdClick() {
        // 点击用户ID时复制到剪贴板
        guard let userInfo = userInfo else { return }
        let account = userInfo.accountValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if !account.isEmpty {
            UIPasteboard.general.string = account
            SVProgressHUD.showSuccess(withStatus: LocalString("已复制"))
        }
    }
    
    // MARK: - Debug Actions
    
    @objc private func onAvatarImageTapped() {
        avatarTapCount += 1
        resetAvatarTapTimer()
        if avatarTapCount >= 5 {
            resetAvatarTapState()
            // 跳转到环境切换页面
            let vc = HostEnvironmentSwitchViewController()
            vc.hidesBottomBarWhenPushed = true
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    private func resetAvatarTapTimer() {
        avatarTapTimer?.invalidate()
        avatarTapTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { [weak self] _ in
            self?.resetAvatarTapState()
        }
    }
    
    private func resetAvatarTapState() {
        avatarTapCount = 0
        avatarTapTimer?.invalidate()
        avatarTapTimer = nil
    }
}

// MARK: - JXPagingViewDelegate

extension ProfileViewController: JXPagingViewDelegate {
    
    func tableHeaderViewHeight(in pagingView: JXPagingView) -> Int {
        // 计算headerView的高度（不包括Tab区域）
        // 顶部按钮区域: 44
        // 用户信息区域: 75 (头像高度) + 16 (顶部间距)
        // 会员状态区域: 24 + 22 + 15 + 44 + 13 = 118 (估算)
        // 金币区域: 56
        // 总间距: 20 + 16 + 24 + 24 + 24 = 108
        // 总计: 44 + 91 + 118 + 56 + 108 = 417
        return 360
    }
    
    func tableHeaderView(in pagingView: JXPagingView) -> UIView {
        return headerView
    }
    
    func heightForPinSectionHeader(in pagingView: JXPagingView) -> Int {
        // Tab区域高度 + 上下间距
        return 85 // 45 (Tab容器高度) + 20 (上方间距) + 20 (下方间距)
    }
    
    func viewForPinSectionHeader(in pagingView: JXPagingView) -> UIView {
        // Tab区域会由JXPagingView管理，不需要手动添加到view
        return tabContainerView
    }
    
    func numberOfLists(in pagingView: JXPagingView) -> Int {
        return 2
    }
    
    func pagingView(_ pagingView: JXPagingView, initListAtIndex index: Int) -> JXPagingViewListViewDelegate {
        if index == 0 {
            return generateListVC
        } else {
            return likeListVC
        }
    }
}

// MARK: - JXPagingMainTableViewGestureDelegate

extension ProfileViewController: JXPagingMainTableViewGestureDelegate {
    
    func mainTableViewGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}

