//
//  RechargeDetailsViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD
import DZNEmptyDataSet

/// 充值详情页面（显示充值历史记录）
class RechargeDetailsViewController: BaseViewController {
    
    // MARK: - UI Components
    
    /// 标题Label
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("Details")
        label.font = UIFont.bold(20)
        label.textColor = .white
        return label
    }()
    
    /// 表格视图
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.emptyDataSetSource = self
        tableView.emptyDataSetDelegate = self
        tableView.backgroundColor = .clear
        tableView.estimatedRowHeight = 90
        tableView.rowHeight = UITableView.automaticDimension
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "RechargeRecordCell")
        return tableView
    }()
    
    // MARK: - Properties
    
    /// 记录列表
    private var records: [RechargeRecordModel] = []
    
    /// 分页起始位置
    private var index: Int = 0
    
    /// 每页条数
    private let count: Int = 10
    
    /// 是否还有更多数据
    private var hasMoreData: Bool = true
    
    /// 是否正在加载
    private var isLoading: Bool = false
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 初始化数据
        records = []
        index = 0
        hasMoreData = true
        isLoading = false
        
        setupUI()
        setupRefresh()
        addObservers()
        
        // 初始加载数据
        loadRechargeHistory(isRefresh: true)
    }
    
    @MainActor
    deinit {
        removeObservers()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // 页面显示时刷新数据
        if records.count > 0 {
            refreshData()
        }
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // 设置标题
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(customBackButton.snp.right).offset(15)
            make.centerY.equalTo(customBackButton)
        }
        
        // 创建表格视图
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.top.equalTo(customBackButton.snp.bottom).offset(30)
            make.left.right.bottom.equalToSuperview()
        }
    }
    
    private func setupRefresh() {
        // 下拉刷新（使用国际化封装）
        tableView.es_addPullToRefresh { [weak self] in
            self?.loadRechargeHistory(isRefresh: true)
        }
        
        // 上拉加载更多（使用国际化封装）
        tableView.es_addInfiniteScrolling { [weak self] in
            self?.loadRechargeHistory(isRefresh: false)
        }
    }
    
    private func addObservers() {
        // 监听语言切换通知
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
    
    // MARK: - Notification Handlers
    
    @objc private func languageDidChange(_ notification: Notification) {
        // 语言切换后更新刷新文案
        DispatchQueue.main.async { [weak self] in
            self?.tableView.es_updateLocalization()
        }
    }
    
    // MARK: - Data Loading
    
    private func loadRechargeHistory(isRefresh: Bool) {
        guard !isLoading else { return }
        
        isLoading = true
        if isRefresh {
            index = 0
            hasMoreData = true
        }
        
        // 分页参数（index和count）
        let parameters: [String: Any] = [
            "index": index,
            "count": count
        ]
        
        // 只在首次加载时显示HUD，刷新时使用ESPullToRefresh
        if isRefresh && records.isEmpty {
            SVProgressHUD.show(withStatus: LocalString("加载中"))
        }
        
        // 使用钱包明细列表接口（user/getUserBudgetList），POST请求
        NetworkManager.shared.POST(PayAPI.budgetList, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            self.isLoading = false
            SVProgressHUD.dismiss()
            self.endRefreshing()
            
            guard let dict = responseObject as? [String: Any],
                  let dataArray = dict["data"] as? [[String: Any]] else {
                if isRefresh {
                    self.records.removeAll()
                }
                self.hasMoreData = false
                self.updateUI()
                return
            }
            
            let newRecords = RechargeRecordModel.modelsFromResponse(dataArray)
            
            if isRefresh {
                self.records.removeAll()
            }
            
            if newRecords.count > 0 {
                self.records.append(contentsOf: newRecords)
                
                // 通过返回数据数量判断是否有更多数据
                self.hasMoreData = newRecords.count >= self.count
                if self.hasMoreData {
                    // 每次增加count
                    self.index += self.count
                }
            } else {
                self.hasMoreData = false
            }
            
            self.updateUI()
        }, failure: { [weak self] error in
            guard let self = self else { return }
            self.isLoading = false
            self.endRefreshing()
            self.hasMoreData = false
            self.updateUI()
        })
    }
    
    private func endRefreshing() {
        tableView.es_stopPullToRefresh()
        if hasMoreData {
            tableView.es_stopLoadingMore()
        } else {
            tableView.es_noticeNoMoreData()
        }
    }
    
    private func updateUI() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.tableView.reloadData()
            
            // 控制footer显示
            if self.records.isEmpty {
                // footer隐藏由ESPullToRefresh自动处理
            } else {
                if !self.hasMoreData {
                    self.tableView.es_noticeNoMoreData()
                }
            }
        }
    }
    
    /// 刷新数据方法
    func refreshData() {
        tableView.es_startPullToRefresh()
    }
}

