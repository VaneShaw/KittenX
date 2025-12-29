//
//  MaterialListViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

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
        // TODO: 注册MaterialCollectionViewCell
        // collectionView.register(MaterialCollectionViewCell.self, forCellWithReuseIdentifier: kMaterialCellId)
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
        // TODO: 实现下拉刷新后取消注释
        // collectionView.es.startPullToRefresh()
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
        // TODO: 使用ESPullToRefresh实现下拉刷新和上拉加载
        // collectionView.es.addPullToRefresh { [weak self] in
        //     self?.loadData(refresh: true)
        // }
        // collectionView.es.addInfiniteScrolling { [weak self] in
        //     self?.loadData(refresh: false)
        // }
    }
    
    private func setupNotifications() {
        // TODO: 监听详情页返回后的收藏状态更新通知
    }
    
    // MARK: - Public Methods
    
    /// 刷新数据
    func refreshData() {
        loadData(refresh: true)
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
        
        let parameters: [String: Any] = [
            "typeId": typeId,
            "index": index,
            "count": count
        ]
        
        NetworkManager.shared.GET(MaterialAPI.list, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            self.isLoading = false
            
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [[String: Any]] else {
                self.handleLoadFailure(refresh: refresh)
                return
            }
            
            let newItems = MaterialItemModel.modelsFromResponse(data)
            
            if refresh {
                self.items = newItems
            } else {
                self.items.append(contentsOf: newItems)
            }
            
            self.index += 1
            self.emptyView.isHidden = self.items.count > 0
            self.collectionView.reloadData()
            
            // TODO: 停止刷新动画
            // if refresh {
            //     self.collectionView.es.stopPullToRefresh()
            // } else {
            //     self.collectionView.es.stopLoadingMore()
            // }
            
        }, failure: { [weak self] error in
            guard let self = self else { return }
            self.isLoading = false
            self.handleLoadFailure(refresh: refresh)
        })
    }
    
    /// 处理加载失败
    private func handleLoadFailure(refresh: Bool) {
        emptyView.isHidden = items.count > 0
        // TODO: 停止刷新动画
        // if refresh {
        //     collectionView.es.stopPullToRefresh()
        // } else {
        //     collectionView.es.stopLoadingMore()
        // }
    }
}

// MARK: - UICollectionViewDataSource

extension MaterialListViewController: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return items.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // TODO: 返回MaterialCollectionViewCell
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PlaceholderCell", for: indexPath)
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension MaterialListViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // 防重复点击
        let currentTime = Date().timeIntervalSince1970
        if currentTime - lastItemClickTime < 0.5 && lastClickIndex == indexPath.item {
            return
        }
        lastItemClickTime = currentTime
        lastClickIndex = indexPath.item
        
        // TODO: 跳转到素材详情页
        // let item = items[indexPath.item]
        // let detailVC = MaterialDetailViewController(materialId: item.materialId)
        // navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension MaterialListViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // TODO: 返回正确的cell大小
        let width = (collectionView.bounds.width - 16 * 3) / 2
        return CGSize(width: width, height: width)
    }
}

