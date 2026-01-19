//
//  UploadHistoryDialog.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage

/// 上传历史记录动作监听器
protocol UploadHistoryDialogDelegate: AnyObject {
    /// 选择了新图片
    /// - Parameters:
    ///   - dialog: 弹窗实例
    ///   - imagePath: 图片路径
    func uploadHistoryDialog(_ dialog: UploadHistoryDialog, didSelectImage imagePath: String)
    
    /// 从历史记录生成
    /// - Parameters:
    ///   - dialog: 弹窗实例
    ///   - historyItem: 历史记录项
    func uploadHistoryDialog(_ dialog: UploadHistoryDialog, didGenerateFromHistory historyItem: UploadHistoryItem)
    
    /// 请求图片选择（需要打开相册）
    /// - Parameter dialog: 弹窗实例
    func uploadHistoryDialogDidRequestImageSelection(_ dialog: UploadHistoryDialog)
}

/// 添加新项数据模型
private class AddNewItem: NSObject {}

/// 历史记录项Cell
private class HistoryItemCell: UICollectionViewCell {
    
    lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        // 圆角：左上20、左下12、右上12、右下20（在layoutSubviews中通过mask设置）
        return imageView
    }()
    
    lazy var deleteButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_photo_delete"), for: .normal)
        button.backgroundColor = .clear
        return button
    }()
    
    lazy var selectedView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear // 去掉背景色
        view.layer.borderWidth = 0 // 去掉边框
        view.layer.borderColor = UIColor.clear.cgColor // 设置为透明
        view.layer.cornerRadius = 10
        view.isHidden = true
        return view
    }()
    
    /// 边框层（用于显示选中状态的边框）
    private var borderLayer: CAShapeLayer?
    
    var isSelectedState: Bool = false {
        didSet {
            selectedView.isHidden = !isSelectedState
            // 选中状态时给 imageView 添加边框
            if isSelectedState {
                updateBorderLayer()
            } else {
                removeBorderLayer()
            }
        }
    }
    
    /// 更新边框层
    private func updateBorderLayer() {
        removeBorderLayer()
        
        let bounds = contentView.bounds
        guard bounds.width > 0 && bounds.height > 0 else {
            return
        }
        
        let topLeft: CGFloat = 20
        let topRight: CGFloat = 12
        let bottomLeft: CGFloat = 12
        let bottomRight: CGFloat = 20
        let borderWidth: CGFloat = 2
        
        // 创建边框路径（向内缩进 borderWidth/2，确保边框完全可见）
        let path = UIBezierPath()
        let inset = borderWidth / 2
        
        // 从左上角开始，顺时针绘制
        // 左上角圆角起点
        path.move(to: CGPoint(x: topLeft, y: inset))
        path.addLine(to: CGPoint(x: bounds.width - topRight, y: inset))
        // 右上角圆角
        path.addArc(withCenter: CGPoint(x: bounds.width - topRight, y: topRight), 
                   radius: topRight - inset, 
                   startAngle: -CGFloat.pi / 2, 
                   endAngle: 0, 
                   clockwise: true)
        
        // 右边（从右上角圆角结束点到右下角圆角起点）
        path.addLine(to: CGPoint(x: bounds.width - inset, y: bounds.height - bottomRight))
        // 右下角圆角
        path.addArc(withCenter: CGPoint(x: bounds.width - bottomRight, y: bounds.height - bottomRight), 
                   radius: bottomRight - inset, 
                   startAngle: 0, 
                   endAngle: CGFloat.pi / 2, 
                   clockwise: true)
        
        // 底边（从右下角圆角结束点到左下角圆角起点）
        path.addLine(to: CGPoint(x: bottomLeft, y: bounds.height - inset))
        // 左下角圆角
        path.addArc(withCenter: CGPoint(x: bottomLeft, y: bounds.height - bottomLeft), 
                   radius: bottomLeft - inset, 
                   startAngle: CGFloat.pi / 2, 
                   endAngle: CGFloat.pi, 
                   clockwise: true)
        
        // 左边（从左下角圆角结束点到左上角圆角起点）
        path.addLine(to: CGPoint(x: inset, y: topLeft))
        // 左上角圆角
        path.addArc(withCenter: CGPoint(x: topLeft, y: topLeft), 
                   radius: topLeft - inset, 
                   startAngle: CGFloat.pi, 
                   endAngle: -CGFloat.pi / 2, 
                   clockwise: true)
        
        path.close()
        
        let borderLayer = CAShapeLayer()
        borderLayer.frame = bounds // 设置 frame，确保边框层正确显示
        borderLayer.path = path.cgPath
        borderLayer.strokeColor = UIColor.hex(0xEE22FD).cgColor
        borderLayer.fillColor = UIColor.clear.cgColor
        borderLayer.lineWidth = borderWidth
        // 将边框层添加到 contentView 上，而不是 imageView，避免被 mask 裁剪
        contentView.layer.addSublayer(borderLayer)
        self.borderLayer = borderLayer
    }
    
    /// 移除边框层
    private func removeBorderLayer() {
        borderLayer?.removeFromSuperlayer()
        borderLayer = nil
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.backgroundColor = .clear // 设置为透明
        
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.height.equalTo(60)
        }
        
        contentView.addSubview(deleteButton)
        deleteButton.snp.makeConstraints { make in
            make.right.top.equalToSuperview() // 移动到右上角
            make.width.height.equalTo(12) // 改为12*12
        }
        // 确保删除按钮在最上层，不被边框挡住
        deleteButton.layer.zPosition = 1000
        
        contentView.addSubview(selectedView)
        selectedView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 确保删除按钮在最上层，不被边框挡住
        contentView.bringSubviewToFront(deleteButton)
        
        // 设置圆角：左上20、左下12、右上12、右下20
        let bounds = imageView.bounds
        if bounds.width > 0 && bounds.height > 0 {
            let topLeft: CGFloat = 20
            let topRight: CGFloat = 12
            let bottomLeft: CGFloat = 12
            let bottomRight: CGFloat = 20
            
            // 使用 UIBezierPath 绘制带不同圆角的路径
            let path = UIBezierPath()
            
            // 从左上角开始，顺时针绘制
            // 左上角圆角
            path.move(to: CGPoint(x: topLeft, y: 0))
            path.addLine(to: CGPoint(x: bounds.width - topRight, y: 0))
            // 右上角圆角
            path.addArc(withCenter: CGPoint(x: bounds.width - topRight, y: topRight), 
                       radius: topRight, 
                       startAngle: -CGFloat.pi / 2, 
                       endAngle: 0, 
                       clockwise: true)
            
            // 右边
            path.addLine(to: CGPoint(x: bounds.width, y: bounds.height - bottomRight))
            // 右下角圆角
            path.addArc(withCenter: CGPoint(x: bounds.width - bottomRight, y: bounds.height - bottomRight), 
                       radius: bottomRight, 
                       startAngle: 0, 
                       endAngle: CGFloat.pi / 2, 
                       clockwise: true)
            
            // 底边
            path.addLine(to: CGPoint(x: bottomLeft, y: bounds.height))
            // 左下角圆角
            path.addArc(withCenter: CGPoint(x: bottomLeft, y: bounds.height - bottomLeft), 
                       radius: bottomLeft, 
                       startAngle: CGFloat.pi / 2, 
                       endAngle: CGFloat.pi, 
                       clockwise: true)
            
            // 左边
            path.addLine(to: CGPoint(x: 0, y: topLeft))
            // 左上角圆角
            path.addArc(withCenter: CGPoint(x: topLeft, y: topLeft), 
                       radius: topLeft, 
                       startAngle: CGFloat.pi, 
                       endAngle: -CGFloat.pi / 2, 
                       clockwise: true)
            
            path.close()
            
            // 创建或更新mask layer
            let maskLayer: CAShapeLayer
            if let existingMask = imageView.layer.mask as? CAShapeLayer {
                maskLayer = existingMask
            } else {
                maskLayer = CAShapeLayer()
                imageView.layer.mask = maskLayer
            }
            
            // 确保 mask 的 frame 正确
            maskLayer.frame = bounds
            maskLayer.path = path.cgPath
            
            // 如果选中状态，更新边框层
            if isSelectedState {
                updateBorderLayer()
            }
        }
    }
    
    func configure(with historyItem: UploadHistoryItem) {
        guard let imageUri = historyItem.imageUri as String?, !imageUri.isEmpty else {
            imageView.image = UIImage(systemName: "photo")
            setNeedsLayout()
            return
        }
        
        // 优先使用AWS URL显示图片（如果本地文件不存在）
        // 1. 如果是HTTP/HTTPS URL，直接使用
        if imageUri.hasPrefix("http://") || imageUri.hasPrefix("https://") {
            imageView.sd_setImage(with: URL(string: imageUri), placeholderImage: UIImage(systemName: "photo")) { [weak self] _, _, _, _ in
                self?.setNeedsLayout()
            }
            return
        }
        
        // 2. 尝试加载本地路径
        if let localImage = UIImage(contentsOfFile: imageUri) {
            imageView.image = localImage
            setNeedsLayout()
            return
        }
        
        // 3. 本地文件不存在，尝试使用AWS路径
        if let awsFullPath = historyItem.awsFullPath as String?, !awsFullPath.isEmpty {
            if awsFullPath.hasPrefix("http://") || awsFullPath.hasPrefix("https://") {
                imageView.sd_setImage(with: URL(string: awsFullPath), placeholderImage: UIImage(systemName: "photo")) { [weak self] _, _, _, _ in
                    self?.setNeedsLayout()
                }
                return
            }
        }
        
        // 4. 如果awsFullPath也不可用，尝试使用awsRelativePath
        if let awsRelativePath = historyItem.awsRelativePath as String?, !awsRelativePath.isEmpty {
            if awsRelativePath.hasPrefix("http://") || awsRelativePath.hasPrefix("https://") {
                imageView.sd_setImage(with: URL(string: awsRelativePath), placeholderImage: UIImage(systemName: "photo")) { [weak self] _, _, _, _ in
                    self?.setNeedsLayout()
                }
                return
            }
        }
        
        // 5. 所有方式都失败，显示占位图
        imageView.image = UIImage(systemName: "photo")
        setNeedsLayout()
    }
    
    func setSelectedState(_ selected: Bool) {
        isSelectedState = selected
    }
}

