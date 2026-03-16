//
//  LoginViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD
import AuthenticationServices

/// 登录视图控制器
class LoginViewController: UIViewController {
    
    // MARK: - UI Components
    
    /// 背景图片视图
    private lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "bg_login")
        imageView.contentMode = .scaleAspectFill
        imageView.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(onBackgroundImageTapped))
        imageView.addGestureRecognizer(tap)
        return imageView
    }()
    
    /// Logo图片视图
    private lazy var logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_login_logo")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 快速登录按钮
    private lazy var quickLoginButton: UIButton = {
        let button = UIButton(type:.custom)
        button.setTitleColor(UIColor.hex(0x333333), for: .normal)
        button.titleLabel?.font = UIFont.medium(16)
        button.layer.cornerRadius = 23.0
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(quickLoginButtonTapped(_:)), for: .touchUpInside)
        button.setImage(UIImage(named: "icon_login_quick"), for: .normal)
        return button
    }()
    
    /// Apple登录按钮
    private lazy var appleLoginButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("使用 Apple 登录"), for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = UIFont.medium(16)
        button.backgroundColor = UIColor.white
        button.layer.cornerRadius = 25.0
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(appleLoginButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 账号登录按钮
    private lazy var accountLoginButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitleColor(UIColor.hex(0x333333), for: .normal)
        button.titleLabel?.font = UIFont.medium(16)
        button.backgroundColor = .white
        button.layer.cornerRadius = 23.0
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(accountLoginButtonTapped(_:)), for: .touchUpInside)
        button.setImage(UIImage(named: "icon_login_account"), for: .normal)
        return button
    }()
    
    /// 协议复选框
    private lazy var agreementCheckbox: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_login_bottom_box_default"), for: .normal)
        button.setImage(UIImage(named: "icon_login_bottom_box_selected"), for: .selected)
        button.addTarget(self, action: #selector(agreementCheckboxTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 协议文字标签
    private lazy var agreementLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0x99FFFFFF) // #99FFFFFF
        label.font = UIFont.regular(12)
        label.numberOfLines = 0
        label.textAlignment = .left
        label.isUserInteractionEnabled = true
        return label
    }()
    
    /// 协议点击手势
    private var agreementTapGesture: UITapGestureRecognizer?
    
    /// 是否同意协议
    private var isAgreedToTerms: Bool = false
    
    /// 背景点击次数（Debug功能）
    private var backgroundTapCount: Int = 0
    
    /// 背景点击定时器
    private var backgroundTapTimer: Timer?
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        addObservers()
    }
    
    @MainActor
    deinit {
        backgroundTapTimer?.invalidate()
        backgroundTapTimer = nil
        removeObservers()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // 设置背景
        setupBackground()
        
        // 设置Logo和应用名称
        setupLogo()
        
        // 设置登录按钮
        setupLoginButtons()
        
        // 设置用户协议
        setupAgreement()
        
        // 设置约束
        setupConstraints()
    }
    
    private func setupBackground() {
        view.backgroundColor = .black
        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func setupLogo() {
        view.addSubview(logoImageView)
        logoImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(80 + SafeArea.statusBarHeight + SafeArea.navigationBarHeight)
            make.width.equalTo(200)
            make.height.equalTo(160)
        }
    }
    
    private func setupLoginButtons() {
       
        
        // Apple登录按钮图标
        let appleIcon = UIImageView(image: UIImage(named: "icon_login_apple"))
        appleIcon.contentMode = .scaleAspectFit
        appleLoginButton.addSubview(appleIcon)
        appleIcon.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(22)
        }
        appleLoginButton.titleLabel?.textAlignment = .center
        view.addSubview(appleLoginButton)
        
