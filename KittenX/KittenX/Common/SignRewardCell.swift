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
    
    private lazy var coinLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0x0AE971)
        label.font = UIFont.bold(18)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var daysLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0x333333)
        label.font = UIFont.regular(11)
        label.textAlignment = .center
        return label
    }()
    
    /// 渐变背景层
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.cornerRadius = 10
        layer.colors = [
            UIColor.hex(0x8809F4).cgColor,
            UIColor.hex(0xEE22FD).cgColor,
            UIColor.hex(0xFFB28A).cgColor
        ]
        layer.locations = [0.0, 0.5, 1.0]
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
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 6, left: 6, bottom: 6, right: 6))
        }
        
        // 创建渐变背景层
        containerView.layer.insertSublayer(gradientLayer, at: 0)
        
        // 金币文本
        containerView.addSubview(coinLabel)
        coinLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(8 + 3)
        }
        
        // 天数文本
        containerView.addSubview(daysLabel)
        daysLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(coinLabel.snp.bottom).offset(6)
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
        if let coinIcon = UIImage(named: "icon_mine_coin_default") {
            let attachment = NSTextAttachment()
            attachment.image = coinIcon
            attachment.bounds = CGRect(x: 0, y: -2, width: 16, height: 16)
            let iconString = NSAttributedString(attachment: attachment)
            
            let attributedText = NSMutableAttributedString()
            attributedText.append(iconString)
            attributedText.append(NSAttributedString(string: " \(coinText)"))
            coinLabel.attributedText = attributedText
        } else {
            coinLabel.text = coinText
        }
        
        // 更新天数文本
        daysLabel.text = daysText
        
        // 强制更新布局，确保渐变层frame正确
        setNeedsLayout()
        layoutIfNeeded()
    }
}