/// 添加新项Cell
private class AddNewCell: UICollectionViewCell {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.backgroundColor = .clear // 去掉背景色
        contentView.layer.cornerRadius = 10
        contentView.layer.masksToBounds = true
        
        let addIcon = UIImageView()
        addIcon.image = UIImage(named: "icon_photo_add")
        addIcon.contentMode = .scaleAspectFit
        contentView.addSubview(addIcon)
        
        addIcon.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(60)
        }
    }
}

/// 上传历史记录选择弹窗
class UploadHistoryDialog: UIView {
    
    weak var delegate: UploadHistoryDialogDelegate?
    
    private lazy var backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 0, alpha: 0.5)
        return view
    }()
    
    private var gradientLayer: CAGradientLayer?
    
    private lazy var dialogView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 20
        view.layer.masksToBounds = true
        
        // 渐变背景：从上到下#2B1E69、#111225
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.hex(0x2B1E69).cgColor,
            UIColor.hex(0x111225).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        gradientLayer.cornerRadius = 20
        view.layer.insertSublayer(gradientLayer, at: 0)
        
        // 保存gradientLayer引用，以便在layoutSubviews中更新frame
        self.gradientLayer = gradientLayer
        
        return view
    }()
    
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_popup_delete"), for: .normal)
        button.addTarget(self, action: #selector(dismiss), for: .touchUpInside)
        return button
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 15
        layout.minimumInteritemSpacing = 5
        layout.sectionInset = UIEdgeInsets(top: 0, left: 32, bottom: 0, right: 0)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(HistoryItemCell.self, forCellWithReuseIdentifier: "HistoryItemCell")
        collectionView.register(AddNewCell.self, forCellWithReuseIdentifier: "AddNewCell")
        return collectionView
    }()
    
    private lazy var uploadButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("上传"))
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.cornerRadius = 25
        button.buttonHeight = 50
        button.addTarget(self, action: #selector(uploadButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    private lazy var generateButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(LocalString("生成"), for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.backgroundColor = .white
        button.layer.cornerRadius = 25
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(generateButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    private let historyManager = UploadHistoryManager.shared
    private var dataList: [Any] = []
    private var selectedIndex: Int = -1
    
    // MARK: - Class Methods
    
    /// 显示弹窗
    /// - Parameter delegate: 代理
    static func show(delegate: UploadHistoryDialogDelegate) {
        let dialog = UploadHistoryDialog()
        dialog.delegate = delegate
        dialog.setupUI()
        dialog.show()
    }
    
    // MARK: - Helper Methods
    
    /// 安全地获取当前 key window
    private func getKeyWindow() -> UIWindow? {
        var window: UIWindow?
        
        if #available(iOS 13.0, *) {
            // iOS 13+ 从所有connectedScenes中查找window
            for scene in UIApplication.shared.connectedScenes {
                if let windowScene = scene as? UIWindowScene {
                    // 优先查找激活的scene
                    if windowScene.activationState == .foregroundActive {
                        window = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
                        if window != nil {
                            break
                        }
                    }
                }
            }
            
            // 如果还没找到，尝试从所有scene中查找
            if window == nil {
                for scene in UIApplication.shared.connectedScenes {
                    if let windowScene = scene as? UIWindowScene {
                        window = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
                        if window != nil {
                            break
                        }
                    }
                }
            }
        } else {
            // iOS 12及以下版本
            window = UIApplication.shared.delegate?.window ?? nil
            if window == nil {
                window = UIApplication.shared.windows.first(where: { $0.isKeyWindow })
            }
        }
        
        return window
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 更新渐变层的frame
        if let gradientLayer = gradientLayer {
            gradientLayer.frame = dialogView.bounds
        }
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        guard let window = getKeyWindow() else {
            return
        }
        
        frame = window.bounds
        window.addSubview(self)
        
        addSubview(backgroundView)
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismiss))
        backgroundView.addGestureRecognizer(tap)
        
        addSubview(dialogView)
        dialogView.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
        }
        
        let titleBar = UIView()
        dialogView.addSubview(titleBar)
        titleBar.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.left.right.equalToSuperview()
            make.height.equalTo(44)
        }
        
        titleBar.addSubview(closeButton)
        closeButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-20)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(23) // 改为23*23
        }
        
        dialogView.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.top.equalTo(titleBar.snp.bottom).offset(20)
            make.left.right.equalToSuperview()
            make.height.equalTo(120)
        }
        
        dialogView.addSubview(uploadButton)
        uploadButton.snp.makeConstraints { make in
            make.top.equalTo(collectionView.snp.bottom).offset(20)
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(50)
        }
        
        dialogView.addSubview(generateButton)
        generateButton.snp.makeConstraints { make in
            make.top.equalTo(uploadButton.snp.bottom).offset(12)
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(50)
            make.bottom.equalToSuperview().offset(-20)
        }
        
        loadHistoryData()
    }
    
    private func loadHistoryData() {
        dataList.removeAll()
        
        // 添加"添加新图片"项（第一个是AddNewItem）
        dataList.append(AddNewItem())
        
        // 添加历史记录项
        let historyList = historyManager.getUploadHistoryList()
        dataList.append(contentsOf: historyList)
        
        // 自动选中最新的历史记录（如果有的话）
        if dataList.count > 1 {
            // 第一个是添加按钮，第二个是最新的历史记录
            selectedIndex = 1
        }
        
        collectionView.reloadData()
    }
    
    private func show() {
        alpha = 0
        dialogView.transform = CGAffineTransform(translationX: 0, y: dialogView.bounds.size.height)
        
        UIView.animate(withDuration: 0.3) {
            self.alpha = 1
            self.dialogView.transform = .identity
        }
    }
    
    @objc private func dismiss() {
        UIView.animate(withDuration: 0.3, animations: {
            self.alpha = 0
            self.dialogView.transform = CGAffineTransform(translationX: 0, y: self.dialogView.bounds.size.height)
        }) { _ in
            self.removeFromSuperview()
        }
    }
    
    // MARK: - Actions
    
    @objc private func uploadButtonTapped(_ sender: UIButton) {
        delegate?.uploadHistoryDialogDidRequestImageSelection(self)
        dismiss()
    }
    
    @objc private func generateButtonTapped(_ sender: UIButton) {
        var selectedItem: UploadHistoryItem?
        if selectedIndex >= 0 && selectedIndex < dataList.count {
            if let item = dataList[selectedIndex] as? UploadHistoryItem {
                selectedItem = item
            }
        }
        
        if selectedItem == nil {
            // 如果没有选中任何项，使用最新的历史记录
            selectedItem = historyManager.getLatestHistoryItem()
            if selectedItem == nil {
                return
            }
        }
        
        delegate?.uploadHistoryDialog(self, didGenerateFromHistory: selectedItem!)
        dismiss()
    }
    
    @objc private func deleteButtonTapped(_ sender: UIButton) {
        let index = sender.tag
        guard index >= 0 && index < dataList.count,
              let historyItem = dataList[index] as? UploadHistoryItem else {
            return
        }
        
        // 删除历史记录
        historyManager.removeUploadHistory(historyItem.imageUri)
        
        // 重新加载数据
        loadHistoryData()
    }
}

