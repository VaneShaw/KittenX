//
//  HotViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage
import SVProgressHUD

/// 热门页面视图控制器
class HotViewController: UIViewController {
    
    /// 背景图片视图
    lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = UIColor(white: 0.1, alpha: 1.0)
        return imageView
    }()
    
    /// 右上角报告按钮（三个点图标）
    lazy var moreButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_home_detail_more_light"), for: .normal)
        button.addTarget(self, action: #selector(moreButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 中心上传按钮（摄像头图标）
    lazy var uploadButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_hot_upload") ?? UIImage(systemName: "camera.fill"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = .clear // 去掉绿色背景
        button.layer.cornerRadius = 0 // 去掉圆角
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(uploadButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 底部素材列表
    lazy var materialCollectionView: UICollectionView = {
        let layout = BottomAlignedCollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0 // 水平滚动时，行间距为0（因为只有一行）
        layout.minimumInteritemSpacing = 10 // 水平滚动时，item间距为10（图片之间的间距）
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        // 注册MaterialCollectionViewCell（与OC版本一致）
        collectionView.register(MaterialCollectionViewCell.self, forCellWithReuseIdentifier: "kMaterialCellId")
        return collectionView
    }()
    
    /// 素材列表
    private var materialList: [MaterialItemModel] = []
    
    /// 当前作为背景的素材
    private var currentBackgroundMaterial: MaterialItemModel?
    
    /// 当前选中的索引
    private var selectedIndex: Int = -1
    
    /// 上次的中心位置
    private var lastCenterPosition: Int = -1
    
    /// 是否有待处理的更新
    private var isPendingUpdate: Bool = false
    
    /// 是否是程序化滚动（避免点击时的重复更新）
    private var isProgrammaticScroll: Bool = false
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .black
        materialList = []
        selectedIndex = -1
        lastCenterPosition = -1
        isPendingUpdate = false
        isProgrammaticScroll = false
        
        setupUI()
        loadMaterialList()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 确保按钮在最上层
        view.bringSubviewToFront(moreButton)
        view.bringSubviewToFront(uploadButton)
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        // 背景图片
        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 右上角报告按钮
        view.addSubview(moreButton)
        moreButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(36)
            make.right.equalToSuperview().offset(-16)
            make.width.height.equalTo(24)
        }
        
        // 中心上传按钮
        view.addSubview(uploadButton)
        uploadButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-15)
            make.bottom.equalToSuperview().offset(-300)
            make.width.height.equalTo(76) // 尺寸改为76*76
        }
        
        // 底部素材列表
        view.addSubview(materialCollectionView)
        materialCollectionView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            // 使用 safeAreaLayoutGuide 动态获取底部安全区域，适配不同 iOS 版本和模拟器/真机差异
            // safeAreaLayoutGuide 已经自动处理了 TabBar 的高度，只需要减去额外的间距（20pt）
            // 这样可以在不同设备、不同 iOS 版本（包括 iOS 26）上正确显示
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-20) // 间距20pt
            make.height.equalTo(144) // 适配选中状态的最大高度144
        }
    }
    
    // MARK: - Data Loading
    
    /// 加载素材列表
    private func loadMaterialList() {
        // 根据安卓代码，使用materialType=1
        let parameters: [String: Any] = [
            "index": 0,
            "count": 20,
            "materialType": 1 // materialType=1
        ]
        
        NetworkManager.shared.GET(MaterialAPI.list, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0,
                  let data = dict["data"] as? [[String: Any]] else {
                return
            }
            
            let models = MaterialItemModel.modelsFromResponse(data)
            self.materialList = models
            
            // 设置默认选中中间位置
            if self.materialList.count > 0 {
                // 预加载所有图片到缓存
                self.preloadImages()
                
                let middleIndex = self.materialList.count / 2
                let middleMaterial = self.materialList[middleIndex]
                
                // 在主线程更新UI
                DispatchQueue.main.async {
                    self.selectedIndex = middleIndex
                    self.lastCenterPosition = middleIndex
                    self.updateBackgroundImage(middleMaterial)
                    
                    // 刷新数据并更新布局
                    self.materialCollectionView.reloadData()
                    
                    // 等待布局完成后再滚动
                    DispatchQueue.main.async {
                        let middlePath = IndexPath(item: middleIndex, section: 0)
                        self.materialCollectionView.scrollToItem(at: middlePath, at: .centeredHorizontally, animated: false)
                        
                        // 滚动完成后，强制刷新布局
                        self.materialCollectionView.performBatchUpdates({
                            self.materialCollectionView.collectionViewLayout.invalidateLayout()
                        }, completion: { _ in
                            self.materialCollectionView.layoutIfNeeded()
                        })
                    }
                }
            }
        }, failure: { error in
            KittenXError("加载素材列表失败: \(error.localizedDescription)")
        })
    }
    
    /// 更新背景图片
    private func updateBackgroundImage(_ material: MaterialItemModel) {
        updateBackgroundImage(material, forceUpdate: false)
    }
    
    /// 更新背景图片
    /// - Parameters:
    ///   - material: 素材对象
    ///   - forceUpdate: 是否强制更新（即使URL相同也更新）
    private func updateBackgroundImage(_ material: MaterialItemModel, forceUpdate: Bool) {
        // 确保在主线程执行
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.updateBackgroundImage(material, forceUpdate: forceUpdate)
            }
            return
        }
        
        guard !material.materialUrl.isEmpty else {
            KittenXLog("updateBackgroundImage: materialUrl为空")
            return
        }
        
        // 避免重复加载同一张图片（除非强制更新）
        if !forceUpdate {
            let currentUrl = currentBackgroundMaterial?.materialUrl
            if let currentUrl = currentUrl, currentUrl == material.materialUrl {
                KittenXLog("updateBackgroundImage: 跳过重复加载，URL: \(material.materialUrl)")
                return
            }
        }
        
        KittenXLog("updateBackgroundImage: 加载图片，URL: \(material.materialUrl)")
        
        guard let url = URL(string: material.materialUrl) else {
            KittenXError("updateBackgroundImage: URL无效，materialUrl: \(material.materialUrl)")
            return
        }
        
        // 先更新currentBackgroundMaterial，然后加载图片
        currentBackgroundMaterial = material
        
        // 使用ALL缓存策略，同时缓存原始数据和解码后的图片（与OC版本一致）
        // 对于动态图（GIF/WebP），会优先使用SOURCE缓存，保持动态效果
        backgroundImageView.sd_setImage(with: url, placeholderImage: VectorImageHelper.defaultLoadingImage(), options: [.retryFailed, .scaleDownLargeImages], context: [.storeCacheType: SDImageCacheType.all.rawValue], progress: nil, completed: { [weak self] image, error, cacheType, imageURL in
            guard let self = self else { return }
            if let error = error {
                KittenXError("updateBackgroundImage: 图片加载失败，URL: \(imageURL?.absoluteString ?? ""), Error: \(error.localizedDescription)")
                // 加载失败时显示错误图片
                self.backgroundImageView.image = UIImage(named: "image_error_ic")
            } else {
                KittenXLog("updateBackgroundImage: 图片加载成功，URL: \(imageURL?.absoluteString ?? "")")
            }
        })
    }
    
    /// 预加载图片到缓存
    private func preloadImages() {
        guard materialList.count > 0 else { return }
        
        let urls = materialList.compactMap { material -> URL? in
            guard !material.materialUrl.isEmpty else { return nil }
            return URL(string: material.materialUrl)
        }
        
        SDWebImagePrefetcher.shared.prefetchURLs(urls)
    }
    
    // MARK: - Actions
    
    /// 报告按钮点击
    @objc private func moreButtonTapped(_ sender: UIButton) {
        // 显示底部弹窗（ActionSheet），包含举报和屏蔽选项
        if currentBackgroundMaterial == nil {
            // 如果当前背景未设置，尝试从列表中取一个可用的
            if materialList.count > 0 && selectedIndex >= 0 && selectedIndex < materialList.count {
                currentBackgroundMaterial = materialList[selectedIndex]
            }
        }
        
        guard let material = currentBackgroundMaterial, material.materialId > 0 else {
            return
        }
        
        // 使用ActionSheet样式
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        // 举报选项
        let reportAction = UIAlertAction(title: LocalString("举报"), style: .default) { [weak self] _ in
            self?.reportMaterialWithType(0) // 0: 举报
        }
        
        // 屏蔽选项
        let blockAction = UIAlertAction(title: LocalString("屏蔽"), style: .default) { [weak self] _ in
            self?.reportMaterialWithType(1) // 1: 屏蔽
        }
        
        // 取消选项
        let cancelAction = UIAlertAction(title: LocalString("取消"), style: .cancel, handler: nil)
        
        alert.addAction(reportAction)
        alert.addAction(blockAction)
        alert.addAction(cancelAction)
        
        // 适配iPad
        if UIDevice.current.userInterfaceIdiom == .pad {
            alert.popoverPresentationController?.sourceView = sender
            alert.popoverPresentationController?.sourceRect = sender.bounds
        }
        
        present(alert, animated: true)
    }
    
    /// 举报素材
    /// - Parameter type: 0=举报, 1=屏蔽
    private func reportMaterialWithType(_ type: Int) {
        guard let material = currentBackgroundMaterial, material.materialId > 0 else {
            return
        }
        
        let materialId = material.materialId
        
        // 找到当前素材在列表中的位置
        guard let position = materialList.firstIndex(where: { $0.materialId == materialId }) else {
            return
        }
        
        SVProgressHUD.show()
        
        let parameters: [String: Any] = [
            "materialId": materialId,
            "type": type
        ]
        
        NetworkManager.shared.POST(MaterialAPI.report, parameters: parameters, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0 else {
                SVProgressHUD.showError(withStatus: LocalString("操作失败"))
                return
            }
            
            let successMessage = type == 0 ? LocalString("举报成功") : LocalString("屏蔽成功")
            SVProgressHUD.showSuccess(withStatus: successMessage)
            
            // 从列表中删除对应数据
            if position >= 0 && position < self.materialList.count {
                self.removeMaterialFromList(position)
            }
        }, failure: { _ in
            // 错误提示由 NetworkManager 自动显示
        })
    }
    
    /// 从列表中删除素材
    private func removeMaterialFromList(_ position: Int) {
        guard position >= 0 && position < materialList.count else {
            return
        }
        
        let oldSelectedIndex = selectedIndex
        let isRemovingSelected = (position == oldSelectedIndex)
        
        // 从列表中删除
        materialList.remove(at: position)
        
        // 调整选中位置
        var newSelectedIndex = -1
        if position < oldSelectedIndex {
            // 删除的位置在选中位置之前，选中位置减1
            newSelectedIndex = oldSelectedIndex - 1
        } else if isRemovingSelected {
            // 删除的是选中项，需要选择新的位置
            if materialList.count > 0 {
                newSelectedIndex = position >= materialList.count ? materialList.count - 1 : position
                if newSelectedIndex < 0 {
                    newSelectedIndex = 0
                }
            }
        } else {
            // 删除的位置在选中位置之后，不需要调整
            newSelectedIndex = oldSelectedIndex
        }
        
        // 更新选中索引和背景
        if newSelectedIndex >= 0 && newSelectedIndex < materialList.count {
            selectedIndex = newSelectedIndex
            let newMaterial = materialList[newSelectedIndex]
            updateBackgroundImage(newMaterial, forceUpdate: true)
            
            // 如果删除的是选中项或删除位置在选中位置之前，需要滚动到新位置
            if isRemovingSelected || (position < oldSelectedIndex) {
                isProgrammaticScroll = true
                
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.materialCollectionView.reloadData()
                    
                    let newPath = IndexPath(item: newSelectedIndex, section: 0)
                    self.materialCollectionView.scrollToItem(at: newPath, at: .centeredHorizontally, animated: true)
                    
                    // 等待滚动动画完成
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        if self.selectedIndex >= 0 && self.selectedIndex < self.materialList.count {
                            let material = self.materialList[self.selectedIndex]
                            self.updateBackgroundImage(material, forceUpdate: true)
                        }
                        self.isProgrammaticScroll = false
                    }
                }
            } else {
                // 删除的位置在选中位置之后，只需要刷新数据
                DispatchQueue.main.async { [weak self] in
                    self?.materialCollectionView.reloadData()
                }
            }
        } else if materialList.count == 0 {
            // 列表为空，清空背景（与OC版本一致）
            currentBackgroundMaterial = nil
            selectedIndex = -1
            DispatchQueue.main.async { [weak self] in
                self?.materialCollectionView.reloadData()
            }
        } else {
            // 列表不为空但选中位置无效，选择第一个（与OC版本一致）
            let fallbackIndex = 0
            selectedIndex = fallbackIndex
            let newMaterial = materialList[fallbackIndex]
            updateBackgroundImage(newMaterial, forceUpdate: true)
            
            isProgrammaticScroll = true
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.materialCollectionView.reloadData()
                
                let fallbackPath = IndexPath(item: fallbackIndex, section: 0)
                self.materialCollectionView.scrollToItem(at: fallbackPath, at: .centeredHorizontally, animated: true)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    if self.selectedIndex >= 0 && self.selectedIndex < self.materialList.count {
                        let material = self.materialList[self.selectedIndex]
                        self.updateBackgroundImage(material, forceUpdate: true)
                    }
                    self.isProgrammaticScroll = false
                }
            }
        }
    }
    
    /// 上传按钮点击
    @objc private func uploadButtonTapped(_ sender: UIButton) {
        // 与素材详情页底部按钮一致：检查金币余额后进入上传页
        if currentBackgroundMaterial == nil {
            // 若当前背景未设置，尝试从列表中取一个可用的
            if materialList.count > 0 {
                let middleIndex = materialList.count / 2
                currentBackgroundMaterial = materialList[middleIndex]
            }
        }
        
        guard let material = currentBackgroundMaterial, material.materialId > 0 else {
            return
        }
        
        checkCoinAndStartUpload(material.materialId)
    }
    
    /// 检查金币并开始上传
    private func checkCoinAndStartUpload(_ materialId: Int) {
        let parameters: [String: Any] = ["materialId": materialId]
        SVProgressHUD.show(withStatus: LocalString("加载中"))
        
        NetworkManager.shared.GET(MaterialAPI.checkSurplusMxd, parameters: parameters, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0 else {
                return
            }
            
            var isSufficient = false
            if let data = dict["data"] as? Bool {
                isSufficient = data
            } else if let data = dict["data"] as? String {
                isSufficient = (data == "true" || data == "1")
            }
            
            if isSufficient {
                // 金币足够，检查VIP权限
                self.checkVipAndStartUpload(materialId)
            } else {
                // 金币不足，显示充值提示
                let title = LocalString("余额不足，是否前往充值？")
                
                // 检查是否有充值广告配置
                let adConfig = AdMobManager.shared.getConfig(placement: .recharge, adType: .rewarded)
                let canShowAd = adConfig != nil && !adConfig!.adUnitId.isEmpty
                
                if canShowAd {
                    // 检查是否可以展示广告（次数未用完）
                    AdMobManager.shared.getLeftRewardCount(placement: .recharge, success: { [weak self] leftCount in
                        DispatchQueue.main.async {
                            guard let self = self else { return }
                            InsufficientBalanceDialog.show(
                                title: title,
                                canShowAd: true,
                                leftCount: leftCount,
                                cancelBlock: {
                                    // 取消按钮，不做任何操作
                                },
                                confirmBlock: { [weak self] in
                                    let vc = RechargeViewController()
                                    vc.hidesBottomBarWhenPushed = true
                                    self?.navigationController?.pushViewController(vc, animated: true)
                                },
                                watchAdBlock: { [weak self] in
                                    guard let self = self else { return }
                                    self.showRewardedAdForRecharge(materialId)
                                }
                            )
                        }
                    }, failure: { [weak self] _ in
                        // 获取剩余次数失败，直接显示看广告按钮（leftCount设为0，表示次数未知）
                        DispatchQueue.main.async {
                            guard let self = self else { return }
                            let leftCount = 0
                            InsufficientBalanceDialog.show(
                                title: title,
                                canShowAd: true,
                                leftCount: leftCount,
                                cancelBlock: {
                                    // 取消按钮，不做任何操作
                                },
                                confirmBlock: { [weak self] in
                                    let vc = RechargeViewController()
                                    vc.hidesBottomBarWhenPushed = true
                                    self?.navigationController?.pushViewController(vc, animated: true)
                                },
                                watchAdBlock: { [weak self] in
                                    guard let self = self else { return }
                                    self.showRewardedAdForRecharge(materialId)
                                }
                            )
                        }
                    })
                } else {
                    // 没有广告配置，不显示看广告按钮
                    InsufficientBalanceDialog.show(
                        title: title,
                        canShowAd: false,
                        leftCount: 0,
                        cancelBlock: {},
                        confirmBlock: { [weak self] in
                            let vc = RechargeViewController()
                            vc.hidesBottomBarWhenPushed = true
                            self?.navigationController?.pushViewController(vc, animated: true)
                        },
                        watchAdBlock: nil
                    )
                }
            }
        }, failure: { _ in
            // 错误提示由 NetworkManager 自动显示
        })
    }
    
    /// 展示激励广告
    private func showRewardedAdForRecharge(_ materialId: Int) {
        AdMobManager.shared.showRewardedAd(placement: .recharge, success: { [weak self] coins in
            // 奖励发放成功，更新用户信息并显示获得奖励弹窗
            UserInfoManager.shared.refreshCurrentUserInfo(success: { _ in
                SignSuccessDialog.show(reward: coins, title: LocalString("get_coins_success_title"))
            }, failure: { _ in })
        }, failure: { error in
            KittenXLog("展示激励广告失败: \(error.localizedDescription)")
        })
    }
    
    /// 检查VIP权限并继续上传流程
    private func checkVipAndStartUpload(_ materialId: Int) {
        // TODO: 加载素材信息用于VIP检查
        // 如果当前背景素材不存在，需要先获取
        // 注意：MaterialItemModel可能没有onlyVip字段，需要重新获取详情来检查
        loadMaterialForVipCheck(materialId)
    }
    
    /// 加载素材信息用于VIP检查
    private func loadMaterialForVipCheck(_ materialId: Int) {
        SVProgressHUD.show()
        let parameters: [String: Any] = ["materialId": materialId]
        
        NetworkManager.shared.GET(MaterialAPI.detail, parameters: parameters, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [String: Any] else {
                // 获取素材信息失败，直接继续上传流程
                self.proceedToUpload(materialId)
                return
            }
            
            // 解析MaterialDetailModel
            if let detailModel = MaterialDetailModel.modelFromResponse(data) {
                // 检查onlyVip字段
                if detailModel.onlyVip == 1 {
                    // 检查用户是否是VIP
                    let isVip = UserInfoManager.shared.isVip()
                    if !isVip {
                        // 不是VIP，显示VIP提示弹窗
                        self.showVipRequiredDialog()
                        return
                    }
                }
            }
            
            // VIP检查通过，继续上传流程
            self.proceedToUpload(materialId)
        }, failure: { [weak self] _ in
            // 获取素材信息失败，直接继续上传流程
            // 错误提示由 NetworkManager 自动显示
            self?.proceedToUpload(materialId)
        })
    }
    
    /// 显示VIP要求弹窗
    private func showVipRequiredDialog() {
        let alert = UIAlertController(
            title: LocalString("仅VIP可用"),
            message: LocalString("此素材仅VIP用户可用，是否前往订阅？"),
            preferredStyle: .alert
        )
        
        let subscribeAction = UIAlertAction(title: LocalString("去订阅"), style: .default) { [weak self] _ in
            // 关闭当前页面并跳转到首页第三个tab（订阅页面，索引2）
            if let tabBarController = self?.tabBarController, let viewControllers = tabBarController.viewControllers, viewControllers.count > 2 {
                tabBarController.selectedIndex = 2 // 第三个tab索引为2
            }
        }
        
        let cancelAction = UIAlertAction(title: LocalString("取消"), style: .cancel, handler: nil)
        
        alert.addAction(subscribeAction)
        alert.addAction(cancelAction)
        present(alert, animated: true)
    }
    
    /// 继续上传流程
    private func proceedToUpload(_ materialId: Int) {
        let vc = UploadMaterialViewController(materialId: materialId)
        vc.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(vc, animated: true)
    }
    
    // MARK: - Helper Methods
    
    /// 找到最接近中心的item位置
    private func findCenterPosition() -> Int {
        let centerX = materialCollectionView.bounds.width / 2 + materialCollectionView.contentOffset.x
        let visibleIndexPaths = materialCollectionView.indexPathsForVisibleItems
        
        guard !visibleIndexPaths.isEmpty else {
            return -1
        }
        
        var minDistance: CGFloat = .greatestFiniteMagnitude
        var centerPosition = -1
        
        for indexPath in visibleIndexPaths {
            if let cell = materialCollectionView.cellForItem(at: indexPath) {
                let cellCenterX = cell.center.x
                let distance = abs(cellCenterX - centerX)
                if distance < minDistance {
                    minDistance = distance
                    centerPosition = indexPath.item
                }
            }
        }
        
        return centerPosition
    }
    
    /// 调整到中心item
    private func adjustToCenterItem() {
        let centerPosition = findCenterPosition()
        guard centerPosition >= 0 && centerPosition < materialList.count else {
            return
        }
        
        if centerPosition != selectedIndex {
            selectedIndex = centerPosition
            lastCenterPosition = centerPosition
            let material = materialList[centerPosition]
            updateBackgroundImage(material)
            
            // 使用动画更新大小
            UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseInOut, animations: {
                self.materialCollectionView.collectionViewLayout.invalidateLayout()
                self.materialCollectionView.layoutIfNeeded()
            }, completion: nil)
        }
        
        // 滚动到中心位置
        let centerPath = IndexPath(item: centerPosition, section: 0)
        materialCollectionView.scrollToItem(at: centerPath, at: .centeredHorizontally, animated: true)
    }
}

