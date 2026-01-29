//
//  UploadMaterialViewController.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD
import DKImagePickerController

/// 素材上传页面（生产素材）
class UploadMaterialViewController: BaseViewController {
    
    // MARK: - Properties
    
    /// 素材ID
    private let materialId: Int
    
    /// 模板图片URL
    private var templateImageUrl: String?
    
    /// 选择的图片路径（用于历史记录）
    private var selectedImagePath: String?
    
    /// 压缩后的图片路径（用于显示）
    private var compressedImagePath: String?
    
    /// 历史记录管理器
    private let historyManager = UploadHistoryManager.shared
    
    // MARK: - UI Components
    
    /// ScrollView容器
    lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()
    
    /// 内容视图
    lazy var contentView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 示例图片（icon_photo_example，350x160）
    lazy var exampleImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_photo_example")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 描述文字容器（包含图标和文字）
    lazy var descriptionContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 第一句话的图标（icon_photo_star，11x11）
    lazy var firstIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_photo_star")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 第一句话标签
    lazy var firstLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("使用一张单人照片")
        label.textColor = .white
        label.font = UIFont.regular(17)
        label.textAlignment = .left
        return label
    }()
    
    /// 第二句话的图标（icon_photo_star，11x11）
    lazy var secondIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_photo_star")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 第二句话标签
    lazy var secondLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("使用一张正面且清晰的照片")
        label.textColor = .white
        label.font = UIFont.regular(17)
        label.textAlignment = .left
        return label
    }()
    
    
    /// 占位View（用于撑开空间，layout_weight=1）
    lazy var spacerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 免责声明卡片（ShapeLinearLayout，背景色#0DFFFFFF）
    lazy var disclaimerCardView: UIView = {
        let view = UIView()
        // 背景色#0DFFFFFF = RGB(13, 255, 255) = 13/255的白色，即alpha约0.05
        view.backgroundColor = UIColor.rgba(255, 255, 255, 13.0/255.0)
        view.layer.cornerRadius = CornerRadius.radius12
        view.layer.masksToBounds = true
        return view
    }()
    
    /// 免责声明标题
    lazy var disclaimerTitleLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("免责声明")
        label.textColor = .white
        label.font = UIFont.regular(17)
        label.textAlignment = .center
        return label
    }()
    
    /// 免责声明内容
    lazy var disclaimerContentLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(FontSize.size14)
        label.numberOfLines = 0
        return label
    }()
    
    /// 上传按钮（渐变背景#0AEA6F到#1CB3C1，包含图标icon_photo_upload）
    lazy var uploadButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("上传"))
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.cornerRadius = CornerRadius.radius12
        button.buttonHeight = 48
        button.addTarget(self, action: #selector(uploadButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    /// 上传按钮图标（icon_photo_upload，20x20dp，在文字左侧，marginEnd 8dp）
    lazy var uploadIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_photo_upload")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    // MARK: - Initialization
    
    /// 初始化时可传入素材ID
    /// - Parameter materialId: 素材ID
    init(materialId: Int) {
        self.materialId = materialId
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = LocalString("上传")
        view.backgroundColor = .black
        setupUI()
        loadDisclaimerFromConfig()
        loadMaterialInfo() // 加载素材信息，获取模板图片URL
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        bringBackButtonToFront()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // 调整上传按钮图标和文字的位置（图标在文字左侧，间距8dp）
        if let titleLabel = uploadButton.titleLabel, let text = titleLabel.text {
            let textSize = (text as NSString).size(withAttributes: [.font: titleLabel.font ?? UIFont.regular(16)])
            let iconWidth: CGFloat = 20.0
            let spacing: CGFloat = 8.0
            let totalWidth = iconWidth + spacing + textSize.width
            
            // 图标距离按钮中心的偏移量（负值表示向左偏移）
            let iconOffset = -totalWidth / 2.0 + iconWidth / 2.0
            uploadIconView.snp.updateConstraints { make in
                make.centerX.equalTo(uploadButton).offset(iconOffset)
            }
            
            // 文字距离按钮中心的偏移量（正值表示向右偏移）
            let textOffset = totalWidth / 2.0 - textSize.width / 2.0
            uploadButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: textOffset, bottom: 0, right: -textOffset)
        }
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        // ScrollView容器（ScrollView包裹所有内容）
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView)
        }
        
        // 描述文字容器（包含图标和文字，在头像切图上方）
        contentView.addSubview(descriptionContainerView)
        descriptionContainerView.snp.makeConstraints { make in
            make.top.equalTo(contentView).offset(SafeArea.statusBarHeight + SafeArea.navigationBarHeight + 70)
            make.left.right.equalTo(contentView).inset(24)
            make.centerX.equalTo(contentView)
        }
        
        // 第一句话的图标（icon_photo_star，11x11）
        descriptionContainerView.addSubview(firstIconImageView)
        firstIconImageView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.top.equalToSuperview()
            make.width.height.equalTo(11)
        }
        
        // 第一句话标签（在图标右侧）
        descriptionContainerView.addSubview(firstLabel)
        firstLabel.snp.makeConstraints { make in
            make.left.equalTo(firstIconImageView.snp.right).offset(8) // 图标和文字间距8
            make.right.equalToSuperview()
            make.centerY.equalTo(firstIconImageView)
        }
        
        // 第二句话的图标（icon_photo_star，11x11）
        descriptionContainerView.addSubview(secondIconImageView)
        secondIconImageView.snp.makeConstraints { make in
            make.left.equalToSuperview() // 与第一句话的图标水平对齐
            make.top.equalTo(firstLabel.snp.bottom).offset(8) // 两句话之间的间距
            make.width.height.equalTo(11)
            make.bottom.equalToSuperview()
        }
        
        // 第二句话标签（在图标右侧）
        descriptionContainerView.addSubview(secondLabel)
        secondLabel.snp.makeConstraints { make in
            make.left.equalTo(secondIconImageView.snp.right).offset(8) // 图标和文字间距8
            make.right.equalToSuperview()
            make.centerY.equalTo(secondIconImageView)
        }
        
        // 示例图片（icon_photo_example，350x160，顶部距离文字20）
        contentView.addSubview(exampleImageView)
        exampleImageView.snp.makeConstraints { make in
            make.top.equalTo(descriptionContainerView.snp.bottom).offset(20)
            make.centerX.equalTo(contentView)
            make.width.equalTo(350)
            make.height.equalTo(160)
        }
        
        // 上传按钮（高度48dp，圆角12dp，渐变背景#0AEA6F到#1CB3C1，底部距离页面底部50，包含图标icon_photo_upload）
        view.addSubview(uploadButton)
        uploadButton.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(24)
            make.height.equalTo(48)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-50)
        }
        
        // 免责声明卡片（ShapeLinearLayout，padding 16dp，圆角12dp，背景色#0DFFFFFF，在上传按钮上方，间距32）
        view.addSubview(disclaimerCardView)
        disclaimerCardView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(24)
            make.bottom.equalTo(uploadButton.snp.top).offset(-32)
        }
        
        // 占位View（用于撑开空间，让底部内容靠下）
        contentView.addSubview(spacerView)
        spacerView.snp.makeConstraints { make in
            make.top.equalTo(exampleImageView.snp.bottom).offset(32)
            make.left.right.equalTo(contentView)
            make.height.greaterThanOrEqualTo(1) // 最小高度1，用于撑开空间
        }
        
        // 免责声明标题（居中，marginBottom 8dp，17sp，白色）
        disclaimerCardView.addSubview(disclaimerTitleLabel)
        disclaimerTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(disclaimerCardView).offset(16)
            make.left.right.equalTo(disclaimerCardView).inset(16)
            make.centerX.equalTo(disclaimerCardView)
        }
        
        // 免责声明内容（14sp，白色，行间距4dp）
        disclaimerCardView.addSubview(disclaimerContentLabel)
        disclaimerContentLabel.snp.makeConstraints { make in
            make.top.equalTo(disclaimerTitleLabel.snp.bottom).offset(8)
            make.left.right.equalTo(disclaimerCardView).inset(16)
            make.bottom.equalTo(disclaimerCardView).offset(-16)
        }
        
        // 更新contentView的底部约束，确保scrollView可以滚动，底部内容不被遮挡
        contentView.snp.makeConstraints { make in
            make.bottom.greaterThanOrEqualTo(disclaimerCardView.snp.top).offset(-32) // 确保有足够空间，不被底部内容遮挡
        }
        
        // 设置scrollView的contentInset，让底部内容不被遮挡
        let bottomInset: CGFloat = 50 + 48 + 32 + 100 // 上传按钮底部50 + 按钮高度48 + 间距32 + 免责声明预估高度100
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
        scrollView.scrollIndicatorInsets = scrollView.contentInset
        
        // 图标在文字左侧（布局：图标在文字左侧，间距8dp）
        // 先设置图标约束，让它在按钮中心左侧
        uploadButton.addSubview(uploadIconView)
        uploadIconView.snp.makeConstraints { make in
            make.centerY.equalTo(uploadButton)
            make.centerX.equalTo(uploadButton) // 先创建centerX约束，后续会在viewDidLayoutSubviews中更新
            make.width.height.equalTo(20)
            // 图标位置会在viewDidLayoutSubviews中调整
        }
    }
    
    // MARK: - Data Loading
    
    /// 加载免责声明提示文字（loadDisclaimerFromConfig方法）
    private func loadDisclaimerFromConfig() {
        // 先尝试从缓存获取配置
        if let cachedConfig = AppConfigManager.shared.getCachedConfig() {
            // 缓存中有配置，直接使用
            if let disclaimerTips = getDisclaimerTips(from: cachedConfig), !disclaimerTips.isEmpty {
                // 设置行间距（lineSpacingExtra 4dp）
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.lineSpacing = 4.0
                let attributedText = NSMutableAttributedString(string: disclaimerTips)
                attributedText.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: disclaimerTips.count))
                disclaimerContentLabel.attributedText = attributedText
            } else {
                // 缓存中没有免责声明提示文字，使用默认文字
                setDefaultDisclaimerContent()
            }
        } else {
            // 缓存中没有配置，请求接口获取
            AppConfigManager.shared.getAppConfig(success: { [weak self] config in
                guard let self = self else { return }
                // 获取disclaimer_tips字段
                if let disclaimerTips = self.getDisclaimerTips(from: config), !disclaimerTips.isEmpty {
                    // 设置行间距（lineSpacingExtra 4dp）
                    let paragraphStyle = NSMutableParagraphStyle()
                    paragraphStyle.lineSpacing = 4.0
                    let attributedText = NSMutableAttributedString(string: disclaimerTips)
                    attributedText.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: disclaimerTips.count))
                    self.disclaimerContentLabel.attributedText = attributedText
                } else {
                    // 接口返回中没有免责声明提示文字，使用默认文字
                    self.setDefaultDisclaimerContent()
                }
            }, failure: { [weak self] _ in
                // 接口请求失败，使用默认文字
                self?.setDefaultDisclaimerContent()
            })
        }
    }
    
    /// 获取免责声明提示文字（getDisclaimerTips方法）
    /// - Parameter config: 配置模型
    /// - Returns: 免责声明提示文字
    private func getDisclaimerTips(from config: AppConfigModel) -> String? {
        // 直接返回disclaimerTips字段
        if let disclaimerTips = config.disclaimerTips, !disclaimerTips.isEmpty {
            return disclaimerTips
        }
        return nil
    }
    
    /// 设置默认免责声明内容（setDefaultDisclaimerContent方法）
    private func setDefaultDisclaimerContent() {
        // 使用默认文案（disclaimer_content_default）
        let defaultTips = LocalString("请上传您自己的照片。如果您使用他人的照片，请先获得他们的明确许可。上传失败可能违反他们的隐私，并可能导致法律责任。感谢您的合作！")
        
        // 设置行间距（lineSpacingExtra 4dp）
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 4.0
        let attributedText = NSMutableAttributedString(string: defaultTips)
        attributedText.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: defaultTips.count))
        disclaimerContentLabel.attributedText = attributedText
    }
    
    /// 加载素材信息，获取模板图片URL
    private func loadMaterialInfo() {
        let params: [String: Any] = ["materialId": materialId]
        NetworkManager.shared.GET(MaterialAPI.detail, parameters: params, success: { [weak self] responseObject in
            guard let self = self else { return }
            
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0,
                  let data = dict["data"] as? [String: Any] else {
                return
            }
            
            if let material = MaterialDetailModel.modelFromResponse(data),
               !material.materialUrl.isEmpty {
                self.templateImageUrl = material.materialUrl
                KittenXLog("加载素材信息成功，模板图片URL: \(material.materialUrl)")
            }
        }, failure: { [weak self] error in
            // 获取素材信息失败，不影响主要功能
            KittenXLog("获取素材信息失败: \(error.localizedDescription)")
        })
    }
    
    // MARK: - Actions
    
    /// 上传按钮点击
    @objc private func uploadButtonTapped(_ sender: UIButton) {
        // 如果有历史记录，显示选择弹窗；否则直接打开相册
        if historyManager.hasHistory() {
            // 有历史记录，显示历史记录选择弹窗（UploadHistoryDialog）
            UploadHistoryDialog.show(delegate: self)
        } else {
            // 没有历史记录，直接打开相册
            selectPhoto()
        }
    }
    
    /// 选择照片
    private func selectPhoto() {
        let picker = DKImagePickerController()
        picker.maxSelectableCount = 1
        picker.assetType = .allPhotos
        picker.allowSwipeToSelect = false
        picker.autoCloseOnSingleSelect = true
        picker.showsCancelButton = true
        
        picker.didSelectAssets = { [weak self] (assets: [DKAsset]) in
            guard let self = self else { return }
            
            if let asset = assets.first {
                asset.fetchFullScreenImage(completeBlock: { [weak self] image, info in
                    guard let self = self, let image = image else { return }
                    
                    // 选择图片后，保存图片路径用于历史记录
                    // 保存图片到临时目录，获取路径（mSelectedImageUri）
                    let tempDir = FilePath.temp
                    let fileName = "selected_image_\(Int(Date().timeIntervalSince1970)).jpg"
                    let filePath = (tempDir as NSString).appendingPathComponent(fileName)
                    
                    if let imageData = image.jpegData(compressionQuality: 1.0),
                       (try? imageData.write(to: URL(fileURLWithPath: filePath))) != nil {
                        self.selectedImagePath = filePath
                        KittenXLog("保存选择的图片路径: \(filePath)")
                    } else {
                        // 如果保存失败，使用时间戳作为标识
                        self.selectedImagePath = "upload_\(Int(Date().timeIntervalSince1970))"
                    }
                    
                    // 开始上传流程（compressImage -> uploadToAws -> callGenerateCreate）
                    self.startUploadWithImage(image)
                })
            }
        }
        
        present(picker, animated: true)
    }
    
    /// 开始上传流程（compressImage方法）
    /// - Parameter image: 要上传的图片
    private func startUploadWithImage(_ image: UIImage) {
        guard image != nil else {
            return
        }
        
        // 显示加载提示（showDialog）
        SVProgressHUD.show(withStatus: LocalString("正在处理图片..."))
        
        // 使用ImageUploadManager处理完整流程（压缩 -> 上传 -> 返回路径）
        ImageUploadManager.shared.uploadImage(
            materialId: materialId,
            image: image,
            progress: { [weak self] progress, status in
                // 更新进度（可选）
                DispatchQueue.main.async {
                    SVProgressHUD.showProgress(Float(progress), status: status)
                }
            },
            success: { [weak self] initImage, fullUrl in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    // 上传成功，保存历史记录（uploadToS3的onSuccess回调）
                    if let selectedImagePath = self.selectedImagePath {
                        // 使用selectedImagePath作为imageUri，initImage作为awsRelativePath
                        // 使用fullUrl作为awsFullPath（完整URL，用于app重启后显示图片）
                        let awsFullPath = fullUrl.isEmpty ? initImage : fullUrl // 优先使用完整URL，如果没有则使用相对路径
                        self.historyManager.addUploadHistory(
                            imageUri: selectedImagePath,
                            awsRelativePath: initImage,
                            awsFullPath: awsFullPath
                        )
                        KittenXLog("保存历史记录 - 图片路径: \(selectedImagePath), AWS相对路径: \(initImage), AWS完整URL: \(fullUrl)")
                    }
                    
                    // 调用生成接口（callGenerateCreate方法）
                    self.callGenerateCreate(relativePath: initImage)
                }
            },
            failure: { [weak self] error in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    SVProgressHUD.dismiss()
                    // 上传失败（uploadToS3的onError回调）
                    // 错误提示由 NetworkManager 自动显示，但这里确保错误被记录和显示
                    KittenXError("图片上传失败: \(error.localizedDescription)")
                    // 确保错误信息已显示（NetworkManager会自动显示，这里作为备用）
                    if let nsError = error as NSError? {
                        let errorMessage = nsError.localizedDescription.isEmpty ? LocalString("图片上传失败，请重试") : nsError.localizedDescription
                        SVProgressHUD.showError(withStatus: errorMessage)
                    }
                }
            }
        )
    }
    
    /// 调用生成接口（callGenerateCreate方法）
    /// - Parameter relativePath: 相对路径
    private func callGenerateCreate(relativePath: String) {
        let parameters: [String: Any] = [
            "materialId": materialId,
            "initImage": relativePath
        ]
        
        NetworkManager.shared.POST(MaterialAPI.generateCreate, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            DispatchQueue.main.async {
                SVProgressHUD.dismiss()
                
                guard let dict = responseObject as? [String: Any],
                      let code = dict["code"] as? Int else {
                    // 响应格式错误，显示错误提示
                    let errorMessage = LocalString("服务器响应格式错误，请稍后重试")
                    SVProgressHUD.showError(withStatus: errorMessage)
                    KittenXError("生成接口响应格式错误: \(responseObject)")
                    return
                }
                
                if code == 0 {
                    if let createIds = dict["data"] as? String, !createIds.isEmpty {
                        KittenXLog("提交生成任务成功，createIds: \(createIds)")
                        
                        // 跳转到上传中页面，传递createIds、压缩图片路径、模板图片URL、materialId
                        // 注意：iOS中compressedImagePath用于显示，实际使用selectedImagePath
                        let uploadingVC = UploadingViewController(
                            materialId: self.materialId,
                            image: nil,
                            createIds: createIds,
                            uploadedImagePath: self.selectedImagePath,
                            templateImageUrl: self.templateImageUrl
                        )
                        self.navigationController?.pushViewController(uploadingVC, animated: true)
                    } else {
                        // createIds为空或格式错误
                        let errorMessage = LocalString("提交生成任务失败，请重试")
                        SVProgressHUD.showError(withStatus: errorMessage)
                        KittenXError("生成接口返回的createIds为空或格式错误: \(dict)")
                    }
                } else {
                    // 显示promptType或message
                    let promptType = dict["promptType"] as? String
                    let message = dict["message"] as? String
                    let errorMessage = promptType ?? message ?? LocalString("提交生成任务失败，请重试")
                    SVProgressHUD.showError(withStatus: errorMessage)
                    KittenXError("生成接口返回错误，code: \(code), message: \(message ?? ""), promptType: \(promptType ?? "")")
                }
            }
        }, failure: { [weak self] error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                SVProgressHUD.dismiss()
                // 错误提示由 NetworkManager 自动显示，但这里确保错误被记录
                KittenXError("提交生成任务失败: \(error.localizedDescription)")
                // 确保错误信息已显示（NetworkManager会自动显示，这里作为备用）
                if let nsError = error as NSError? {
                    let errorMessage = nsError.localizedDescription.isEmpty ? LocalString("网络请求失败，请检查网络连接后重试") : nsError.localizedDescription
                    SVProgressHUD.showError(withStatus: errorMessage)
                }
            }
        })
    }
}

