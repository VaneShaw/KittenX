//
//  ContactUsViewController.swift
//  KittenX
//
//  联系客服页面（ContactUsActivity）
//

import UIKit
import SnapKit
import SVProgressHUD

private let kContactUsImageCellId = "ContactUsImageCellId"
private let kMaxImageCount = 3

/// 联系客服图片Cell
private class ContactUsImageCell: UICollectionViewCell {
    
    /// 图片视图
    lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.masksToBounds = true
        imageView.layer.cornerRadius = 10
        return imageView
    }()
    
    /// 删除按钮
    lazy var deleteButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_photo_delete"), for: .normal)
        button.addTarget(self, action: #selector(deleteButtonTapped), for: .touchUpInside)
        return button
    }()
    
    /// 删除回调
    var deleteBlock: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        contentView.addSubview(deleteButton)
        deleteButton.snp.makeConstraints { make in
            make.bottom.right.equalToSuperview()
            make.width.equalTo(22)
            make.height.equalTo(18)
        }
    }
    
    func configure(with image: UIImage?, showDelete: Bool) {
        if let image = image {
            imageView.image = image
            deleteButton.isHidden = !showDelete
        } else {
            // 添加按钮
            imageView.image = UIImage(named: "icon_photo_add")
            deleteButton.isHidden = true
        }
    }
    
    @objc private func deleteButtonTapped() {
        deleteBlock?()
    }
}

/// 联系客服页面
class ContactUsViewController: BaseViewController {
    
    // MARK: - UI Components
    
    /// ScrollView容器
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()
    
