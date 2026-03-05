//
//  AccountLoginViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD

/// 账号密码登录视图控制器
class AccountLoginViewController: BaseViewController {
    
    // MARK: - Properties
    
    /// 是否同意协议
    private var isAgreedToTerms: Bool = true
    
    // MARK: - UI Components
    
    /// 账号容器
    private lazy var accountContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 账号标签
    private lazy var accountLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("Account")
        label.textColor = .white
        label.font = UIFont.regular(14)
        return label
    }()
    
    /// 账号输入框
    private lazy var accountTextField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .clear
        textField.layer.cornerRadius = 0
        textField.layer.borderWidth = 0
        textField.borderStyle = .none
        textField.textColor = .white
        textField.font = UIFont.regular(16)
        textField.placeholder = LocalString("Please enter your account")
        
//        // 添加左边距
//        let leftPaddingView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 0))
//        textField.leftView = leftPaddingView
//        textField.leftViewMode = .always
        
        // 添加清除按钮
        let clearButton = UIButton(type: .custom)
        clearButton.setImage(UIImage(named: "icon_login_account_delete"), for: .normal)
        clearButton.addTarget(self, action: #selector(clearAccountText(_:)), for: .touchUpInside)
        
        let rightViewContainer = UIView(frame: CGRect(x: 0, y: 0, width: 34, height: 22))
        rightViewContainer.backgroundColor = .clear
        rightViewContainer.addSubview(clearButton)
        clearButton.frame = CGRect(x: 0, y: 0, width: 22, height: 22)
        
        textField.rightView = rightViewContainer
        textField.rightViewMode = .always
        
        return textField
    }()
    
    /// 账号输入框下方横线
    private lazy var accountLineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(0xFFFFFF).withAlphaComponent(0.3)
        return view
    }()
    
    /// 密码容器
    private lazy var passwordContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 密码标签
    private lazy var passwordLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("Password")
        label.textColor = .white
        label.font = UIFont.regular(14)
        return label
    }()
    
    /// 密码输入框
    private lazy var passwordTextField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .clear
        textField.layer.cornerRadius = 0
        textField.layer.borderWidth = 0
        textField.borderStyle = .none
        textField.textColor = .white
        textField.font = UIFont.regular(16)
        textField.placeholder = LocalString("Please enter your password")
        textField.isSecureTextEntry = true
        
