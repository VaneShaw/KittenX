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
    
    /// 渐变起始颜色（左侧）
    var gradientStartColor: UIColor = UIColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0) {
        didSet {
            updateGradientColors()
        }
    }
    
    /// 渐变结束颜色（右侧）
    var gradientEndColor: UIColor = UIColor(red: 0.0, green: 0.6, blue: 0.7, alpha: 1.0) {
        didSet {
            updateGradientColors()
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
        // 防止颜色为 nil 导致崩溃
        guard gradientStartColor != nil && gradientEndColor != nil else {
            return
        }
        gradientLayer.colors = [
            gradientStartColor.cgColor,
            gradientEndColor.cgColor
        ]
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
    
    /// 便利构造方法（使用默认渐变颜色：绿色到蓝绿色）
    /// - Parameter title: 按钮标题
    /// - Returns: GradientButton实例
    static func button(title: String) -> GradientButton {
        return button(title: title, startColor: nil, endColor: nil)
    }
}

