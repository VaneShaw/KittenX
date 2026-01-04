//
//  MaterialListViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage
import ESPullToRefresh

/// 素材列表视图控制器
class MaterialListViewController: UIViewController {
    
    /// 素材类型ID
    private let typeId: Int
    
    /// CollectionView
    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        // 间距16pt
        layout.minimumLineSpacing = 16.0
        layout.minimumInteritemSpacing = 16.0
        layout.sectionInset = UIEdgeInsets(top: 16.0, left: 16.0, bottom: 16.0, right: 16.0)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.dataSource = self
        collectionView.delegate = self
        // 注册MaterialCollectionViewCell（与OC版本一致）
        collectionView.register(MaterialCollectionViewCell.self, forCellWithReuseIdentifier: "kMaterialCellId")
        return collectionView
    }()
    
    /// 空状态视图
    lazy var emptyView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.isHidden = true
        
        let iconImageView = UIImageView()
        iconImageView.image = UIImage(named: "icon_mine_default_image")
        iconImageView.contentMode = .scaleAspectFit
        view.addSubview(iconImageView)
        iconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(80)
        }
        
        return view
    }()
    
    /// 素材列表
    private var items: [MaterialItemModel] = []
    
    /// 当前页码
    private var index: Int = 0
    
    /// 每页数量
    private let count: Int = 20
    
    /// 是否正在加载
    private var isLoading: Bool = false
    
    /// 是否已添加上拉加载（在第一次数据加载完成后添加）
    private var hasAddedInfiniteScrolling: Bool = false
    
    /// 最后点击时间（防重复点击）
    private var lastItemClickTime: TimeInterval = 0
    
    /// 最后点击的位置
    private var lastClickIndex: Int = -1
    
    // MARK: - Initialization
    
    /// 指定类型初始化
    /// - Parameter materialType: 素材类型ID
    init(materialType: Int) {
        self.typeId = materialType
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupCollectionView()
        setupEmptyView()
        setupRefresh()
        setupNotifications()
        collectionView.es_startPullToRefresh()
    }
    
    // MARK: - Setup
    
    private func setupCollectionView() {
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func setupEmptyView() {
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func setupRefresh() {
        // 只添加下拉刷新，上拉加载在第一次数据加载完成后添加
        collectionView.es_addPullToRefresh { [weak self] in
            guard let self = self else { return }
            // 在刷新回调中直接执行刷新操作
            self.performRefresh()
        }
    }
    
    /// 添加上拉加载（在第一次数据加载完成后调用）
    private func setupInfiniteScrolling() {
        guard !hasAddedInfiniteScrolling else { return }
        hasAddedInfiniteScrolling = true
        
        collectionView.es_addInfiniteScrolling { [weak self] in
            guard let self = self else { return }
            // 在加载回调中直接执行加载操作
            self.performLoadMore()
        }
    }
    
    /// 执行刷新操作（在刷新回调中调用）
    private func performRefresh() {
        guard !isLoading else {
            // 如果正在加载，直接停止刷新
            DispatchQueue.main.async { [weak self] in
                self?.collectionView.es_stopPullToRefresh()
            }
            return
        }
        
        isLoading = true
        index = 0
        
        let parameters: [String: Any] = [
            "materialType": typeId,
            "index": index,
            "count": count
        ]
        
        NetworkManager.shared.GET(MaterialAPI.list, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [[String: Any]] else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.emptyView.isHidden = self.items.count > 0
                    // 延迟一点再停止刷新，确保 UI 状态正确
                    DispatchQueue.main.async {
                        self.collectionView.es_stopPullToRefresh()
                    }
                }
                return
            }
            
            let newItems = MaterialItemModel.modelsFromResponse(data)
            
            DispatchQueue.main.async {
                self.isLoading = false
                self.items = newItems
                self.index = newItems.count
                
                // 根据数据是否为空显示/隐藏空状态
                if self.items.count > 0 {
                    self.emptyView.isHidden = true
                    self.collectionView.isHidden = false
                    
                    // 第一次数据加载完成后，添加上拉加载
                    if !self.hasAddedInfiniteScrolling {
                        self.setupInfiniteScrolling()
                    }
                    
                    // 处理上拉加载的"没有更多数据"状态
                    if newItems.count < self.count {
                        self.collectionView.es_noticeNoMoreData()
                    } else {
                        self.collectionView.es_resetNoMoreData()
                    }
                } else {
                    self.emptyView.isHidden = false
                    self.collectionView.isHidden = true
                }
                
                // 更新UI
                UIView.performWithoutAnimation {
                    self.collectionView.reloadData()
                }
                
                // 停止刷新动画（确保在下一个 runloop 中执行，让 UI 更新完成）
                DispatchQueue.main.async {
                    self.collectionView.es_stopPullToRefresh()
                }
            }
        }, failure: { [weak self] error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.isLoading = false
                self.emptyView.isHidden = self.items.count > 0
                // 延迟一点再停止刷新，确保 UI 状态正确
                DispatchQueue.main.async {
                    self.collectionView.es_stopPullToRefresh()
                }
            }
        })
    }
    
    /// 执行加载更多操作（在加载回调中调用）
    private func performLoadMore() {
        guard !isLoading else {
            // 如果正在加载，直接停止加载
            DispatchQueue.main.async { [weak self] in
                self?.collectionView.es_stopLoadingMore()
            }
            return
        }
        
        isLoading = true
        
        let parameters: [String: Any] = [
            "materialType": typeId,
            "index": index,
            "count": count
        ]
        
        NetworkManager.shared.GET(MaterialAPI.list, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [[String: Any]] else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.collectionView.es_stopLoadingMore()
                    self.collectionView.es_noticeNoMoreData()
                }
                return
            }
            
            let newItems = MaterialItemModel.modelsFromResponse(data)
            
            DispatchQueue.main.async {
                self.isLoading = false
                self.items.append(contentsOf: newItems)
                self.index += newItems.count
                
                // 处理上拉加载的"没有更多数据"状态
                if newItems.count < self.count {
                    self.collectionView.es_noticeNoMoreData()
                } else {
                    self.collectionView.es_resetNoMoreData()
                }
                
                // 更新UI
                UIView.performWithoutAnimation {
                    self.collectionView.reloadData()
                }
                
                // 停止加载动画
                self.collectionView.es_stopLoadingMore()
            }
        }, failure: { [weak self] error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.isLoading = false
                self.collectionView.es_stopLoadingMore()
            }
        })
    }
    
    private func setupNotifications() {
        // 监听详情页返回后的收藏状态更新通知（与OC版本一致）
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleMaterialDetailFavoriteChanged(_:)),
            name: NSNotification.Name("MaterialDetailFavoriteChangedNotification"),
            object: nil
        )
        // 监听素材被举报/屏蔽的通知（与OC版本一致）
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleMaterialReported(_:)),
            name: NSNotification.Name("MaterialReportedNotification"),
            object: nil
        )
        // 监听语言切换通知（与OC版本一致）
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(languageDidChange(_:)),
            name: .languageDidChange,
            object: nil
        )
    }
    
    @MainActor
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func handleMaterialDetailFavoriteChanged(_ notification: Notification) {
        // 精确更新对应item的收藏状态，避免整体刷新（与OC版本一致）
        guard let userInfo = notification.userInfo,
              let materialId = userInfo["materialId"] as? Int,
              let isFavorite = userInfo["isFavorite"] as? Bool else {
            return
        }
        
        let likeCount = userInfo["likeCount"] as? Int
        
        // 查找对应的item并更新
        for index in items.indices {
            if items[index].materialId == materialId {
                items[index].isFavorite = isFavorite
                if let likeCount = likeCount, likeCount >= 0 {
                    items[index].favoriteQty = likeCount
                }
                // 只更新对应的cell，不整体刷新
                let indexPath = IndexPath(item: index, section: 0)
                collectionView.reloadItems(at: [indexPath])
                break
            }
        }
    }
    
    @objc private func handleMaterialReported(_ notification: Notification) {
        // 从列表中移除被举报/屏蔽的item（与OC版本一致）
        guard let userInfo = notification.userInfo,
              let materialId = userInfo["materialId"] as? Int else {
            return
        }
        
        // 查找对应的item并移除
        for (index, item) in items.enumerated() {
            if item.materialId == materialId {
                items.remove(at: index)
                let indexPath = IndexPath(item: index, section: 0)
                collectionView.deleteItems(at: [indexPath])
                
                // 如果删除后列表为空，显示空状态
                if items.count == 0 {
                    emptyView.isHidden = false
                    collectionView.isHidden = true
                }
                break
            }
        }
    }
    
    @objc private func languageDidChange(_ notification: Notification) {
        // 语言切换后更新刷新控件文案（与OC版本一致）
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.collectionView.es_updateLocalization()
        }
    }
    
    // MARK: - Public Methods
    
    /// 刷新数据
    func refreshData() {
        // 如果已经在刷新，直接返回
        guard !isLoading else { return }
        // 触发下拉刷新
        collectionView.es_startPullToRefresh()
    }
    
    // MARK: - Private Methods
    
    /// 加载数据
    /// - Parameter refresh: 是否刷新
    private func loadData(refresh: Bool) {
        guard !isLoading else { return }
        
        isLoading = true
        
        if refresh {
            index = 0
        }
        
        // 与OC版本保持一致，使用materialType作为参数名
        let parameters: [String: Any] = [
            "materialType": typeId,
            "index": index,
            "count": count
        ]
        
        NetworkManager.shared.GET(MaterialAPI.list, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [[String: Any]] else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.handleLoadFailure(refresh: refresh)
                }
                return
            }
            
            let newItems = MaterialItemModel.modelsFromResponse(data)
            
            // 在主线程更新 UI
            DispatchQueue.main.async {
                self.isLoading = false
                
                if refresh {
                    self.items = newItems
                } else {
                    self.items.append(contentsOf: newItems)
                }
                
                // 与OC版本保持一致，index += models.count（不是+1）
                self.index += newItems.count
                
                // 与OC版本保持一致，处理上拉加载的"没有更多数据"状态
                if newItems.count < self.count {
                    self.collectionView.es_noticeNoMoreData()
                } else {
                    self.collectionView.es_resetNoMoreData()
                }
                
                // 根据数据是否为空显示/隐藏空状态（与OC版本一致）
                if self.items.count > 0 {
                    self.emptyView.isHidden = true
                    self.collectionView.isHidden = false
                } else {
                    self.emptyView.isHidden = false
                    self.collectionView.isHidden = true
                }
                
                // 与OC版本保持一致，禁用动画减少闪烁
                UIView.performWithoutAnimation {
                    self.collectionView.reloadData()
                }
                
                // 停止刷新动画（在下一个 runloop 中执行，确保 UI 更新完成）
                DispatchQueue.main.async {
                    if refresh {
                        self.collectionView.es_stopPullToRefresh()
                    } else {
                        self.collectionView.es_stopLoadingMore()
                    }
                }
            }
            
        }, failure: { [weak self] error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.isLoading = false
                self.handleLoadFailure(refresh: refresh)
            }
        })
    }
    
    /// 处理加载失败
    private func handleLoadFailure(refresh: Bool) {
        emptyView.isHidden = items.count > 0
        // 停止刷新动画
        if refresh {
            collectionView.es_stopPullToRefresh()
        } else {
            collectionView.es_stopLoadingMore()
        }
    }
}

