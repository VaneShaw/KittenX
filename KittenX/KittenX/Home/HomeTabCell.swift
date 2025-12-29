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
    
    /// 容器视图
    lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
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
    }
    
    // MARK: - Setup
    
    private func setupViews() {
        contentView.backgroundColor = .clear
        
        // 外层容器：左右 padding 25pt
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(25)
            make.right.equalToSuperview().offset(-25)
            make.top.bottom.equalToSuperview()
        }
        
        // 文字标签：上下 padding 12pt
        containerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(12)
            make.bottom.equalToSuperview().offset(-12)
        }
    }
    
    // MARK: - Public Methods
    
    /// 配置Cell
    /// - Parameters:
    ///   - title: 标题
    ///   - selected: 是否选中
    func configureWithTitle(_ title: String, selected: Bool) {
        titleLabel.text = title
        // 样式：选中和未选中都是 20pt，选中时白色，未选中时 #999999
        if selected {
            titleLabel.textColor = .white
            titleLabel.font = UIFont.regular(20)
        } else {
            titleLabel.textColor = UIColor.kittenXLightTextColor // #999999
            titleLabel.font = UIFont.regular(20)
        }
    }
}

