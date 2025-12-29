//
//  MaterialCollectionViewCell.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage

/// 素材CollectionView Cell代理
protocol MaterialCollectionViewCellDelegate: AnyObject {
    func materialCollectionViewCell(_ cell: MaterialCollectionViewCell, didTapLikeWithModel model: MaterialItemModel)
}

/// 素材CollectionView Cell
class MaterialCollectionViewCell: UICollectionViewCell {
    
    // MARK: - UI Components
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 5.0
        view.layer.masksToBounds = true
        return view
    }()
    
    /// 素材图片
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 10.0
        imageView.layer.masksToBounds = true
        imageView.backgroundColor = UIColor.hex(0x1D2B2C)
        return imageView
    }()
    
    /// VIP图标
    private lazy var vipIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_vip_list_light")
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        return imageView
    }()
    
    /// 点赞容器
    private lazy var likeContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        view.layer.cornerRadius = 12.0
        view.layer.masksToBounds = true
        view.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(likeContainerTapped(_:)))
        view.addGestureRecognizer(tap)
        return view
    }()
    
    /// 点赞图标
    private lazy var likeIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 点赞数量
    private lazy var likeCountLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(12)
        return label
    }()
    
    // MARK: - Properties
    
    /// 代理
    weak var delegate: MaterialCollectionViewCellDelegate?
    
    /// 是否显示点赞按钮，默认为YES
    var showLikeButton: Bool = true {
        didSet {
            likeContainerView.isHidden = !showLikeButton
        }
    }
    
    /// 当前绑定的model
    private var currentModel: MaterialItemModel?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        // 取消当前图片加载任务
        imageView.sd_cancelCurrentImageLoad()
        imageView.image = nil
        currentModel = nil
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 素材图片
        containerView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // VIP图标
        containerView.addSubview(vipIconView)
        vipIconView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.right.equalToSuperview().offset(-8)
            make.width.equalTo(27)
            make.height.equalTo(20)
        }
        
        // 点赞容器
        containerView.addSubview(likeContainerView)
        likeContainerView.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-10)
            make.bottom.equalToSuperview().offset(-10)
        }
        
        // 点赞图标
        likeContainerView.addSubview(likeIconView)
        likeIconView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.top.equalToSuperview().offset(4)
            make.bottom.equalToSuperview().offset(-4)
            make.width.height.equalTo(16)
        }
        
        // 点赞数量
        likeContainerView.addSubview(likeCountLabel)
        likeCountLabel.snp.makeConstraints { make in
            make.left.equalTo(likeIconView.snp.right).offset(4)
            make.right.equalToSuperview().offset(-8)
            make.centerY.equalTo(likeIconView)
        }
        
        showLikeButton = true
    }
    
    // MARK: - Actions
    
    @objc private func likeContainerTapped(_ gesture: UITapGestureRecognizer) {
        guard let model = currentModel else { return }
        delegate?.materialCollectionViewCell(self, didTapLikeWithModel: model)
    }
    
    // MARK: - Configure
    
    /// 配置Cell
    /// - Parameter model: 素材模型
    func configure(with model: MaterialItemModel) {
        currentModel = model
        
        // 加载图片
        if let url = URL(string: model.materialUrl) {
            imageView.sd_setImage(with: url, placeholderImage: VectorImageHelper.defaultLoadingImage(), options: .retryFailed) { [weak self] image, error, _, _ in
                if error != nil {
                    self?.imageView.image = UIImage(named: "image_error_ic")
                    self?.imageView.backgroundColor = UIColor.hex(0x1D2B2C)
                } else {
                    self?.imageView.backgroundColor = UIColor.hex(0x1D2B2C)
                }
            }
        } else {
            imageView.image = UIImage(named: "image_error_ic")
            imageView.backgroundColor = UIColor.hex(0x1D2B2C)
        }
        
        // 设置VIP图标显示/隐藏
        vipIconView.isHidden = model.onlyVip != 1
        
        // 设置点赞状态
        let favoriteQty = model.favoriteQty ?? 0
        likeCountLabel.text = "\(favoriteQty)"
        
        // 设置点赞图标（根据isFavorite显示不同图标）
        // 使用与安卓相同的图片资源命名：icon_home_collection_light / icon_home_collection_dark
        if model.isFavorite {
            likeIconView.image = UIImage(named: "icon_home_collection_light")
        } else {
            likeIconView.image = UIImage(named: "icon_home_collection_dark")
        }
    }
}