// MARK: - UICollectionViewDataSource

extension MaterialListViewController: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return items.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "kMaterialCellId", for: indexPath) as! MaterialCollectionViewCell
        cell.delegate = self
        
        // 按顺序加载图片，避免动效混乱（与OC版本一致）
        // 直接配置，SDWebImage会自动处理加载顺序和缓存
        guard indexPath.item < items.count else {
            KittenXError("MaterialListViewController: indexPath.item(\(indexPath.item))超出数组范围(\(items.count))")
            return cell
        }
        let model = items[indexPath.item]
        cell.configure(with: model)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension MaterialListViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // 防重复点击（600ms防重复点击，与OC版本一致）
        let now = Date().timeIntervalSince1970 * 1000 // 转换为毫秒
        if now - lastItemClickTime < 600 {
            return
        }
        lastItemClickTime = now
        lastClickIndex = indexPath.item
        
        guard indexPath.item < items.count else {
            KittenXError("MaterialListViewController: didSelectItemAt indexPath.item(\(indexPath.item))超出数组范围(\(items.count))")
            return
        }
        let model = items[indexPath.item]
        
        // 预加载图片（点击后预加载详情页需要的大图，与OC版本一致）
        let materialUrl = model.materialUrl
        if !materialUrl.isEmpty {
            if let url = URL(string: materialUrl) {
                SDWebImagePrefetcher.shared.prefetchURLs([url])
            }
        }
        
        // 跳转到素材详情页
        let detailVC = MaterialDetailViewController(materialId: model.materialId)
        detailVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension MaterialListViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 与OC版本保持一致，计算item大小
        let width = collectionView.bounds.width
        let layout = collectionViewLayout as! UICollectionViewFlowLayout
        let inset = layout.sectionInset
        let spacing = layout.minimumInteritemSpacing
        // 可用宽度 = 总宽度 - 左边缘 - 右边缘 - 中间间距
        let available = width - inset.left - inset.right - spacing
        let itemW = floor(available / 2.0)
        // 固定高度220pt（对应OC版本的220.0）
        let itemH: CGFloat = 220.0
        return CGSize(width: itemW, height: itemH)
    }
}