// MARK: - UICollectionViewDataSource

extension HotViewController: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return materialList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "kMaterialCellId", for: indexPath) as! MaterialCollectionViewCell
        
        guard indexPath.item < materialList.count else {
            KittenXError("HotViewController: indexPath.item(\(indexPath.item))超出数组范围(\(materialList.count))")
            return cell
        }
        
        let model = materialList[indexPath.item]
        cell.showLikeButton = false // 热门页面不显示点赞相关view
        cell.configure(with: model)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension HotViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard indexPath.item != selectedIndex else { return }
        
        // 标记为程序化滚动，避免滚动过程中的重复更新
        isProgrammaticScroll = true
        
        selectedIndex = indexPath.item
        lastCenterPosition = indexPath.item
        let material = materialList[indexPath.item]
        updateBackgroundImage(material)
        
        // 先滚动到位，等滚动完成后再更新布局
        materialCollectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        
        // 等待滚动动画完成后再更新布局
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }
            
            // 使用动画更新大小
            UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseInOut, animations: {
                self.materialCollectionView.collectionViewLayout.invalidateLayout()
                self.materialCollectionView.layoutIfNeeded()
            }, completion: { _ in
                self.isProgrammaticScroll = false
            })
        }
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension HotViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 选中时放大：115x144，未选中：100x121
        let isSelected = (indexPath.item == selectedIndex)
        return isSelected ? CGSize(width: 115, height: 144) : CGSize(width: 100, height: 121)
    }
}