    /// 内容视图
    private lazy var contentView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 标题标签（TitleBar，19sp，白色）
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("联系我们")
        label.textColor = .white
        label.font = UIFont.regular(19)
        label.textAlignment = .center
        return label
    }()
    
    /// 描述标签（16sp，白色，marginTop 20dp，marginBottom 8dp）
    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("描述:")
        label.textColor = .white
        label.font = UIFont.regular(16)
        return label
    }()
    
    /// 第一个框（包含标题和textView）
    private lazy var firstContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.rgba(255, 255, 255, 0.05) // 白色背景不透明度5%
        view.layer.cornerRadius = 19.0
        view.layer.masksToBounds = true
        return view
    }()
    
    /// 第二个框（包含上传图片标题和上传图片功能组件）
    private lazy var secondContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.rgba(255, 255, 255, 0.05) // 白色背景不透明度5%
        view.layer.cornerRadius = 19.0
        view.layer.masksToBounds = true
        return view
    }()
    
    /// 描述输入框（去掉背景圆角）
    private lazy var descriptionTextView: UITextView = {
        let textView = UITextView()
        textView.backgroundColor = .clear
        textView.textColor = .white
        textView.font = UIFont.regular(16)
        textView.textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        textView.textContainer.lineFragmentPadding = 0 // 去掉左右边距
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(textViewTextDidChange(_:)),
            name: UITextView.textDidChangeNotification,
            object: textView
        )
        return textView
    }()
    
    /// 占位符标签（textColorHint #80FFFFFF）
    private lazy var placeholderLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("请输入您的问题或建议")
        label.textColor = UIColor.rgba(255, 255, 255, 0.5) // #80FFFFFF
        label.font = UIFont.regular(16)
        label.numberOfLines = 0
        return label
    }()
    
    /// 上传图片标签（16sp，白色，marginTop 24dp，marginBottom 12dp）
    private lazy var uploadImageCountLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(16)
        return label
    }()
    
    /// 图片列表（RecyclerView，4列网格，minHeight 120dp）
    private lazy var imagesCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 12.0
        layout.minimumInteritemSpacing = 12.0
        layout.sectionInset = .zero
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(ContactUsImageCell.self, forCellWithReuseIdentifier: kContactUsImageCellId)
        return collectionView
    }()
    
    /// 提交按钮（50dp高度，渐变背景#0AEA6F到#1CB3C1，radius 25dp）
    private lazy var submitButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("提交"))
        button.cornerRadius = 25.0
        button.buttonHeight = 50.0
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.addTarget(self, action: #selector(submitButtonTapped), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Data Properties
    
    /// 已选择的图片数组
    private var selectedImages: [UIImage] = []
    
    /// 本地图片路径数组
    private var imagePaths: [String] = []
    
    /// 上传状态跟踪
    private var uploadingCount: Int = 0
    
    /// 已上传的相对路径数组
    private var uploadedRelativePaths: [String] = []
    
    /// 图片路径到相对路径的映射
    private var imagePathToRelativePath: [String: String] = [:]
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateImageCountDisplay()
        setupKeyboardDismiss()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        bringBackButtonToFront()
    }
    
    @MainActor
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        // ScrollView容器
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
        
        // 标题标签
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(customBackButton.snp.centerY)
            make.left.right.equalToSuperview().inset(16)
            make.height.equalTo(44)
        }
        
        // 第一个框
        contentView.addSubview(firstContainerView)
        firstContainerView.snp.makeConstraints { make in
            make.top.equalTo(customBackButton.snp.bottom).offset(30)
            make.left.right.equalToSuperview().inset(15)
            make.height.equalTo(162)
        }
        
        // 描述标签（在第一个框内）
        firstContainerView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(18)
            make.left.equalToSuperview().offset(18)
            make.right.equalToSuperview().offset(-18)
        }
        
        // 描述输入框（在第一个框内）
        firstContainerView.addSubview(descriptionTextView)
        descriptionTextView.addSubview(placeholderLabel)
        
        // placeholderLabel位置
        placeholderLabel.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
        }
        
        descriptionTextView.snp.makeConstraints { make in
            make.top.equalTo(descriptionLabel.snp.bottom).offset(15)
            make.left.equalToSuperview().offset(18)
            make.right.equalToSuperview().offset(-18)
            make.bottom.equalToSuperview().offset(-18)
        }
        
        // 第二个框
        contentView.addSubview(secondContainerView)
        secondContainerView.snp.makeConstraints { make in
            make.top.equalTo(firstContainerView.snp.bottom).offset(13)
            make.left.right.equalToSuperview().inset(15)
            make.height.equalTo(162)
        }
        
        // 上传图片标签（在第二个框内）
        secondContainerView.addSubview(uploadImageCountLabel)
        uploadImageCountLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(18)
            make.left.equalToSuperview().offset(18)
            make.right.equalToSuperview().offset(-18)
        }
        
        // 图片列表（在第二个框内）
        secondContainerView.addSubview(imagesCollectionView)
        imagesCollectionView.snp.makeConstraints { make in
            make.top.equalTo(uploadImageCountLabel.snp.bottom).offset(18)
            make.left.equalToSuperview().offset(18)
            make.right.equalToSuperview().offset(-18)
            make.bottom.equalToSuperview().offset(-18)
        }
        
        // 提交按钮
        contentView.addSubview(submitButton)
        submitButton.snp.makeConstraints { make in
            make.top.equalTo(secondContainerView.snp.bottom).offset(50)
            make.left.right.equalToSuperview().inset(16)
            make.height.equalTo(50)
            make.bottom.equalToSuperview().offset(-24)
        }
    }
    
    private func updateImageCountDisplay() {
        let text = String(format: LocalString("上传图片(%@)"), "\(selectedImages.count)/\(kMaxImageCount)")
        uploadImageCountLabel.text = text
    }
    
    /// 设置键盘收回
    private func setupKeyboardDismiss() {
        // 添加点击手势，点击空白区域收回键盘
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false // 不阻止其他控件的点击事件
        view.addGestureRecognizer(tapGesture)
        
        // 设置UITextView的代理
        descriptionTextView.delegate = self
    }
    
    /// 收回键盘
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Actions
    
    @objc private func selectPhoto() {
        if selectedImages.count >= kMaxImageCount {
            SVProgressHUD.showError(withStatus: LocalString("最多只能上传3张图片"))
            return
        }
        
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        picker.allowsEditing = false
        present(picker, animated: true)
    }
    
    @objc private func submitButtonTapped() {
        // 提交工单（submitWorkOrder）
        let description = descriptionTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        if description.isEmpty {
            SVProgressHUD.showError(withStatus: LocalString("请输入问题或建议"))
            return
        }
        
        if uploadingCount > 0 {
            SVProgressHUD.showError(withStatus: LocalString("图片正在上传中，请稍候"))
            return
        }
        
        // 根据当前图片列表，构建上传路径列表
        var currentUploadedPaths: [String] = []
        for imagePath in imagePaths {
            if let relativePath = imagePathToRelativePath[imagePath], !relativePath.isEmpty {
                currentUploadedPaths.append(relativePath)
            }
        }
        
        // 构建图片路径字符串（用逗号分隔）
        let imagePathsString = currentUploadedPaths.joined(separator: ",")
        
        KittenXLog("当前图片数量: \(imagePaths.count)")
        KittenXLog("已上传路径数量: \(currentUploadedPaths.count)")
        KittenXLog("图片路径: \(imagePathsString)")
        
        // 调用提交接口（SubmitWorkOrderApi）
        SVProgressHUD.show()
        
        let params: [String: Any] = [
            "orderDescribe": description,
            "image": imagePathsString
        ]
        
        NetworkManager.shared.POST(MaterialAPI.workOrderSubmit, parameters: params, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            guard let self = self,
                  let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int else {
                SVProgressHUD.showError(withStatus: LocalString("提交失败"))
                return
            }
            
            if code == 0 {
                SVProgressHUD.showSuccess(withStatus: LocalString("提交成功"))
                // 延迟返回上一页（finish()）
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.navigationController?.popViewController(animated: true)
                }
            } else {
                let errorMsg = dict["promptType"] as? String ?? LocalString("提交失败")
                SVProgressHUD.showError(withStatus: errorMsg)
            }
        }, failure: { error in
            // 错误提示由 NetworkManager 自动显示
            SVProgressHUD.dismiss()
        })
    }
    
    // MARK: - Image Upload
    
    /// 保存图片到临时目录
    private func saveImageToTempDirectory(_ image: UIImage) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }
        
        let fileName = "contact_us_image_\(Int(Date().timeIntervalSince1970 * 1000)).jpg"
        let tempDir = NSTemporaryDirectory()
        let filePath = (tempDir as NSString).appendingPathComponent(fileName)
        
        do {
            try imageData.write(to: URL(fileURLWithPath: filePath))
            return filePath
        } catch {
            KittenXError("保存图片失败: \(error.localizedDescription)")
            return nil
        }
    }
    
    /// 上传图片到AWS
    private func uploadImageToAws(_ imagePath: String) {
        SVProgressHUD.show()
        uploadingCount += 1
        
        // 获取文件后缀
        let fileName = (imagePath as NSString).lastPathComponent
        var suffix = (fileName as NSString).pathExtension
        if suffix.isEmpty {
            suffix = "jpg"
        }
        
        // 调用AWS上传接口获取配置（AwsUploadApi，typeCode=WORK_ORDER）
        let params: [String: Any] = [
            "typeCode": "workOrder",
            "suffix": suffix
        ]
        
        KittenXLog("开始上传图片，typeCode=workOrder, suffix=\(suffix)")
        
        NetworkManager.shared.POST(MaterialAPI.awsUpload, parameters: params, success: { [weak self] responseObject in
            guard let self = self,
                  let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0,
                  let data = dict["data"] as? [String: Any],
                  let poolId = data["poolId"] as? String,
                  let region = data["region"] as? String,
                  let bucket = data["bucket"] as? String,
                  let filePathName = data["filePathName"] as? String else {
                self?.uploadingCount -= 1
                if self?.uploadingCount == 0 {
                    SVProgressHUD.dismiss()
                }
                let errorMsg = (responseObject as? [String: Any])?["message"] as? String ?? LocalString("获取上传配置失败")
                SVProgressHUD.showError(withStatus: errorMsg)
                return
            }
            
            // 上传到S3（uploadToS3）
            guard let image = UIImage(contentsOfFile: imagePath) else {
                self.uploadingCount -= 1
                if self.uploadingCount == 0 {
                    SVProgressHUD.dismiss()
                }
                SVProgressHUD.showError(withStatus: LocalString("图片加载失败"))
                return
            }
            
            AWSUploader.shared.uploadImage(
                image,
                poolId: poolId,
                region: region,
                bucket: bucket,
                filePathName: filePathName,
                progress: nil,
                success: { [weak self] fullUrl, relativePath in
                    guard let self = self else { return }
                    // 上传成功，保存相对路径
                    self.uploadedRelativePaths.append(relativePath)
                    self.imagePathToRelativePath[imagePath] = relativePath
                    self.uploadingCount -= 1
                    
                    KittenXLog("图片上传成功: \(relativePath)")
                    KittenXLog("原始路径: \(imagePath)")
                    
                    if self.uploadingCount == 0 {
                        SVProgressHUD.dismiss()
                    }
                },
                failure: { [weak self] error in
                    guard let self = self else { return }
                    self.uploadingCount -= 1
                    if self.uploadingCount == 0 {
                        SVProgressHUD.dismiss()
                    }
                    KittenXError("上传到S3失败: \(error.localizedDescription)")
                    SVProgressHUD.showError(withStatus: String(format: LocalString("上传图片失败: %@"), error.localizedDescription))
                }
            )
        }, failure: { [weak self] error in
            guard let self = self else { return }
            self.uploadingCount -= 1
            if self.uploadingCount == 0 {
                SVProgressHUD.dismiss()
            }
            KittenXError("上传图片失败: \(error.localizedDescription)")
            SVProgressHUD.showError(withStatus: String(format: LocalString("上传图片失败: %@"), error.localizedDescription))
        })
    }
    
    // MARK: - Delete Image
    
    private func deleteImage(at index: Int) {
        if index >= 0 && index < imagePaths.count {
            let imagePath = imagePaths[index]
            // 同时移除对应的上传路径
            if let relativePath = imagePathToRelativePath[imagePath],
               uploadedRelativePaths.contains(relativePath) {
                uploadedRelativePaths.removeAll { $0 == relativePath }
            }
            imagePathToRelativePath.removeValue(forKey: imagePath)
            
            selectedImages.remove(at: index)
            imagePaths.remove(at: index)
            imagesCollectionView.reloadData()
            updateImageCountDisplay()
        }
    }
    
    // MARK: - UITextView Notification
    
    @objc private func textViewTextDidChange(_ notification: Notification) {
        placeholderLabel.isHidden = !descriptionTextView.text.isEmpty
    }
}