// MARK: - MaterialCollectionViewCellDelegate

extension MaterialListViewController: MaterialCollectionViewCellDelegate {
    
    func materialCollectionViewCell(_ cell: MaterialCollectionViewCell, didTapLikeWithModel model: MaterialItemModel) {
        // 切换点赞状态（点击点赞区域切换状态，与OC版本一致）
        let newFavoriteState = !model.isFavorite
        
        // 调用点赞接口（与OC版本一致）
        let parameters: [String: Any] = [
            "materialId": model.materialId,
            "add": newFavoriteState
        ]
        
        NetworkManager.shared.POST(MaterialAPI.favoriteAdd, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0 else {
                return
            }
            
            // 点赞成功，更新本地数据（更新model状态和数量，与OC版本一致）
            // 刷新对应位置的cell
            if let index = self.items.firstIndex(where: { $0.materialId == model.materialId }) {
                // 更新items数组中对应元素的状态和数量
                self.items[index].isFavorite = newFavoriteState
                
                // 更新点赞数量
                let currentCount = self.items[index].favoriteQty ?? 0
                if newFavoriteState {
                    self.items[index].favoriteQty = currentCount + 1
                } else {
                    self.items[index].favoriteQty = max(0, currentCount - 1)
                }
                
                let indexPath = IndexPath(item: index, section: 0)
                self.collectionView.reloadItems(at: [indexPath])
            }
        }, failure: { error in
            // 错误提示由 NetworkManager 自动显示（与OC版本一致）
        })
    }
}

