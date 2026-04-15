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
import Photos
import AVFoundation
import AVKit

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
    
    /// 视频容器（fl_video_container）
    private lazy var videoContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        view.isHidden = true // 初始隐藏
        return view
    }()
    
    /// 视频播放器（VideoView）
    private var videoPlayer: AVPlayer?
    
    /// 视频播放器图层
    private var videoPlayerLayer: AVPlayerLayer?
    
    /// 当前视频URL（mCurrentVideoUrl）
    private var currentVideoUrl: String?
    
    /// 是否已切换到视频显示（mHasSwitchedToVideo）
    private var hasSwitchedToVideo: Bool = false
    
    /// 记录进入后台前是否正在播放
    private var wasPlayingBeforeBackground: Bool = false
    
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
        // 默认使用项目常用的紫色渐变（从左到右：#8809F4、#EE22FD、#FFB28A）
        button.gradientColors = [
            UIColor.hex(0x8809F4),
            UIColor.hex(0xEE22FD),
            UIColor.hex(0xFFB28A)
        ]
        button.cornerRadius = 25.0 // 圆角25
        return button
    }()
    
    /// 保存到相册按钮（生成详情模式显示）
    private lazy var saveToAlbumButton: GradientButton = {
        let button = GradientButton()
        button.setTitle(LocalString("保存到相册"), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.bold(17) // 17sp, bold
        // 渐变颜色：项目常用的紫色渐变（从左到右：#8809F4、#EE22FD、#FFB28A）
        button.gradientColors = [
            UIColor.hex(0x8809F4),
            UIColor.hex(0xEE22FD),
            UIColor.hex(0xFFB28A)
        ]
        button.cornerRadius = 25.0 // 圆角25
        button.addTarget(self, action: #selector(saveToAlbumButtonTapped(_:)), for: .touchUpInside)
        button.isHidden = true // 初始状态隐藏，根据pageType在updateUI中显示/隐藏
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
        
        currentVideoUrl = nil
        hasSwitchedToVideo = false
        wasPlayingBeforeBackground = false
        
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
        view.bringSubviewToFront(saveToAlbumButton)
        view.bringSubviewToFront(generateButton)
        
        // 确保视图层级正确：materialImageView作为背景，videoContainer在materialImageView之上（如果需要），按钮在最上层
        if !videoContainer.isHidden {
            // 如果视频容器显示，确保它在materialImageView之上
            view.insertSubview(videoContainer, aboveSubview: materialImageView)
        }
        
        // 如果视频容器可见且视频暂停，恢复播放（从其他页面返回时）
        // 注意：应用从后台回到前台时的恢复由 applicationWillEnterForeground 处理
        if let player = videoPlayer, !videoContainer.isHidden, player.rate == 0.0 {
            player.play()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 页面消失时暂停视频播放
        videoPlayer?.pause()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 更新视频播放器图层frame
        if let playerLayer = videoPlayerLayer {
            playerLayer.frame = videoContainer.bounds
        }
    }
    
    deinit {
        // 移除应用状态通知监听
        NotificationCenter.default.removeObserver(self, name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIApplication.willEnterForegroundNotification, object: nil)
        
        // 清理视频播放器
        if let player = videoPlayer {
            NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)
            player.pause()
            videoPlayer = nil
        }
        if let playerLayer = videoPlayerLayer {
            playerLayer.removeFromSuperlayer()
            videoPlayerLayer = nil
        }
        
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
        
        // 视频播放器容器（fl_video_container，初始隐藏）
        view.addSubview(videoContainer)
        videoContainer.snp.makeConstraints { make in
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
            make.width.height.equalTo(45) // 大小45*45
        }
        
        // 添加底部容器
        view.addSubview(bottomContainer)
        bottomContainer.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-30) // marginBottom 30dp
            make.height.equalTo(200)
        }
        
        // 添加生成按钮（在底部容器中）
        // 素材详情模式：在最底部；生成详情模式：在保存到相册按钮上方
        bottomContainer.addSubview(generateButton)
        generateButton.snp.makeConstraints { make in
            make.left.right.equalTo(bottomContainer).inset(30) // marginHorizontal 30dp
            make.height.equalTo(50) // 高度50
        }
        
        // 添加收藏按钮（在底部容器中，生成按钮上方，素材详情模式显示）
        bottomContainer.addSubview(favoriteButton)
        favoriteButton.snp.makeConstraints { make in
            make.left.right.equalTo(bottomContainer).inset(30) // marginHorizontal 30dp
            make.bottom.equalTo(generateButton.snp.top).offset(-20) // marginBottom 20dp（相对于生成按钮）
            make.height.equalTo(50) // 高度50
        }
        
        // 添加保存到相册按钮（在底部容器中，生成详情模式显示）
        // 生成详情模式：在最底部；素材详情模式：隐藏
        bottomContainer.addSubview(saveToAlbumButton)
        saveToAlbumButton.snp.makeConstraints { make in
            make.left.right.equalTo(bottomContainer).inset(30) // marginHorizontal 30dp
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
        // 根据页面类型显示/隐藏按钮并调整布局
        if pageType == 0 {
            // 素材详情模式：显示点赞按钮，隐藏保存到相册按钮
            favoriteButton.isHidden = false
            saveToAlbumButton.isHidden = true
            
            // 生成按钮在最底部
            generateButton.snp.remakeConstraints { make in
                make.left.right.equalTo(bottomContainer).inset(30) // marginHorizontal 30dp
                make.bottom.equalTo(bottomContainer).offset(-20) // marginBottom 20dp（距离底部容器底部20dp）
                make.height.equalTo(50) // 高度50
            }
            
            // 生成按钮使用项目常用的紫色渐变（从左到右：#8809F4、#EE22FD、#FFB28A）
            generateButton.gradientColors = [
                UIColor.hex(0x8809F4),
                UIColor.hex(0xEE22FD),
                UIColor.hex(0xFFB28A)
            ]
            generateButton.backgroundColor = .clear
            
            // 更新收藏按钮（显示图标和数量）
            updateFavoriteButton(with: model)
        } else {
            // 生成详情模式：隐藏点赞按钮，显示保存到相册按钮
            favoriteButton.isHidden = true
            saveToAlbumButton.isHidden = false
            
            // 保存到相册按钮在最底部
            saveToAlbumButton.snp.remakeConstraints { make in
                make.left.right.equalTo(bottomContainer).inset(30) // marginHorizontal 30dp
                make.bottom.equalTo(bottomContainer).offset(-20) // marginBottom 20dp（距离底部容器底部20dp）
                make.height.equalTo(50) // 高度50
            }
            
            // 生成按钮在保存到相册按钮上方
            generateButton.snp.remakeConstraints { make in
                make.left.right.equalTo(bottomContainer).inset(30) // marginHorizontal 30dp
                make.bottom.equalTo(saveToAlbumButton.snp.top).offset(-20) // marginBottom 20dp（相对于保存到相册按钮）
                make.height.equalTo(50) // 高度50
            }
            
            // 生成按钮改为黑色半透明背景（#000000 50%不透明度）
            // 隐藏渐变层，使用纯色背景
            generateButton.gradientColors = []
            generateButton.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        }
        
        // 更新生成按钮标题
        let generateTitle = String(format: LocalString("生成(%d金币)"), model.generatePrice)
        generateButton.setTitle(generateTitle, for: .normal)
        
        // 根据页面类型决定显示内容
        // 生成详情模式：优先使用createTask的videoUrl或imageUrl（生成结果）
        // 素材详情模式：使用detailModel.materialUrl（原素材）
        let shouldCheckVideoMode = (pageType == 1 || pageType == 2) // 生成详情模式
        
        var displayVideoUrl: String?
        var displayImageUrl: String?
        var isVideoType = false
        
        if shouldCheckVideoMode, let createTask = createTask {
            // 生成详情模式：优先使用createTask的URL
            // 判断是否是视频类型：如果有videoUrl就是视频类型
            if !createTask.videoUrl.isEmpty {
                displayVideoUrl = createTask.videoUrl
                isVideoType = true
            }
            // 无论是否有videoUrl，都使用imageUrl作为封面
            if !createTask.imageUrl.isEmpty {
                displayImageUrl = createTask.imageUrl
            }
        }
        
        // 如果createTask没有URL，或者不是生成详情模式，使用detailModel的URL
        if displayVideoUrl == nil && displayImageUrl == nil {
            if shouldCheckVideoMode && model.materialMode == 2 && !model.materialUrl.isEmpty {
                displayVideoUrl = model.materialUrl
                isVideoType = true
            } else if !model.materialUrl.isEmpty {
                displayImageUrl = model.materialUrl
            }
        }
        
        // 显示逻辑：
        // 1. 如果是视频类型：先显示封面imageUrl，如果videoUrl有值，接着加载播放videoUrl内容
        // 2. 非视频类型：直接显示封面imageUrl
        if isVideoType, let videoUrl = displayVideoUrl, !videoUrl.isEmpty {
            // 视频类型，先显示封面图（imageUrl），等视频加载完成后再显示视频
            materialImageView.isHidden = false
            videoContainer.isHidden = true
            
            // 先显示封面图（imageUrl）
            if let imageUrl = displayImageUrl, !imageUrl.isEmpty {
                let coverUrl = URL(string: imageUrl)
                materialImageView.sd_setImage(
                    with: coverUrl,
                    placeholderImage: UIImage(named: "image_error_ic"),
                    options: [.retryFailed, .scaleDownLargeImages],
                    context: [.storeCacheType: SDImageCacheType.all.rawValue]
                )
            } else {
                // 如果没有封面图，显示占位图
                materialImageView.image = UIImage(named: "image_error_ic")
            }
            
            // 如果视频URL和当前加载的相同，不重复设置
            if currentVideoUrl != videoUrl {
                currentVideoUrl = videoUrl
                hasSwitchedToVideo = false
                // 准备视频播放（加载完成后会自动切换到视频显示）
                prepareVideoDisplay()
            }
        } else if let imageUrl = displayImageUrl, !imageUrl.isEmpty {
            // 非视频类型，直接显示封面imageUrl
            materialImageView.isHidden = false
            videoContainer.isHidden = true
            
            let url = URL(string: imageUrl)
            materialImageView.sd_setImage(
                with: url,
                placeholderImage: UIImage(named: "image_error_ic"),
                options: [.retryFailed, .scaleDownLargeImages],
                context: [.storeCacheType: SDImageCacheType.all.rawValue]
            )
        } else {
            // 没有URL，使用原素材URL作为fallback
            materialImageView.isHidden = false
            videoContainer.isHidden = true
            loadMaterialImage(url: model.materialUrl)
        }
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
            // 与充值页面保持一致：从接口获取剩余次数并拼接展示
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
                            self?.showRewardedAdForRecharge(materialId: materialId)
                        }
                    )
                }
            }, failure: { [weak self] _ in
                // 获取剩余次数失败时，按0次展示（与Hot页逻辑一致）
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
                            self?.showRewardedAdForRecharge(materialId: materialId)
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
            // 切换到第三个tab（订阅页面，索引2）
            if let tabBarController = self?.tabBarController,
               let viewControllers = tabBarController.viewControllers,
               viewControllers.count > 2 {
                tabBarController.selectedIndex = 2 // 第三个tab索引为2
            }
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
    
    /// 保存到相册按钮点击
    @objc private func saveToAlbumButtonTapped(_ sender: UIButton) {
        // 从CreateTask获取videoUrl或imageUrl（生成详情模式）
        var saveUrl: String?
        var isVideo = false
        
        if pageType == 1 || pageType == 2 {
            // 生成详情模式：优先使用CreateTask的videoUrl，其次使用imageUrl
            if let createTask = createTask {
                if !createTask.videoUrl.isEmpty {
                    saveUrl = createTask.videoUrl
                    isVideo = true
                } else if !createTask.imageUrl.isEmpty {
                    saveUrl = createTask.imageUrl
                    isVideo = false
                } else {
                    // 如果CreateTask没有URL，尝试从detailModel获取
                    saveUrl = detailModel?.materialUrl
                    isVideo = (detailModel?.materialMode == 2)
                }
            }
        } else {
            // 素材详情模式：使用materialUrl（但这种情况不应该显示保存按钮）
            saveUrl = detailModel?.materialUrl
            isVideo = (detailModel?.materialMode == 2)
        }
        
        guard let url = saveUrl, !url.isEmpty else {
            SVProgressHUD.showError(withStatus: LocalString("URL无效"))
            return
        }
        
        // 如果还没有确定是视频，通过检查URL或当前显示状态来判断
        var finalIsVideo = isVideo
        if !finalIsVideo {
            // 方法1: 检查当前显示的是否是视频（最准确的方法）
            if !videoContainer.isHidden {
                finalIsVideo = true
            } else {
                // 方法2: 检查URL的扩展名或路径
                let urlLower = url.lowercased()
                if urlLower.contains(".mp4") || urlLower.contains(".mov") ||
                   urlLower.contains(".avi") || urlLower.contains("video") {
                    finalIsVideo = true
                }
            }
        }
        
        SVProgressHUD.show(withStatus: LocalString("保存中..."))
        
        if finalIsVideo {
            // 保存视频
            saveVideoToAlbum(url: url)
        } else {
            // 保存图片
            saveImageToAlbum(url: url)
        }
    }
    
    /// 保存图片到相册
    /// - Parameter url: 图片URL
    private func saveImageToAlbum(url: String) {
        guard let imageURL = URL(string: url) else {
            SVProgressHUD.dismiss()
            SVProgressHUD.showError(withStatus: LocalString("URL无效"))
            return
        }
        
        SDWebImageManager.shared.loadImage(
            with: imageURL,
            options: [.retryFailed],
            progress: nil
        ) { [weak self] image, data, error, cacheType, finished, imageURL in
            guard let self = self else { return }
            SVProgressHUD.dismiss()
            
            if let image = image, finished {
                // 请求相册权限
                PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
                    DispatchQueue.main.async {
                        if status == .authorized || status == .limited {
                            // 保存图片到相册
                            UIImageWriteToSavedPhotosAlbum(image, self, #selector(self.image(_:didFinishSavingWithError:contextInfo:)), nil)
                        } else {
                            SVProgressHUD.showError(withStatus: LocalString("需要相册访问权限才能保存图片"))
                        }
                    }
                }
            } else {
                SVProgressHUD.showError(withStatus: LocalString("保存失败"))
            }
        }
    }
    
    /// 保存视频到相册
    /// - Parameter url: 视频URL
    private func saveVideoToAlbum(url: String) {
        guard let videoURL = URL(string: url) else {
            SVProgressHUD.dismiss()
            SVProgressHUD.showError(withStatus: LocalString("视频URL无效"))
            return
        }
        
        // 检查相册访问权限
        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        if status == .notDetermined {
            // 请求权限
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { [weak self] newStatus in
                DispatchQueue.main.async {
                    if newStatus == .authorized || newStatus == .limited {
                        self?.downloadAndSaveVideo(url: videoURL)
                    } else {
                        SVProgressHUD.dismiss()
                        SVProgressHUD.showError(withStatus: LocalString("需要相册访问权限才能保存视频"))
                    }
                }
            }
        } else if status == .authorized || status == .limited {
            // 已有权限，直接下载和保存
            downloadAndSaveVideo(url: videoURL)
        } else {
            // 权限被拒绝
            SVProgressHUD.dismiss()
            SVProgressHUD.showError(withStatus: LocalString("需要相册访问权限才能保存视频"))
        }
    }
    
    /// 下载并保存视频到相册
    /// - Parameter url: 视频URL
    private func downloadAndSaveVideo(url: URL) {
        SVProgressHUD.show(withStatus: LocalString("保存中..."))
        
        let downloadTask = URLSession.shared.downloadTask(with: url) { [weak self] location, response, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    SVProgressHUD.dismiss()
                    SVProgressHUD.showError(withStatus: LocalString("下载视频失败"))
                    KittenXError("下载视频失败: \(error.localizedDescription)")
                }
                return
            }
            
            guard let location = location else {
                DispatchQueue.main.async {
                    SVProgressHUD.dismiss()
                    SVProgressHUD.showError(withStatus: LocalString("下载视频失败"))
                }
                return
            }
            
            // 将临时文件复制到持久位置（Documents目录）
            let fileManager = FileManager.default
            guard let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
                DispatchQueue.main.async {
                    SVProgressHUD.dismiss()
                    SVProgressHUD.showError(withStatus: LocalString("保存失败"))
                }
                return
            }
            
            let fileName = "video_\(Int(Date().timeIntervalSince1970))_\(arc4random() % 10000).mp4"
            let destinationURL = documentsDirectory.appendingPathComponent(fileName)
            
            do {
                // 如果目标文件已存在，先删除
                if fileManager.fileExists(atPath: destinationURL.path) {
                    try fileManager.removeItem(at: destinationURL)
                }
                // 复制文件
                try fileManager.copyItem(at: location, to: destinationURL)
                
                // 保存视频到相册
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: destinationURL)
                }, completionHandler: { success, error in
                    // 清理临时文件
                    try? fileManager.removeItem(at: destinationURL)
                    
                    DispatchQueue.main.async {
                        SVProgressHUD.dismiss()
                        if success {
                            SVProgressHUD.showSuccess(withStatus: LocalString("保存成功"))
                        } else {
                            let errorMsg = error?.localizedDescription ?? LocalString("保存失败")
                            SVProgressHUD.showError(withStatus: errorMsg)
                            if let error = error {
                                KittenXError("保存视频失败: \(error.localizedDescription)")
                            }
                        }
                    }
                })
            } catch {
                DispatchQueue.main.async {
                    SVProgressHUD.dismiss()
                    SVProgressHUD.showError(withStatus: LocalString("保存失败"))
                    KittenXError("复制视频文件失败: \(error.localizedDescription)")
                }
            }
        }
        
        downloadTask.resume()
    }
    
    /// 图片保存完成回调
    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            SVProgressHUD.showError(withStatus: LocalString("保存失败"))
            KittenXError("保存图片失败: \(error.localizedDescription)")
        } else {
            SVProgressHUD.showSuccess(withStatus: LocalString("保存成功"))
        }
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
        
        // 监听应用进入后台和回到前台的通知
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationDidEnterBackground(_:)),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillEnterForeground(_:)),
            name: UIApplication.willEnterForegroundNotification,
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
    
    // MARK: - Application State
    
    /// 应用进入后台
    @objc private func applicationDidEnterBackground(_ notification: Notification) {
        // 记录进入后台前的播放状态
        if let player = videoPlayer {
            wasPlayingBeforeBackground = (player.rate > 0.0)
            if wasPlayingBeforeBackground {
                player.pause()
                KittenXLog("[MaterialDetailViewController] 应用进入后台，暂停视频播放")
            }
        }
    }
    
    /// 应用回到前台
    @objc private func applicationWillEnterForeground(_ notification: Notification) {
        // 如果进入后台前正在播放，则恢复播放
        if let player = videoPlayer, wasPlayingBeforeBackground, !videoContainer.isHidden {
            // 延迟一点再恢复播放，确保应用完全激活
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                guard let self = self, let player = self.videoPlayer, !self.videoContainer.isHidden else { return }
                player.play()
                KittenXLog("[MaterialDetailViewController] 应用回到前台，恢复视频播放")
            }
        }
        wasPlayingBeforeBackground = false
    }
    
    // MARK: - Video Playback
    
    /// 准备视频显示
    private func prepareVideoDisplay() {
        guard let videoUrlString = currentVideoUrl, !videoUrlString.isEmpty else {
            return
        }
        
        // 清理旧的播放器
        if let player = videoPlayer {
            NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)
            player.pause()
            videoPlayer = nil
        }
        if let playerLayer = videoPlayerLayer {
            playerLayer.removeFromSuperlayer()
            videoPlayerLayer = nil
        }
        
        // 创建AVPlayer
        guard let videoURL = URL(string: videoUrlString) else {
            KittenXError("[MaterialDetailViewController] 视频URL无效: \(videoUrlString)")
            return
        }
        
        let playerItem = AVPlayerItem(url: videoURL)
        let player = AVPlayer(playerItem: playerItem)
        self.videoPlayer = player
        
        // 创建AVPlayerLayer
        let playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspectFill // centerCrop效果
        videoContainer.layer.addSublayer(playerLayer)
        self.videoPlayerLayer = playerLayer
        
        // 设置图层frame（在viewDidLayoutSubviews中更新）
        view.setNeedsLayout()
        
        // 监听播放完成，实现循环播放
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(videoDidPlayToEnd(_:)),
            name: .AVPlayerItemDidPlayToEndTime,
            object: playerItem
        )
        
        // 监听播放状态，当视频准备好后切换到视频显示
        playerItem.addObserver(self, forKeyPath: "status", options: [.new], context: nil)
        
        // 延迟一点再开始播放，确保设置完成
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            guard let self = self, let player = self.videoPlayer, self.currentVideoUrl != nil else { return }
            player.play()
            KittenXLog("[MaterialDetailViewController] 视频开始播放: \(videoUrlString)")
        }
    }
    
    /// 监听播放状态变化
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "status" {
            guard let playerItem = object as? AVPlayerItem else { return }
            
            if playerItem.status == .readyToPlay {
                // 视频准备好后，切换到视频显示
                if !hasSwitchedToVideo {
                    hasSwitchedToVideo = true
                    materialImageView.isHidden = true
                    videoContainer.isHidden = false
                    KittenXLog("[MaterialDetailViewController] 切换到视频显示")
                }
                // 移除观察者
                playerItem.removeObserver(self, forKeyPath: "status")
            } else if playerItem.status == .failed {
                KittenXError("[MaterialDetailViewController] 视频加载失败: \(playerItem.error?.localizedDescription ?? "未知错误")")
                // 移除观察者
                playerItem.removeObserver(self, forKeyPath: "status")
            }
        } else {
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
        }
    }
    
    /// 视频播放完成，循环播放
    @objc private func videoDidPlayToEnd(_ notification: Notification) {
        if let player = videoPlayer {
            // 重新开始播放（seekTo(0) + start()）
            player.seek(to: .zero)
            player.play()
            KittenXLog("[MaterialDetailViewController] 视频循环播放")
        }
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
