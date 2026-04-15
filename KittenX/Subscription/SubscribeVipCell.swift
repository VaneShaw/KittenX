//
//  SubscribeVipCell.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// SubscribeVipCell代理协议
protocol SubscribeVipCellDelegate: AnyObject {
    func subscribeVipCell(_ cell: SubscribeVipCell, didSelectItem item: VipItemModel)
}

/// VIP订阅Cell
class SubscribeVipCell: UICollectionViewCell {
    
    // MARK: - Properties
    
    weak var delegate: SubscribeVipCellDelegate?
    var vipItem: VipItemModel? {
        didSet {
            // 当模型更新时，根据模型的选中状态更新UI
            if let item = vipItem {
                // 同步isSelected属性（避免触发didSet的循环更新）
                let shouldUpdate = (super.isSelected != item.isSelected)
                if shouldUpdate {
                    super.isSelected = item.isSelected
                }
                // 根据模型的选中状态更新UI
                updateSelectedState(item.isSelected)
            }
        }
    }
    override var isSelected: Bool {
        didSet {
            // 更新模型的选中状态
            if var item = vipItem, item.isSelected != isSelected {
                item.isSelected = isSelected
                // 更新vipItem（会触发didSet，但isSelected已经同步，不会重复更新UI）
                vipItem = item
            }
        }
    }
    
    // MARK: - UI Components
    
