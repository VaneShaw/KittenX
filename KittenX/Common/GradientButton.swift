//
//  GradientButton.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit

/// 渐变按钮组件
/// 支持水平渐变效果，常见用于主要操作按钮
class GradientButton: UIButton {
    
    /// 渐变颜色数组（从左到右）
    var gradientColors: [UIColor] = [
        UIColor.hex(0x8809F4),
        UIColor.hex(0xEE22FD),
        UIColor.hex(0xFFB28A)
    ] {
        didSet {
            updateGradientColors()
        }
    }
    
    /// 渐变起始颜色（左侧）- 兼容旧代码
    var gradientStartColor: UIColor {
        get {
            return gradientColors.first ?? UIColor.hex(0x8809F4)
        }
        set {
            if gradientColors.isEmpty {
                gradientColors = [newValue]
            } else {
                gradientColors[0] = newValue
            }
        }
    }
    
    /// 渐变结束颜色（右侧）- 兼容旧代码
    var gradientEndColor: UIColor {
        get {
            return gradientColors.last ?? UIColor.hex(0xFFB28A)
        }
        set {
            if gradientColors.isEmpty {
                gradientColors = [newValue]
            } else {
                gradientColors[gradientColors.count - 1] = newValue
            }
        }
    }
    
    /// 圆角半径，默认12
    var cornerRadius: CGFloat = 12.0 {
        didSet {
            layer.cornerRadius = cornerRadius
            gradientLayer.cornerRadius = cornerRadius
        }
    }
    
    /// 按钮高度，默认50
    var buttonHeight: CGFloat = 50.0
    
    /// 渐变层
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.cornerRadius = cornerRadius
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
        // 设置文字样式
        setTitleColor(UIColor.hex(0x333333), for: .normal)
        titleLabel?.font = UIFont.bold(16)
        
        // 创建渐变层
        layer.insertSublayer(gradientLayer, at: 0)
        
        // 设置渐变颜色
        updateGradientColors()
        
        // 设置圆角
        layer.cornerRadius = cornerRadius
        layer.masksToBounds = true
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 更新渐变层的frame和圆角
        gradientLayer.frame = bounds
        gradientLayer.cornerRadius = cornerRadius
    }
    
    // MARK: - Update
    
    private func updateGradientColors() {
        // 如果渐变颜色数组为空，隐藏渐变层，使用backgroundColor
        if gradientColors.isEmpty {
            gradientLayer.isHidden = true
            return
        }
        
        // 显示渐变层
        gradientLayer.isHidden = false
        
        // 将颜色数组转换为 CGColor 数组
        gradientLayer.colors = gradientColors.map { $0.cgColor }
        // 设置渐变位置（均匀分布）
        if gradientColors.count > 1 {
            let locations = (0..<gradientColors.count).map { Double($0) / Double(gradientColors.count - 1) }
            gradientLayer.locations = locations.map { NSNumber(value: $0) }
        } else {
            gradientLayer.locations = nil
        }
    }
    
    // MARK: - Override
    
    override var isEnabled: Bool {
        didSet {
            alpha = isEnabled ? 1.0 : 0.6
        }
    }
    
    // MARK: - Class Methods
    
    /// 便利构造方法
    /// - Parameters:
    ///   - title: 按钮标题
    ///   - startColor: 渐变起始颜色
    ///   - endColor: 渐变结束颜色
    /// - Returns: GradientButton实例
    static func button(title: String, startColor: UIColor?, endColor: UIColor?) -> GradientButton {
        let button = GradientButton()
        button.setTitle(title, for: .normal)
        // 只有当颜色不为 nil 时才设置，否则使用默认值
        if let startColor = startColor {
            button.gradientStartColor = startColor
        }
        if let endColor = endColor {
            button.gradientEndColor = endColor
        }
        return button
    }
    
    /// 便利构造方法（使用默认渐变颜色：紫色到粉色到橙色）
    /// - Parameter title: 按钮标题
    /// - Returns: GradientButton实例
    static func button(title: String) -> GradientButton {
        return button(title: title, startColor: nil, endColor: nil)
    }
}

