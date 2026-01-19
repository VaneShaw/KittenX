//
//  HomeViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// 刷新素材列表通知名称
let kRefreshMaterialListNotification = Notification.Name("RefreshMaterialListNotification")

/// 首页主控制器
class HomeViewController: UIViewController {
    
    /// 顶部Tab CollectionView
    lazy var tabCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 13
        layout.minimumLineSpacing = 13
        layout.sectionInset = UIEdgeInsets(top: 0, left: 13, bottom: 0, right: 12)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(HomeTabCell.self, forCellWithReuseIdentifier: "HomeTabCell")
        return collectionView
    }()
    
    /// 分页ScrollView
    lazy var pagesScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.backgroundColor = .clear
        scrollView.delegate = self
        return scrollView
    }()
    
    /// 背景图片视图
    lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "bg_login_account")
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()
    
    /// 空状态标签
    lazy var emptyLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("暂无数据")
        label.textColor = UIColor.kittenXLightTextColor
        label.font = UIFont.regular(14)
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()
    
    /// 素材类型列表
    private var types: [MaterialTypeModel] = []
    
    /// 页面控制器列表
    private var pages: [MaterialListViewController] = []
    
    /// 当前索引
    private var currentIndex: Int = 0
    
    /// 是否已经加载过数据
    private var hasLoadedData: Bool = false
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 背景图
        setupBackgroundImage()
        pages = []
        hasLoadedData = false
        setupTopTabs()
        setupPagesScrollView()
        setupEmptyLabel()
        fetchCategories()
        
        // 监听刷新列表通知
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRefreshMaterialListNotification(_:)),
            name: kRefreshMaterialListNotification,
            object: nil
        )
    }
    
    @MainActor
    deinit {
        // 移除通知监听
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setupBackgroundImage() {
        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    /// 顶部横向可滚动分类Tab
    private func setupTopTabs() {
        view.addSubview(tabCollectionView)
        tabCollectionView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(8)
            make.left.right.equalToSuperview()
            make.height.equalTo(30)
        }
    }
    
    /// 横向分页容器
    private func setupPagesScrollView() {
        view.addSubview(pagesScrollView)
        pagesScrollView.snp.makeConstraints { make in
            make.top.equalTo(tabCollectionView.snp.bottom).offset(8)
            make.left.right.bottom.equalToSuperview()
        }
    }
    
    /// 空状态标签
    private func setupEmptyLabel() {
        view.addSubview(emptyLabel)
        emptyLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
        }
    }
    
    // MARK: - Networking
    
    /// 获取分类列表
    private func fetchCategories() {
        // 只有在没有加载过数据时才加载
        guard !hasLoadedData else {
            return
        }
        
        NetworkManager.shared.GET(MaterialAPI.typeList, parameters: nil, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            // 与OC版本保持一致，直接使用responseObject[@"data"]
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [[String: Any]] else {
                self.types = []
                self.hasLoadedData = true
                self.reloadTabsAndPages()
                return
            }
            
            self.types = MaterialTypeModel.modelsFromResponse(data)
            self.hasLoadedData = true
            self.reloadTabsAndPages()
        }, failure: { [weak self] error in
            guard let self = self else { return }
            self.types = []
            self.hasLoadedData = true // 即使失败也标记为已加载，避免重复请求
            self.reloadTabsAndPages()
        })
    }
    
    /// 刷新数据
    func refreshData() {
        // 如果已经有数据，直接通知所有MaterialListViewController刷新
        if hasLoadedData && pages.count > 0 {
            for vc in pages {
                vc.refreshData()
            }
        } else {
            // 如果没有数据，重新加载分类
            hasLoadedData = false
            fetchCategories()
        }
    }
    
    /// 处理刷新素材列表通知
    @objc private func handleRefreshMaterialListNotification(_ notification: Notification) {
        // 收到刷新通知时，刷新所有MaterialListViewController
        refreshData()
    }
    
    // MARK: - Reload
    
    /// 重新加载Tabs和Pages
    private func reloadTabsAndPages() {
        // 移除旧的页面
        for vc in pages {
            vc.removeFromParent()
            vc.view.removeFromSuperview()
        }
        pages.removeAll()
        currentIndex = 0
        
        // 创建新的页面
        for type in types {
            let vc = MaterialListViewController(materialType: type.typeId)
            addChild(vc)
            pages.append(vc)
        }
        
        emptyLabel.isHidden = types.count > 0
        tabCollectionView.reloadData()
        
        if types.count > 0 {
            let firstIndexPath = IndexPath(item: 0, section: 0)
            tabCollectionView.selectItem(at: firstIndexPath, animated: false, scrollPosition: .left)
            
            // 确保在下一个 runloop 中设置 contentOffset，让布局先完成
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                // 设置 contentOffset 为 0，确保显示左边距
                self.tabCollectionView.contentOffset = CGPoint(x: 0, y: 0)
            }
        }
        
        layoutPages()
    }
    
    /// 布局页面
    private func layoutPages() {
        let width = pagesScrollView.bounds.width
        let height = pagesScrollView.bounds.height
        
        guard width > 0 && height > 0 else {
            view.layoutIfNeeded()
            let newWidth = pagesScrollView.bounds.width
            let newHeight = pagesScrollView.bounds.height
            guard newWidth > 0 && newHeight > 0 else { return }
            pagesScrollView.contentSize = CGSize(width: newWidth * CGFloat(pages.count), height: newHeight)
            for (idx, vc) in pages.enumerated() {
                vc.view.frame = CGRect(x: CGFloat(idx) * newWidth, y: 0, width: newWidth, height: newHeight)
                if vc.view.superview == nil {
                    pagesScrollView.addSubview(vc.view)
                }
            }
            return
        }
        
        pagesScrollView.contentSize = CGSize(width: width * CGFloat(pages.count), height: height)
        for (idx, vc) in pages.enumerated() {
            vc.view.frame = CGRect(x: CGFloat(idx) * width, y: 0, width: width, height: height)
            if vc.view.superview == nil {
                pagesScrollView.addSubview(vc.view)
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutPages()
    }
    
    // MARK: - Tab Helpers
    
    /// 滚动Tabs到可见索引
    private func scrollTabsToVisibleIndex(_ index: Int) {
        guard index >= 0 && index < types.count else { return }
        let indexPath = IndexPath(item: index, section: 0)
        // 只滚动，不调用 selectItem，因为 reloadData() 已经更新了所有 cell 的状态
        tabCollectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
    }
}

// MARK: - UIScrollViewDelegate

extension HomeViewController: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView == pagesScrollView else { return }
        let width = max(scrollView.bounds.width, 1)
        let page = Int(round(scrollView.contentOffset.x / width))
        if page >= 0 && page < types.count && currentIndex != page {
            let oldIndex = currentIndex
            currentIndex = page
            
            // 只更新变化的 cell，避免全部刷新导致的闪烁
            var indexPathsToReload: [IndexPath] = [IndexPath(item: currentIndex, section: 0)]
            if oldIndex >= 0 && oldIndex < types.count {
                indexPathsToReload.append(IndexPath(item: oldIndex, section: 0))
            }
            tabCollectionView.reloadItems(at: indexPathsToReload)
            
            // 然后滚动标签
            scrollTabsToVisibleIndex(page)
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        guard scrollView == pagesScrollView else { return }
        let width = max(scrollView.bounds.width, 1)
        let page = Int(round(scrollView.contentOffset.x / width))
        if page >= 0 && page < types.count {
            let oldIndex = currentIndex
            currentIndex = page
            
            // 只更新变化的 cell，避免全部刷新导致的闪烁
            var indexPathsToReload: [IndexPath] = [IndexPath(item: currentIndex, section: 0)]
            if oldIndex >= 0 && oldIndex < types.count && oldIndex != currentIndex {
                indexPathsToReload.append(IndexPath(item: oldIndex, section: 0))
            }
            tabCollectionView.reloadItems(at: indexPathsToReload)
            
            // 然后滚动标签
            scrollTabsToVisibleIndex(page)
        }
    }
}