// MARK: - UploadHistoryDialogDelegate

extension UploadMaterialViewController: UploadHistoryDialogDelegate {
    
    /// 选择了新图片
    func uploadHistoryDialog(_ dialog: UploadHistoryDialog, didSelectImage imagePath: String) {
        // 选择了新图片，直接开始上传流程
        // 注意：iOS中通过DKImagePickerController选择，这里不需要处理
        // 图片选择会通过DKImagePickerController回调处理
    }
    
    /// 从历史记录生成
    func uploadHistoryDialog(_ dialog: UploadHistoryDialog, didGenerateFromHistory historyItem: UploadHistoryItem) {
        // 从历史记录生成，使用历史记录的AWS路径
        guard !historyItem.awsRelativePath.isEmpty else {
            SVProgressHUD.showError(withStatus: LocalString("历史记录无效"))
            return
        }
        
        // 调用生成接口
        let parameters: [String: Any] = [
            "materialId": materialId,
            "initImage": historyItem.awsRelativePath
        ]
        
        NetworkManager.shared.POST(MaterialAPI.generateCreate, parameters: parameters, success: { [weak self] responseObject in
            guard let self = self else { return }
            DispatchQueue.main.async {
                guard let dict = responseObject as? [String: Any],
                      let code = dict["code"] as? Int else {
                    // 响应格式错误，显示错误提示
                    let errorMessage = LocalString("服务器响应格式错误，请稍后重试")
                    SVProgressHUD.showError(withStatus: errorMessage)
                    KittenXError("从历史记录生成接口响应格式错误: \(responseObject)")
                    return
                }
                
                if code == 0 {
                    if let createIds = dict["data"] as? String, !createIds.isEmpty {
                        KittenXLog("提交生成任务成功，createIds: \(createIds)")
                        
                        // 跳转到上传中页面（使用历史记录的图片路径）
                        // 优先使用awsFullPath（完整URL），如果没有或不是完整URL，再使用imageUri
                        var imagePathForDisplay: String?
                        if !historyItem.awsFullPath.isEmpty {
                            // 如果awsFullPath是完整URL，优先使用
                            if historyItem.awsFullPath.hasPrefix("http://") || historyItem.awsFullPath.hasPrefix("https://") {
                                imagePathForDisplay = historyItem.awsFullPath
                            } else {
                                // 如果不是完整URL，尝试使用imageUri（可能是本地路径）
                                imagePathForDisplay = historyItem.imageUri
                            }
                        } else {
                            // 如果没有awsFullPath，使用imageUri
                            imagePathForDisplay = historyItem.imageUri
                        }
                        
                        let uploadingVC = UploadingViewController(
                            materialId: self.materialId,
                            image: nil,
                            createIds: createIds,
                            uploadedImagePath: imagePathForDisplay,
                            templateImageUrl: self.templateImageUrl
                        )
                        self.navigationController?.pushViewController(uploadingVC, animated: true)
                    } else {
                        // createIds为空或格式错误
                        let errorMessage = LocalString("提交生成任务失败，请重试")
                        SVProgressHUD.showError(withStatus: errorMessage)
                        KittenXError("从历史记录生成接口返回的createIds为空或格式错误: \(dict)")
                    }
                } else {
                    let promptType = dict["promptType"] as? String
                    let message = dict["message"] as? String
                    let errorMessage = promptType ?? message ?? LocalString("提交生成任务失败，请重试")
                    SVProgressHUD.showError(withStatus: errorMessage)
                    KittenXError("从历史记录生成接口返回错误，code: \(code), message: \(message ?? ""), promptType: \(promptType ?? "")")
                }
            }
        }, failure: { [weak self] error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                SVProgressHUD.dismiss()
                // 错误提示由 NetworkManager 自动显示，但这里确保错误被记录
                KittenXError("从历史记录生成任务失败: \(error.localizedDescription)")
                // 确保错误信息已显示（NetworkManager会自动显示，这里作为备用）
                if let nsError = error as NSError? {
                    let errorMessage = nsError.localizedDescription.isEmpty ? LocalString("网络请求失败，请检查网络连接后重试") : nsError.localizedDescription
                    SVProgressHUD.showError(withStatus: errorMessage)
                }
            }
        })
    }
    
    /// 请求图片选择（需要打开相册）
    func uploadHistoryDialogDidRequestImageSelection(_ dialog: UploadHistoryDialog) {
        // 请求图片选择，打开相册
        selectPhoto()
    }
}