//        // 快速登录按钮图标
//        let quickIcon = UIImageView(image: UIImage(named: "icon_login_quick"))
//        quickIcon.contentMode = .scaleAspectFit
//        quickLoginButton.addSubview(quickIcon)
//        quickIcon.snp.makeConstraints { make in
//            make.left.equalToSuperview().offset(16)
//            make.centerY.equalToSuperview()
//            make.width.height.equalTo(22)
//        }
//        quickLoginButton.titleLabel?.textAlignment = .center
        view.addSubview(quickLoginButton)
        
//        // 账号登录按钮图标
//        let accountIcon = UIImageView(image: UIImage(named: "icon_login_account"))
//        accountIcon.contentMode = .scaleAspectFit
//        accountLoginButton.addSubview(accountIcon)
//        accountIcon.snp.makeConstraints { make in
//            make.left.equalToSuperview().offset(16)
//            make.centerY.equalToSuperview()
//            make.width.height.equalTo(20)
//        }
//        accountLoginButton.titleLabel?.textAlignment = .center
        view.addSubview(accountLoginButton)
    }
    
    private func setupAgreement() {
        view.addSubview(agreementCheckbox)
        view.addSubview(agreementLabel)
        setupAgreementText()
    }
    
    private func setupAgreementText() {
        // 协议文字分为前缀、用户协议、和、隐私政策
        var prefix = LocalString("如果你登录，即表示你同意用")
        var userAgreement = LocalString("用户协议")
        let and = LocalString("和")
        var privacyPolicy = LocalString("隐私政策")
        
        // 在英文环境下，将空格替换为 non-breaking space
        if LanguageManager.shared.currentLanguage == .english {
            userAgreement = userAgreement.replacingOccurrences(of: " ", with: "\u{00A0}")
            privacyPolicy = privacyPolicy.replacingOccurrences(of: " ", with: "\u{00A0}")
        }
        
        let fullText = "\(prefix)\(userAgreement)\(and)\(privacyPolicy)"
        
        let attributedString = NSMutableAttributedString(string: fullText)
        
        // 设置整体样式（#99FFFFFF）
        let tipsColor = UIColor.hex(0x99FFFFFF)
        attributedString.addAttribute(.foregroundColor, value: tipsColor, range: NSRange(location: 0, length: fullText.count))
        attributedString.addAttribute(.font, value: UIFont.regular(12), range: NSRange(location: 0, length: fullText.count))
        
        // 设置"用户协议"为链接颜色
        if let userAgreementRange = fullText.range(of: userAgreement) {
            let nsRange = NSRange(userAgreementRange, in: fullText)
            let linkColor = UIColor(red: 0xED/255.0, green: 0x20/255.0, blue: 0xFD/255.0, alpha: 1.0)
            attributedString.addAttribute(.foregroundColor, value: linkColor, range: nsRange)
        }
        
        // 设置"隐私政策"为链接颜色
        if let privacyPolicyRange = fullText.range(of: privacyPolicy) {
            let nsRange = NSRange(privacyPolicyRange, in: fullText)
            let linkColor = UIColor(red: 0xED/255.0, green: 0x20/255.0, blue: 0xFD/255.0, alpha: 1.0)
            attributedString.addAttribute(.foregroundColor, value: linkColor, range: nsRange)
        }
        
        agreementLabel.attributedText = attributedString
        
        // 添加点击手势
        if agreementTapGesture == nil {
            agreementTapGesture = UITapGestureRecognizer(target: self, action: #selector(agreementLabelTapped(_:)))
            agreementLabel.addGestureRecognizer(agreementTapGesture!)
        }
    }
    
    private func setupConstraints() {
  
        // Apple登录按钮
        appleLoginButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
            make.top.equalTo(self.view.snp.centerY).offset(100)
            make.height.equalTo(50)
        }
        
        // 协议复选框
        agreementCheckbox.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.top.equalTo(appleLoginButton.snp.bottom).offset(14)
            make.width.height.equalTo(18)
        }
        
        // 协议文字
        agreementLabel.snp.makeConstraints { make in
            make.left.equalTo(agreementCheckbox.snp.right).offset(8)
            make.right.equalToSuperview().offset(-20)
            make.centerY.equalTo(agreementCheckbox)
        }
        
        // 快速登录按钮
        quickLoginButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(125);
            make.bottom.equalTo(-55);
            make.width.height.equalTo(46)
        }
        
        // 账号登录按钮
        accountLoginButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-125);
            make.bottom.equalTo(-55);
            make.width.height.equalTo(46)
        }
        
        
    }
    
    // MARK: - Observers
    
    private func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(languageDidChange(_:)),
            name: .languageDidChange,
            object: nil
        )
    }
    
    private func removeObservers() {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func languageDidChange(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in
            self?.updateButtonTitles()
            self?.setupAgreementText()
        }
    }
    
    private func updateButtonTitles() {
//        quickLoginButton.setTitle(LocalString("快速登录"), for: .normal)
        appleLoginButton.setTitle(LocalString("使用 Apple 登录"), for: .normal)
//        accountLoginButton.setTitle(LocalString("账号密码登录"), for: .normal)
    }
    
    // MARK: - Button Actions
    
    @objc private func quickLoginButtonTapped(_ sender: UIButton) {
        guard isAgreedToTerms else {
            SVProgressHUD.showError(withStatus: LocalString("请先同意用户协议和隐私政策"))
            return
        }
        performQuickLogin()
    }
    
    @objc private func appleLoginButtonTapped(_ sender: UIButton) {
        guard isAgreedToTerms else {
            SVProgressHUD.showError(withStatus: LocalString("请先同意用户协议和隐私政策"))
            return
        }
        performAppleLogin()
    }
    
    @objc private func accountLoginButtonTapped(_ sender: UIButton) {
        guard isAgreedToTerms else {
            SVProgressHUD.showError(withStatus: LocalString("请先同意用户协议和隐私政策"))
            return
        }
        
        let accountLoginVC = AccountLoginViewController()
        let navigationController = UINavigationController(rootViewController: accountLoginVC)
        navigationController.modalPresentationStyle = .fullScreen
        present(navigationController, animated: true)
    }
    
    @objc private func agreementCheckboxTapped(_ sender: UIButton) {
        isAgreedToTerms.toggle()
        sender.isSelected = isAgreedToTerms
        KittenXLog("协议复选框被点击，选中状态: \(isAgreedToTerms ? "是" : "否")")
    }
    
    @objc private func agreementLabelTapped(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: agreementLabel)
        
        var userAgreement = LocalString("用户协议")
        var privacyPolicy = LocalString("隐私政策")
        guard let fullText = agreementLabel.attributedText?.string else {
            return
        }
        
        // 在英文环境下，需要将空格替换为 non-breaking space
        if LanguageManager.shared.currentLanguage == .english {
            userAgreement = userAgreement.replacingOccurrences(of: " ", with: "\u{00A0}")
            privacyPolicy = privacyPolicy.replacingOccurrences(of: " ", with: "\u{00A0}")
        }
        
        let characterIndex = characterIndexAtPoint(location, in: agreementLabel)
        guard characterIndex != NSNotFound else {
            return
        }
        
        if let userAgreementRange = fullText.range(of: userAgreement),
           NSLocationInRange(characterIndex, NSRange(userAgreementRange, in: fullText)) {
            showUserAgreement()
        } else if let privacyPolicyRange = fullText.range(of: privacyPolicy),
                  NSLocationInRange(characterIndex, NSRange(privacyPolicyRange, in: fullText)) {
            showPrivacyPolicy()
        }
    }
    
    // MARK: - Debug Actions (背景点击隐藏功能)
    
    /// 背景点击处理 - 点击5次可进入环境切换
    @objc private func onBackgroundImageTapped() {
        backgroundTapCount += 1
        KittenXLog("📱 背景被点击: \(backgroundTapCount)/5")
        resetBackgroundTapTimer()
        
        if backgroundTapCount >= 5 {
            resetBackgroundTapState()
            KittenXLog("✅ 触发环境切换页面")
            // 跳转到环境切换页面
            let vc = HostEnvironmentSwitchViewController()
            vc.hidesBottomBarWhenPushed = true
            
            // 检查是否在 NavigationController 中
            if let navController = navigationController {
                KittenXLog("🔀 在 NavigationController 中，使用 push")
                navController.pushViewController(vc, animated: true)
            } else {
                KittenXLog("⚠️ 不在 NavigationController 中，使用 present")
                // 如果不在导航控制器中，创建一个新的导航控制器
                let navController = UINavigationController(rootViewController: vc)
                navController.modalPresentationStyle = .fullScreen
                present(navController, animated: true) {
                    KittenXLog("🎉 已 present 环境切换页面")
                }
            }
        }
    }
    
    /// 重置背景点击定时器
    private func resetBackgroundTapTimer() {
        backgroundTapTimer?.invalidate()
        backgroundTapTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { [weak self] _ in
            self?.resetBackgroundTapState()
        }
    }
    
    /// 重置背景点击状态
    private func resetBackgroundTapState() {
        backgroundTapCount = 0
    }
    
    // MARK: - Helper Methods
    
    /// 精确计算点击位置对应的字符索引
    private func characterIndexAtPoint(_ point: CGPoint, in label: UILabel) -> Int {
        guard let attributedText = label.attributedText, attributedText.length > 0 else {
            return NSNotFound
        }
        
        guard !label.bounds.isEmpty else {
            return NSNotFound
        }
        
        let textStorage = NSTextStorage(attributedString: attributedText)
        let layoutManager = NSLayoutManager()
        textStorage.addLayoutManager(layoutManager)
        
        let textContainer = NSTextContainer(size: label.bounds.size)
        textContainer.lineFragmentPadding = 0
        textContainer.maximumNumberOfLines = label.numberOfLines
        textContainer.lineBreakMode = label.lineBreakMode
        
        if label.textAlignment == .center || label.textAlignment == .right {
            let textSize = attributedText.boundingRect(
                with: CGSize(width: CGFloat.greatestFiniteMagnitude, height: label.bounds.size.height),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                context: nil
            ).size
            if textSize.width < label.bounds.size.width {
                textContainer.size = CGSize(width: textSize.width, height: label.bounds.size.height)
            }
        }
        
        layoutManager.addTextContainer(textContainer)
        layoutManager.ensureLayout(for: textContainer)
        
        var adjustedPoint = point
        if label.textAlignment == .center {
            let textSize = attributedText.boundingRect(
                with: CGSize(width: CGFloat.greatestFiniteMagnitude, height: label.bounds.size.height),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                context: nil
            ).size
            if textSize.width < label.bounds.size.width {
                let offsetX = (label.bounds.size.width - textSize.width) / 2.0
                adjustedPoint = CGPoint(x: point.x - offsetX, y: point.y)
            }
        } else if label.textAlignment == .right {
            let textSize = attributedText.boundingRect(
                with: CGSize(width: CGFloat.greatestFiniteMagnitude, height: label.bounds.size.height),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                context: nil
            ).size
            if textSize.width < label.bounds.size.width {
                let offsetX = label.bounds.size.width - textSize.width
                adjustedPoint = CGPoint(x: point.x - offsetX, y: point.y)
            }
        }
        
        let characterIndex = layoutManager.characterIndex(
            for: adjustedPoint,
            in: textContainer,
            fractionOfDistanceBetweenInsertionPoints: nil
        )
        
        if characterIndex >= attributedText.length {
            return NSNotFound
        }
        
        return characterIndex
    }
    
    private func showUserAgreement() {
        guard let config = AppConfigManager.shared.getCachedConfig(),
              let userAgreementUrl = config.userAgreementUrl,
              !userAgreementUrl.isEmpty else {
            KittenXError("用户协议链接暂不可用")
            SVProgressHUD.showError(withStatus: LocalString("用户协议链接暂不可用"))
            return
        }
        
        let browserVC = BrowserViewController(url: userAgreementUrl)
        browserVC.title = LocalString("用户协议")
        let navVC = UINavigationController(rootViewController: browserVC)
        navVC.modalPresentationStyle = .fullScreen
        present(navVC, animated: true)
    }
    
    private func showPrivacyPolicy() {
        guard let config = AppConfigManager.shared.getCachedConfig(),
              let privacyPolicyUrl = config.privacyPolicyUrl,
              !privacyPolicyUrl.isEmpty else {
            KittenXError("隐私政策链接暂不可用")
            SVProgressHUD.showError(withStatus: LocalString("隐私政策链接暂不可用"))
            return
        }
        
        let browserVC = BrowserViewController(url: privacyPolicyUrl)
        browserVC.title = LocalString("隐私政策")
        let navVC = UINavigationController(rootViewController: browserVC)
        navVC.modalPresentationStyle = .fullScreen
        present(navVC, animated: true)
    }
    
    // MARK: - Login Methods
    
    private func performQuickLogin() {
        SVProgressHUD.show(withStatus: LocalString("加载中"))
        
        // 获取设备UUID
        let imei = DeviceIdentifierManager.shared.getDeviceUUID()
        guard !imei.isEmpty else {
            SVProgressHUD.dismiss()
            SVProgressHUD.showError(withStatus: "获取设备标识失败")
            return
        }
        
        KittenXLog("设备IMEI: \(imei)")
        
        // 获取配置
        if let config = AppConfigManager.shared.getCachedConfig() {
            continueQuickLoginWithConfig(config, imei: imei)
            return
        }
        
        AppConfigManager.shared.getAppConfig(success: { [weak self] config in
            self?.continueQuickLoginWithConfig(config, imei: imei)
        }, failure: { error in
            KittenXError("获取配置失败: \(error.localizedDescription)")
            SVProgressHUD.dismiss()
        })
    }
    
    private func continueQuickLoginWithConfig(_ config: AppConfigModel, imei: String) {
        // 获取 login_imei_salt
        var loginImeiSalt = config.loginImeiSalt
        
        // 如果没有 login_imei_salt，尝试从缓存中的配置获取
        if loginImeiSalt == nil || loginImeiSalt?.isEmpty == true {
            if let cachedConfig = AppConfigManager.shared.getCachedConfig() {
                loginImeiSalt = cachedConfig.loginImeiSalt
            }
        }
        
        guard let salt = loginImeiSalt, !salt.isEmpty else {
            SVProgressHUD.dismiss()
            SVProgressHUD.showError(withStatus: LocalString("获取登录配置失败，请稍后重试"))
            return
        }
        
        let finalLoginImeiSalt = salt
        
        KittenXLog("login_imei_salt: \(finalLoginImeiSalt)")
        
        // 生成签名：IMEI + login_imei_salt，然后进行 Base64 编码
        let signatureString = "\(imei)\(finalLoginImeiSalt)"
        guard let signatureData = signatureString.data(using: .utf8) else {
            SVProgressHUD.dismiss()
            SVProgressHUD.showError(withStatus: "签名生成失败")
            return
        }
        let signature = signatureData.base64EncodedString()
        
        KittenXLog("签名字符串: \(signatureString)")
        KittenXLog("Base64签名: \(signature)")
        
        // 调用快速登录接口
        UserManager.shared.quickLogin(username: imei, signature: signature, success: { [weak self] tokenInfo in
            KittenXLog("快速登录成功，token信息: \(tokenInfo)")
            
            guard let accessToken = tokenInfo["access_token"] as? String,
                  let refreshToken = tokenInfo["refresh_token"] as? String else {
                SVProgressHUD.dismiss()
                SVProgressHUD.showError(withStatus: LocalString("登录响应格式错误"))
                return
            }
            
            let tokenType = tokenInfo["token_type"] as? String ?? "bearer"
            let expiresIn = tokenInfo["expires_in"] as? Int ?? 3600
            
            // 保存token信息
            UserManager.shared.saveUserTokens(
                accessToken: accessToken,
                refreshToken: refreshToken,
                tokenType: tokenType,
                expiresIn: expiresIn
            )
            
            // 设置网络管理器的Bearer认证
            NetworkManager.shared.setBearerAuthWithToken(accessToken)
            
            // 保存用户信息
            UserManager.shared.saveUserInfo(tokenInfo)
            
            // 获取用户详细信息
            self?.fetchUserInfoAfterQuickLogin()
        }, failure: { error in
            KittenXError("快速登录失败: \(error.localizedDescription)")
        })
    }
    
    private func fetchUserInfoAfterQuickLogin() {
        // 请求用户信息
        requestUserInfo()
    }
    
    /// 请求用户信息
    private func requestUserInfo() {
        UserInfoManager.shared.refreshCurrentUserInfo(success: { [weak self] userInfo in
            KittenXLog("获取用户详细信息成功: \(userInfo.nickname ?? "")")
            
            // 隐藏加载状态
            SVProgressHUD.dismiss()
            
            // 跳转到首页并关闭所有登录相关页面
            self?.transitionToMainInterface()
        }, failure: { [weak self] error in
            KittenXError("获取用户详细信息失败: \(error.localizedDescription)")
            
            // 即使获取用户信息失败，也跳转到首页
            self?.transitionToMainInterface()
        })
    }
    
    private func transitionToMainInterface() {
        let mainTabBarController = MainTabBarController()
        
        // 设置根视图控制器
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
        
        if let window = window {
            UIView.transition(with: window, duration: 0.5, options: .transitionCrossDissolve, animations: {
                window.rootViewController = mainTabBarController
            }, completion: nil)
        } else {
            // 如果还是找不到window，尝试从AppDelegate获取
            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                appDelegate.window?.rootViewController = mainTabBarController
            } else {
                KittenXError("LoginViewController: 无法找到window，无法跳转到主界面")
            }
        }
        
        // 登录成功后不再刷新 Google AdMob 配置（广告已关闭）