// MARK: - UICollectionViewDataSource

extension UploadHistoryDialog: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let item = dataList[indexPath.item]
        
        if item is AddNewItem {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AddNewCell", for: indexPath) as! AddNewCell
            return cell
        } else if let historyItem = item as? UploadHistoryItem {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HistoryItemCell", for: indexPath) as! HistoryItemCell
            cell.configure(with: historyItem)
            cell.setSelectedState(indexPath.item == selectedIndex)
            
            // 删除按钮点击事件
            cell.deleteButton.tag = indexPath.item
            cell.deleteButton.removeTarget(nil, action: nil, for: .allEvents)
            cell.deleteButton.addTarget(self, action: #selector(deleteButtonTapped(_:)), for: .touchUpInside)
            
            return cell
        }
        
        return UICollectionViewCell()
    }
}

// MARK: - UICollectionViewDelegate

extension UploadHistoryDialog: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = dataList[indexPath.item]
        
        if item is AddNewItem {
            // 点击添加新图片
            delegate?.uploadHistoryDialogDidRequestImageSelection(self)
            dismiss()
        } else if item is UploadHistoryItem {
            // 点击历史记录项，选中状态由内部处理
            let oldIndex = selectedIndex
            selectedIndex = indexPath.item
            
            // 更新选中状态
            if oldIndex >= 0 && oldIndex < dataList.count {
                if let oldCell = collectionView.cellForItem(at: IndexPath(item: oldIndex, section: 0)) as? HistoryItemCell {
                    oldCell.setSelectedState(false)
                }
            }
            
            if let cell = collectionView.cellForItem(at: indexPath) as? HistoryItemCell {
                cell.setSelectedState(true)
            }
        }
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension UploadHistoryDialog: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 历史记录项60x60dp，添加新项也是60x60dp
        return CGSize(width: 60, height: 60)
    }
}

