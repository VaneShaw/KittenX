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
        view.backgroundColor = UIColor(white: 1.0, alpha: 0.031) // #08FFFFFF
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
    
    /// 标题和时间容器
    private lazy var titleTimeContainerView: UIView = {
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
    
    /// 状态标签行容器
    private lazy var statusRowView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.isHidden = true
        return view
    }()
    
    /// 状态标签
    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.regular(12)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    /// 队列信息标签
    private lazy var queueInfoLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.regular(12)
        label.textColor = .white
        return label
    }()
    
    /// 进度点容器
    private lazy var progressDotsContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 状态标签渐变背景layer
    private var statusGradientLayer: CAGradientLayer?
    
    /// 进度点视图数组
    private var progressDotViews: [UIView] = []
    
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
            // 创建自定义圆角路径：topLeft/topRight/bottomLeft/bottomRight: 10/5/5/10
            let path = UIBezierPath()
            let width = parentLayer.bounds.size.width
            let height = parentLayer.bounds.size.height
            let topLeft: CGFloat = 10
            let topRight: CGFloat = 5
            let bottomLeft: CGFloat = 5
            let bottomRight: CGFloat = 10
            
            path.move(to: CGPoint(x: topLeft, y: 0))
            path.addLine(to: CGPoint(x: width - topRight, y: 0))
            path.addQuadCurve(to: CGPoint(x: width, y: topRight), controlPoint: CGPoint(x: width, y: 0))
            path.addLine(to: CGPoint(x: width, y: height - bottomRight))
            path.addQuadCurve(to: CGPoint(x: width - bottomRight, y: height), controlPoint: CGPoint(x: width, y: height))
            path.addLine(to: CGPoint(x: bottomLeft, y: height))
            path.addQuadCurve(to: CGPoint(x: 0, y: height - bottomLeft), controlPoint: CGPoint(x: 0, y: height))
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
        
        // 标题和时间容器
        innerContainerView.addSubview(titleTimeContainerView)
        titleTimeContainerView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(15)
        }
        
        // 标题Label
        titleTimeContainerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.top.bottom.equalToSuperview()
        }
        
        // 时间Label
        titleTimeContainerView.addSubview(timeLabel)
        timeLabel.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-15)
            make.top.bottom.equalToSuperview()
            make.left.greaterThanOrEqualTo(titleLabel.snp.right).offset(15)
        }
        
        // 图片卡片容器
        innerContainerView.addSubview(imageCardView)
        imageCardView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.width.equalTo(175)
            make.height.equalTo(220)
            make.top.equalTo(titleTimeContainerView.snp.bottom).offset(15)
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
        
        // 状态标签行容器
        innerContainerView.addSubview(statusRowView)
        statusRowView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(imageCardView.snp.bottom).offset(10)
            make.height.equalTo(0)
            make.bottom.equalToSuperview()
        }
        
        // 状态标签背景容器
        let statusBackgroundView = UIView()
        statusBackgroundView.layer.masksToBounds = true
        statusRowView.addSubview(statusBackgroundView)
        statusBackgroundView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.height.equalTo(24)
            make.centerY.equalToSuperview()
        }
        
        // 创建渐变背景layer
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.hex(0x8809F4).cgColor,
            UIColor.hex(0xEE22FD).cgColor,
            UIColor.hex(0xFFB28A).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.locations = [0.0, 0.5, 1.0]
        statusBackgroundView.layer.addSublayer(gradientLayer)
        statusGradientLayer = gradientLayer
        
        // 状态标签
        statusBackgroundView.addSubview(statusLabel)
        statusLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 8))
        }
        
        // 进度点容器
        statusRowView.addSubview(progressDotsContainer)
        progressDotsContainer.snp.makeConstraints { make in
            make.left.equalTo(statusBackgroundView.snp.right).offset(8)
            make.centerY.equalToSuperview()
            make.height.equalTo(8)
        }
        
        // 队列信息标签
        statusRowView.addSubview(queueInfoLabel)
        queueInfoLabel.snp.makeConstraints { make in
            make.left.equalTo(progressDotsContainer.snp.right).offset(8)
            make.centerY.equalToSuperview()
            make.right.lessThanOrEqualToSuperview()
        }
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
        
        // 设置队列信息
        queueInfoLabel.text = model.positionRemark
        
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
        coverImageView.backgroundColor = .clear
        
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
        
        // 显示状态标签行
        statusRowView.isHidden = false
        
        // 更新进度点
        updateProgressDots(createTask)
    }
    
    private func showCompletedState(_ createTask: CreateTaskModel) {
        coverImageView.isHidden = false
        
        // 去掉渐变背景
        coverImageView.layer.sublayers?.forEach { layer in
            if layer is CAGradientLayer {
                layer.removeFromSuperlayer()
            }
        }
        coverImageView.backgroundColor = UIColor.hex(0x1D2B2C)
        
        // 加载图片
        if !createTask.imageUrl.isEmpty, let url = URL(string: createTask.imageUrl) {
            coverImageView.sd_setImage(with: url, placeholderImage: VectorImageHelper.defaultLoadingImage(), options: .retryFailed) { [weak self] image, error, _, _ in
                if error != nil {
                    self?.setFailureImage()
                } else {
                    self?.coverImageView.contentMode = .scaleAspectFill
                    self?.coverImageView.backgroundColor = UIColor.hex(0x1D2B2C)
                }
            }
        } else {
            setFailureImage()
        }
        
        // 隐藏状态标签行
        statusRowView.isHidden = true
        progressDotsContainer.isHidden = true
    }
    
    private func showDefaultState(_ createTask: CreateTaskModel) {
        coverImageView.isHidden = false
        
        // 去掉渐变背景
        coverImageView.layer.sublayers?.forEach { layer in
            if layer is CAGradientLayer {
                layer.removeFromSuperlayer()
            }
        }
        coverImageView.backgroundColor = UIColor.hex(0x1D2B2C)
        setFailureImage()
        
        // 显示状态标签行
        statusRowView.isHidden = false
        statusRowView.snp.remakeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(imageCardView.snp.bottom).offset(10)
            make.height.equalTo(20)
            make.bottom.equalToSuperview()
        }
        
        // 非排队状态，隐藏进度点
        progressDotsContainer.isHidden = true
    }
    
    private func updateProgressDots(_ createTask: CreateTaskModel) {
        // 清除旧的进度点
        progressDotViews.forEach { $0.removeFromSuperview() }
        progressDotViews.removeAll()
        
        // 获取position值
        let position = createTask.position ?? 0
        let dotCount = min(max(position, 0), 5) // 限制在0-5之间
        
        if dotCount <= 0 {
            progressDotsContainer.isHidden = true
            return
        }
        
        progressDotsContainer.isHidden = false
        
        // 创建进度点
        let dotSize: CGFloat = 8
        let spacing: CGFloat = 4
        let totalWidth = CGFloat(dotCount) * dotSize + CGFloat(dotCount - 1) * spacing
        
        progressDotsContainer.snp.updateConstraints { make in
            make.width.equalTo(totalWidth)
        }
        
        let dotColors = [
            UIColor.hex(0x1E3A8A),
            UIColor.hex(0x3B82F6),
            UIColor.hex(0x60A5FA),
            UIColor.hex(0x93C5FD),
            UIColor.hex(0xDBEAFE)
        ]
        
        for i in 0..<dotCount {
            let dotView = UIView()
            dotView.backgroundColor = dotColors[min(i, dotColors.count - 1)]
            dotView.layer.cornerRadius = 2
            dotView.layer.masksToBounds = true
            progressDotsContainer.addSubview(dotView)
            progressDotViews.append(dotView)
            
            dotView.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(CGFloat(i) * (dotSize + spacing))
                make.width.height.equalTo(dotSize)
                make.centerY.equalToSuperview()
            }
        }
    }
    
    private func setFailureImage() {
        if let failureImage = UIImage(named: "icon_failure_default_ image") {
            let targetSize = CGSize(width: 145, height: 120)
            UIGraphicsBeginImageContextWithOptions(targetSize, false, UIScreen.main.scale)
            failureImage.draw(in: CGRect(origin: .zero, size: targetSize))
            let scaledImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            
            coverImageView.image = scaledImage
            coverImageView.contentMode = .center
            coverImageView.backgroundColor = UIColor.hex(0x1D2B2C)
        } else {
            coverImageView.image = UIImage(named: "image_error_ic")
            coverImageView.contentMode = .scaleAspectFill
            coverImageView.backgroundColor = UIColor.hex(0x1D2B2C)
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