//        // 登录成功后，刷新广告配置
//        AdMobManager.shared.reloadAdConfig(success: { configs in
//            KittenXLog("登录后刷新广告配置成功，共\(configs.count)个配置")
//        }, failure: { error in
//            KittenXError("登录后刷新广告配置失败: \(error.localizedDescription)")
//        })
    }
    
    // MARK: - Apple Sign In
    
    @available(iOS 13.0, *)
    private func performAppleLogin() {
        // 检查是否在模拟器上运行
        #if targetEnvironment(simulator)
        KittenXLog("当前在模拟器上运行，Apple登录可能无法正常工作")
        #endif
        
        // 记录 Bundle ID 用于诊断
        if let bundleID = Bundle.main.bundleIdentifier {
            KittenXLog("当前 Bundle ID: \(bundleID)")
        }
        
        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        
        KittenXLog("开始执行Apple登录请求")
        controller.performRequests()
    }
    
    @available(iOS 13.0, *)
    private func handleAppleLoginResult(_ appleToken: String, email: String?, name: String?) {
        guard !appleToken.isEmpty else {
            SVProgressHUD.showError(withStatus: LocalString("无法获取Apple登录信息"))
            return
        }
        
        SVProgressHUD.show(withStatus: LocalString("登录中"))
        
        let parameters = ["code": appleToken]
        
        NetworkManager.shared.POST(UserAPI.loginApple, parameters: parameters, success: { [weak self] responseObject in
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0,
                  let data = dict["data"] as? [String: Any] else {
                SVProgressHUD.dismiss()
                let message = (responseObject as? [String: Any])?["message"] as? String ?? LocalString("Apple登录失败")
                SVProgressHUD.showError(withStatus: message)
                return
            }
            
            if let accessToken = data["access_token"] as? String,
               let refreshToken = data["refresh_token"] as? String {
                let tokenType = data["token_type"] as? String ?? "Bearer"
                let expiresIn = data["expires_in"] as? Int ?? 3600
                
                UserManager.shared.saveUserTokens(
                    accessToken: accessToken,
                    refreshToken: refreshToken,
                    tokenType: tokenType,
                    expiresIn: expiresIn
                )
                
                NetworkManager.shared.setBearerAuthWithToken(accessToken)
            }
            
            // 获取用户信息
            self?.requestUserInfo()
        }, failure: { error in
            KittenXError("Apple登录接口请求失败: \(error.localizedDescription)")
        })
    }
}