// MARK: - UITableViewDataSource

extension RechargeDetailsViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return records.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        var cell = tableView.dequeueReusableCell(withIdentifier: "RechargeRecordCell")
        if cell == nil {
            cell = UITableViewCell(style: .default, reuseIdentifier: "RechargeRecordCell")
        }
        
        // 清除旧内容
        cell?.contentView.subviews.forEach { $0.removeFromSuperview() }
        
        let record = records[indexPath.row]
        
        cell?.selectionStyle = .none
        cell?.backgroundColor = .clear
        cell?.contentView.backgroundColor = .clear
        
        // 创建cell内容视图（按安卓布局：圆角15dp，paddingHorizontal 16dp，paddingVertical 16dp，marginBottom 16dp）
        let containerView = UIView()
        containerView.layer.cornerRadius = 15
        containerView.backgroundColor = UIColor(white: 1.0, alpha: 0.03) // #0DFFFFFF
        cell?.contentView.addSubview(containerView)
        
        containerView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(16)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview().offset(-10)
        }
        
        // 第一行：标题（左）+ 金额（右）
        let firstRowView = UIView()
        containerView.addSubview(firstRowView)
        
        firstRowView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(16)
            make.top.equalToSuperview().offset(20)
        }
        
        // 标题（左对齐，15sp bold，白色）
        let title = record.budgetCode.isEmpty ? record.remarks : record.budgetCode
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.bold(15)
        titleLabel.textColor = .white
        firstRowView.addSubview(titleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        
        // 金额（右对齐，15sp bold，根据budgetType显示颜色）
        let coins = record.coins > 0 ? record.coins : record.budgetNum
        let coinsText: String
        let coinsColor: UIColor
        let coinsUnit = LocalString("Coins")
        
        if record.budgetType == 1 {
            // 支出
            coinsText = "-\(coins) \(coinsUnit)"
            coinsColor = UIColor.hex(0xB93218) // 红色
        } else {
            // 收入
            coinsText = "+\(coins) \(coinsUnit)"
            coinsColor = UIColor.hex(0x0AE971) // 绿色
        }
        
        let coinsLabel = UILabel()
        coinsLabel.text = coinsText
        coinsLabel.font = UIFont.bold(15)
        coinsLabel.textColor = coinsColor
        coinsLabel.textAlignment = .right
        firstRowView.addSubview(coinsLabel)
        
        coinsLabel.snp.makeConstraints { make in
            make.right.equalToSuperview()
            make.centerY.equalToSuperview()
            make.left.greaterThanOrEqualTo(titleLabel.snp.right).offset(10)
        }
        
        // 第二行：时间（左对齐，12sp，black9 #999999）
        let timeLabel = UILabel()
        timeLabel.text = record.createTime.isEmpty ? "" : record.createTime
        timeLabel.font = UIFont.regular(12)
        timeLabel.textColor = UIColor.hex(0x999999)
        containerView.addSubview(timeLabel)
        
        timeLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
            make.bottom.equalToSuperview().offset(-16)
        }
        
        return cell ?? UITableViewCell()
    }
}

// MARK: - UITableViewDelegate

extension RechargeDetailsViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 90
    }
}

// MARK: - DZNEmptyDataSetSource

extension RechargeDetailsViewController: DZNEmptyDataSetSource {
    
    func title(forEmptyDataSet scrollView: UIScrollView!) -> NSAttributedString! {
        let text = LocalString("暂无充值记录")
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.regular(16),
            .foregroundColor: UIColor.white
        ]
        return NSAttributedString(string: text, attributes: attributes)
    }
}

// MARK: - DZNEmptyDataSetDelegate

extension RechargeDetailsViewController: DZNEmptyDataSetDelegate {
    
    func emptyDataSetShouldDisplay(_ scrollView: UIScrollView!) -> Bool {
        return true
    }
}

