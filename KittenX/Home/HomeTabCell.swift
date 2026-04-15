//
//  HomeTabCell.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// 首页Tab Cell
class HomeTabCell: UICollectionViewCell {
    
    /// 背景容器视图（用于显示背景色和渐变）
    lazy var backgroundContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 15
        view.layer.masksToBounds = true
        return view
    }()
    
    /// 标题标签
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.kittenXLightTextColor // 未选中时 #999999
        label.font = UIFont.regular(20) // 20pt
        label.textAlignment = .center
        return label
    }()
    
    /// 渐变背景层
    private var gradientLayer: CAGradientLayer?
    
    // MARK: - Lifecycle
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = ""
        // 清除渐变层和背景色
        gradientLayer?.removeFromSuperlayer()
        gradientLayer = nil
        backgroundContainerView.backgroundColor = .clear
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // 更新渐变层的frame，确保完全覆盖背景容器
        if let gradientLayer = gradientLayer {
            gradientLayer.frame = backgroundContainerView.bounds
            gradientLayer.cornerRadius = 15
        }
    }
    
    // MARK: - Setup
    
    private func setupViews() {
        contentView.backgroundColor = .clear
        
        // 背景容器视图：高度30，圆角15，居中显示，宽度根据内容自适应
        contentView.addSubview(backgroundContainerView)
        backgroundContainerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.height.equalTo(30)
            make.top.bottom.equalToSuperview()
        }
        
        // 文字标签：居中显示，左右各留15的内边距，宽度根据文字内容自适应
        backgroundContainerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.bottom.equalToSuperview()
        }
        
        // 设置优先级，确保文字标签不会被压缩
        titleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        titleLabel.setContentHuggingPriority(.required, for: .horizontal)
    }
    
    // MARK: - Public Methods
    
    /// 配置Cell
    /// - Parameters:
    ///   - title: 标题
    ///   - selected: 是否选中
    func configureWithTitle(_ title: String, selected: Bool) {
        titleLabel.text = title
        
        // 移除旧的渐变层
        gradientLayer?.removeFromSuperlayer()
        gradientLayer = nil
        
        // 清除背景色
        backgroundContainerView.backgroundColor = .clear
        
        if selected {
            // 选中状态：渐变背景（从左到右#8809F4#EE22FD#FFB28A），白色字体
            let gradient = CAGradientLayer()
            gradient.colors = [
                UIColor.hex(0x8809F4).cgColor,
                UIColor.hex(0xEE22FD).cgColor,
                UIColor.hex(0xFFB28A).cgColor
            ]
            gradient.startPoint = CGPoint(x: 0, y: 0.5)
            gradient.endPoint = CGPoint(x: 1, y: 0.5)
            gradient.locations = [0.0, 0.5, 1.0]
            gradient.cornerRadius = 15
            backgroundContainerView.layer.insertSublayer(gradient, at: 0)
            gradientLayer = gradient
            
            titleLabel.textColor = .white
            titleLabel.font = UIFont.regular(20)
            
            // 强制布局一次，确保bounds确定后设置frame
            backgroundContainerView.layoutIfNeeded()
            if !backgroundContainerView.bounds.isEmpty {
                gradient.frame = backgroundContainerView.bounds
            }
        } else {
            // 未选中状态：背景色#EDFEFC（12%透明度），字体颜色#999999
            backgroundContainerView.backgroundColor = UIColor.hex(0xEDFEFC).withAlphaComponent(0.12)
            titleLabel.textColor = UIColor.hex(0x999999)
            titleLabel.font = UIFont.regular(20)
        }
    }
}

