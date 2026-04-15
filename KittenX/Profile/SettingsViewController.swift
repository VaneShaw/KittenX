//
//  SettingsViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD

/// 设置页面行类型枚举
enum SettingsRow: Int {
    case language = 0
    case agreement
    case privacy
    case version
    case delete
    case count
}

/// 设置页面视图控制器
class SettingsViewController: BaseViewController {
    
    // MARK: - UI Components
    
    /// 表格视图
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none // 使用CardView，不需要分隔线
        tableView.backgroundColor = .clear
        return tableView
    }()
    
    /// 退出登录按钮
    private lazy var logoutButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("退出登录"))
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.cornerRadius = 25
        button.addTarget(self, action: #selector(logoutButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Properties
    
    /// 标题数组
    private let titles: [String] = [
        LocalString("语言"),
        LocalString("用户协议"),
        LocalString("隐私政策"),
        LocalString("版本号"),
        LocalString("删除账号")
    ]
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = LocalString("设置")
        
        // background="#0A1C1B"
        view.backgroundColor = UIColor(red: 0.04, green: 0.11, blue: 0.11, alpha: 1.0) // #0A1C1B
        
        setupLogoutButton()
        setupTableView()
    }
    
    // MARK: - Setup UI
    
    /// 设置退出登录按钮
    private func setupLogoutButton() {
        view.addSubview(logoutButton)
        
        // marginHorizontal=dp_16, marginTop=dp_30, marginBottom=dp_60, height=dp_50
        logoutButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16) // dp_16
            make.right.equalToSuperview().offset(-16) // dp_16
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-60) // marginBottom=dp_60
            make.height.equalTo(50) // dp_50
        }
    }
    
    /// 设置表格视图
    private func setupTableView() {
        view.addSubview(tableView)
        
        // paddingHorizontal=dp_16, paddingTop=dp_20
        // RecyclerView layout_weight=1，占据剩余空间
        tableView.snp.makeConstraints { make in
            make.top.equalTo(customBackButton.snp.bottom).offset(18)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(logoutButton.snp.top).offset(-30) // marginTop=dp_30（相对于退出登录按钮）
        }
    }
    
    // MARK: - Actions
    
    /// 打开用户协议
    private func openUserAgreement() {
        guard let config = AppConfigManager.shared.getCachedConfig(),
              let userAgreementUrl = config.userAgreementUrl,
              !userAgreementUrl.isEmpty else {
            SVProgressHUD.showError(withStatus: LocalString("用户协议链接暂不可用"))
            return
        }
        
        let browserVC = BrowserViewController(url: userAgreementUrl)
        browserVC.title = LocalString("用户协议")
        browserVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(browserVC, animated: true)
    }
    
    /// 打开隐私政策
    private func openPrivacyPolicy() {
        guard let config = AppConfigManager.shared.getCachedConfig(),
              let privacyPolicyUrl = config.privacyPolicyUrl,
              !privacyPolicyUrl.isEmpty else {
            SVProgressHUD.showError(withStatus: LocalString("隐私政策链接暂不可用"))
            return
        }
        
        let browserVC = BrowserViewController(url: privacyPolicyUrl)
        browserVC.title = LocalString("隐私政策")
        browserVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(browserVC, animated: true)
    }
    
    /// 显示删除账号确认对话框
    private func confirmDeleteAccount() {
        let alert = UIAlertController(
            title: LocalString("确认删除"),
            message: LocalString("此操作不可撤销，是否继续？"),
            preferredStyle: .alert
        )
        
        let deleteAction = UIAlertAction(title: LocalString("删除账号"), style: .destructive) { [weak self] _ in
            self?.performDeleteAccount()
        }
        
        let cancelAction = UIAlertAction(title: LocalString("取消"), style: .cancel, handler: nil)
        
        alert.addAction(deleteAction)
        alert.addAction(cancelAction)
        present(alert, animated: true, completion: nil)
    }
    
    /// 调用删除账号接口
    private func performDeleteAccount() {
        SVProgressHUD.show(withStatus: LocalString("加载中"))
        
        // 调用删除账号接口 user/del/user
        NetworkManager.shared.POST(UserAPI.deleteUser, parameters: nil, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int else {
                // 即使接口返回失败，也清理本地数据并跳转
                self?.clearUserData()
                self?.navigateToLoginPage()
                return
            }
            
            if code == 0 {
                // 删除成功，清理本地数据并返回登录页
                self?.clearUserData()
                self?.navigateToLoginPage()
            } else {
                // 即使接口返回失败，也清理本地数据并跳转
                self?.clearUserData()
                self?.navigateToLoginPage()
            }
        }, failure: { [weak self] error in
            // 失败也清理并回到登录
            self?.clearUserData()
            self?.navigateToLoginPage()
        })
    }
    
    /// 清除用户数据
    private func clearUserData() {
        // 清除Token信息（TokenManager.getInstance(this).clearLoginInfo()）
        UserManager.shared.logout()
        
        // 清除用户信息（UserInfoManager.getInstance(this).clearUserInfo()）
        // UserManager的logout方法已经包含了清除用户信息的逻辑
        UserInfoManager.shared.clearUserInfo()
    }
    
    /// 退出登录按钮点击事件
    @objc private func logoutButtonTapped(_ sender: UIButton) {
        let alert = UIAlertController(
            title: LocalString("退出登录"),
            message: LocalString("确定要退出登录吗？"),
            preferredStyle: .alert
        )
        
        let confirmAction = UIAlertAction(title: LocalString("确定"), style: .destructive) { [weak self] _ in
            self?.performLogout()
        }
        
        let cancelAction = UIAlertAction(title: LocalString("取消"), style: .cancel, handler: nil)
        
        alert.addAction(confirmAction)
        alert.addAction(cancelAction)
        present(alert, animated: true, completion: nil)
    }
    
    /// 执行退出登录
    private func performLogout() {
        // 显示加载提示
        SVProgressHUD.show(withStatus: LocalString("加载中"))
        
        // 执行退出登录（调用后端接口）
        UserManager.shared.logoutWithSuccess({ [weak self] in
            SVProgressHUD.dismiss()
            
            // 接口调用成功，跳转到登录页面
            self?.navigateToLoginPage()
        }, failure: { error in
            // 接口调用失败，错误提示由 NetworkManager 自动显示
            // 不进行后续操作，保持在当前页面
            SVProgressHUD.dismiss()
        })
    }
    
    /// 跳转到登录页面
    private func navigateToLoginPage() {
        var window: UIWindow?
        
        if #available(iOS 13.0, *) {
            for windowScene in UIApplication.shared.connectedScenes {
                if let scene = windowScene as? UIWindowScene,
                   scene.activationState == .foregroundActive {
                    window = scene.windows.first
                    break
                }
            }
        } else {
            window = UIApplication.shared.delegate?.window ?? nil
        }
        
        guard let targetWindow = window else {
            return
        }
        
        let loginViewController = LoginViewController()
        UIView.transition(with: targetWindow, duration: 0.5, options: .transitionCrossDissolve, animations: {
            targetWindow.rootViewController = loginViewController
        }, completion: nil)
    }
}

