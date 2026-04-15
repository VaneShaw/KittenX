//
//  LanguageSettingsViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// 语言设置视图控制器
/// 用于显示和切换应用语言
class LanguageSettingsViewController: BaseViewController {
    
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
    
    // MARK: - Properties
    
    /// 支持的语言列表
    private var languages: [[String: Any]] = []
    
    /// 当前语言类型
    private var currentLanguage: LanguageType = .chinese
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        loadData()
        addObservers()
    }
    
    @MainActor
    deinit {
        removeObservers()
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        // background="#0A1C1B"
        view.backgroundColor = UIColor(red: 0.04, green: 0.11, blue: 0.11, alpha: 1.0) // #0A1C1B
        title = LocalString("语言设置")
        
        // 使用和设置页面一样的TableView样式
        view.addSubview(tableView)
        
        // RecyclerView layout_weight=1，占据剩余空间
        tableView.snp.makeConstraints { make in
            make.top.equalTo(customBackButton.snp.bottom).offset(18)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
        }
    }
    
    // MARK: - Load Data
    
    private func loadData() {
        let manager = LanguageManager.shared
        languages = manager.supportedLanguages()
        currentLanguage = manager.currentLanguage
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
    
    // MARK: - Notification Handling
    
    @objc private func languageDidChange(_ notification: Notification) {
        // 语言切换后更新界面
        DispatchQueue.main.async { [weak self] in
            self?.loadData()
            self?.tableView.reloadData()
            self?.title = LocalString("语言设置")
        }
    }
    
    // MARK: - Helper Methods
    
    /// 显示语言切换成功提示
    private func showLanguageChangeAlert(_ languageName: String) {
        let message = "\(LocalString("语言已切换到")) \(languageName)"
        
        let alert = UIAlertController(
            title: LocalString("提示"),
            message: message,
            preferredStyle: .alert
        )
        
        let okAction = UIAlertAction(title: LocalString("确定"), style: .default, handler: nil)
        alert.addAction(okAction)
        
        present(alert, animated: true, completion: nil)
    }
}

// MARK: - UITableViewDataSource

extension LanguageSettingsViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return languages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellIdentifier = "LanguageCell"
        var cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier)
        
        if cell == nil {
            cell = UITableViewCell(style: .default, reuseIdentifier: cellIdentifier)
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
            // 对齐设置页面：cardView左右边距16（RecyclerView paddingHorizontal=dp_16）
            cardView.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(16)
                make.right.equalToSuperview().offset(-16)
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
                make.right.lessThanOrEqualToSuperview().offset(-50) // 为checkmark留出空间
            }
            
            // 选中状态图标（checkmark）
            let checkmarkImageView = UIImageView()
            // 使用系统checkmark图标，如果没有则使用箭头图标
            if #available(iOS 13.0, *) {
                if let checkmarkImage = UIImage(systemName: "checkmark") {
                    checkmarkImageView.image = checkmarkImage.withTintColor(.white, renderingMode: .alwaysTemplate)
                } else {
                    checkmarkImageView.image = UIImage(named: "icon_mine_enter_default")
                }
            } else {
                checkmarkImageView.image = UIImage(named: "icon_mine_enter_default")
            }
            checkmarkImageView.contentMode = .scaleAspectFit
            checkmarkImageView.tag = 1002 // 用于后续查找
            checkmarkImageView.isHidden = true // 默认隐藏，选中时显示
            cardView.addSubview(checkmarkImageView)
            checkmarkImageView.snp.makeConstraints { make in
                make.right.equalToSuperview().offset(-16) // paddingHorizontal=dp_16
                make.centerY.equalToSuperview()
                make.width.height.equalTo(24) // 图标大小
            }
        }
        
        // 获取自定义视图（通过tag查找）
        guard let cardView = cell?.contentView.viewWithTag(1000),
              let titleLabel = cardView.viewWithTag(1001) as? UILabel,
              let checkmarkImageView = cardView.viewWithTag(1002) as? UIImageView else {
            return cell ?? UITableViewCell()
        }
        
        let language = languages[indexPath.row]
        guard let languageTypeRaw = language["type"] as? Int,
              let languageType = LanguageType(rawValue: languageTypeRaw) else {
            return cell ?? UITableViewCell()
        }
        
        // 设置语言名称
        if let displayName = language["displayName"] as? String {
            titleLabel.text = displayName
        }
        
        // 设置选中状态
        if languageType == currentLanguage {
            checkmarkImageView.isHidden = false // 显示checkmark
            // 选中状态可以使用不同颜色，但这里保持白色
            titleLabel.textColor = .white
        } else {
            checkmarkImageView.isHidden = true // 隐藏checkmark
            titleLabel.textColor = .white
        }
        
        return cell ?? UITableViewCell()
    }
}

// MARK: - UITableViewDelegate

extension LanguageSettingsViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let language = languages[indexPath.row]
        guard let languageTypeRaw = language["type"] as? Int,
              let languageType = LanguageType(rawValue: languageTypeRaw) else {
            return
        }
        
        if languageType != currentLanguage {
            // 切换语言
            let manager = LanguageManager.shared
            manager.setLanguage(languageType)
            
            // 显示切换成功提示
            if let displayName = language["displayName"] as? String {
                showLanguageChangeAlert(displayName)
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        // CardView高度52dp + marginBottom=dp_16 = 68dp
        return 53.0
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 53.0 // CardView高度52dp + marginBottom=dp_16 = 68dp
    }
    
    // 每个CardView有marginBottom=dp_16，通过section间距实现
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0.01 // 最小高度（没有section header）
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
}