// MARK: - UIScrollViewDelegate

extension HotViewController: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // 如果是程序化滚动（点击触发），不处理滚动更新
        guard !isProgrammaticScroll else { return }
        
        // 找到最接近中心的item位置
        let centerPosition = findCenterPosition()
        
        // 只有当中心位置真正改变时才更新
        guard centerPosition != -1 && centerPosition != lastCenterPosition else { return }
        
        // 先检查位置是否有效
        guard centerPosition >= 0 && centerPosition < materialList.count else {
            lastCenterPosition = -1
            return
        }
        
        lastCenterPosition = centerPosition
        
        // 使用 isPendingUpdate 标志避免频繁更新
        guard !isPendingUpdate else { return }
        isPendingUpdate = true
        
        let finalCenterPosition = centerPosition
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.isPendingUpdate = false
            
            // 再次检查位置是否有效
            guard self.materialList.count > 0 && finalCenterPosition >= 0 && finalCenterPosition < self.materialList.count else {
                if finalCenterPosition < 0 || finalCenterPosition >= self.materialList.count {
                    self.lastCenterPosition = -1
                }
                return
            }
            
            if finalCenterPosition != self.selectedIndex {
                self.selectedIndex = finalCenterPosition
                let material = self.materialList[finalCenterPosition]
                self.updateBackgroundImage(material)
                
                // 使用动画更新大小
                UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseInOut, animations: {
                    self.materialCollectionView.collectionViewLayout.invalidateLayout()
                    self.materialCollectionView.layoutIfNeeded()
                }, completion: nil)
            }
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        // 滑动停止时重置状态
        let wasProgrammatic = isProgrammaticScroll
        lastCenterPosition = -1
        isPendingUpdate = false
        isProgrammaticScroll = false
        
        // 只在非程序化滚动时执行
        if !wasProgrammatic {
            adjustToCenterItem()
        }
    }
    
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        // 如果不再减速，也调整到中心
        if !decelerate {
            let wasProgrammatic = isProgrammaticScroll
            lastCenterPosition = -1
            isPendingUpdate = false
            isProgrammaticScroll = false
            
            if !wasProgrammatic {
                adjustToCenterItem()
            }
        }
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        // 开始拖动时重置状态
        lastCenterPosition = -1
        isProgrammaticScroll = false
    }
}

