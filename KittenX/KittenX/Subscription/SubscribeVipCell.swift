//
//  SubscribeVipCell.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// SubscribeVipCell代理协议
@objc protocol SubscribeVipCellDelegate: AnyObject {
    func subscribeVipCell(_ cell: SubscribeVipCell, didSelectItem item: VipItemModel)
}

/// VIP订阅Cell
class SubscribeVipCell: UICollectionViewCell {
    
    // MARK: - Properties
    
    weak var delegate: SubscribeVipCellDelegate?
    var vipItem: VipItemModel?
    var isSelected: Bool = false {
        didSet {
            updateSelectedState(isSelected)
        }
    }
    
    // MARK: - UI Components
    
    private lazy var cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear // 初始为透明，渐变层会覆盖
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        return view
    }()
    
    private lazy var discountTagView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.97, green: 0.43, blue: 0.55, alpha: 1.0) // #F76E8C
        view.layer.cornerRadius = 13
        view.layer.masksToBounds = true
        view.isHidden = true
        return view
    }()
    
    private lazy var discountLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.bold(12)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var typeRemarkLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(15)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var currencySymbolLabel: UILabel = {
        let label = UILabel()
        label.text = "$"
        label.textColor = UIColor(red: 0.04, green: 0.91, blue: 0.44, alpha: 1.0) // #0AE971
        label.font = UIFont.bold(18)
        return label
    }()
    
    private lazy var payMoneyLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(red: 0.04, green: 0.91, blue: 0.44, alpha: 1.0) // #0AE971
        label.font = UIFont.bold(28)
        return label
    }()
    
    private lazy var priceRemarkLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0) // #999999
        label.font = UIFont.regular(12)
        label.textAlignment = .center
        return label
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        // 卡片容器
        contentView.addSubview(cardView)
        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 类型备注
        cardView.addSubview(typeRemarkLabel)
        typeRemarkLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.centerX.equalToSuperview()
            make.left.right.equalToSuperview().inset(16)
        }
        
        // 价格容器
        let priceContainer = UIView()
        cardView.addSubview(priceContainer)
        priceContainer.snp.makeConstraints { make in
            make.top.equalTo(typeRemarkLabel.snp.bottom).offset(8)
            make.centerX.equalToSuperview()
            make.height.equalTo(40)
        }
        
        // 货币符号
        priceContainer.addSubview(currencySymbolLabel)
        currencySymbolLabel.snp.makeConstraints { make in
            make.left.centerY.equalToSuperview()
        }
        
        // 价格
        priceContainer.addSubview(payMoneyLabel)
        payMoneyLabel.snp.makeConstraints { make in
            make.left.equalTo(currencySymbolLabel.snp.right).offset(2)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview()
        }
        
        // 价格说明
        cardView.addSubview(priceRemarkLabel)
        priceRemarkLabel.snp.makeConstraints { make in
            make.top.equalTo(priceContainer.snp.bottom).offset(4)
            make.centerX.equalToSuperview()
            make.left.right.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().offset(-16)
        }
        
        // 折扣标签（左上角）
        contentView.addSubview(discountTagView)
        discountTagView.snp.makeConstraints { make in
            make.top.left.equalToSuperview()
            make.height.equalTo(26)
        }
        
        discountTagView.addSubview(discountLabel)
        discountLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(8)
            make.top.bottom.equalToSuperview().inset(4)
        }
        
        // 添加点击手势
        let tap = UITapGestureRecognizer(target: self, action: #selector(cellTapped))
        contentView.addGestureRecognizer(tap)
        
        // 初始化时创建默认渐变背景（未选中状态），确保刚进页面时就有背景色
        setupDefaultGradientBackground()
    }
    
    private func setupDefaultGradientBackground() {
        // 标记需要创建默认渐变背景，实际创建在 layoutSubviews 中进行（此时 bounds 已确定）
        // 这样确保刚进页面时就有背景色
        cardView.backgroundColor = .clear
    }
    
    // MARK: - Configure
    
    /// 配置Cell
    /// - Parameters:
    ///   - item: VIP项
    ///   - selected: 是否选中
    func configure(vipItem: VipItemModel, selected: Bool) {
        self.vipItem = vipItem
        self.isSelected = selected
        
        // 设置类型备注
        typeRemarkLabel.text = vipItem.typeRemark ?? ""
        
        // 设置价格
        payMoneyLabel.text = String(format: "%.2f", vipItem.payMoney)
        
        // 设置价格说明
        priceRemarkLabel.text = vipItem.priceRemark ?? ""
        
        // 设置折扣标签
        if let discountRemark = vipItem.discountRemark, !discountRemark.isEmpty {
            discountLabel.text = discountRemark
            discountTagView.isHidden = false
        } else {
            discountTagView.isHidden = true
        }
        
        // 更新选中状态
        updateSelectedState(selected)
        
        // 强制布局一次，确保渐变层立即显示（即使 bounds 还未确定，也会在 layoutSubviews 中更新）
        setNeedsLayout()
        layoutIfNeeded()
    }
    
    // MARK: - Update Selected State
    
    private func updateSelectedState(_ selected: Bool) {
        // 无论选中还是未选中，都使用深绿色渐变背景
        // 先移除旧的渐变层
        let sublayers = cardView.layer.sublayers ?? []
        for layer in sublayers {
            if layer is CAGradientLayer {
                layer.removeFromSuperlayer()
            }
        }
        
        // 创建深绿色渐变背景（即使 bounds 为空也创建，会在 layoutSubviews 中更新 frame）
        let gradient = CAGradientLayer()
        // 优先使用 bounds，如果为空则使用 frame，如果还是为空则使用临时值
        var gradientFrame = cardView.bounds
        if gradientFrame.isEmpty {
            gradientFrame = cardView.frame
            if gradientFrame.isEmpty {
                // 使用一个默认的 frame，确保渐变层被创建并显示
                gradientFrame = CGRect(x: 0, y: 0, width: 200, height: 200)
            }
        }
        gradient.frame = gradientFrame
        gradient.colors = [
            UIColor(red: 0.11, green: 0.20, blue: 0.15, alpha: 1.0).cgColor, // #1C3427
            UIColor(red: 0.04, green: 0.12, blue: 0.10, alpha: 1.0).cgColor  // #091E1A
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 0, y: 1)
        gradient.cornerRadius = 12
        cardView.layer.insertSublayer(gradient, at: 0)
        // 设置背景色为透明，让渐变层显示
        cardView.backgroundColor = .clear
        
        if selected {
            // 选中状态：绿色边框
            cardView.layer.borderWidth = 1
            cardView.layer.borderColor = UIColor(red: 0.04, green: 0.92, blue: 0.44, alpha: 1.0).cgColor // #0AEA6F
        } else {
            // 未选中状态：无边框
            cardView.layer.borderWidth = 0
            cardView.layer.borderColor = UIColor.clear.cgColor
        }
    }
    
    // MARK: - Actions
    
    @objc private func cellTapped() {
        guard let vipItem = vipItem else { return }
        delegate?.subscribeVipCell(self, didSelectItem: vipItem)
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 更新所有渐变层的frame（确保背景色正确显示）
        let sublayers = cardView.layer.sublayers ?? []
        var hasGradientLayer = false
        for layer in sublayers {
            if let gradientLayer = layer as? CAGradientLayer {
                hasGradientLayer = true
                // 如果 bounds 不为空，更新 frame；如果为空，保持之前的 frame（可能是临时 frame）
                if !cardView.bounds.isEmpty {
                    gradientLayer.frame = cardView.bounds
                }
            }
        }
        
        // 如果没有渐变层且 bounds 不为空，创建默认渐变背景（确保刚进页面时就有背景色）
        if !hasGradientLayer && !cardView.bounds.isEmpty {
            let gradient = CAGradientLayer()
            gradient.frame = cardView.bounds
            gradient.colors = [
                UIColor(red: 0.11, green: 0.20, blue: 0.15, alpha: 1.0).cgColor, // #1C3427
                UIColor(red: 0.04, green: 0.12, blue: 0.10, alpha: 1.0).cgColor  // #091E1A
            ]
            gradient.startPoint = CGPoint(x: 0, y: 0)
            gradient.endPoint = CGPoint(x: 0, y: 1)
            gradient.cornerRadius = 12
            cardView.layer.insertSublayer(gradient, at: 0)
        }
    }
}

