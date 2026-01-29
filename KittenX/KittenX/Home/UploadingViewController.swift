//
//  UploadingViewController.swift
//  KittenX
//
//  上传中页面（仿照安卓 UploadingActivity）
//

import UIKit
import SnapKit
import SDWebImage
import ObjectiveC

/// 上传中页面
/// 显示上传进度，处理图片上传和生成任务提交
class UploadingViewController: BaseViewController {
    
    // MARK: - Constants
    
    private static let kPollingInterval: TimeInterval = 5.0 // 5秒轮询一次
    private static let kMaxPollingFailCount: Int = 3 // 最多连续失败3次
    
    // MARK: - Properties
    
    /// 素材ID
    private let materialId: Int
    
    /// 从历史记录生成时的参数
    private let createIds: String?
    private let uploadedImagePath: String?
    
    /// 模板图片URL（用于显示）
    var templateImageUrl: String?
    
    // MARK: - UI Elements
    
    /// 标题标签 "创建灵感中..."
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("灵感创建中...")
        label.textColor = .white
        label.font = UIFont.bold(18) // 18sp bold
        label.textAlignment = .center
        return label
    }()
    
    /// 上传的图片（左侧）
    private lazy var uploadedImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill // centerCrop
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 10 // bg_image_rounded圆角
        imageView.layer.masksToBounds = true
        return imageView
    }()
    
    /// 模板图片（右侧）
    private lazy var templateImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill // centerCrop
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 10 // bg_image_rounded圆角
        imageView.layer.masksToBounds = true
        return imageView
    }()
    
    /// 箭头图标
    private lazy var arrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_photo_arrow")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 进度步骤指示器（5个小方块）
    private lazy var progressStepsContainer: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 进度步骤视图数组
    private var progressStepViews: [UIView] = []
    
    /// 进度条
    private lazy var progressView: UIProgressView = {
        let progressView = UIProgressView(progressViewStyle: .default)
        progressView.progressTintColor = .clear // 设置为透明，使用渐变层显示
        progressView.trackTintColor = UIColor(white: 0.3, alpha: 1.0)
        progressView.layer.cornerRadius = 2 // 高度4，圆角2
        progressView.layer.masksToBounds = true
        progressView.progress = 0.0
        
        // 创建渐变层
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.hex(0xAF83F3).cgColor,
            UIColor.hex(0xEA30E4).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.cornerRadius = 2
        // 插入到第1层（在背景色之上），确保背景色能显示
        progressView.layer.insertSublayer(gradientLayer, at: 1)
        
        // 保存渐变层引用
        self.progressGradientLayer = gradientLayer
        
        return progressView
    }()
    
    /// 队列信息标签
    private lazy var queueInfoLabel: UILabel = {
        let label = UILabel()
        label.text = ""
        label.textColor = UIColor.hex(0x999999) // uploading_queue_text
        label.font = UIFont.regular(12) // 12sp
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()
    
    /// VIP加速按钮
    private lazy var vipButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("开通会员加速生成"))
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.regular(16) // 16sp
        button.cornerRadius = 25 // 圆角25
        button.buttonHeight = 50 // 高度50
        // 设置渐变颜色：#8809F4 -> #EE22FD -> #FFB28A
        button.gradientColors = [
            UIColor.hex(0x8809F4),
            UIColor.hex(0xEE22FD),
            UIColor.hex(0xFFB28A)
        ]
        button.addTarget(self, action: #selector(vipButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 移到后台按钮的背景view（用于显示渐变边框效果）
    private lazy var backgroundButtonBorderView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 26 // 比按钮大1，圆角也要大1
        view.layer.masksToBounds = true
        
        // 设置渐变背景
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.hex(0x8809F4).cgColor,
            UIColor.hex(0xEE22FD).cgColor,
            UIColor.hex(0xFFB28A).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.cornerRadius = 26
        view.layer.insertSublayer(gradientLayer, at: 0)
        
        // 保存gradientLayer引用以便在layoutSubviews中更新frame
        objc_setAssociatedObject(view, &AssociatedKeys.gradientLayer, gradientLayer, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        
        return view
    }()
    
    /// 移到后台按钮
    private lazy var backgroundButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("列入后台"), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.regular(16) // 16sp
        button.backgroundColor = .black // 背景色黑色
        button.layer.cornerRadius = 25 // 圆角25
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(backgroundButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    // 用于存储gradientLayer的关联key
    private struct AssociatedKeys {
        static var gradientLayer = "gradientLayer"
        static var progressGradientLayer = "progressGradientLayer"
    }
    
    /// 进度条渐变层
    private var progressGradientLayer: CAGradientLayer?
    
    // MARK: - Polling Related
    
    /// 轮询定时器
    private var pollingTimer: Timer?
    
    /// 是否正在轮询
    private var isPolling: Bool = false
    
    /// 轮询失败计数
    private var pollingFailCount: Int = 0
    
    // MARK: - Progress Steps Animation Related
    
    /// 进度点动画定时器
    private var progressStepsAnimationTimer: Timer?
    
    /// 当前动画步骤索引
    private var currentAnimatedStepIndex: Int = 0
    
    // MARK: - State
    
    /// 是否已取消
    private var isCancelled: Bool = false
    
    // MARK: - Initialization
    
    /// 初始化上传中页面（需要上传图片）
    /// - Parameters:
    ///   - materialId: 素材ID
    ///   - image: 要上传的图片
    convenience init(materialId: Int, image: UIImage) {
        // UploadingActivity不再处理上传，只处理轮询
        // 如果传入了image，说明流程错误，应该使用createIds初始化
        self.init(materialId: materialId, image: nil, createIds: nil, uploadedImagePath: nil, templateImageUrl: nil)
    }
    
    /// 初始化上传中页面（从历史记录生成，直接进入轮询）
    /// - Parameters:
    ///   - materialId: 素材ID
    ///   - image: 图片（可选，用于显示）
    ///   - createIds: 生成任务ID（多个用逗号分隔）
    ///   - uploadedImagePath: 已上传的图片路径（用于显示）
    ///   - templateImageUrl: 模板图片URL（用于显示）
    init(materialId: Int, image: UIImage?, createIds: String?, uploadedImagePath: String?, templateImageUrl: String?) {
        self.materialId = materialId
        self.createIds = createIds
        self.uploadedImagePath = uploadedImagePath
        self.templateImageUrl = templateImageUrl
        self.isCancelled = false
        self.isPolling = false
        self.pollingFailCount = 0
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.title = LocalString("创建灵感中...")
        // 使用bg_login作为背景
        if let bgLogin = UIImage(named: "bg_login") {
            self.view.backgroundColor = UIColor(patternImage: bgLogin)
        } else {
            self.view.backgroundColor = .black
        }
        self.progressStepViews = []
        setupUI()
        
        // UploadingActivity只处理轮询，上传在PhotoUploadActivity中完成
        // 如果传入了createIds，直接开始轮询
        if let createIds = self.createIds, !createIds.isEmpty {
            startPolling()
        } else {
            // 如果没有createIds，说明流程异常，返回上一页
            KittenXError("UploadingViewController初始化时没有createIds，流程异常")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // 更新退到后台按钮背景view的渐变层frame
        if let gradientLayer = objc_getAssociatedObject(backgroundButtonBorderView, &AssociatedKeys.gradientLayer) as? CAGradientLayer {
            gradientLayer.frame = backgroundButtonBorderView.bounds
        }
        
        // 更新进度条渐变层的frame
        updateProgressGradientLayer()
    }
    
    /// 更新进度条渐变层的frame
    private func updateProgressGradientLayer() {
        guard let gradientLayer = progressGradientLayer else {
            return
        }
        
        let bounds = progressView.bounds
        let progress = CGFloat(progressView.progress)
        
        // 计算进度部分的rect（根据进度值计算宽度）
        // UIProgressView 内部有 padding，通常左右各 2pt
        let padding: CGFloat = 2
        let trackWidth = bounds.width - padding * 2
        let progressWidth = trackWidth * progress
        
        let progressRect = CGRect(
            x: padding,
            y: 0,
            width: progressWidth,
            height: bounds.height
        )
        
        // 渐变层只覆盖进度部分
        gradientLayer.frame = progressRect
        gradientLayer.cornerRadius = 2
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        bringBackButtonToFront()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopPolling()
    }
    
    deinit {
        // 清理操作（deinit 中可以直接调用，不需要主线程）
        stopPolling()
        stopProgressStepsAnimation()
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        // 标题栏（高度60dp，marginTop 30dp，paddingHorizontal 16dp，文字18sp bold，居中）
        // iPad上增加顶部间距
        let topMargin: CGFloat = Device.isiPad ? 50 : 30
        let titleBar = UIView()
        titleBar.backgroundColor = .clear
        view.addSubview(titleBar)
        
        titleBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(topMargin)
            make.left.right.equalToSuperview()
            make.height.equalTo(60)
        }
        
        titleBar.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.left.right.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16))
        }
        
        // 主要内容区域（marginTop 60dp，paddingHorizontal 20dp，paddingTop 40dp）
        // iPad上增加左右边距，使内容居中显示
        let horizontalPadding: CGFloat = Device.isiPad ? 60 : 20
        let topPadding: CGFloat = Device.isiPad ? 60 : 40
        let contentView = UIView()
        view.addSubview(contentView)
        
        contentView.snp.makeConstraints { make in
            make.top.equalTo(titleBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
        
        // 三个图片区域（水平排列，居中）
        // iPad上限制最大宽度，使内容居中
        let imagesContainer = UIView()
        contentView.addSubview(imagesContainer)
        
        if Device.isiPad {
            // iPad上限制最大宽度并居中
            imagesContainer.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(topPadding)
                make.centerX.equalToSuperview()
                make.width.lessThanOrEqualTo(600) // 限制最大宽度
                make.left.greaterThanOrEqualToSuperview().offset(horizontalPadding)
                make.right.lessThanOrEqualToSuperview().offset(-horizontalPadding)
                make.height.greaterThanOrEqualTo(260)
            }
        } else {
            imagesContainer.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(topPadding)
                make.left.right.equalToSuperview().inset(UIEdgeInsets(top: 0, left: horizontalPadding, bottom: 0, right: horizontalPadding))
                make.height.greaterThanOrEqualTo(260)
            }
        }
        
        // 上传的图片（左侧，100x100dp，marginStart 15dp，marginEnd 5dp，背景bg_image_rounded）
        // 使用bg_image_rounded作为背景，实际图片显示在上面
        let uploadedImageContainer = UIView()
        if let bgImageRounded = UIImage(named: "bg_image_rounded") {
            uploadedImageContainer.backgroundColor = UIColor(patternImage: bgImageRounded)
        } else {
            uploadedImageContainer.backgroundColor = UIColor(white: 0.2, alpha: 1.0)
        }
        uploadedImageContainer.layer.cornerRadius = 10 // bg_image_rounded圆角
        uploadedImageContainer.layer.masksToBounds = true
        imagesContainer.addSubview(uploadedImageContainer)
        
        uploadedImageContainer.addSubview(uploadedImageView)
        uploadedImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 箭头图标（中间，75x75dp，icon_photo_arrow）
        imagesContainer.addSubview(arrowImageView)
        
        // 模板图片（右侧，175x220dp，marginStart 5dp，marginEnd 15dp，背景bg_image_rounded）
        // 使用bg_image_rounded作为背景，实际图片显示在上面
        let templateImageContainer = UIView()
        if let bgImageRoundedTemplate = UIImage(named: "bg_image_rounded") {
            templateImageContainer.backgroundColor = UIColor(patternImage: bgImageRoundedTemplate)
        } else {
            templateImageContainer.backgroundColor = UIColor(white: 0.2, alpha: 1.0)
        }
        templateImageContainer.layer.cornerRadius = 10 // bg_image_rounded圆角
        templateImageContainer.layer.masksToBounds = true
        imagesContainer.addSubview(templateImageContainer)
        
        templateImageContainer.addSubview(templateImageView)
        templateImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 左边图片：底部对齐，左边与父视图对齐，固定尺寸116*116
        uploadedImageContainer.snp.makeConstraints { make in
            make.left.equalToSuperview() // 左边与父视图对齐
            make.bottom.equalToSuperview() // 底部对齐
            make.width.height.equalTo(116) // 固定尺寸116*116
        }
        
        // 箭头图标：放到左边图片的上方，x轴对齐（centerX与左边图片的centerX对齐）
        arrowImageView.snp.makeConstraints { make in
            make.centerX.equalTo(uploadedImageContainer.snp.centerX) // x轴对齐（与左边图片中心X轴对齐）
            make.bottom.equalTo(uploadedImageContainer.snp.top) // 放在左边图片的上方（底部对齐到左边图片的顶部）
            make.width.height.equalTo(75) // 75x75dp
        }
        
        // 右边图片：固定尺寸205*260，底部对齐，右边无间距
        templateImageContainer.snp.makeConstraints { make in
            make.right.equalToSuperview() // 右边无间距
            make.bottom.equalToSuperview() // 底部对齐
            make.width.equalTo(205) // 固定宽度205
            make.height.equalTo(260) // 固定高度260
        }
        
        // 设置图片内容
        setupImages()
        
        // 进度步骤容器已隐藏（去掉闪烁的进度提示）
        progressStepsContainer.isHidden = true
        
        // 进度条（CustomProgressBar，高度4dp，marginHorizontal 50dp，marginTop 80dp）
        // iPad上增加左右边距
        let progressHorizontalMargin: CGFloat = Device.isiPad ? 100 : 50
        contentView.addSubview(progressView)
        
        if Device.isiPad {
            // iPad上限制最大宽度并居中
            progressView.snp.makeConstraints { make in
                make.top.equalTo(imagesContainer.snp.bottom).offset(80)
                make.centerX.equalToSuperview()
                make.width.lessThanOrEqualTo(500) // 限制最大宽度
                make.left.greaterThanOrEqualToSuperview().offset(progressHorizontalMargin)
                make.right.lessThanOrEqualToSuperview().offset(-progressHorizontalMargin)
                make.height.equalTo(4)
            }
        } else {
            progressView.snp.makeConstraints { make in
                make.top.equalTo(imagesContainer.snp.bottom).offset(80)
                make.left.right.equalToSuperview().inset(UIEdgeInsets(top: 0, left: progressHorizontalMargin, bottom: 0, right: progressHorizontalMargin))
                make.height.equalTo(4)
            }
        }
        
        // 队列信息标签（文字12sp，颜色#999999，marginTop 16dp，居中）
        contentView.addSubview(queueInfoLabel)
        
        queueInfoLabel.snp.makeConstraints { make in
            make.top.equalTo(progressView.snp.bottom).offset(16) // marginTop 16dp
            make.centerX.equalToSuperview()
        }
        
        // 占位View（layout_weight=1，用于撑开空间）
        let spacerView = UIView()
        contentView.addSubview(spacerView)
        
        spacerView.snp.makeConstraints { make in
            make.top.equalTo(queueInfoLabel.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.greaterThanOrEqualTo(1)
        }
        
        // 底部按钮区域（marginTop 100dp，marginBottom 20dp）
        let buttonsContainer = UIView()
        contentView.addSubview(buttonsContainer)
        
        buttonsContainer.snp.makeConstraints { make in
            make.top.equalTo(spacerView.snp.bottom).offset(100) // marginTop 100dp
            make.left.right.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-20) // marginBottom 20dp
        }
        
        // 根据用户VIP状态显示/隐藏VIP按钮
        let isVip = UserInfoManager.shared.isVip()
        vipButton.isHidden = isVip
        
        buttonsContainer.addSubview(vipButton)
        vipButton.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.right.equalToSuperview()
            make.height.equalTo(50) // 高度50
        }
        
        // 退到后台按钮的背景view（渐变边框效果）
        buttonsContainer.addSubview(backgroundButtonBorderView)
        backgroundButtonBorderView.snp.makeConstraints { make in
            make.top.equalTo(vipButton.snp.bottom).offset(12) // marginTop 12dp
            make.left.right.equalToSuperview()
            make.height.equalTo(52) // 比按钮高2（上下各多1）
            make.bottom.equalToSuperview()
        }
        
        // 退到后台按钮（覆盖在背景view上）
        backgroundButtonBorderView.addSubview(backgroundButton)
        backgroundButton.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.left.right.equalToSuperview().inset(1) // 左右各缩进1
            make.height.equalTo(50) // 高度50
        }
    }
    
    private func setupImages() {
        // placeholder使用icon_photo_upload，error使用image_error_ic
        let placeholderImage = UIImage(named: "icon_photo_upload") ?? UIImage(systemName: "photo")
        let errorImage = UIImage(named: "image_error_ic") ?? placeholderImage
        
        // 设置上传的图片（setupImages方法）
        if let uploadedImagePath = self.uploadedImagePath, !uploadedImagePath.isEmpty {
            // 从历史记录传入的图片路径
            if uploadedImagePath.hasPrefix("http://") || uploadedImagePath.hasPrefix("https://") {
                uploadedImageView.sd_setImage(with: URL(string: uploadedImagePath),
                                               placeholderImage: placeholderImage,
                                               options: [.retryFailed, .highPriority]) { [weak self] image, error, cacheType, imageURL in
                    if error != nil || image == nil {
                        // 加载失败显示错误图片
                        self?.uploadedImageView.image = errorImage
                        self?.uploadedImageView.contentMode = .scaleAspectFit
                    } else {
                        self?.uploadedImageView.contentMode = .scaleAspectFill
                    }
                }
            } else {
                // 本地路径（支持文件路径）
                if let localImage = UIImage(contentsOfFile: uploadedImagePath) {
                    uploadedImageView.image = localImage
                    uploadedImageView.contentMode = .scaleAspectFill
                } else {
                    // 加载失败显示错误图片
                    uploadedImageView.image = errorImage
                    uploadedImageView.contentMode = .scaleAspectFit
                }
            }
        } else {
            // 上传图片路径为空，使用默认图片icon_photo_upload
            uploadedImageView.image = placeholderImage
            uploadedImageView.contentMode = .scaleAspectFit
        }
        
        // 设置模板图片（支持WebP动图，placeholder使用icon_photo_upload，error使用image_error_ic）
        if let templateImageUrl = self.templateImageUrl, !templateImageUrl.isEmpty {
            templateImageView.sd_setImage(with: URL(string: templateImageUrl),
                                         placeholderImage: placeholderImage,
                                         options: [.retryFailed, .highPriority]) { [weak self] image, error, cacheType, imageURL in
                if error != nil || image == nil {
                    // 加载失败显示错误图片
                    self?.templateImageView.image = errorImage
                    self?.templateImageView.contentMode = .scaleAspectFit
                } else {
                    self?.templateImageView.contentMode = .scaleAspectFill
                }
            }
            KittenXLog("设置模板图片URL: \(templateImageUrl)")
        } else {
            // 模板图片URL为空，使用默认图片icon_photo_upload
            templateImageView.image = placeholderImage
            templateImageView.contentMode = .scaleAspectFit
            KittenXLog("模板图片URL为空，使用占位图")
        }
    }
    
    private func setupProgressSteps() {
        // 创建5个小方块进度指示器（GradientProgressView内部有5个小方块）
        // 容器宽度90dp，高度20dp，需要居中排列5个小方块
        let stepSize: CGFloat = 12
        let spacing: CGFloat = 8
        let totalWidth = stepSize * 5 + spacing * 4
        let startX = (90 - totalWidth) / 2 // 容器宽度90dp
        
        for i in 0..<5 {
            let stepView = UIView()
            stepView.frame = CGRect(x: startX + CGFloat(i) * (stepSize + spacing), y: (20 - stepSize) / 2, width: stepSize, height: stepSize) // 垂直居中
            stepView.layer.cornerRadius = 2
            stepView.layer.masksToBounds = true
            stepView.backgroundColor = UIColor(white: 0.3, alpha: 1.0) // 默认未完成
            stepView.layer.borderWidth = 1
            stepView.layer.borderColor = UIColor(white: 0.5, alpha: 1.0).cgColor
            progressStepsContainer.addSubview(stepView)
            progressStepViews.append(stepView)
        }
        
        // 初始化动画索引
        currentAnimatedStepIndex = 0
    }
    
    /// 计算上传图片的动态尺寸（ScreenUtils.getUploadedImageSize）
    private func getUploadedImageSize() -> CGFloat {
        let screenWidth = Screen.width
        let screenWidthDp = screenWidth / (UIScreen.main.scale > 2 ? 3 : 2) // 简化计算
        let scale = UIScreen.main.scale
        
        let imageSizeRatio: CGFloat
        if screenWidthDp < 360 {
            imageSizeRatio = scale < 2.0 ? 0.28 : 0.25
        } else if screenWidthDp <= 414 {
            imageSizeRatio = scale < 2.0 ? 0.25 : 0.22
        } else if screenWidthDp <= 480 {
            imageSizeRatio = scale < 3.0 ? 0.22 : 0.20
        } else {
            imageSizeRatio = scale < 3.0 ? 0.20 : 0.18
        }
        
        let imageSize = screenWidth * imageSizeRatio
        
        // 最小和最大尺寸限制
        let minSize: CGFloat = scale < 2.0 ? 70 : 80
        let maxSize: CGFloat = scale < 3.0 ? 120 : 140
        
        return max(minSize, min(maxSize, imageSize))
    }
    
    /// 计算模板图片的动态尺寸（ScreenUtils.getTemplateImageSize）
    private func getTemplateImageSize() -> [CGFloat] {
        let screenWidth = Screen.width
        let screenWidthDp = screenWidth / (UIScreen.main.scale > 2 ? 3 : 2)
        let scale = UIScreen.main.scale
        
        let imageWidthRatio: CGFloat
        if screenWidthDp < 360 {
            imageWidthRatio = scale < 2.0 ? 0.45 : 0.40
        } else if screenWidthDp <= 414 {
            imageWidthRatio = scale < 2.0 ? 0.42 : 0.38
        } else if screenWidthDp <= 480 {
            imageWidthRatio = scale < 3.0 ? 0.40 : 0.35
        } else {
            imageWidthRatio = scale < 3.0 ? 0.38 : 0.32
        }
        
        var imageWidth = screenWidth * imageWidthRatio
        
        // 最小和最大宽度限制
        let minWidth: CGFloat = scale < 2.0 ? 120 : 140
        let maxWidth: CGFloat = scale < 3.0 ? 200 : 220
        
        imageWidth = max(minWidth, min(maxWidth, imageWidth))
        
        // 计算高度，保持宽高比约 0.8:1（高度比宽度大25%）
        let imageHeight = imageWidth * 1.25
        
        return [imageWidth, imageHeight]
    }
    
    /// 启动进度点循环闪动动画
    private func startProgressStepsAnimation() {
        stopProgressStepsAnimation()
        
        // 重置所有点为默认状态
        for stepView in progressStepViews {
            stepView.backgroundColor = UIColor(white: 0.3, alpha: 1.0)
            stepView.layer.borderColor = UIColor(white: 0.5, alpha: 1.0).cgColor
            stepView.alpha = 0.5 // 默认半透明
        }
        
        currentAnimatedStepIndex = 0
        
        // 创建定时器，每0.3秒切换一次
        progressStepsAnimationTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in
            self?.animateProgressSteps()
        }
        // 立即执行一次
        animateProgressSteps()
    }
    
    /// 停止进度点循环闪动动画
    private func stopProgressStepsAnimation() {
        progressStepsAnimationTimer?.invalidate()
        progressStepsAnimationTimer = nil
        
        // 重置所有点为默认状态
        for stepView in progressStepViews {
            stepView.backgroundColor = UIColor(white: 0.3, alpha: 1.0)
            stepView.layer.borderColor = UIColor(white: 0.5, alpha: 1.0).cgColor
            stepView.alpha = 0.5
        }
    }
    
    /// 执行进度点闪动动画
    private func animateProgressSteps() {
        // 确保数组不为空
        guard !progressStepViews.isEmpty else {
            return
        }
        
        // 重置所有点
        for stepView in progressStepViews {
            stepView.backgroundColor = UIColor(white: 0.3, alpha: 1.0)
            stepView.layer.borderColor = UIColor(white: 0.5, alpha: 1.0).cgColor
            stepView.alpha = 0.5
        }
        
        // 高亮当前点
        if currentAnimatedStepIndex < progressStepViews.count {
            let currentStepView = progressStepViews[currentAnimatedStepIndex]
            currentStepView.backgroundColor = UIColor(red: 0.0, green: 0.5, blue: 1.0, alpha: 1.0)
            currentStepView.layer.borderColor = UIColor(red: 0.0, green: 0.5, blue: 1.0, alpha: 1.0).cgColor
            currentStepView.alpha = 1.0
        }
        
        // 移动到下一个点（确保数组不为空才执行取模运算）
        currentAnimatedStepIndex = (currentAnimatedStepIndex + 1) % progressStepViews.count
    }
    
    // MARK: - Polling
    
    private func startPolling() {
        if isPolling {
            return
        }
        
        guard let createIds = self.createIds, !createIds.isEmpty else {
            KittenXError("createIds为空，无法开始轮询")
            return
        }
        
        isPolling = true
        pollingFailCount = 0
        KittenXLog("开始轮询，createIds: \(createIds)")
        
        // 不再启动进度点循环闪动动画（已去掉闪烁的进度提示）
        
        // 立即执行一次
        requestCreateStatus()
        
        // 设置定时器，每5秒轮询一次
        pollingTimer = Timer.scheduledTimer(withTimeInterval: Self.kPollingInterval, repeats: true) { [weak self] _ in
            self?.requestCreateStatus()
        }
    }
    
    private func stopPolling() {
        isPolling = false
        pollingTimer?.invalidate()
        pollingTimer = nil
        
        // 停止进度点动画
        stopProgressStepsAnimation()
    }
    
    private func requestCreateStatus() {
        if !isPolling || isCancelled {
            return
        }
        
        guard let createIds = self.createIds, !createIds.isEmpty else {
            stopPolling()
            return
        }
        
        // GetCreateByIdsApi参数名是ids（虽然方法名是setCreateIds）
        let parameters: [String: Any] = [
            "ids": createIds // 参数名是ids
        ]
        
        NetworkManager.shared.GET(MaterialAPI.taskList, parameters: parameters, success: { [weak self] responseObject in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if self.isCancelled || !self.isPolling {
                    return
                }
                
                // 请求成功，重置失败计数
                self.pollingFailCount = 0
                
                guard let dict = responseObject as? [String: Any],
                      let code = dict["code"] as? Int else {
                    return
                }
                
                if code == 0 {
                    if let dataArray = dict["data"] as? [[String: Any]], !dataArray.isEmpty,
                       let statusData = dataArray.first {
                        self.updateUIWithStatusData(statusData)
                    } else {
                        KittenXLog("接口返回数据为空")
                    }
                } else {
                    let message = dict["message"] as? String ?? "未知错误"
                    KittenXError("接口返回错误: \(message)")
                }
            }
        }, failure: { [weak self] error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if self.isCancelled || !self.isPolling {
                    return
                }
                
                // 请求失败，增加失败计数
                self.pollingFailCount += 1
                
                if self.pollingFailCount >= Self.kMaxPollingFailCount {
                    // 连续失败3次，停止轮询
                    self.stopPolling()
                    KittenXError("轮询连续失败3次，停止轮询")
                }
            }
        })
    }
    
    private func updateUIWithStatusData(_ statusData: [String: Any]) {
        // 安全提取字段值，处理NSNull情况
        var status: Int = 0
        var progress: CGFloat = 0.0
        var position: Int = 0
        
        if let statusValue = statusData["status"] as? Int {
            status = statusValue
        }
        
        if let progressValue = statusData["progress"] as? Double {
            progress = CGFloat(progressValue)
        } else if let progressValue = statusData["progress"] as? Int {
            progress = CGFloat(progressValue) / 100.0
        }
        
        if let positionValue = statusData["position"] as? Int {
            position = positionValue
        }
        
        KittenXLog("收到进度值: \(String(format: "%.2f", progress)), 状态: \(status), 位置: \(position)")
        
        // 更新进度条
        progressView.progress = Float(progress)
        
        // 更新进度条渐变层的frame
        updateProgressGradientLayer()
        
        // 根据状态更新UI
        if status == 1 {
            // 排队中，显示队列信息
            queueInfoLabel.text = String(format: LocalString("当前队列号：%ld，请等待"), position)
            queueInfoLabel.isHidden = false
            titleLabel.text = LocalString("创建灵感中...")
        } else if status == 2 {
            // 处理中（status==2时queueInfoView.setVisibility(View.GONE)，但会设置文本"进行中... %d%%"）
            let progressPercent = Int(progress * 100)
            queueInfoLabel.text = String(format: LocalString("进行中... %ld%%"), progressPercent)
            queueInfoLabel.isHidden = true // status==2时隐藏队列信息
            titleLabel.text = LocalString("创建灵感中...")
        } else if status == 3 {
            // 完成
            queueInfoLabel.isHidden = true
            progressView.progress = 1.0
            // 更新进度条渐变层的frame
            updateProgressGradientLayer()
            // 不再更新进度步骤（已去掉闪烁的进度提示）
            stopPolling()
            
            // 处理完成后的逻辑
            handleGenerationComplete(statusData)
        } else if status == 4 || status == 5 {
            // 生成失败
            stopPolling()
            
            // 处理生成失败
            handleGenerationFailed(statusData)
        }
    }
    
    private func handleGenerationComplete(_ statusData: [String: Any]) {
        // 延迟2秒后跳转到生成详情页，并携带必要ID参数
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            guard let self = self, !self.isCancelled else { return }
            
            // 从statusData中提取createId、resultVideoUrl、resultImageUrl、videoUrl、imageUrl（安全提取，处理NSNull）
            var createId: String?
            var resultVideoUrl: String?
            var resultImageUrl: String?
            var videoUrl: String?
            var imageUrl: String?
            
            if let createIdValue = statusData["createId"] as? String {
                createId = createIdValue
            }
            
            // 优先检查resultVideoUrl，如果没有则检查videoUrl
            if let resultVideoUrlValue = statusData["resultVideoUrl"] as? String {
                resultVideoUrl = resultVideoUrlValue
            }
            
            // 如果没有resultVideoUrl，检查videoUrl字段
            if resultVideoUrl == nil || resultVideoUrl!.isEmpty {
                if let videoUrlValue = statusData["videoUrl"] as? String {
                    videoUrl = videoUrlValue
                }
            }
            
            // 检查resultImageUrl
            if let resultImageUrlValue = statusData["resultImageUrl"] as? String {
                resultImageUrl = resultImageUrlValue
            }
            
            // 如果没有resultImageUrl，检查imageUrl字段
            if resultImageUrl == nil || resultImageUrl!.isEmpty {
                if let imageUrlValue = statusData["imageUrl"] as? String {
                    imageUrl = imageUrlValue
                }
            }
            
            // 优先使用resultVideoUrl或videoUrl，其次使用resultImageUrl或imageUrl
            let finalVideoUrl = resultVideoUrl ?? videoUrl
            let finalImageUrl = resultImageUrl ?? imageUrl
            
            KittenXLog("生成完成，准备跳转到详情页 - createId: \(createId ?? ""), videoUrl: \(finalVideoUrl ?? ""), imageUrl: \(finalImageUrl ?? ""), materialId: \(self.materialId)")
            
            // 跳转到生成详情页（VideoDetailActivity.startForGenerate）
            if let createId = createId, !createId.isEmpty {
                // 创建CreateTaskModel对象（CreateTask）
                // 注意：OC版本中会传递pageType和createTask参数，但Swift版本的MaterialDetailViewController目前只支持materialId初始化
                // 如果需要完整功能，需要扩展MaterialDetailViewController的初始化方法以支持pageType和createTask
                let createTask = CreateTaskModel(
                    createId: createId,
                    userId: 0,
                    materialId: self.materialId,
                    initialImage: "",
                    addDate: "",
                    completeDate: "",
                    status: 3, // 生成成功
                    position: nil,
                    imageUrl: finalImageUrl ?? "",
                    videoUrl: finalVideoUrl ?? "",
                    executionDuration: "",
                    error: "",
                    progress: 100,
                    typeRemark: "",
                    statusRemark: "",
                    positionRemark: "",
                    onlyVip: 0
                )
                
                // 跳转到生成详情页（MaterialDetailPageTypeGenerateFromUploading）
                let detailVC = MaterialDetailViewController(materialId: self.materialId, pageType: 1, createTask: createTask)
                detailVC.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(detailVC, animated: true)
            } else {
                // createId为空，返回上一页
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    private func handleGenerationFailed(_ statusData: [String: Any]) {
        // 安全提取error字段，处理NSNull情况
        var errorMessage: String?
        if let errorValue = statusData["error"] as? String {
            errorMessage = errorValue
        }
        
        if errorMessage == nil || errorMessage!.isEmpty {
            errorMessage = LocalString("生成失败，请重试")
        }
        
        let alert = UIAlertController(
            title: LocalString("生成失败"),
            message: errorMessage,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: LocalString("确定"), style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        
        present(alert, animated: true)
    }
    
    // MARK: - UI Updates
    
    private func updateProgress(_ progress: CGFloat, status: String) {
        progressView.progress = Float(progress)
        let progressPercent = Int(progress * 100)
        queueInfoLabel.text = String(format: "%ld%%", progressPercent)
        queueInfoLabel.isHidden = false
        titleLabel.text = status
        
        // 进度点不再根据进度更新，而是循环闪动
    }
    
    private func showError(_ errorMessage: String) {
        titleLabel.text = errorMessage
        titleLabel.textColor = UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0)
        
        // 延迟后返回上一页
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            if let self = self, !self.isCancelled {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    // MARK: - Actions
    
    @objc private func vipButtonTapped(_ sender: UIButton) {
        // 跳转到VIP订阅页面（第三个tab）
        if let tabBarController = self.tabBarController, let viewControllers = tabBarController.viewControllers, viewControllers.count > 2 {
            tabBarController.selectedIndex = 2
        }
    }
    
    @objc private func backgroundButtonTapped(_ sender: UIButton) {
        // 移到后台 - 关闭当前页面，返回到首页（参考安卓逻辑）
        // ActivityManager.getInstance().finishAllActivities();
        // HomeActivity.start(getContext());
        navigationController?.popToRootViewController(animated: true)
    }
    
    override func performBackAction() {
        // 点击返回键时停止轮询并关闭所有相关页面（参考安卓逻辑）
        stopPolling()
        
        // 关闭所有页面并跳转到首页
        navigationController?.popToRootViewController(animated: true)
    }
}

