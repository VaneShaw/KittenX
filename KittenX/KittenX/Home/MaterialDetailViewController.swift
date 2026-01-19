//
//  MaterialDetailViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage
import SVProgressHUD

/// 素材详情视图控制器
class MaterialDetailViewController: BaseViewController {
    
    // MARK: - Properties
    
    /// 素材ID
    private let materialId: Int
    
    /// 页面类型（0:普通详情页, 1:生成详情页）
    private let pageType: Int
    
    /// 生成任务模型（pageType=1时使用）
    private let createTask: CreateTaskModel?
    
    /// 素材详情数据
    private var detailModel: MaterialDetailModel?
    
    /// 是否正在加载
    private var isLoading: Bool = false
    
    /// 标记是否有收藏操作（mHasFavoriteAction）
    private var hasFavoriteAction: Bool = false
    
    /// 滚动视图
    lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.backgroundColor = .clear
        scrollView.showsVerticalScrollIndicator = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()
    
    /// 内容视图
    lazy var contentView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 素材图片视图
    lazy var materialImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill // centerCrop，全屏显示
        imageView.backgroundColor = UIColor(white: 0.1, alpha: 1.0)
        imageView.clipsToBounds = true
        imageView.isUserInteractionEnabled = false // 背景图片不拦截点击事件
        return imageView
    }()
    
    /// 底部容器
    private lazy var bottomContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = true
        return view
    }()
    
    /// 收藏按钮（点赞按钮）
    lazy var favoriteButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor.black.withAlphaComponent(0.5) // like_count_bg: #80000000
        button.layer.cornerRadius = 25.0 // 圆角25
        button.layer.masksToBounds = true
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.bold(FontSize.size14) // 14sp, bold
        // 设置图片在文字左边，间距12（图片右移6，文字左移6，总间距12）
        button.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 6)
        button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 0)
        button.contentHorizontalAlignment = .center
        button.addTarget(self, action: #selector(favoriteButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 生成按钮
    lazy var generateButton: GradientButton = {
        let button = GradientButton()
        button.setTitle(LocalString("生成"), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.bold(17) // 17sp, bold
        button.addTarget(self, action: #selector(generateButtonTapped(_:)), for: .touchUpInside)
        // 渐变颜色从左到右：#8809F4、#EE22FD、#FFB28A
        button.gradientColors = [
            UIColor.hex(0x8809F4),
            UIColor.hex(0xEE22FD),
            UIColor.hex(0xFFB28A)
        ]
        button.cornerRadius = 25.0 // 圆角25
        return button
    }()
    
    /// 加载指示器
    lazy var loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    /// 更多按钮（举报、屏蔽等）
    lazy var moreButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_home_detail_more_light"), for: .normal)
        button.tintColor = .white
        button.addTarget(self, action: #selector(moreButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Initialization
    
    /// 指定素材ID初始化
    /// - Parameter materialId: 素材ID
    init(materialId: Int) {
        self.materialId = materialId
        self.pageType = 0
        self.createTask = nil
        super.init(nibName: nil, bundle: nil)
    }
    
    /// 指定素材ID、页面类型和生成任务初始化
    /// - Parameters:
    ///   - materialId: 素材ID
    ///   - pageType: 页面类型（0:普通详情页, 1:生成详情页）
    ///   - createTask: 生成任务模型（pageType=1时使用）
    init(materialId: Int, pageType: Int, createTask: CreateTaskModel?) {
        self.materialId = materialId
        self.pageType = pageType
        self.createTask = createTask
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupNotifications()
        loadMaterialDetail()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // 确保返回按钮和最上层控件在最上层
        bringBackButtonToFront()
        if let bottomContainerSuperview = bottomContainer.superview {
            view.bringSubviewToFront(bottomContainerSuperview)
        }
        view.bringSubviewToFront(moreButton)
        view.bringSubviewToFront(favoriteButton)
        view.bringSubviewToFront(generateButton)
    }
    
    deinit {
        // 移除通知监听（deinit 中可以直接调用，不需要主线程）
        removeNotifications()
    }
    
    // MARK: - Back Action
    
    /// 重写返回操作，如果有收藏操作则刷新列表并切换到首页
    @objc override func performBackAction() {
        // 如果有收藏操作，返回首页并刷新列表
        if hasFavoriteAction {
            // 发送通知刷新首页列表
            NotificationCenter.kittenXPost(
                kRefreshMaterialListNotification,
                object: nil
            )
            // 切换到首页tab（索引0）
            if let tabBarController = tabBarController,
               let viewControllers = tabBarController.viewControllers,
               viewControllers.count > 0 {
                tabBarController.selectedIndex = 0
            }
        }
        
        // 如果是从生成中页面跳转过来的，返回时跳过生成中页面
        if pageType == 2 { // MaterialDetailPageTypeGenerateFromUploading
            navigationController?.popToRootViewController(animated: true)
            return
        }
        
        // 默认返回逻辑
        super.performBackAction()
    }
    
    // MARK: - Setup UI
    
    /// 设置UI
    private func setupUI() {
        view.backgroundColor = .black
        
        // 素材图片作为背景（centerCrop，支持WebP动图）
        view.addSubview(materialImageView)
        materialImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 添加滚动视图
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 添加内容视图
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
        
        // 添加更多按钮（右上角，与返回按钮垂直居中对齐）
        view.addSubview(moreButton)
        moreButton.snp.makeConstraints { make in
            make.centerY.equalTo(customBackButton)
            make.right.equalToSuperview().offset(-20)
            make.width.height.equalTo(22) // 标准导航栏按钮尺寸
        }
        
        // 添加底部容器
        view.addSubview(bottomContainer)
        bottomContainer.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-30) // marginBottom 30dp
            make.height.equalTo(200)
        }
        
        // 添加生成按钮（在底部容器中）
        bottomContainer.addSubview(generateButton)
        generateButton.snp.makeConstraints { make in
            make.left.right.equalTo(bottomContainer).inset(30) // marginHorizontal 30dp
            make.bottom.equalTo(bottomContainer).offset(-20) // marginBottom 20dp
            make.height.equalTo(50) // 高度50
        }
        
        // 添加收藏按钮（在底部容器中，生成按钮上方）
        bottomContainer.addSubview(favoriteButton)
        favoriteButton.snp.makeConstraints { make in
            make.left.right.equalTo(bottomContainer).inset(30) // marginHorizontal 30dp
            make.bottom.equalTo(generateButton.snp.top).offset(-20) // marginBottom 20dp（相对于生成按钮）
            make.height.equalTo(50) // 高度50
        }
        
        // 添加加载指示器
        view.addSubview(loadingIndicator)
        loadingIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        // 设置图片预览功能
        setupImagePreview()
    }
    
    // MARK: - Load Data
    
    /// 加载素材详情
    private func loadMaterialDetail() {
        guard !isLoading else { return }
        guard materialId > 0 else {
            KittenXError("素材ID无效: \(materialId)")
            return
        }
        
        isLoading = true
        loadingIndicator.startAnimating()
        
        let parameters: [String: Any] = [
            "materialId": materialId
        ]
        
        NetworkManager.shared.GET(MaterialAPI.detail, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            self.isLoading = false
            self.loadingIndicator.stopAnimating()
            
            guard let dict = responseObject as? [String: Any],
                  let data = dict["data"] as? [String: Any] else {
                SVProgressHUD.showError(withStatus: LocalString("获取素材详情失败"))
                return
            }
            
            // 解析素材详情
            guard let detailModel = MaterialDetailModel.modelFromResponse(data) else {
                SVProgressHUD.showError(withStatus: LocalString("素材数据格式错误"))
                return
            }
            
            self.detailModel = detailModel
            self.updateUI(with: detailModel)
            
        }, failure: { [weak self] error in
            guard let self = self else { return }
            self.isLoading = false
            self.loadingIndicator.stopAnimating()
            // 错误提示由 NetworkManager 自动显示
        })
    }
    
    /// 更新UI
    /// - Parameter model: 素材详情模型
    private func updateUI(with model: MaterialDetailModel) {
        // 更新收藏按钮（显示图标和数量）
        updateFavoriteButton(with: model)
        
        // 更新生成按钮标题
        let generateTitle = String(format: LocalString("生成(%d金币)"), model.generatePrice)
        generateButton.setTitle(generateTitle, for: .normal)
        
        // 加载素材图片
        loadMaterialImage(url: model.materialUrl)
    }
    
    /// 更新收藏按钮状态（不重新加载图片）
    /// - Parameter model: 素材详情模型
    private func updateFavoriteButton(with model: MaterialDetailModel) {
        // 更新收藏按钮（显示图标和数量）
        let favoriteCount = model.favoriteQty ?? 0
        let favoriteCountText = "\(favoriteCount)"
        favoriteButton.setTitle(favoriteCountText, for: .normal)
        
        // 已点赞使用icon_home_collection_light，未点赞使用icon_home_collection_dark
        let heartImageName = model.isFavorite ? "icon_home_collection_light" : "icon_home_collection_dark"
        if let heartImage = UIImage(named: heartImageName) {
            // 调整图片大小为20x20
            let resizedImage = resizeImage(heartImage, toSize: CGSize(width: 20, height: 20))
            favoriteButton.setImage(resizedImage, for: .normal)
        }
    }
    
    /// 调整图片大小
    /// - Parameters:
    ///   - image: 原始图片
    ///   - size: 目标尺寸
    /// - Returns: 调整后的图片
    private func resizeImage(_ image: UIImage?, toSize size: CGSize) -> UIImage? {
        guard let image = image else { return nil }
        
        UIGraphicsBeginImageContextWithOptions(size, false, UIScreen.main.scale)
        image.draw(in: CGRect(x: 0, y: 0, width: size.width, height: size.height))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return resizedImage
    }
    
    /// 加载素材图片
    /// - Parameter url: 图片URL
    private func loadMaterialImage(url: String) {
        guard !url.isEmpty else {
            KittenXError("素材URL为空")
            return
        }
        
        // 使用SDWebImage加载图片，支持WebP格式
        materialImageView.sd_setImage(
            with: URL(string: url),
            placeholderImage: nil,
            options: [.retryFailed, .highPriority],
            progress: nil
        ) { [weak self] image, error, cacheType, url in
            guard let self = self else { return }
            
            if let error = error {
                // 忽略"Operation cancelled"错误，这是正常的（当新的加载任务开始时，SDWebImage会自动取消之前的任务）
                let errorDescription = error.localizedDescription
                if !errorDescription.contains("cancelled") && !errorDescription.contains("取消") {
                    KittenXError("加载素材图片失败: \(errorDescription)")
                    SVProgressHUD.showError(withStatus: LocalString("图片加载失败"))
                }
            } else if let image = image {
                KittenXLog("素材图片加载成功")
                // 图片作为背景全屏显示，不需要调整高度
            }
        }
    }
    
    /// 更新内容视图高度
    /// - Parameter image: 图片
    private func updateContentViewHeight(for image: UIImage) {
        let imageSize = image.size
        let screenWidth = Screen.width
        let imageHeight = screenWidth * (imageSize.height / imageSize.width)
        
        // 使用 remakeConstraints 重新创建约束，因为初始约束是相对于宽度的，需要改为固定值
        materialImageView.snp.remakeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.width.equalToSuperview()
            make.height.equalTo(imageHeight)
        }
        
        // contentView 使用 remakeConstraints 重新创建约束
        // 注意：不能同时使用 edges 和 height，因为 edges 包含 bottom，会与 height 冲突
        // 所以使用 top、left、right、width、height 来替代 edges
        contentView.snp.remakeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.width.equalToSuperview()
            make.height.greaterThanOrEqualTo(imageHeight)
        }
    }
    
    // MARK: - Actions
    
    /// 收藏按钮点击
    @objc private func favoriteButtonTapped(_ sender: UIButton) {
        guard let model = detailModel else { return }
        
        let isFavorite = !model.isFavorite
        toggleFavorite(isFavorite: isFavorite)
    }
    
    /// 切换收藏状态
    /// - Parameter isFavorite: 是否收藏
    private func toggleFavorite(isFavorite: Bool) {
        guard let model = detailModel else { return }
        
        let parameters: [String: Any] = [
            "materialId": model.materialId,
            "add": isFavorite
        ]
        
        SVProgressHUD.show()
        
        NetworkManager.shared.POST(MaterialAPI.favoriteAdd, parameters: parameters, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0 else {
                SVProgressHUD.showError(withStatus: LocalString("操作失败"))
                return
            }
            
            // 标记有收藏操作
            self.hasFavoriteAction = true
            
            // 更新本地状态和数量
            var updatedModel = model
            updatedModel.isFavorite = isFavorite
            
            var currentCount = updatedModel.favoriteQty ?? 0
            if isFavorite {
                currentCount += 1
            } else {
                currentCount = max(0, currentCount - 1)
            }
            updatedModel.favoriteQty = currentCount
            self.detailModel = updatedModel
            
            // 只更新收藏按钮状态，不重新加载图片（图片URL没有变化）
            self.updateFavoriteButton(with: updatedModel)
            
            // 发送通知，通知列表页更新对应item的收藏状态（对应ActivityResultLauncher）
            let likeCount = updatedModel.favoriteQty ?? 0
            NotificationCenter.kittenXPost(
                Notification.Name("MaterialDetailFavoriteChangedNotification"),
                object: nil,
                userInfo: ["materialId": model.materialId, "isFavorite": isFavorite, "likeCount": likeCount]
            )
            
        }, failure: { _ in
            // 错误提示由 NetworkManager 自动显示
        })
    }
    
    /// 生成按钮点击
    @objc private func generateButtonTapped(_ sender: UIButton) {
        guard let model = detailModel else { return }
        
        KittenXLog("生成按钮被点击，素材ID: \(model.materialId)")
        
        // 检查余额
        checkBalanceAndProceed(materialId: model.materialId)
    }
    
    // MARK: - Generate Flow
    
    /// 检查余额并继续流程
    /// - Parameter materialId: 素材ID
    private func checkBalanceAndProceed(materialId: Int) {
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
                // 余额足够，检查VIP权限
                self.checkVipAndProceed(materialId: materialId)
            } else {
                // 余额不足，显示充值提示
                self.showInsufficientBalanceDialog(materialId: materialId)
            }
        }, failure: { [weak self] _ in
            guard let self = self else { return }
            SVProgressHUD.dismiss()
            // 错误提示由 NetworkManager 自动显示
        })
    }
    
    /// 检查VIP权限并继续流程
    /// - Parameter materialId: 素材ID
    private func checkVipAndProceed(materialId: Int) {
        guard let model = detailModel else {
            // 如果详情数据不存在，直接继续流程
            proceedToImagePicker(materialId: materialId)
            return
        }
        
        // 检查是否是VIP专用素材
        if model.isOnlyVip {
            // 检查用户是否是VIP（UserInfoManager.getInstance(this).isVip()）
            let isVip = UserInfoManager.shared.isVip()
            if isVip {
                // 是VIP，继续流程
                proceedToImagePicker(materialId: materialId)
            } else {
                // 不是VIP，显示VIP提示弹窗
                showVipRequiredDialog()
            }
        } else {
            // 不是VIP专用素材，直接继续流程
            proceedToImagePicker(materialId: materialId)
        }
    }
    
    /// 显示余额不足弹窗
    /// - Parameter materialId: 素材ID
    private func showInsufficientBalanceDialog(materialId: Int) {
        let title = LocalString("余额不足，是否前往充值？")
        
        // 检查是否有充值广告配置
        let adConfig = AdMobManager.shared.getConfig(placement: .recharge, adType: .rewarded)
        let canShowAd = adConfig != nil && !adConfig!.adUnitId.isEmpty
        
        if canShowAd {
            // 临时实现：直接显示看广告按钮（leftCount设为0，表示次数未知）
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
                    self?.showRewardedAdForRecharge(materialId: materialId)
                }
            )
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
    
    /// 展示激励广告
    /// - Parameter materialId: 素材ID
    private func showRewardedAdForRecharge(materialId: Int) {
        AdMobManager.shared.showRewardedAd(placement: .recharge, success: { [weak self] coins in
            // 奖励发放成功，更新用户信息并显示获得奖励弹窗
            UserInfoManager.shared.refreshCurrentUserInfo(success: { _ in
                SignSuccessDialog.show(reward: coins, title: LocalString("get_coins_success_title"))
                
            }, failure: { _ in })
        }, failure: { error in
            KittenXLog("展示激励广告失败: \(error.localizedDescription)")
        })
    }
    
    /// 显示VIP要求弹窗
    private func showVipRequiredDialog() {
        let alert = UIAlertController(
            title: LocalString("仅VIP可用"),
            message: LocalString("此素材仅VIP用户可用，是否前往订阅？"),
            preferredStyle: .alert
        )
        
        let cancelAction = UIAlertAction(title: LocalString("取消"), style: .cancel, handler: nil)
        let confirmAction = UIAlertAction(title: LocalString("前往订阅"), style: .default) { [weak self] _ in
            let vc = SubscriptionViewController()
            vc.hidesBottomBarWhenPushed = true
            self?.navigationController?.pushViewController(vc, animated: true)
        }
        
        alert.addAction(cancelAction)
        alert.addAction(confirmAction)
        
        present(alert, animated: true)
    }
    
    /// 继续到图片选择流程
    /// - Parameter materialId: 素材ID
    private func proceedToImagePicker(materialId: Int) {
        // 直接跳转到上传页面
        navigateToUploadPage(materialId: materialId)
    }
    
    /// 跳转到上传页面
    /// - Parameter materialId: 素材ID
    private func navigateToUploadPage(materialId: Int) {
        let uploadVC = UploadMaterialViewController(materialId: materialId)
        uploadVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(uploadVC, animated: true)
    }
    
    // MARK: - Image Preview
    
    /// 设置图片预览功能
    private func setupImagePreview() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(imageViewTapped(_:)))
        materialImageView.addGestureRecognizer(tapGesture)
    }
    
    /// 图片点击事件
    @objc private func imageViewTapped(_ gesture: UITapGestureRecognizer) {
        guard let image = materialImageView.image else { return }
        
        // 显示全屏预览
        showFullScreenPreview(image: image)
    }
    
    /// 显示全屏预览
    /// - Parameter image: 要预览的图片
    private func showFullScreenPreview(image: UIImage) {
        let previewVC = ImagePreviewViewController(image: image)
        previewVC.modalPresentationStyle = .fullScreen
        present(previewVC, animated: true)
    }
    
    // MARK: - More Actions
    
    /// 更多按钮点击
    @objc private func moreButtonTapped(_ sender: UIButton) {
        // 根据页面类型显示不同的弹窗
        if pageType == 1 || pageType == 2 { // MaterialDetailPageTypeGenerate || MaterialDetailPageTypeGenerateFromUploading
            // 生成详情模式：显示删除底部弹窗
            showDeleteActionSheet()
        } else {
            // 素材详情模式：显示底部弹窗（举报和屏蔽）
            let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            
            // 举报选项（type: 0）
            let reportAction = UIAlertAction(title: LocalString("举报"), style: .destructive) { [weak self] _ in
                self?.reportMaterialWithType(0) // 0: report
            }
            
            // 屏蔽选项（type: 1）
            let blockAction = UIAlertAction(title: LocalString("屏蔽"), style: .destructive) { [weak self] _ in
                self?.reportMaterialWithType(1) // 1: block
            }
            
            // 取消选项
            let cancelAction = UIAlertAction(title: LocalString("取消"), style: .cancel, handler: nil)
            
            alert.addAction(reportAction)
            alert.addAction(blockAction)
            alert.addAction(cancelAction)
            
            // iPad支持
            if UIDevice.current.userInterfaceIdiom == .pad {
                alert.popoverPresentationController?.sourceView = sender
                alert.popoverPresentationController?.sourceRect = sender.bounds
            }
            
            present(alert, animated: true)
        }
    }
    
    /// 举报素材
    /// - Parameter type: 0=举报, 1=屏蔽
    private func reportMaterialWithType(_ type: Int) {
        // 调用reportMaterial API，参数materialId和type（0:report, 1:block）
        guard materialId > 0 else {
            SVProgressHUD.showError(withStatus: LocalString("素材ID无效"))
            return
        }
        
        let parameters: [String: Any] = [
            "materialId": materialId,
            "type": type
        ]
        
        SVProgressHUD.show()
        
        NetworkManager.shared.POST(MaterialAPI.report, parameters: parameters, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0 else {
                SVProgressHUD.showError(withStatus: LocalString("操作失败"))
                return
            }
            
            // 成功后关闭当前页面，通知列表页移除对应item（对应material_reported）
            // 发送通知，通知列表页移除对应item
            NotificationCenter.kittenXPost(
                Notification.Name("MaterialReportedNotification"),
                object: nil,
                userInfo: ["materialId": self.materialId]
            )
            // 切换到首页tab（索引0）
            if let tabBarController = self.tabBarController,
               let viewControllers = tabBarController.viewControllers,
               viewControllers.count > 0 {
                tabBarController.selectedIndex = 0
            }
            // 关闭当前页面
            self.navigationController?.popViewController(animated: true)
            
        }, failure: { _ in
            // 错误提示由 NetworkManager 自动显示
        })
    }
    
    // MARK: - Delete Action
    
    /// 显示删除底部弹窗
    private func showDeleteActionSheet() {
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        // 删除选项
        let deleteAction = UIAlertAction(title: LocalString("删除"), style: .destructive) { [weak self] _ in
            self?.showDeleteConfirmDialog()
        }
        
        // 取消选项
        let cancelAction = UIAlertAction(title: LocalString("取消"), style: .cancel, handler: nil)
        
        alert.addAction(deleteAction)
        alert.addAction(cancelAction)
        
        // iPad支持
        if UIDevice.current.userInterfaceIdiom == .pad {
            alert.popoverPresentationController?.sourceView = moreButton
            alert.popoverPresentationController?.sourceRect = moreButton.bounds
        }
        
        present(alert, animated: true)
    }
    
    /// 显示删除确认对话框
    private func showDeleteConfirmDialog() {
        let alert = UIAlertController(
            title: LocalString("删除素材"),
            message: LocalString("确定要删除这个素材吗？"),
            preferredStyle: .alert
        )
        
        let confirmAction = UIAlertAction(title: LocalString("确定"), style: .destructive) { [weak self] _ in
            self?.deleteGenerateMaterial()
        }
        
        let cancelAction = UIAlertAction(title: LocalString("取消"), style: .cancel, handler: nil)
        
        alert.addAction(confirmAction)
        alert.addAction(cancelAction)
        
        present(alert, animated: true)
    }
    
    /// 删除生成的素材
    private func deleteGenerateMaterial() {
        guard let createTask = createTask,
              !createTask.createId.isEmpty else {
            SVProgressHUD.showError(withStatus: LocalString("删除失败：素材信息无效"))
            return
        }
        
        let createId = createTask.createId
        
        SVProgressHUD.show()
        
        // DeleteCreateApi，参数ids（多个用,号分隔）
        let parameters: [String: Any] = [
            "ids": createId
        ]
        
        NetworkManager.shared.POST(MaterialAPI.deleteCreate, parameters: parameters, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0 else {
                SVProgressHUD.showError(withStatus: LocalString("删除失败"))
                return
            }
            
            // 删除成功后返回并通知列表刷新
            NotificationCenter.kittenXPost(
                .generateDetailDeleted,
                object: nil,
                userInfo: [GenerateDetailDeletedKeys.createId: createId]
            )
            self.navigationController?.popViewController(animated: true)
            
        }, failure: { _ in
            // 错误提示由 NetworkManager 自动显示
        })
    }
    
    // MARK: - Notifications
    
    /// 设置通知监听
    private func setupNotifications() {
        // 监听收藏状态变化通知（从其他页面返回时更新）
        NotificationCenter.kittenXAddObserver(
            self,
            selector: #selector(handleFavoriteStatusChangedNotification(_:)),
            name: Notification.Name("MaterialDetailFavoriteChangedNotification"),
            object: nil
        )
    }
    
    /// 移除通知监听
    private func removeNotifications() {
        NotificationCenter.kittenXRemoveObserver(self)
    }
    
    /// 处理收藏状态变化通知
    @objc private func handleFavoriteStatusChangedNotification(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let changedMaterialId = userInfo["materialId"] as? Int,
              let isFavorite = userInfo["isFavorite"] as? Bool,
              let model = detailModel,
              changedMaterialId == model.materialId else {
            return
        }
        
        // 更新本地模型和UI（MaterialDetailModel是struct，需要创建新实例）
        var updatedModel = model
        updatedModel.isFavorite = isFavorite
        if let likeCount = userInfo["likeCount"] as? Int {
            updatedModel.favoriteQty = likeCount
        }
        self.detailModel = updatedModel
        // 只更新收藏按钮状态，不重新加载图片
        updateFavoriteButton(with: updatedModel)
    }
}


