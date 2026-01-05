//
//  GenerateListViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage
import QuartzCore
import ESPullToRefresh
import JXPagingView

/// 通知名称：生成详情页删除成功
extension Notification.Name {
    static let generateDetailDeleted = Notification.Name("GenerateDetailDeletedNotification")
}

/// 通知 UserInfo Key
struct GenerateDetailDeletedKeys {
    static let createId = "createId"
}

/// 生成列表视图控制器
class GenerateListViewController: UIViewController {
    
    // MARK: - UI Components
    
    /// 表格视图（用于嵌套滚动）
    private(set) lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.estimatedRowHeight = 300 // 根据安卓布局估算：16+15+15+220+12+24+16 = 约300
        tableView.rowHeight = UITableView.automaticDimension
        // 设置 alwaysBounceVertical 为 YES，确保即使内容不够时也能触发下拉刷新
        tableView.alwaysBounceVertical = true
        // 设置 contentInsetAdjustmentBehavior，确保在嵌套滚动中刷新能正常工作
        if #available(iOS 11.0, *) {
            tableView.contentInsetAdjustmentBehavior = .never
        }
        // 注意：不设置contentInset，避免影响下拉刷新的正常工作（与点赞页面保持一致）
        tableView.register(GenerateListCell.self, forCellReuseIdentifier: kGenerateCellId)
        return tableView
    }()
    
    /// 空状态视图
    private lazy var emptyView: UIView = {
        let view = UIView()
        view.isHidden = true
        view.backgroundColor = .clear
        
        // 空状态图标（icon_mine_default_image，80dp x 80dp）
        let emptyIcon = UIImageView()
        emptyIcon.image = UIImage(named: "icon_mine_default_image")
        emptyIcon.contentMode = .scaleAspectFit
        view.addSubview(emptyIcon)
        emptyIcon.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(80)
        }
        
        return view
    }()
    
    // MARK: - Properties
    
    /// 数据列表
    private var dataList: [CreateTaskModel] = []
    
    /// 分页起始位置
    private var index: Int = 0
    
    /// 每页条数
    private let count: Int = 10
    
    /// 是否正在加载
    private var isLoading: Bool = false
    
    /// 是否还有更多数据
    private var hasMoreData: Bool = true
    
    /// 防重复点击（600ms间隔）
    private var lastClickTime: TimeInterval = 0
    
    /// 最后点击的索引
    private var lastClickIndex: Int = -1
    
    /// 滚动回调（用于嵌套滚动）
    private var listViewDidScrollCallback: ((UIScrollView) -> Void)?
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor(red: 0.04, green: 0.11, blue: 0.11, alpha: 1.0) // #0A1C1B
        
        setupUI()
        setupRefresh()
        setupNotifications()
        // 不在 viewDidLoad 中直接加载数据，等列表出现时再加载（listDidAppear）
    }
    
    @MainActor
    deinit {
        removeNotifications()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 空状态视图
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(350)
        }
    }
    
    private func setupRefresh() {
        tableView.es_addPullToRefresh { [weak self] in
            self?.loadData(isRefresh: true)
        }
        tableView.es_addInfiniteScrolling { [weak self] in
            self?.loadData(isRefresh: false)
        }
    }
    
    private func setupNotifications() {
        // 监听生成详情页删除成功的通知
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleGenerateDetailDeleted(_:)),
            name: .generateDetailDeleted,
            object: nil
        )
        
        // 监听语言切换通知
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(languageDidChange(_:)),
            name: .languageDidChange,
            object: nil
        )
    }
    
    private func removeNotifications() {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Notification Handlers
    
    @objc private func handleGenerateDetailDeleted(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let createId = userInfo[GenerateDetailDeletedKeys.createId] as? String,
              !createId.isEmpty else {
            return
        }
        
        let removedPosition = removeByCreateId(createId)
        if removedPosition >= 0 && dataList.count == 0 {
            // 列表为空，显示空状态（已在removeByCreateId中调用updateUI）
        }
    }
    
    @objc private func languageDidChange(_ notification: Notification) {
        // 语言切换后更新刷新文案
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.tableView.es_updateLocalization()
        }
    }
    
    // MARK: - Public Methods
    
    /// 刷新数据
    func refreshData() {
        tableView.es_startPullToRefresh()
    }
    
    /// 根据createId删除item
    /// - Parameter createId: 创建ID
    /// - Returns: 删除的位置，如果未找到返回-1
    @discardableResult
    func removeByCreateId(_ createId: String) -> Int {
        guard !createId.isEmpty else {
            return -1
        }
        
        for (index, task) in dataList.enumerated() {
            if task.createId == createId {
                dataList.remove(at: index)
                tableView.deleteRows(at: [IndexPath(row: index, section: 0)], with: .fade)
                
                // 如果删除后列表为空，显示空状态
                if dataList.count == 0 {
                    updateUI()
                }
                
                return index
            }
        }
        
        return -1
    }
    
    // MARK: - Private Methods
    
    /// 加载数据
    /// - Parameter isRefresh: 是否刷新
    private func loadData(isRefresh: Bool) {
        guard !isLoading else { return }
        
        isLoading = true
        if isRefresh {
            index = 0 // 刷新时重置index为0
            hasMoreData = true
        }
        
        // 使用index和count作为分页参数
        let parameters: [String: Any] = [
            "index": index,
            "count": count
        ]
        
        NetworkManager.shared.GET(MaterialAPI.createList, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [[String: Any]] else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    if isRefresh {
                        self.dataList.removeAll()
                    }
                    self.hasMoreData = false
                    self.endRefreshing()
                    self.updateUI()
                }
                return
            }
            
            let models = CreateTaskModel.modelsFromResponse(data)
            
            DispatchQueue.main.async {
                self.isLoading = false
                
                if isRefresh {
                    self.dataList.removeAll()
                }
                
                if models.count > 0 {
                    self.dataList.append(contentsOf: models)
                    // 更新index：已加载的数据数量
                    self.index += models.count
                    // 判断是否还有更多数据：如果返回的数据少于请求的数量，说明没有更多数据了
                    self.hasMoreData = models.count >= self.count
                } else {
                    // 返回空数组，说明没有更多数据了
                    self.hasMoreData = false
                }
                
                self.endRefreshing()
                self.updateUI()
            }
        }, failure: { [weak self] error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.isLoading = false
                self.hasMoreData = false
                self.endRefreshing()
                self.updateUI()
            }
        })
    }
    
    /// 结束刷新
    private func endRefreshing() {
        tableView.es_stopPullToRefresh()
        if !hasMoreData {
            tableView.es_noticeNoMoreData()
        } else {
            tableView.es_resetNoMoreData()
        }
    }
    
    /// 更新UI
    private func updateUI() {
        tableView.reloadData()
        
        if dataList.count == 0 {
            tableView.isHidden = true
            emptyView.isHidden = false
            tableView.es_noticeNoMoreData()
        } else {
            tableView.isHidden = false
            emptyView.isHidden = true
            if hasMoreData {
                tableView.es_resetNoMoreData()
            } else {
                tableView.es_noticeNoMoreData()
            }
        }
    }
    
    /// 跳转到详情页
    /// - Parameter createTask: 生成任务模型
    private func navigateToDetailWithCreateTask(_ createTask: CreateTaskModel) {
        // VideoDetailActivity.startForGenerate(context, createTask)
        // 需要传递：
        // 1. createTask (CreateTaskModel)
        // 2. pageType (PAGE_TYPE_GENERATE = 1)
        // 3. materialId (createTask.materialId)
        
        // 使用MaterialDetailViewController，传递pageType参数和createTask
        if createTask.materialId > 0 {
            let vc = MaterialDetailViewController(materialId: createTask.materialId, pageType: 1, createTask: createTask)
            vc.hidesBottomBarWhenPushed = true
            
            navigationController?.pushViewController(vc, animated: true)
            KittenXLog("跳转到详情页，createId: \(createTask.createId), materialId: \(createTask.materialId)")
        } else {
            KittenXError("无法跳转，materialId无效: \(createTask.materialId)")
        }
    }
}