// MARK: - ASAuthorizationControllerDelegate

@available(iOS 13.0, *)
extension LoginViewController: ASAuthorizationControllerDelegate {
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let userID = appleIDCredential.user
            
            var identityToken: String?
            if let tokenData = appleIDCredential.identityToken {
                identityToken = String(data: tokenData, encoding: .utf8)
            }
            
            let email = appleIDCredential.email
            var fullName: String?
            if let name = appleIDCredential.fullName {
                var nameComponents: [String] = []
                if let givenName = name.givenName {
                    nameComponents.append(givenName)
                }
                if let familyName = name.familyName {
                    nameComponents.append(familyName)
                }
                fullName = nameComponents.isEmpty ? nil : nameComponents.joined(separator: " ")
            }
            
            // 获取实际运行的Bundle ID
            let actualBundleID = Bundle.main.bundleIdentifier ?? "未知"
            KittenXLog("Apple登录成功 - userID: \(userID), email: \(email ?? ""), name: \(fullName ?? "")")
            KittenXLog("实际运行的Bundle ID: \(actualBundleID)")
            
            guard let appleToken = identityToken, !appleToken.isEmpty else {
                SVProgressHUD.showError(withStatus: LocalString("无法获取Apple登录信息"))
                return
            }
            
            // 使用 JWTTokenParser 解析和打印 identityToken 的详细信息
            KittenXLog("identityToken长度: \(appleToken.count)")
            JWTTokenParser.printDetails(appleToken, prefix: "[KittenX] ")
            
