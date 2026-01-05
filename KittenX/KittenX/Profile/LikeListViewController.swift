//
//  LikeListViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage
import ESPullToRefresh
import JXPagingView

/// 滚动代理协议（用于嵌套滚动）
protocol LikeListViewControllerScrollDelegate: AnyObject {
    func likeListViewController(_ controller: LikeListViewController, didScrollToOffset offset: CGFloat)
}

/// 喜欢列表视图控制器
class LikeListViewController: UIViewController {
    
    // MARK: - UI Components
    
    /// 集合视图（用于嵌套滚动）
    private(set) lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 12, left: 20, bottom: 12, right: 20)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        // 设置 alwaysBounceVertical 为 YES，确保即使内容不够时也能触发下拉刷新
        collectionView.alwaysBounceVertical = true
        // 设置 contentInsetAdjustmentBehavior，确保在嵌套滚动中刷新能正常工作
        if #available(iOS 11.0, *) {
            collectionView.contentInsetAdjustmentBehavior = .never
        }
        collectionView.register(MaterialCollectionViewCell.self, forCellWithReuseIdentifier: kLikeCellId)
        return collectionView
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
    
    /// 滚动代理（用于嵌套滚动）
    weak var scrollDelegate: LikeListViewControllerScrollDelegate?
    
    /// 数据列表
    private var dataList: [MaterialItemModel] = []
    
    /// 分页起始位置
    private var index: Int = 0
    
    /// 每页条数
    private let count: Int = 10
    
    /// 是否正在加载
    private var isLoading: Bool = false
    
    /// 是否还有更多数据
    private var hasMoreData: Bool = true
    
    /// 防重复点击
    private var lastItemClickTime: TimeInterval = 0
    
    /// 最后点击的位置
    private var lastClickIndex: Int = -1
    
    /// 滚动回调（用于嵌套滚动）
    private var listViewDidScrollCallback: ((UIScrollView) -> Void)?
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor(red: 0.04, green: 0.11, blue: 0.11, alpha: 1.0) // #0A1C1B
        
        setupUI()
        setupRefresh()
        addObservers()
    }
    
    @MainActor
    deinit {
        removeObservers()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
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
        collectionView.es_addPullToRefresh { [weak self] in
            self?.loadData(isRefresh: true)
        }
        collectionView.es_addInfiniteScrolling { [weak self] in
            self?.loadData(isRefresh: false)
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
            guard let self = self else { return }
            self.collectionView.es_updateLocalization()
        }
    }
    
    // MARK: - Public Methods
    
    /// 刷新数据
    func refreshData() {
        collectionView.es_startPullToRefresh()
    }
    
    /// 处理cell点击事件（用于delegate转发）
    /// - Parameter indexPath: 索引路径
    func handleCellSelectionAtIndexPath(_ indexPath: IndexPath) {
        // 防重复点击（600ms防重复点击）
        let now = Date().timeIntervalSince1970 * 1000
        if now - lastItemClickTime < 600 {
            return
        }
        lastItemClickTime = now
        lastClickIndex = indexPath.item
        
        guard indexPath.item >= 0 && indexPath.item < dataList.count else {
            return
        }
        
        let model = dataList[indexPath.item]
        
        // 预加载图片（点击后预加载详情页需要的大图）
        if !model.materialUrl.isEmpty, let url = URL(string: model.materialUrl) {
            SDWebImagePrefetcher.shared.prefetchURLs([url])
        }
        
        // 跳转到素材详情页（MaterialDetailActivity）
        let detailVC = MaterialDetailViewController(materialId: model.materialId)
        detailVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(detailVC, animated: true)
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
        
        NetworkManager.shared.GET(MaterialAPI.favoriteList, parameters: parameters, success: { [weak self] responseObject in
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
            
            let models = MaterialItemModel.modelsFromResponse(data)
            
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
        collectionView.es_stopPullToRefresh()
        if !hasMoreData {
            collectionView.es_noticeNoMoreData()
        } else {
            collectionView.es_resetNoMoreData()
        }
    }
    
    /// 更新UI
    private func updateUI() {
        collectionView.reloadData()
        
        if dataList.count == 0 {
            collectionView.isHidden = true
            emptyView.isHidden = false
            collectionView.es_noticeNoMoreData()
        } else {
            collectionView.isHidden = false
            emptyView.isHidden = true
            if hasMoreData {
                collectionView.es_resetNoMoreData()
            } else {
                collectionView.es_noticeNoMoreData()
            }
        }
    }
}

// MARK: - UICollectionViewDataSource

extension LikeListViewController: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kLikeCellId, for: indexPath) as! MaterialCollectionViewCell
        guard indexPath.item < dataList.count else {
            KittenXError("LikeListViewController: indexPath.item(\(indexPath.item))超出数组范围(\(dataList.count))")
            return cell
        }
        let model = dataList[indexPath.item]
        cell.configure(with: model)
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension LikeListViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (Screen.width - 20 * 2 - 12) / 2.0
        return CGSize(width: width, height: width * 1.2)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        handleCellSelectionAtIndexPath(indexPath)
    }
}

// MARK: - UIScrollViewDelegate

extension LikeListViewController: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // 通知嵌套滚动事件
        listViewDidScrollCallback?(scrollView)
        
        // 通知代理
        scrollDelegate?.likeListViewController(self, didScrollToOffset: scrollView.contentOffset.y)
    }
}

// MARK: - JXPagingViewListViewDelegate

extension LikeListViewController: JXPagingViewListViewDelegate {
    
    func listView() -> UIView {
        return view
    }
    
    func listScrollView() -> UIScrollView {
        return collectionView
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

private let kLikeCellId = "LikeListCell"