// MARK: - UICollectionViewDataSource

extension HomeViewController: UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return types.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeTabCell", for: indexPath) as! HomeTabCell
        guard indexPath.item < types.count else {
            KittenXError("HomeViewController: indexPath.item(\(indexPath.item))超出数组范围(\(types.count))")
            return cell
        }
        let model = types[indexPath.item]
        let selected = indexPath.item == currentIndex
        cell.configureWithTitle(model.displayName, selected: selected)
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension HomeViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard indexPath.item != currentIndex else { return }
        let oldIndex = currentIndex
        currentIndex = indexPath.item
        
        // 只更新变化的 cell，避免全部刷新导致的闪烁
        var indexPathsToReload: [IndexPath] = [IndexPath(item: currentIndex, section: 0)]
        if oldIndex >= 0 && oldIndex < types.count {
            indexPathsToReload.append(IndexPath(item: oldIndex, section: 0))
        }
        tabCollectionView.reloadItems(at: indexPathsToReload)
        
        // 然后滚动页面和标签
        let width = pagesScrollView.bounds.width
        let offset = CGPoint(x: CGFloat(currentIndex) * width, y: 0)
        pagesScrollView.setContentOffset(offset, animated: true)
        scrollTabsToVisibleIndex(currentIndex)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension HomeViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        guard indexPath.item < types.count else {
            KittenXError("HomeViewController: sizeForItemAt indexPath.item(\(indexPath.item))超出数组范围(\(types.count))")
            return CGSize(width: 100, height: 30)
        }
        let model = types[indexPath.item]
        let title = model.displayName.isEmpty ? "" : model.displayName
        // 文字大小 20pt（选中和未选中一样）
        let font = UIFont.regular(20)
        let textSize = (title as NSString).size(withAttributes: [.font: font])
        // 左右 padding 各 15pt
        let horizontalPadding: CGFloat = 15.0 * 2
        // 高度固定为 30pt
        let width = ceil(textSize.width) + horizontalPadding
        let height: CGFloat = 30.0
        return CGSize(width: width, height: height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 13
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 13
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 13, bottom: 0, right: 12)
    }
}

