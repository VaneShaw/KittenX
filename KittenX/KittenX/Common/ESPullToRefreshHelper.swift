//
//  ESPullToRefreshHelper.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import ESPullToRefresh
import SnapKit

/// ESPullToRefresh 国际化封装类
/// 自动设置所有刷新和加载状态的国际化文案
/// 用于替代 OC 版本的 MJRefreshHelper
class ESPullToRefreshHelper {
    
    // MARK: - Header (下拉刷新)
    
    /// 创建已国际化的下拉刷新 Header Animator
    /// - Parameter refreshingBlock: 刷新回调（可选，通常通过 ScrollView 的 es.addPullToRefresh 设置）
    /// - Returns: 已配置国际化的刷新 Animator
    static func headerWithRefreshingBlock(_ refreshingBlock: (() -> Void)? = nil) -> ESRefreshHeaderAnimator {
        let animator = CustomRefreshHeaderAnimator()
        return animator
    }
    
    /// 配置 Header 的国际化文案
    /// - Parameter animator: ESRefreshHeaderAnimator 实例
    static func configureHeaderLocalization(_ animator: ESRefreshHeaderAnimator) {
        if let customAnimator = animator as? CustomRefreshHeaderAnimator {
            customAnimator.updateLocalization()
        }
    }
    
    // MARK: - Footer (上拉加载)
    
    /// 创建已国际化的上拉加载 Footer Animator
    /// - Parameter refreshingBlock: 加载回调（可选，通常通过 ScrollView 的 es.addInfiniteScrolling 设置）
    /// - Returns: 已配置国际化的加载 Animator
    static func footerWithRefreshingBlock(_ refreshingBlock: (() -> Void)? = nil) -> ESRefreshFooterAnimator {
        let animator = CustomRefreshFooterAnimator()
        return animator
    }
    
    /// 配置 Footer 的国际化文案
    /// - Parameter animator: ESRefreshFooterAnimator 实例
    static func configureFooterLocalization(_ animator: ESRefreshFooterAnimator) {
        if let customAnimator = animator as? CustomRefreshFooterAnimator {
            customAnimator.updateLocalization()
        }
    }
    
    // MARK: - Update Localization
    
    /// 更新 ScrollView 的 Header 和 Footer 国际化文案（用于语言切换时调用）
    /// - Parameter scrollView: 包含刷新组件的 ScrollView
    static func updateLocalizationForScrollView(_ scrollView: UIScrollView) {
        // 更新 Header
        if let header = scrollView.es.header {
            if let animator = header.animator as? CustomRefreshHeaderAnimator {
                animator.updateLocalization()
            }
        }
        
        // 更新 Footer
        if let footer = scrollView.es.footer {
            if let animator = footer.animator as? CustomRefreshFooterAnimator {
                animator.updateLocalization()
            }
        }
    }
}

// MARK: - Custom Refresh Header Animator

/// 自定义下拉刷新 Animator（支持国际化）
class CustomRefreshHeaderAnimator: ESRefreshHeaderAnimator {
    
    private lazy var indicatorView: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(14)
        label.textAlignment = .center
        return label
    }()
    
    override init() {
        super.init()
        setupUI()
        updateLocalization()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(indicatorView)
        addSubview(statusLabel)
        
        indicatorView.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(-50)
            make.centerY.equalToSuperview()
        }
        
        statusLabel.snp.makeConstraints { make in
            make.left.equalTo(indicatorView.snp.right).offset(10)
            make.centerY.equalToSuperview()
            make.right.lessThanOrEqualToSuperview().offset(-20)
        }
    }
    
    /// 更新国际化文案
    func updateLocalization() {
        // 根据当前状态更新文案
        refresh(state: state)
    }
    
    override func refresh(state: ESRefreshViewState) {
        super.refresh(state: state)
        
        switch state {
        case .pullToRefresh:
            statusLabel.text = LocalString("下拉可以刷新")
            indicatorView.stopAnimating()
        case .releaseToRefresh:
            statusLabel.text = LocalString("释放立即刷新")
            indicatorView.stopAnimating()
        case .refreshing:
            statusLabel.text = LocalString("正在刷新...")
            indicatorView.startAnimating()
        default:
            break
        }
    }
}

// MARK: - Custom Refresh Footer Animator

/// 自定义上拉加载 Animator（支持国际化）
class CustomRefreshFooterAnimator: ESRefreshFooterAnimator {
    
    private lazy var indicatorView: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.regular(14)
        label.textAlignment = .center
        return label
    }()
    
    override init() {
        super.init()
        setupUI()
        updateLocalization()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(indicatorView)
        addSubview(statusLabel)
        
        indicatorView.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(-50)
            make.centerY.equalToSuperview()
        }
        
        statusLabel.snp.makeConstraints { make in
            make.left.equalTo(indicatorView.snp.right).offset(10)
            make.centerY.equalToSuperview()
            make.right.lessThanOrEqualToSuperview().offset(-20)
        }
    }
    
    /// 更新国际化文案
    func updateLocalization() {
        // 根据当前状态更新文案
        refresh(state: state)
    }
    
    override func refresh(state: ESRefreshViewState) {
        super.refresh(state: state)
        
        switch state {
        case .pullToRefresh:
            statusLabel.text = LocalString("上拉可以加载")
            indicatorView.stopAnimating()
        case .releaseToRefresh:
            statusLabel.text = LocalString("释放立即加载")
            indicatorView.stopAnimating()
        case .refreshing:
            statusLabel.text = LocalString("正在加载...")
            indicatorView.startAnimating()
        case .noMoreData:
            statusLabel.text = LocalString("没有更多数据了")
            indicatorView.stopAnimating()
        default:
            break
        }
    }
}

// MARK: - UIScrollView Extension

extension UIScrollView {
    
    /// 添加下拉刷新（已国际化）
    /// - Parameter handler: 刷新回调
    func es_addPullToRefresh(handler: @escaping () -> Void) {
        let animator = ESPullToRefreshHelper.headerWithRefreshingBlock()
        self.es.addPullToRefresh(animator: animator) {
            handler()
        }
    }
    
    /// 添加上拉加载（已国际化）
    /// - Parameter handler: 加载回调
    func es_addInfiniteScrolling(handler: @escaping () -> Void) {
        let animator = ESPullToRefreshHelper.footerWithRefreshingBlock()
        self.es.addInfiniteScrolling(animator: animator) {
            handler()
        }
    }
    
    /// 停止下拉刷新
    func es_stopPullToRefresh() {
        self.es.stopPullToRefresh()
    }
    
    /// 停止上拉加载
    func es_stopLoadingMore() {
        self.es.stopLoadingMore()
    }
    
    /// 停止上拉加载（没有更多数据）
    func es_noticeNoMoreData() {
        self.es.noticeNoMoreData()
    }
    
    /// 重置上拉加载状态（恢复可以加载更多）
    func es_resetNoMoreData() {
        self.es.resetNoMoreData()
    }
    
    /// 开始下拉刷新
    func es_startPullToRefresh() {
        self.es.startPullToRefresh()
    }
    
    /// 更新国际化文案（用于语言切换时调用）
    func es_updateLocalization() {
        ESPullToRefreshHelper.updateLocalizationForScrollView(self)
    }
}

