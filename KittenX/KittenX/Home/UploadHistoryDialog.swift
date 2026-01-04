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
        imageView.layer.cornerRadius = 10
        imageView.layer.masksToBounds = true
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
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor(red: 0.0, green: 0.8, blue: 0.5, alpha: 1.0).cgColor
        view.layer.cornerRadius = 10
        view.isHidden = true
        return view
    }()
    
    var isSelectedState: Bool = false {
        didSet {
            selectedView.isHidden = !isSelectedState
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.height.equalTo(60)
        }
        
        contentView.addSubview(deleteButton)
        deleteButton.snp.makeConstraints { make in
            make.right.bottom.equalToSuperview()
            make.width.equalTo(22)
            make.height.equalTo(18)
        }
        
        contentView.addSubview(selectedView)
        selectedView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    func configure(with historyItem: UploadHistoryItem) {
        guard let imageUri = historyItem.imageUri as String?, !imageUri.isEmpty else {
            imageView.image = UIImage(systemName: "photo")
            return
        }
        
        // 优先使用AWS URL显示图片（如果本地文件不存在）
        // 1. 如果是HTTP/HTTPS URL，直接使用
        if imageUri.hasPrefix("http://") || imageUri.hasPrefix("https://") {
            imageView.sd_setImage(with: URL(string: imageUri), placeholderImage: UIImage(systemName: "photo"))
            return
        }
        
        // 2. 尝试加载本地路径
        if let localImage = UIImage(contentsOfFile: imageUri) {
            imageView.image = localImage
            return
        }
        
        // 3. 本地文件不存在，尝试使用AWS路径
        if let awsFullPath = historyItem.awsFullPath as String?, !awsFullPath.isEmpty {
            if awsFullPath.hasPrefix("http://") || awsFullPath.hasPrefix("https://") {
                imageView.sd_setImage(with: URL(string: awsFullPath), placeholderImage: UIImage(systemName: "photo"))
                return
            }
        }
        
        // 4. 如果awsFullPath也不可用，尝试使用awsRelativePath
        if let awsRelativePath = historyItem.awsRelativePath as String?, !awsRelativePath.isEmpty {
            if awsRelativePath.hasPrefix("http://") || awsRelativePath.hasPrefix("https://") {
                imageView.sd_setImage(with: URL(string: awsRelativePath), placeholderImage: UIImage(systemName: "photo"))
                return
            }
        }
        
        // 5. 所有方式都失败，显示占位图
        imageView.image = UIImage(systemName: "photo")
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
        contentView.backgroundColor = UIColor(white: 0.2, alpha: 1.0)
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
    
    private lazy var dialogView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(0x00191A)
        view.layer.cornerRadius = 20
        view.layer.masksToBounds = true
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
        let button = GradientButton.button(
            title: LocalString("上传"),
            startColor: UIColor(red: 10/255.0, green: 234/255.0, blue: 111/255.0, alpha: 1.0),
            endColor: UIColor(red: 28/255.0, green: 179/255.0, blue: 193/255.0, alpha: 1.0)
        )
        button.setTitleColor(UIColor.hex(0x333333), for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.cornerRadius = 12
        button.buttonHeight = 48
        button.addTarget(self, action: #selector(uploadButtonTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    private lazy var generateButton: GradientButton = {
        let button = GradientButton.button(
            title: LocalString("生成"),
            startColor: UIColor(red: 133/255.0, green: 250/255.0, blue: 255/255.0, alpha: 1.0),
            endColor: UIColor(red: 231/255.0, green: 252/255.0, blue: 196/255.0, alpha: 1.0)
        )
        button.setTitleColor(UIColor.hex(0x333333), for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.cornerRadius = 12
        button.buttonHeight = 48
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
            make.width.height.equalTo(23)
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
            make.height.equalTo(48)
        }
        
        dialogView.addSubview(generateButton)
        generateButton.snp.makeConstraints { make in
            make.top.equalTo(uploadButton.snp.bottom).offset(12)
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(48)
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