// MARK: - UITableViewDataSource

extension GenerateListViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: kGenerateCellId, for: indexPath) as! GenerateListCell
        guard indexPath.row < dataList.count else {
            KittenXError("GenerateListViewController: indexPath.row(\(indexPath.row))超出数组范围(\(dataList.count))")
            return cell
        }
        let model = dataList[indexPath.row]
        cell.configure(with: model)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension GenerateListViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard indexPath.row < dataList.count else {
            KittenXError("GenerateListViewController: didSelectRowAt indexPath.row(\(indexPath.row))超出数组范围(\(dataList.count))")
            return
        }
        let model = dataList[indexPath.row]
        
        // 防重复点击（600ms间隔，SystemClock.elapsedRealtime()）
        let now = CACurrentMediaTime() * 1000 // 转换为毫秒
        if now - lastClickTime < 600 {
            return
        }
        lastClickTime = now
        lastClickIndex = indexPath.row
        
        // 检查状态，status为1（排队中）或2（生成中）时不可点击，4、5（生成失败）也不可点击
        if model.status == 1 || model.status == 2 || model.status == 4 || model.status == 5 {
            // 不执行任何操作，也不显示提示
            return
        }
        
        // 预加载生成详情需要的大图（videoUrl 优先，其次 imageUrl）
        var preloadUrl: String?
        if !model.videoUrl.isEmpty {
            preloadUrl = model.videoUrl
        } else if !model.imageUrl.isEmpty {
            preloadUrl = model.imageUrl
        }
        
        if let urlString = preloadUrl, !urlString.isEmpty, let url = URL(string: urlString) {
            SDWebImagePrefetcher.shared.prefetchURLs([url])
        }
        
        // 跳转到详情页
        navigateToDetailWithCreateTask(model)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // 通知嵌套滚动事件
        listViewDidScrollCallback?(scrollView)
    }
}

// MARK: - JXPagingViewListViewDelegate

extension GenerateListViewController: JXPagingViewListViewDelegate {
    
    func listView() -> UIView {
        return view
    }
    
    func listScrollView() -> UIScrollView {
        return tableView
    }
    
    func listViewDidScrollCallback(callback: @escaping (UIScrollView) -> Void) {
        listViewDidScrollCallback = callback
    }
    
    func listScrollViewWillResetContentOffset() {
        // 当主滚动视图滚动到顶部时，会调用此方法重置子列表的contentOffset
        // 在 JXPagingView 嵌套滚动中，当主滚动视图的 header 还没有消失时，
        // 子列表的 contentOffset 会被重置，此时下拉刷新才能正常工作
        // 注意：OC版本此方法是空的，让JXPagingView自己处理，不需要手动重置
    }
    
    func listDidAppear() {
        // 列表已经出现时，如果数据为空，自动加载数据
        if dataList.count == 0 && !isLoading {
            loadData(isRefresh: true)
        }
    }
}

// MARK: - Constants

private let kGenerateCellId = "GenerateListCell"