            // 打印完整的 identityToken 用于详细对比
            KittenXLog("=== identityToken 完整内容（用于对比） ===")
            KittenXLog("identityToken: \(appleToken)")
            
            handleAppleLoginResult(appleToken, email: email, name: fullName)
        } else {
            KittenXError("警告：授权凭证类型不正确")
            SVProgressHUD.showError(withStatus: LocalString("Apple登录凭证类型错误"))
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        KittenXError("Apple登录失败: \(error.localizedDescription)")
        
        // 记录详细的错误信息
        if let nsError = error as NSError? {
            KittenXError("错误域: \(nsError.domain), 错误代码: \(nsError.code), 错误描述: \(nsError.localizedDescription)")
            
            // 记录 UserInfo 中的详细信息
            if let userInfo = nsError.userInfo as? [String: Any], !userInfo.isEmpty {
                KittenXError("错误详情: \(userInfo)")
            }
        }
        
        // 检查是否是 AKAuthenticationError (错误代码 -7026)
        if let nsError = error as NSError?,
           nsError.domain == "AKAuthenticationError" || nsError.code == -7026 {
            KittenXError("检测到 AKAuthenticationError -7026，这通常表示：")
            KittenXError("  1. App ID 在 Apple Developer 后台未启用 'Sign in with Apple'")
            KittenXError("  2. Bundle ID 与 App ID 不匹配")
            KittenXError("  3. 证书或配置文件配置不正确")
            KittenXError("  4. 当前在模拟器上运行（模拟器需要特殊配置）")
            
            if let bundleID = Bundle.main.bundleIdentifier {
                KittenXError("当前 Bundle ID: \(bundleID)")
                KittenXError("请确认在 Apple Developer 后台为 App ID '\(bundleID)' 启用了 'Sign in with Apple'")
            }
            
            SVProgressHUD.showError(withStatus: LocalString("Apple登录配置错误，请检查App ID配置"))
            return
        }
        
        if let authError = error as? ASAuthorizationError {
            switch authError.code {
            case .canceled:
                KittenXLog("用户取消Apple登录")
                // 用户取消不需要显示错误提示
            case .unknown:
                // 错误代码 1000 - 未知错误
                KittenXError("Apple登录未知错误，可能原因：")
                KittenXError("  1. 设备不支持Apple登录（请使用真机测试）")
                KittenXError("  2. 未在Xcode中启用Sign in with Apple能力")
                KittenXError("  3. 未在Apple Developer中配置App ID")
                KittenXError("  4. 网络连接问题")
                KittenXError("  5. presentationAnchor返回无效的window")
                
                // 检查是否在模拟器上
                #if targetEnvironment(simulator)
                KittenXError("  6. 当前在模拟器上运行，Apple登录可能无法正常工作")
                SVProgressHUD.showError(withStatus: LocalString("请在真机上测试Apple登录功能"))
                #else
                SVProgressHUD.showError(withStatus: LocalString("Apple登录失败，请检查设备设置或稍后重试"))
                #endif
            case .invalidResponse:
                KittenXError("Apple登录响应无效")
                SVProgressHUD.showError(withStatus: LocalString("Apple登录响应无效，请重试"))
            case .notHandled:
                KittenXError("Apple登录请求未处理")
                SVProgressHUD.showError(withStatus: LocalString("Apple登录请求未处理，请重试"))
            case .failed:
                KittenXError("Apple登录请求失败")
                SVProgressHUD.showError(withStatus: LocalString("Apple登录请求失败，请重试"))
            @unknown default:
                let errorMessage = error.localizedDescription.isEmpty ? LocalString("Apple登录失败") : error.localizedDescription
                SVProgressHUD.showError(withStatus: errorMessage)
            }
        } else {
            let errorMessage = error.localizedDescription.isEmpty ? LocalString("Apple登录失败") : error.localizedDescription
            SVProgressHUD.showError(withStatus: errorMessage)
        }
    }
}