// MARK: - UITableViewDataSource

extension SettingsViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return SettingsRow.count.rawValue
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellId = "SettingsCell"
        var cell = tableView.dequeueReusableCell(withIdentifier: cellId)
        
        if cell == nil {
            cell = UITableViewCell(style: .default, reuseIdentifier: cellId)
            cell?.selectionStyle = .none // 去掉点击时的颜色效果
            cell?.backgroundColor = .clear // 透明背景，让CardView样式显示
            
            // CardView样式，cardBackgroundColor=#0DFFFFFF (半透明白色), cardCornerRadius=dp_15
            let cardView = UIView()
            cardView.backgroundColor = UIColor(white: 1.0, alpha: 0.05) // #0DFFFFFF 转换为 RGBA
            cardView.layer.cornerRadius = 15.0 // dp_15
            cardView.layer.masksToBounds = true
            cardView.tag = 1000 // 用于后续查找
            cell?.contentView.addSubview(cardView)
            
            // paddingVertical=dp_16, paddingHorizontal=dp_16, marginBottom=dp_16
            cardView.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(15)
                make.right.equalToSuperview().offset(-15)
                make.top.equalToSuperview()
                make.height.equalTo(52) // 固定高度52dp（CardView内容高度）
            }
            
            // 自定义标题Label（textSize=sp_15, textStyle=bold, textColor=white）
            let titleLabel = UILabel()
            titleLabel.textColor = .white
            titleLabel.font = UIFont.bold(15)
            titleLabel.tag = 1001 // 用于后续查找
            cardView.addSubview(titleLabel)
            titleLabel.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(16) // paddingHorizontal=dp_16
                make.centerY.equalToSuperview()
                make.right.lessThanOrEqualToSuperview().offset(-100) // 为副标题和箭头留出空间
            }
            
            // 自定义副标题Label（textSize=sp_15, textColor=black9）
            let subtitleLabel = UILabel()
            subtitleLabel.textColor = UIColor.hex(0x999999) // black9 对应 #999999
            subtitleLabel.font = UIFont.regular(15)
            subtitleLabel.textAlignment = .right
            subtitleLabel.tag = 1002 // 用于后续查找
            cardView.addSubview(subtitleLabel)
            subtitleLabel.snp.makeConstraints { make in
                make.right.equalToSuperview().offset(-40) // 为箭头留出空间（箭头宽度约24dp + padding 16dp）
                make.centerY.equalToSuperview()
                make.left.greaterThanOrEqualTo(titleLabel.snp.right).offset(12) // marginEnd=dp_12（相对于标题）
            }
            
            // 箭头图标（icon_mine_enter_default）
            let arrowImageView = UIImageView()
            arrowImageView.image = UIImage(named: "icon_mine_enter_default")
            arrowImageView.contentMode = .scaleAspectFit
            arrowImageView.tag = 1003 // 用于后续查找
            cardView.addSubview(arrowImageView)
            arrowImageView.snp.makeConstraints { make in
                make.right.equalToSuperview().offset(-16) // paddingHorizontal=dp_16
                make.centerY.equalToSuperview()
                make.width.height.equalTo(24) // 箭头图标大小
            }
        }
        
        // 获取自定义视图（通过tag查找）
        guard let cardView = cell?.contentView.viewWithTag(1000),
              let titleLabel = cardView.viewWithTag(1001) as? UILabel,
              let subtitleLabel = cardView.viewWithTag(1002) as? UILabel,
              let arrowImageView = cardView.viewWithTag(1003) as? UIImageView else {
            return cell ?? UITableViewCell()
        }
        
        // 设置标题
        let title = titles[indexPath.row]
        titleLabel.text = title
        subtitleLabel.text = nil
        subtitleLabel.isHidden = true
        
        switch indexPath.row {
        case SettingsRow.language.rawValue:
            // 显示当前语言（来源于 LanguageManager）
            subtitleLabel.text = LanguageManager.shared.currentLanguageName
            subtitleLabel.isHidden = false
            arrowImageView.isHidden = false // 有箭头
        case SettingsRow.agreement.rawValue:
            arrowImageView.isHidden = false // 有箭头
        case SettingsRow.privacy.rawValue:
            arrowImageView.isHidden = false // 有箭头
        case SettingsRow.version.rawValue:
            let shortVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
            let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
            subtitleLabel.text = "\(shortVersion) (\(build))"
            subtitleLabel.isHidden = false
            arrowImageView.isHidden = true // 没有箭头
            cell?.selectionStyle = .none
        case SettingsRow.delete.rawValue:
            arrowImageView.isHidden = false // 有箭头
            // 删除账号保持白色文字（安卓中没有特殊颜色）
            titleLabel.textColor = .white
        default:
            break
        }
        
        return cell ?? UITableViewCell()
    }
}

// MARK: - UITableViewDelegate

extension SettingsViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        // CardView高度52dp + marginBottom=dp_16 = 68dp
        return 53.0
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 68.0 // CardView高度52dp + marginBottom=dp_16 = 68dp
    }
    
    // 每个CardView有marginBottom=dp_16，通过section间距实现
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0.01 // 最小高度
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.01 // 最小高度
    }
    
    // 列表项之间的间距（marginBottom=dp_16）
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return UIView()
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        switch indexPath.row {
        case SettingsRow.language.rawValue:
            let vc = LanguageSettingsViewController()
            navigationController?.pushViewController(vc, animated: true)
        case SettingsRow.agreement.rawValue:
            openUserAgreement()
        case SettingsRow.privacy.rawValue:
            openPrivacyPolicy()
        case SettingsRow.version.rawValue:
            // 无动作
            break
        case SettingsRow.delete.rawValue:
            confirmDeleteAccount()
        default:
            break
        }
    }
}