// MARK: - ImagePreviewViewController

/// 图片全屏预览视图控制器
private class ImagePreviewViewController: UIViewController {
    
    private let previewImage: UIImage
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 3.0
        scrollView.delegate = self
        scrollView.backgroundColor = .black
        return scrollView
    }()
    
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView(image: previewImage)
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        return imageView
    }()
    
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(systemName: "xmark"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        button.layer.cornerRadius = 20
        button.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        return button
    }()
    
    init(image: UIImage) {
        self.previewImage = image
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .black
        
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        scrollView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.lessThanOrEqualToSuperview()
        }
        
        view.addSubview(closeButton)
        closeButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(Margin.margin20)
            make.right.equalToSuperview().offset(-Margin.margin20)
            make.width.height.equalTo(40)
        }
        
        // 双击放大
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(doubleTapGesture(_:)))
        doubleTap.numberOfTapsRequired = 2
        imageView.addGestureRecognizer(doubleTap)
    }
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func doubleTapGesture(_ gesture: UITapGestureRecognizer) {
        if scrollView.zoomScale > scrollView.minimumZoomScale {
            scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
        } else {
            let point = gesture.location(in: imageView)
            let zoomRect = CGRect(x: point.x - 50, y: point.y - 50, width: 100, height: 100)
            scrollView.zoom(to: zoomRect, animated: true)
        }
    }
}

extension ImagePreviewViewController: UIScrollViewDelegate {
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        // 居中显示
        let boundsSize = scrollView.bounds.size
        var frameToCenter = imageView.frame
        
        if frameToCenter.size.width < boundsSize.width {
            frameToCenter.origin.x = (boundsSize.width - frameToCenter.size.width) / 2
        } else {
            frameToCenter.origin.x = 0
        }
        
        if frameToCenter.size.height < boundsSize.height {
            frameToCenter.origin.y = (boundsSize.height - frameToCenter.size.height) / 2
        } else {
            frameToCenter.origin.y = 0
        }
        
        imageView.frame = frameToCenter
    }
}
