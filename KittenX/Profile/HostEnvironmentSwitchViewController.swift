//
//  HostEnvironmentSwitchViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD

/// 环境切换视图控制器
class HostEnvironmentSwitchViewController: BaseViewController {
    
    // MARK: - UI Components
    
    /// 当前环境标签
    private lazy var currentEnvLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.bold(16)
        label.textColor = .white
        return label
    }()
    
    /// 当前URL标签
    private lazy var currentUrlLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.regular(14)
        label.textColor = UIColor.hex(0x87A0A0)
        label.numberOfLines = 0
        return label
    }()
    
    /// 正式环境按钮
    private lazy var productionButton: UIButton = {
        createOptionButton(title: LocalString("正式环境"), tag: HostEnvironmentType.production.rawValue)
    }()
    
    /// 测试环境按钮
    private lazy var testButton: UIButton = {
        createOptionButton(title: LocalString("测试环境"), tag: HostEnvironmentType.test.rawValue)
    }()
    
    /// 自定义输入容器
    private lazy var customInputContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 1.0, alpha: 0.05)
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        view.layer.borderWidth = 1.0
        view.layer.borderColor = UIColor(white: 1.0, alpha: 0.1).cgColor
        return view
    }()
    
    /// 自定义输入框
    private lazy var customTextField: UITextField = {
        let textField = UITextField()
        textField.delegate = self
        textField.textColor = .white
        textField.font = UIFont.regular(14)
        textField.attributedPlaceholder = NSAttributedString(
            string: LocalString("请输入自定义地址"),
            attributes: [.foregroundColor: UIColor(white: 1.0, alpha: 0.4)]
        )
        textField.keyboardType = .URL
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    /// 保存按钮
    private lazy var saveButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("保存"))
        button.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Properties
    
    /// 选中的环境类型
    private var selectedEnvironment: HostEnvironmentType = .production
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = LocalString("环境切换")
        view.backgroundColor = UIColor.hex(0x0A1C1B)
        
        selectedEnvironment = HostEnvironmentManager.shared.currentEnvironment
        customTextField.text = HostEnvironmentManager.shared.customBaseURL
        
        setupUI()
        updateSelectionState()
        updateCurrentInfo()
        
        // 监听环境变化通知
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(hostEnvironmentChanged),
            name: .hostEnvironmentDidChange,
            object: nil
        )
    }
    
    @MainActor
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        view.addSubview(currentEnvLabel)
        currentEnvLabel.snp.makeConstraints { make in
            make.top.equalTo(customBackButton.snp.bottom).offset(24)
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
        }
        
        view.addSubview(currentUrlLabel)
        currentUrlLabel.snp.makeConstraints { make in
            make.top.equalTo(currentEnvLabel.snp.bottom).offset(8)
            make.left.right.equalTo(currentEnvLabel)
        }
        
        view.addSubview(productionButton)
        view.addSubview(testButton)
        
        productionButton.snp.makeConstraints { make in
            make.top.equalTo(currentUrlLabel.snp.bottom).offset(32)
            make.left.equalToSuperview().offset(20)
            make.height.equalTo(52)
        }
        
        testButton.snp.makeConstraints { make in
            make.top.equalTo(productionButton)
            make.left.equalTo(productionButton.snp.right).offset(12)
            make.right.equalToSuperview().offset(-20)
            make.width.equalTo(productionButton)
            make.height.equalTo(productionButton)
        }
        
        view.addSubview(customInputContainer)
        customInputContainer.snp.makeConstraints { make in
            make.top.equalTo(productionButton.snp.bottom).offset(24)
            make.left.equalTo(productionButton)
            make.right.equalTo(testButton)
            make.height.equalTo(72)
        }
        
        customInputContainer.addSubview(customTextField)
        customTextField.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12))
        }
        
        let customTap = UITapGestureRecognizer(target: self, action: #selector(customContainerTapped))
        customTap.cancelsTouchesInView = false
        customInputContainer.addGestureRecognizer(customTap)
        
        view.addSubview(saveButton)
        saveButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-40)
            make.height.equalTo(48)
        }
    }
    
    // MARK: - Actions
    
    @objc private func hostEnvironmentChanged() {
        selectedEnvironment = HostEnvironmentManager.shared.currentEnvironment
        customTextField.text = HostEnvironmentManager.shared.customBaseURL
        updateSelectionState()
        updateCurrentInfo()
    }
    
    @objc private func optionButtonTapped(_ sender: UIButton) {
        guard let environment = HostEnvironmentType(rawValue: sender.tag) else {
            return
        }
        selectedEnvironment = environment
        if selectedEnvironment != .custom {
            customTextField.resignFirstResponder()
        }
        updateSelectionState()
    }
    
    @objc private func customContainerTapped() {
        selectedEnvironment = .custom
        updateSelectionState()
    }
    
    @objc private func saveButtonTapped() {
        var customURL: String? = nil
        if selectedEnvironment == .custom {
            let trimmed = customTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if trimmed.isEmpty {
                SVProgressHUD.showError(withStatus: LocalString("请输入合法的地址"))
                return
            }
            customURL = trimmed
        }
        
        HostEnvironmentManager.shared.switchToEnvironment(selectedEnvironment, customURL: customURL)
        updateCurrentInfo()
        SVProgressHUD.showSuccess(withStatus: LocalString("切换成功"))
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self = self else { return }
            // 优先使用 pop（如果在 NavigationController 中）
            if self.navigationController != nil {
                self.navigationController?.popViewController(animated: true)
            } else {
                // 如果不在 NavigationController 中，使用 dismiss
                self.dismiss(animated: true)
            }
        }
    }
    
    // MARK: - Helpers
    
    private func updateCurrentInfo() {
        let manager = HostEnvironmentManager.shared
        var envName = ""
        switch manager.currentEnvironment {
        case .production:
            envName = LocalString("正式环境")
        case .test:
            envName = LocalString("测试环境")
        case .custom:
            envName = LocalString("自定义环境")
        }
        currentEnvLabel.text = String(format: "%@：%@", LocalString("当前环境"), envName)
        currentUrlLabel.text = String(format: "%@：%@", LocalString("当前地址"), manager.currentBaseURL)
    }
    
    private func updateSelectionState() {
        styleButton(productionButton, selected: selectedEnvironment == .production)
        styleButton(testButton, selected: selectedEnvironment == .test)
        
        let isCustom = selectedEnvironment == .custom
        customInputContainer.layer.borderColor = (isCustom ? UIColor.hex(0x1CB3C1).cgColor : UIColor(white: 1.0, alpha: 0.1).cgColor)
        customInputContainer.layer.borderWidth = 1.0
        customTextField.textColor = .white
        
        if isCustom {
            // 确保 textField 已经添加到视图层次结构中，并且视图已经布局完成后再调用 becomeFirstResponder
            if customTextField.superview != nil && customTextField.window != nil {
                // 使用 dispatch_async 确保在主线程的下一个 runloop 中执行，此时视图已经完全布局
                DispatchQueue.main.async { [weak self] in
                    guard let self = self,
                          self.customTextField.superview != nil,
                          self.customTextField.window != nil else {
                        return
                    }
                    self.customTextField.becomeFirstResponder()
                }
            }
        }
    }
    
    private func styleButton(_ button: UIButton, selected: Bool) {
        if selected {
            button.backgroundColor = UIColor.hex(0x1CB3C1)
            button.setTitleColor(.black, for: .normal)
            button.layer.borderColor = UIColor.hex(0x1CB3C1).cgColor
        } else {
            button.backgroundColor = .clear
            button.setTitleColor(.white, for: .normal)
            button.layer.borderColor = UIColor(white: 1.0, alpha: 0.2).cgColor
        }
    }
    
    private func createOptionButton(title: String, tag: Int) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont.bold(16)
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 1.0
        button.layer.borderColor = UIColor(white: 1.0, alpha: 0.2).cgColor
        button.tag = tag
        button.addTarget(self, action: #selector(optionButtonTapped(_:)), for: .touchUpInside)
        return button
    }
}

// MARK: - UITextFieldDelegate

extension HostEnvironmentSwitchViewController: UITextFieldDelegate {
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        selectedEnvironment = .custom
        updateSelectionState()
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

