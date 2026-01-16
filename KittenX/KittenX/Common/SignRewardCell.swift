//
//  SignRewardCell.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// 签到奖励列表Cell
class SignRewardCell: UICollectionViewCell {
    
    // MARK: - UI Components
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 10
        view.layer.masksToBounds = true
        return view
    }()
    
    private lazy var coinIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "icon_mine_coin_default")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private lazy var coinLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0xEB1FFD)
        label.font = UIFont.bold(14)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var daysLabelContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(0xA151EC)
        view.layer.cornerRadius = 8
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMinYCorner]
        return view
    }()
    
    private lazy var daysLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(10)
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.5
        label.numberOfLines = 1
        return label
    }()
    
    /// 渐变背景层
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.startPoint = CGPoint(x: 0.5, y: 0)
        layer.endPoint = CGPoint(x: 0.5, y: 1)
        layer.cornerRadius = 10
        layer.colors = [
            UIColor.hex(0xEA89DE).cgColor,
            UIColor.hex(0xC2BEE6).cgColor
        ]
        layer.locations = [0.0, 1.0]
        return layer
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        contentView.backgroundColor = .clear
        
        // 内层容器
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(6)
            make.left.right.equalToSuperview()
            make.height.equalTo(62)
        }
        
        // 创建渐变背景层
        containerView.layer.insertSublayer(gradientLayer, at: 0)
        
        // 金币图标
        containerView.addSubview(coinIconImageView)
        coinIconImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-8)
            make.width.height.equalTo(22)
        }
        
        // 金币文本
        containerView.addSubview(coinLabel)
        coinLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(coinIconImageView.snp.bottom).offset(4)
        }
        
        // 天数文本容器 - 整个cell的右上角
        contentView.addSubview(daysLabelContainer)
        daysLabelContainer.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.right.equalToSuperview()
            make.width.equalTo(44)
            make.height.equalTo(16)
        }
        
        // 天数文本
        daysLabelContainer.addSubview(daysLabel)
        daysLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 更新渐变层的frame和圆角
        gradientLayer.frame = containerView.bounds
        gradientLayer.cornerRadius = 10
        
        // 确保containerView的圆角正确应用
        containerView.layer.cornerRadius = 10
        containerView.layer.masksToBounds = true
        
        // 更新daysLabelContainer的圆角（左上、左下、右上圆角8，右下不要圆角）
        daysLabelContainer.layer.cornerRadius = 8
        daysLabelContainer.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMinYCorner]
        daysLabelContainer.layer.masksToBounds = true
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
    }
    
    // MARK: - Configuration
    
    /// 配置Cell
    /// - Parameters:
    ///   - coinText: 金币文本（如：+10）
    ///   - daysText: 天数文本（如：7 Days）
    func configureWithCoinText(_ coinText: String, daysText: String) {
        // 更新金币文本
            coinLabel.text = coinText
        
        // 更新天数文本
        daysLabel.text = daysText
        
        // 强制更新布局，确保渐变层frame正确
        setNeedsLayout()
        layoutIfNeeded()
    }
}