// MARK: - UICollectionViewDataSource

extension ContactUsViewController: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        // 显示已选图片 + 添加按钮（如果未达到最大数量）
        let count = selectedImages.count
        if count < kMaxImageCount {
            return count + 1 // 添加按钮
        }
        return count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: kContactUsImageCellId, for: indexPath) as! ContactUsImageCell
        
        // 添加按钮始终在第一个位置（如果未达到最大数量）
        let showAddButton = (selectedImages.count < kMaxImageCount)
        if showAddButton && indexPath.item == 0 {
            // 显示添加按钮
            cell.configure(with: nil, showDelete: false)
            cell.deleteBlock = nil
        } else {
            // 显示已选图片（需要调整索引，因为第一个位置是添加按钮）
            let imageIndex = showAddButton ? (indexPath.item - 1) : indexPath.item
            if imageIndex >= 0 && imageIndex < selectedImages.count {
                let image = selectedImages[imageIndex]
                cell.configure(with: image, showDelete: true)
                
                let finalIndex = imageIndex // 保存索引用于删除
                cell.deleteBlock = { [weak self] in
                    self?.deleteImage(at: finalIndex)
                }
            }
        }
        
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension ContactUsViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 上传图片的item尺寸改为65*65
        return CGSize(width: 65, height: 65)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // 添加按钮始终在第一个位置（如果未达到最大数量）
        let showAddButton = (selectedImages.count < kMaxImageCount)
        if showAddButton && indexPath.item == 0 {
            // 点击添加按钮
            selectPhoto()
        }
        // 点击已选图片，不做处理（删除通过删除按钮）
    }
}

// MARK: - UITextViewDelegate

extension ContactUsViewController: UITextViewDelegate {
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        // 开始编辑时，滚动到可见区域
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let rect = textView.convert(textView.bounds, to: self.scrollView)
            self.scrollView.scrollRectToVisible(rect, animated: true)
        }
    }
    
    func textViewDidChange(_ textView: UITextView) {
        // 更新占位符显示状态
        placeholderLabel.isHidden = !textView.text.isEmpty
    }
}

// MARK: - UIImagePickerControllerDelegate

extension ContactUsViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let image = info[.originalImage] as? UIImage, selectedImages.count < kMaxImageCount {
            // 保存图片到临时目录（copyUriToPrivateFile）
            if let imagePath = saveImageToTempDirectory(image) {
                selectedImages.append(image)
                imagePaths.append(imagePath)
                imagesCollectionView.reloadData()
                updateImageCountDisplay()
                
                // 开始上传到AWS（uploadImageToAws）
                uploadImageToAws(imagePath)
            } else {
                SVProgressHUD.showError(withStatus: LocalString("处理图片失败"))
            }
        }
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

