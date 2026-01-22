//
//  GenerateListCell.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SDWebImage

/// 生成列表Cell
class GenerateListCell: UITableViewCell {
    
    // MARK: - UI Components
    
    /// 外层容器（对应CardView）
    private lazy var outerContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.03) // #FFFFFF 3%不透明度
        view.layer.cornerRadius = 15
        view.layer.masksToBounds = true
        return view
    }()
    
    /// 内层容器（对应LinearLayout）
    private lazy var innerContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 标题Label
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.bold(15)
        label.textColor = .white
        return label
    }()
    
    /// 时间Label
    private lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.regular(12)
        label.textColor = UIColor.hex(0x999999) // black9
        return label
    }()
    
    /// 图片卡片容器
    private lazy var imageCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 10
        view.layer.masksToBounds = true
        return view
    }()
    
    /// 封面图
    private lazy var coverImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 10
        imageView.layer.masksToBounds = true
        return imageView
    }()
    
    /// VIP图标
    private lazy var vipImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_vip_list_light")
        imageView.isHidden = true
        return imageView
    }()
    
    /// 生成中GIF图
    private lazy var loadingGifImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        // 加载GIF图片（从Bundle中加载）
        if let gifURL = Bundle.main.url(forResource: "mine_loading", withExtension: "gif") {
            imageView.sd_setImage(with: gifURL)
        } else if let gifPath = Bundle.main.path(forResource: "mine_loading", ofType: "gif") {
            imageView.sd_setImage(with: URL(fileURLWithPath: gifPath))
        }
        return imageView
    }()
    
    /// 加载GIF图片
    private func loadGifImage() {
        // 加载GIF图片（从Bundle中加载）
        if let gifURL = Bundle.main.url(forResource: "mine_loading", withExtension: "gif") {
            // 使用SDWebImage加载GIF，确保动画播放
            loadingGifImageView.sd_setImage(with: gifURL, placeholderImage: nil, options: [.retryFailed]) { [weak self] image, error, cacheType, url in
                if let image = image {
                    // 确保GIF动画播放
                    self?.loadingGifImageView.image = image
                }
            }
        } else if let gifPath = Bundle.main.path(forResource: "mine_loading", ofType: "gif") {
            loadingGifImageView.sd_setImage(with: URL(fileURLWithPath: gifPath), placeholderImage: nil, options: [.retryFailed]) { [weak self] image, error, cacheType, url in
                if let image = image {
                    // 确保GIF动画播放
                    self?.loadingGifImageView.image = image
                }
            }
        } else {
            // 尝试从Assets中加载（虽然不推荐，但作为fallback）
            if let gifImage = UIImage(named: "mine_loading") {
                loadingGifImageView.image = gifImage
            }
        }
    }
    
    /// 状态标签
    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.regular(12)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    /// 状态标签渐变背景layer
    private var statusGradientLayer: CAGradientLayer?
    
    /// 状态标签背景容器
    private lazy var statusBackgroundView: UIView = {
        let view = UIView()
        view.layer.masksToBounds = true
        view.isHidden = true // 默认隐藏
        return view
    }()
    
    /// 进度点视图数组
    
    // MARK: - Initialization
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 更新状态标签的渐变背景layer的frame和圆角
        if let gradientLayer = statusGradientLayer, gradientLayer.superlayer != nil {
            let parentLayer = gradientLayer.superlayer!
            gradientLayer.frame = parentLayer.bounds
            // 状态标签在图片右下角，只保留左上和右下的圆角（去掉右上和左下）
            let path = UIBezierPath()
            let width = parentLayer.bounds.size.width
            let height = parentLayer.bounds.size.height
            let topLeft: CGFloat = 12
            let topRight: CGFloat = 0  // 右上无圆角
            let bottomLeft: CGFloat = 0  // 左下无圆角
            let bottomRight: CGFloat = 0  // 右下无圆角（因为紧贴边缘）
            
            path.move(to: CGPoint(x: topLeft, y: 0))
            path.addLine(to: CGPoint(x: width - topRight, y: 0))
            if topRight > 0 {
                path.addQuadCurve(to: CGPoint(x: width, y: topRight), controlPoint: CGPoint(x: width, y: 0))
            } else {
                path.addLine(to: CGPoint(x: width, y: 0))
            }
            path.addLine(to: CGPoint(x: width, y: height - bottomRight))
            if bottomRight > 0 {
                path.addQuadCurve(to: CGPoint(x: width - bottomRight, y: height), controlPoint: CGPoint(x: width, y: height))
            } else {
                path.addLine(to: CGPoint(x: width, y: height))
            }
            path.addLine(to: CGPoint(x: bottomLeft, y: height))
            if bottomLeft > 0 {
                path.addQuadCurve(to: CGPoint(x: 0, y: height - bottomLeft), controlPoint: CGPoint(x: 0, y: height))
            } else {
                path.addLine(to: CGPoint(x: 0, y: height))
            }
            path.addLine(to: CGPoint(x: 0, y: topLeft))
            path.addQuadCurve(to: CGPoint(x: topLeft, y: 0), controlPoint: CGPoint(x: 0, y: 0))
            path.close()
            
            let maskLayer = CAShapeLayer()
            maskLayer.path = path.cgPath
            gradientLayer.mask = maskLayer
        }
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        // 外层容器
        contentView.addSubview(outerContainerView)
        outerContainerView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(10)
            make.right.equalToSuperview().offset(-10)
            make.top.equalToSuperview().offset(5)
            make.bottom.equalToSuperview().offset(-5)
        }
        
        // 内层容器
        outerContainerView.addSubview(innerContainerView)
        innerContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(16)
        }
        
        // 标题Label（x轴居中）
        innerContainerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
        }
        
        // 时间Label（x轴居中，在标题下面，距离标题底部8）
        innerContainerView.addSubview(timeLabel)
        timeLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
        }
        
        // 图片卡片容器（x轴居中，距离时间底部15）
        innerContainerView.addSubview(imageCardView)
        imageCardView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(175)
            make.height.equalTo(220)
            make.top.equalTo(timeLabel.snp.bottom).offset(15)
            make.bottom.equalToSuperview().offset(-10)
        }
        
        // 封面图
        imageCardView.addSubview(coverImageView)
        coverImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // VIP图标
        imageCardView.addSubview(vipImageView)
        vipImageView.snp.makeConstraints { make in
            make.top.right.equalToSuperview().inset(8)
        }
        
        // 生成中GIF图（居中显示）
        imageCardView.addSubview(loadingGifImageView)
        loadingGifImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(42)
        }
        
        // 状态标签背景容器（添加到coverImageView上，右下角，紧贴边缘）
        coverImageView.addSubview(statusBackgroundView)
        statusBackgroundView.snp.makeConstraints { make in
            make.bottom.right.equalToSuperview()
            make.height.equalTo(24)
        }
        
        // 创建渐变背景layer
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.hex(0xC1BFE6).cgColor, // 从左
            UIColor.hex(0xEA88DE).cgColor  // 到右
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        statusBackgroundView.layer.addSublayer(gradientLayer)
        statusGradientLayer = gradientLayer
        
        // 状态标签（x轴居中，宽度自适应内容）
        statusBackgroundView.addSubview(statusLabel)
        statusLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview()
            make.top.bottom.equalToSuperview()
            make.left.greaterThanOrEqualToSuperview().offset(8)
            make.right.lessThanOrEqualToSuperview().offset(-8)
        }
        
        // 让背景容器的宽度根据label的内容自动调整（最小宽度40，最大宽度不限制）
        statusBackgroundView.snp.makeConstraints { make in
            make.width.greaterThanOrEqualTo(40)
        }
        
        // 设置label的压缩和抗拉伸优先级，确保文字可见
        statusLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        statusLabel.setContentHuggingPriority(.required, for: .horizontal)
    }
    
    // MARK: - Configure
    
    /// 配置Cell
    /// - Parameter model: 生成任务模型
    func configure(with model: CreateTaskModel) {
        // 设置标题
        titleLabel.text = model.typeRemark.isEmpty ? "AI face changing" : model.typeRemark
        
        // 设置时间
        timeLabel.text = formatDateTime(model.addDate)
        
        // 设置状态标签
        statusLabel.text = model.statusRemark.isEmpty ? LocalString("mine_in_queue") : model.statusRemark
        
        // 设置完文字后，让label根据内容调整大小
        statusLabel.sizeToFit()
        
        // 根据label的实际宽度调整背景容器的宽度（label宽度 + 左右边距16）
        let labelWidth = statusLabel.frame.width > 0 ? statusLabel.frame.width : statusLabel.intrinsicContentSize.width
        statusBackgroundView.snp.remakeConstraints { make in
            make.bottom.right.equalToSuperview()
            make.height.equalTo(24)
            make.width.equalTo(max(labelWidth + 16, 40)) // 最小宽度40
        }
        
        
        // 设置VIP图标显示/隐藏
        vipImageView.isHidden = model.onlyVip != 1
        
        // 根据status状态显示不同内容
        switch model.status {
        case 1, 2: // 排队中、生成中
            showLoadingState(model)
        case 3: // 生成成功
            showCompletedState(model)
        default: // 其他状态
            showDefaultState(model)
        }
    }
    
    // MARK: - State Methods
    
    private func showLoadingState(_ createTask: CreateTaskModel) {
        coverImageView.isHidden = false
        coverImageView.backgroundColor = UIColor.hex(0x36295F)
        
        // 恢复原始约束
        coverImageView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 设置渐变背景
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.hex(0xCECDF5).cgColor,
            UIColor.hex(0xF0CADB).cgColor,
            UIColor.hex(0xCFCBF5).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0, y: 1)
        gradientLayer.cornerRadius = 10
        
        // 移除旧的渐变层
        coverImageView.layer.sublayers?.forEach { layer in
            if layer is CAGradientLayer {
                layer.removeFromSuperlayer()
            }
        }
        coverImageView.layer.insertSublayer(gradientLayer, at: 0)
        coverImageView.image = nil
        
        // 显示生成中GIF图
        loadingGifImageView.isHidden = false
        // 确保GIF动画播放
        loadGifImage()
        
        // 显示状态标签（在图片右下角）
        statusBackgroundView.isHidden = false
        
    }
    
    private func showCompletedState(_ createTask: CreateTaskModel) {
        coverImageView.isHidden = false
        
        // 去掉渐变背景
        coverImageView.layer.sublayers?.forEach { layer in
            if layer is CAGradientLayer {
                layer.removeFromSuperlayer()
            }
        }
        coverImageView.backgroundColor = UIColor.white.withAlphaComponent(0.03) // #FFFFFF 3%不透明度
        
        // 加载图片
        if !createTask.imageUrl.isEmpty, let url = URL(string: createTask.imageUrl) {
            coverImageView.sd_setImage(with: url, placeholderImage: VectorImageHelper.defaultLoadingImage(), options: .retryFailed) { [weak self] image, error, _, _ in
                if error != nil {
                    self?.setFailureImage()
                } else {
                    self?.coverImageView.contentMode = .scaleAspectFill
                    self?.coverImageView.backgroundColor = UIColor.white.withAlphaComponent(0.03) // #FFFFFF 3%不透明度
                    // 恢复原始约束
                    self?.coverImageView.snp.remakeConstraints { make in
                        make.edges.equalToSuperview()
                    }
                }
            }
        } else {
            setFailureImage()
        }
        
        // 隐藏生成中GIF图
        loadingGifImageView.isHidden = true
        
        // 隐藏状态标签（在图片右下角）
        statusBackgroundView.isHidden = true
        
    }
    
    private func showDefaultState(_ createTask: CreateTaskModel) {
        coverImageView.isHidden = false
        
        // 去掉渐变背景
        coverImageView.layer.sublayers?.forEach { layer in
            if layer is CAGradientLayer {
                layer.removeFromSuperlayer()
            }
        }
        coverImageView.backgroundColor = UIColor.white.withAlphaComponent(0.03) // #FFFFFF 3%不透明度
        setFailureImage()
        
        // 隐藏生成中GIF图
        loadingGifImageView.isHidden = true
        
        // 显示状态标签（在图片右下角）
        statusBackgroundView.isHidden = false
    }
    
    
    private func setFailureImage() {
        if let failureImage = UIImage(named: "icon_failure_default_ image") {
            coverImageView.image = failureImage
            coverImageView.contentMode = .scaleAspectFit
            coverImageView.backgroundColor = UIColor.white.withAlphaComponent(0.03) // #FFFFFF 3%不透明度
            // 设置左右边距10，高度自适应
            coverImageView.snp.remakeConstraints { make in
                make.left.equalToSuperview().offset(10)
                make.right.equalToSuperview().offset(-10)
                make.top.bottom.equalToSuperview()
            }
        } else {
            coverImageView.image = UIImage(named: "image_error_ic")
            coverImageView.contentMode = .scaleAspectFill
            coverImageView.backgroundColor = UIColor.white.withAlphaComponent(0.03) // #FFFFFF 3%不透明度
            // 恢复原始约束
            coverImageView.snp.remakeConstraints { make in
                make.edges.equalToSuperview()
            }
        }
    }
    
    private func formatDateTime(_ dateTimeStr: String) -> String {
        guard !dateTimeStr.isEmpty else {
            return ""
        }
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        outputFormatter.locale = Locale.current
        
        let inputFormats = [
            "yyyy-MM-dd'T'HH:mm:ss.SSSXXX",
            "yyyy-MM-dd'T'HH:mm:ss.SSS",
            "yyyy-MM-dd'T'HH:mm:ss",
            "yyyy-MM-dd HH:mm:ss",
            "yyyy-MM-dd HH:mm"
        ]
        
        for format in inputFormats {
            let inputFormatter = DateFormatter()
            inputFormatter.dateFormat = format
            inputFormatter.locale = Locale.current
            if let date = inputFormatter.date(from: dateTimeStr) {
                return outputFormatter.string(from: date)
            }
        }
        
        KittenXError("无法解析日期格式: \(dateTimeStr)")
        return dateTimeStr
    }
}