    private lazy var cardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(0x292830) // #292830
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = false // 设置为false，让边框能显示出来
        // 默认无边框
        view.layer.borderWidth = 0
        view.layer.borderColor = UIColor.clear.cgColor
        return view
    }()
    
    private lazy var discountTagView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear // 使用渐变背景，所以设置为透明
        view.layer.cornerRadius = 13
        view.layer.masksToBounds = true
        view.isHidden = true
        return view
    }()
    
    /// 折扣标签渐变层
    private var discountGradientLayer: CAGradientLayer?
    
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
        label.textColor = UIColor.hex(0xEB1FFD)
        label.font = UIFont.bold(18)
        return label
    }()
    
    private lazy var payMoneyLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0xEB1FFD)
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
        // 卡片容器（上下左右各少1px，让边框能显示出来）
        contentView.addSubview(cardView)
        cardView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(1)
            make.left.equalToSuperview().offset(1)
            make.right.equalToSuperview().offset(-1)
            make.bottom.equalToSuperview().offset(-1)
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
        
        // 折扣标签（右上角）- 最后添加，确保在最上层
        contentView.addSubview(discountTagView)
        discountTagView.snp.makeConstraints { make in
            make.top.right.equalToSuperview()
            make.height.equalTo(26)
        }
        
        discountTagView.addSubview(discountLabel)
        discountLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(8)
            make.top.bottom.equalToSuperview().inset(4)
        }
        
        // 确保折扣标签在最上层
        contentView.bringSubviewToFront(discountTagView)
        
        // 添加点击手势
        let tap = UITapGestureRecognizer(target: self, action: #selector(cellTapped))
        contentView.addGestureRecognizer(tap)
        
        // cardView的背景色已经设置为#292830，不需要额外处理
    }
    
    // MARK: - Configure
    
    /// 配置Cell
    /// - Parameters:
    ///   - item: VIP项
    ///   - selected: 是否选中
    func configure(vipItem: VipItemModel, selected: Bool) {
        // 更新模型的选中状态
        var updatedItem = vipItem
        updatedItem.isSelected = selected
        
        // 先设置isSelected，避免触发vipItem的didSet
        self.isSelected = selected
        
        // 然后设置vipItem，这会触发didSet并根据模型的isSelected更新UI
        self.vipItem = updatedItem
        
        // 设置类型备注
        typeRemarkLabel.text = updatedItem.typeRemark ?? ""
        
        // 设置价格
        payMoneyLabel.text = String(format: "%.2f", updatedItem.payMoney)
        
        // 设置价格说明
        priceRemarkLabel.text = updatedItem.priceRemark ?? ""
        
        // 设置折扣标签
        if let discountRemark = updatedItem.discountRemark, !discountRemark.isEmpty {
            discountLabel.text = discountRemark
            discountTagView.isHidden = false
            // 设置折扣标签渐变背景
            setupDiscountTagGradient()
        } else {
            discountTagView.isHidden = true
        }
        
        // 确保边框状态正确（在 configure 中再次设置，防止重用机制影响）
        updateSelectedState(selected)
        
        // 强制布局一次，确保边框立即显示
        setNeedsLayout()
        layoutIfNeeded()
    }
    
    // MARK: - Update Selected State
    
    /// 根据模型的选中状态更新UI
    private func updateSelectedStateFromModel() {
        guard let item = vipItem else { return }
        updateSelectedState(item.isSelected)
    }
    
    private func updateSelectedState(_ selected: Bool) {
        // 确保背景色为 #292830
        cardView.backgroundColor = UIColor.hex(0x292830)
        
        if selected {
            // 选中状态：边框颜色 #EA89DE
            cardView.layer.borderWidth = 1
            cardView.layer.borderColor = UIColor.hex(0xEA89DE).cgColor
        } else {
            // 未选中状态：无边框
            cardView.layer.borderWidth = 0
            cardView.layer.borderColor = UIColor.clear.cgColor
        }
        
        // 确保折扣标签始终在最上层
        contentView.bringSubviewToFront(discountTagView)
        
        // 强制更新布局
        setNeedsLayout()
        layoutIfNeeded()
        
        // 延迟再次设置边框，确保不会被 layoutSubviews 覆盖
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if selected {
                self.cardView.layer.borderWidth = 1
                self.cardView.layer.borderColor = UIColor.hex(0xEA89DE).cgColor
                self.cardView.layer.setNeedsDisplay()
            }
        }
    }
    
    // MARK: - Setup Discount Tag Gradient
    
    private func setupDiscountTagGradient() {
        // 移除旧的渐变层
        discountGradientLayer?.removeFromSuperlayer()
        discountGradientLayer = nil
        
        // 创建渐变层
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.hex(0xC2BEE6).cgColor, // 从左
            UIColor.hex(0xEA89DE).cgColor  // 到右
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        gradient.cornerRadius = 13
        
        // 设置初始frame
        let gradientFrame = discountTagView.bounds.isEmpty ? CGRect(x: 0, y: 0, width: 100, height: 26) : discountTagView.bounds
        gradient.frame = gradientFrame
        
        discountTagView.layer.insertSublayer(gradient, at: 0)
        discountGradientLayer = gradient
    }
    
    // MARK: - Prepare For Reuse
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // 不在这里重置边框，让 configure 方法来设置边框状态
    }
    
    // MARK: - Actions
    
    @objc private func cellTapped() {
        guard let vipItem = vipItem else { return }
        delegate?.subscribeVipCell(self, didSelectItem: vipItem)
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 确保背景色为 #292830
        if cardView.backgroundColor != UIColor.hex(0x292830) {
            cardView.backgroundColor = UIColor.hex(0x292830)
        }
        
        // 确保边框状态正确（根据 isSelected 状态）
        // 注意：这里使用 vipItem?.isSelected 而不是 isSelected，因为 isSelected 可能还没有更新
        let shouldShowBorder = (vipItem?.isSelected ?? false) || isSelected
        if shouldShowBorder {
            cardView.layer.borderWidth = 1
            cardView.layer.borderColor = UIColor.hex(0xEA89DE).cgColor
        } else {
            cardView.layer.borderWidth = 0
            cardView.layer.borderColor = UIColor.clear.cgColor
        }
        
        // 更新折扣标签渐变层的frame
        if let discountGradient = discountGradientLayer, !discountTagView.bounds.isEmpty {
            discountGradient.frame = discountTagView.bounds
            discountGradient.cornerRadius = 13
        }
    }
}