// MARK: - ASAuthorizationControllerPresentationContextProviding

@available(iOS 13.0, *)
extension LoginViewController: ASAuthorizationControllerPresentationContextProviding {
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        // 优先使用当前视图的window
        if let window = view.window {
            KittenXLog("使用当前视图的window作为presentationAnchor")
            return window
        }
        
        // 如果当前视图的window为nil，尝试从SceneDelegate获取keyWindow
        if #available(iOS 13.0, *) {
            for scene in UIApplication.shared.connectedScenes {
                if let windowScene = scene as? UIWindowScene {
                    // 优先查找keyWindow
                    if let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow }) {
                        KittenXLog("使用Scene中的keyWindow作为presentationAnchor")
                        return keyWindow
                    }
                    // 如果没有keyWindow，使用第一个window
                    if let firstWindow = windowScene.windows.first {
                        KittenXLog("使用Scene中的第一个window作为presentationAnchor")
                        return firstWindow
                    }
                }
            }
        }
        
        // 最后尝试从AppDelegate获取
        if let appDelegate = UIApplication.shared.delegate,
           let window = appDelegate.window {
            KittenXLog("使用AppDelegate的window作为presentationAnchor")
            return window ?? UIWindow(frame: UIScreen.main.bounds)
        }
        
        // 最后的备用方案：创建一个临时的window（这种情况应该很少发生）
        KittenXError("警告：无法获取有效的window，使用临时window作为presentationAnchor")
        return UIWindow(frame: UIScreen.main.bounds)
    }
}