//        // 添加左边距
//        let leftPaddingView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 0))
//        textField.leftView = leftPaddingView
//        textField.leftViewMode = .always
        
        return textField
    }()
    
    /// 密码输入框下方横线
    private lazy var passwordLineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(0xFFFFFF).withAlphaComponent(0.3)
        return view
    }()
    
    /// 登录按钮
    private lazy var loginButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("Login"), for: .normal)
        button.setTitleColor(UIColor.white, for: .normal)
        button.titleLabel?.font = UIFont.medium(18)
        button.layer.cornerRadius = 25
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(loginButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 协议复选框
    private lazy var agreementCheckbox: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_login_bottom_box_default"), for: .normal)
        button.setImage(UIImage(named: "icon_login_bottom_box_selected"), for: .selected)
        button.isSelected = true // 默认勾选
        button.addTarget(self, action: #selector(agreementCheckboxTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 协议文字标签
    private lazy var agreementLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0x999999)
        label.font = UIFont.regular(12)
        label.numberOfLines = 0
        label.textAlignment = .left
        label.isUserInteractionEnabled = true
        return label
    }()
    
    /// 协议点击手势
    private var agreementTapGesture: UITapGestureRecognizer?
    
    /// 登录按钮渐变层
    private var loginButtonGradientLayer: CAGradientLayer?
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        loadLastLoginAccount()
        addObservers()
    }
    
    @MainActor
    deinit {
        removeObservers()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // 更新渐变层的frame
        if let gradientLayer = loginButtonGradientLayer {
            gradientLayer.frame = loginButton.bounds
        }
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        setupAccountInput()
        setupPasswordInput()
        setupLoginButton()
        setupAgreement()
        setupConstraints()
    }
    
    private func setupAccountInput() {
        view.addSubview(accountContainer)
        
        // 账号图标
        let accountIcon = UIImageView(image: UIImage(named: "icon_login_account_account"))
        accountIcon.contentMode = .scaleAspectFit
        accountContainer.addSubview(accountIcon)
        
        accountContainer.addSubview(accountLabel)
        accountContainer.addSubview(accountTextField)
        accountContainer.addSubview(accountLineView)
        
        accountIcon.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalTo(accountLabel)
            make.width.height.equalTo(23)
        }
        
        accountLabel.snp.makeConstraints { make in
            make.left.equalTo(accountIcon.snp.right).offset(8)
            make.top.equalToSuperview()
        }
        
        accountTextField.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(accountLabel.snp.bottom).offset(20)
            make.height.equalTo(44)
        }
        
        accountLineView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(0)
            make.right.equalToSuperview().offset(0)
            make.top.equalTo(accountTextField.snp.bottom)
            make.height.equalTo(1)
        }
    }
    
    private func setupPasswordInput() {
        view.addSubview(passwordContainer)
        
        // 密码图标
        let passwordIcon = UIImageView(image: UIImage(named: "icon_login_account_account(1)"))
        passwordIcon.contentMode = .scaleAspectFit
        passwordContainer.addSubview(passwordIcon)
        
        passwordContainer.addSubview(passwordLabel)
        passwordContainer.addSubview(passwordTextField)
        passwordContainer.addSubview(passwordLineView)
        
        passwordIcon.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalTo(passwordLabel)
            make.width.height.equalTo(23)
        }
        
        passwordLabel.snp.makeConstraints { make in
            make.left.equalTo(passwordIcon.snp.right).offset(8)
            make.top.equalToSuperview()
        }
        
        passwordTextField.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(passwordLabel.snp.bottom).offset(20)
            make.height.equalTo(44)
        }
        
        passwordLineView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(0)
            make.right.equalToSuperview().offset(0)
            make.top.equalTo(passwordTextField.snp.bottom)
            make.height.equalTo(1)
        }
    }
    
    private func setupLoginButton() {
        // 设置渐变背景
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.hex(0x8809F4).cgColor,
            UIColor.hex(0xEE22FD).cgColor,
            UIColor.hex(0xFFB28A).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.cornerRadius = 10
        loginButton.layer.insertSublayer(gradientLayer, at: 0)
        loginButtonGradientLayer = gradientLayer
        
        updateLoginButtonState()
        view.addSubview(loginButton)
    }
    
    private func updateLoginButtonState() {
        loginButton.isEnabled = isAgreedToTerms
        loginButton.alpha = isAgreedToTerms ? 1.0 : 0.5
    }
    
    private func setupAgreement() {
        view.addSubview(agreementCheckbox)
        view.addSubview(agreementLabel)
        setupAgreementText()
    }
    
    private func setupAgreementText() {
        var prefix = LocalString("如果你登录，即表示你同意用")
        var userAgreement = LocalString("用户协议")
        let and = LocalString("和")
        var privacyPolicy = LocalString("隐私政策")
        
        if LanguageManager.shared.currentLanguage == .english {
            userAgreement = userAgreement.replacingOccurrences(of: " ", with: "\u{00A0}")
            privacyPolicy = privacyPolicy.replacingOccurrences(of: " ", with: "\u{00A0}")
        }
        
        let fullText = "\(prefix)\(userAgreement)\(and)\(privacyPolicy)"
        let attributedString = NSMutableAttributedString(string: fullText)
        
        let tipsColor = UIColor.hex(0x999999)
        attributedString.addAttribute(.foregroundColor, value: tipsColor, range: NSRange(location: 0, length: fullText.count))
        attributedString.addAttribute(.font, value: UIFont.regular(12), range: NSRange(location: 0, length: fullText.count))
        
        if let userAgreementRange = fullText.range(of: userAgreement) {
            let nsRange = NSRange(userAgreementRange, in: fullText)
            let linkColor = UIColor(red: 0xED/255.0, green: 0x20/255.0, blue: 0xFD/255.0, alpha: 1.0)
            attributedString.addAttribute(.foregroundColor, value: linkColor, range: nsRange)
        }
        
        if let privacyPolicyRange = fullText.range(of: privacyPolicy) {
            let nsRange = NSRange(privacyPolicyRange, in: fullText)
            let linkColor = UIColor(red: 0xED/255.0, green: 0x20/255.0, blue: 0xFD/255.0, alpha: 1.0)
            attributedString.addAttribute(.foregroundColor, value: linkColor, range: nsRange)
        }
        
        agreementLabel.attributedText = attributedString
        
        if agreementTapGesture == nil {
            agreementTapGesture = UITapGestureRecognizer(target: self, action: #selector(agreementLabelTapped(_:)))
            agreementLabel.addGestureRecognizer(agreementTapGesture!)
        }
    }
    
    private func setupConstraints() {
        accountContainer.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
            make.top.equalTo(customBackButton.snp.bottom).offset(60)
            make.height.equalTo(100)
        }
        
        passwordContainer.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
            make.top.equalTo(accountContainer.snp.bottom).offset(30)
            make.height.equalTo(100)
        }
        
        loginButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(40)
            make.right.equalToSuperview().offset(-40)
            make.top.equalTo(passwordContainer.snp.bottom).offset(40)
            make.height.equalTo(50)
        }
        
        agreementCheckbox.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-20)
            make.width.height.equalTo(18)
        }
        
        agreementLabel.snp.makeConstraints { make in
            make.left.equalTo(agreementCheckbox.snp.right).offset(8)
            make.right.equalToSuperview().offset(-20)
            make.centerY.equalTo(agreementCheckbox)
        }
    }
    
    // MARK: - Load/Save Account
    
    private func loadLastLoginAccount() {
        if let lastAccount = UserDefaults.standard.string(forKey: "KittenXLastLoginAccount"), !lastAccount.isEmpty {
            accountTextField.text = lastAccount
        }
    }
    
    private func saveLastLoginAccount() {
        if let account = accountTextField.text, !account.isEmpty {
            UserDefaults.standard.set(account, forKey: "KittenXLastLoginAccount")
            UserDefaults.standard.synchronize()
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
            self?.setupAgreementText()
        }
    }
    
    // MARK: - Button Actions
    
    @objc private func clearAccountText(_ sender: UIButton) {
        accountTextField.text = ""
    }
    
    @objc private func loginButtonTapped(_ sender: UIButton) {
        KittenXLog("登录按钮被点击")
        
        guard let account = accountTextField.text, !account.isEmpty else {
            showAlert(LocalString("请输入账号"))
            return
        }
        
        guard let password = passwordTextField.text, !password.isEmpty else {
            showAlert(LocalString("请输入密码"))
            return
        }
        
        performLogin()
    }
    
    @objc private func agreementCheckboxTapped(_ sender: UIButton) {
        isAgreedToTerms.toggle()
        sender.isSelected = isAgreedToTerms
        updateLoginButtonState()
        KittenXLog("协议复选框被点击，选中状态: \(isAgreedToTerms ? "是" : "否")")
    }
    
    @objc private func agreementLabelTapped(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: agreementLabel)
        
        var userAgreement = LocalString("用户协议")
        var privacyPolicy = LocalString("隐私政策")
        guard let fullText = agreementLabel.attributedText?.string else {
            return
        }
        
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
    
    // MARK: - Helper Methods
    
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
    
    private func showAlert(_ message: String) {
        let alert = UIAlertController(title: LocalString("提示"), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: LocalString("确定"), style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Login Methods
    
    private func performLogin() {
        KittenXLog("开始执行登录")
        
        SVProgressHUD.show(withStatus: LocalString("登录中..."))
        
        let parameters: [String: Any] = [
            "username": accountTextField.text ?? "",
            "password": passwordTextField.text ?? ""
        ]
        
        KittenXLog("登录参数: \(parameters)")
        KittenXLog("登录URL: \(UserAPI.loginAccount)")
        
        NetworkManager.shared.POST(UserAPI.loginAccount, parameters: parameters, success: { [weak self] responseObject in
            KittenXLog("登录成功: \(responseObject)")
            self?.handleLoginSuccess(responseObject)
        }, failure: { error in
            KittenXError("登录失败: \(error.localizedDescription)")
        })
    }
    
    private func handleLoginSuccess(_ responseObject: Any) {
        KittenXLog("处理登录成功响应: \(responseObject)")
        
        guard let dict = responseObject as? [String: Any],
              let data = dict["data"] as? [String: Any] else {
            SVProgressHUD.showError(withStatus: LocalString("登录响应格式错误"))
            return
        }
        
        guard let accessToken = data["access_token"] as? String,
              let refreshToken = data["refresh_token"] as? String else {
            SVProgressHUD.showError(withStatus: LocalString("登录响应格式错误"))
            return
        }
        
        let tokenType = data["token_type"] as? String ?? "bearer"
        let expiresIn = data["expires_in"] as? Int ?? 3600
        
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
        UserManager.shared.saveUserInfo(data)
        
        // 保存登录成功的账号
        saveLastLoginAccount()
        
        KittenXLog("Token保存成功: \(tokenType) \(accessToken)")
        
        // 获取用户详细信息
        fetchUserInfoAfterLogin()
    }
    
    private func fetchUserInfoAfterLogin() {
        KittenXLog("登录成功后获取用户详细信息")
        
        UserInfoManager.shared.refreshCurrentUserInfo(success: { [weak self] userInfo in
            KittenXLog("获取用户详细信息成功: \(userInfo.nickname ?? "")")
            
            // 隐藏加载状态
            SVProgressHUD.dismiss()
            
            // 跳转到主界面
            self?.transitionToMainInterface()
        }, failure: { [weak self] error in
            KittenXError("获取用户详细信息失败: \(error.localizedDescription)")
            
            // 即使获取用户信息失败，也继续跳转到主界面
            self?.transitionToMainInterface()
        })
    }
    
    private func transitionToMainInterface() {
        let mainTabBarController = MainTabBarController()
        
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
                KittenXError("AccountLoginViewController: 无法找到window，无法跳转到主界面")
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
}

