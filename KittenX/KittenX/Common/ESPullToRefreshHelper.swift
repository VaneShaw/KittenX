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
        if let header = scrollView.header {
            if let animator = header.animator as? CustomRefreshHeaderAnimator {
                animator.updateLocalization()
            }
        }
        
        // 更新 Footer
        if let footer = scrollView.footer {
            if let animator = footer.animator as? CustomRefreshFooterAnimator {
                animator.updateLocalization()
            }
        }
    }
}

// MARK: - Custom Refresh Header Animator

/// 自定义下拉刷新 Animator（支持国际化）
class CustomRefreshHeaderAnimator: ESRefreshHeaderAnimator {
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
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
        label.textAlignment = .left
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        // 先调用父类 init，父类会添加默认的 subviews (imageView, titleLabel, indicatorView)
        // 然后设置我们的自定义 UI
        setupUI()
        updateLocalization()
        // 立即隐藏默认的 subviews（父类已经添加了它们）
        hideDefaultSubviews()
    }
    
    convenience init() {
        self.init(frame: .zero)
    }
    
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // 每次布局时都隐藏默认的 subviews（避免中英文重叠）
        hideDefaultSubviews()
    }
    
    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        // 在添加到父视图后，隐藏默认的 subviews
        if newSuperview != nil {
            DispatchQueue.main.async { [weak self] in
                self?.hideDefaultSubviews()
            }
        }
    }
    
    /// 隐藏 ESPullToRefresh 默认的 subviews
    private func hideDefaultSubviews() {
        // ESRefreshHeaderAnimator 有默认的 imageView, titleLabel, indicatorView
        // 这些是在父类的 init 中添加的，我们需要移除它们
        // 遍历所有 subviews，移除不是我们自定义的视图
        let ourSubviews = Set(containerView.subviews + [containerView])
        var subviewsToRemove: [UIView] = []
        for subview in subviews {
            // 如果不是我们的自定义视图，可能是默认的视图，移除它
            if !ourSubviews.contains(subview) {
                // 检查是否是默认的 indicator、label 或 imageView
                if subview is UIActivityIndicatorView || subview is UILabel || subview is UIImageView {
                    subviewsToRemove.append(subview)
                }
            }
        }
        // 移除默认视图，避免占用空间和重叠
        for subview in subviewsToRemove {
            subview.removeFromSuperview()
        }
    }
    
    private func setupUI() {
        backgroundColor = .clear
        
        // 使用容器视图来避免与 ESPullToRefresh 默认样式重叠
        addSubview(containerView)
        containerView.addSubview(indicatorView)
        containerView.addSubview(statusLabel)
        
        // 容器视图居中
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.height.equalTo(44)
            make.width.greaterThanOrEqualTo(120)
        }
        
        // Indicator 在左侧
        indicatorView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.height.equalTo(20)
        }
        
        // Label 在 Indicator 右侧
        statusLabel.snp.makeConstraints { make in
            make.left.equalTo(indicatorView.snp.right).offset(8)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview()
        }
    }
    
    /// 更新国际化文案
    func updateLocalization() {
        // 根据当前状态更新文案
        updateStatusForState(state)
    }
    
    private func updateStatusForState(_ state: ESRefreshViewState) {
        switch state {
        case .pullToRefresh:
            statusLabel.text = LocalString("下拉可以刷新")
            indicatorView.stopAnimating()
        case .releaseToRefresh:
            statusLabel.text = LocalString("释放立即刷新")
            indicatorView.stopAnimating()
        case .refreshing, .autoRefreshing:
            statusLabel.text = LocalString("正在刷新...")
            indicatorView.startAnimating()
        default:
            break
        }
    }
    
    override func refresh(view: ESRefreshComponent, stateDidChange state: ESRefreshViewState) {
        super.refresh(view: view, stateDidChange: state)
        updateStatusForState(state)
    }
    
    override func refreshAnimationBegin(view: ESRefreshComponent) {
        super.refreshAnimationBegin(view: view)
        indicatorView.startAnimating()
        statusLabel.text = LocalString("正在刷新...")
    }
    
    override func refreshAnimationEnd(view: ESRefreshComponent) {
        super.refreshAnimationEnd(view: view)
        indicatorView.stopAnimating()
        statusLabel.text = LocalString("下拉可以刷新")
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
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        // 先调用父类 init，父类会添加默认的 subviews (titleLabel, indicatorView)
        // 然后设置我们的自定义 UI
        setupUI()
        updateLocalization()
        // 立即移除默认的 subviews（父类已经添加了它们）
        hideDefaultSubviews()
    }
    
    convenience init() {
        self.init(frame: .zero)
    }
    
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // 每次布局时都检查并移除默认的 subviews（避免中英文重叠）
        hideDefaultSubviews()
    }
    
    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        // 在添加到父视图后，移除默认的 subviews
        if newSuperview != nil {
            DispatchQueue.main.async { [weak self] in
                self?.hideDefaultSubviews()
            }
        }
    }
    
    /// 隐藏 ESPullToRefresh 默认的 subviews
    private func hideDefaultSubviews() {
        // ESRefreshFooterAnimator 有默认的 titleLabel, indicatorView
        // 这些是在父类的 init 中添加的，我们需要移除它们
        // 遍历所有 subviews，移除不是我们自定义的视图
        let ourSubviews = Set(containerView.subviews + [containerView])
        var subviewsToRemove: [UIView] = []
        for subview in subviews {
            // 如果不是我们的自定义视图，可能是默认的视图，移除它
            if !ourSubviews.contains(subview) {
                // 检查是否是默认的 indicator 或 label
                if subview is UIActivityIndicatorView || subview is UILabel {
                    subviewsToRemove.append(subview)
                }
            }
        }
        // 移除默认视图，避免占用空间和重叠
        for subview in subviewsToRemove {
            subview.removeFromSuperview()
        }
    }
    
    private func setupUI() {
        backgroundColor = .clear
        
        // 使用容器视图来避免与 ESPullToRefresh 默认样式重叠
        addSubview(containerView)
        containerView.addSubview(indicatorView)
        containerView.addSubview(statusLabel)
        
        // 容器视图居中
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.height.equalTo(44)
            make.width.greaterThanOrEqualTo(120)
        }
        
        // Indicator 在左侧
        indicatorView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.height.equalTo(20)
        }
        
        // Label 在 Indicator 右侧
        statusLabel.snp.makeConstraints { make in
            make.left.equalTo(indicatorView.snp.right).offset(8)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview()
        }
    }
    
    /// 更新国际化文案
    func updateLocalization() {
        // 根据当前状态更新文案
        updateStatusForState(state)
    }
    
    private func updateStatusForState(_ state: ESRefreshViewState) {
        switch state {
        case .pullToRefresh:
            statusLabel.text = LocalString("上拉可以加载")
            indicatorView.stopAnimating()
        case .releaseToRefresh:
            statusLabel.text = LocalString("释放立即加载")
            indicatorView.stopAnimating()
        case .refreshing, .autoRefreshing:
            statusLabel.text = LocalString("正在加载...")
            indicatorView.startAnimating()
        case .noMoreData:
            statusLabel.text = LocalString("没有更多数据了")
            indicatorView.stopAnimating()
        default:
            break
        }
    }
    
    override func refresh(view: ESRefreshComponent, stateDidChange state: ESRefreshViewState) {
        super.refresh(view: view, stateDidChange: state)
        updateStatusForState(state)
    }
    
    override func refreshAnimationBegin(view: ESRefreshComponent) {
        super.refreshAnimationBegin(view: view)
        indicatorView.startAnimating()
        statusLabel.text = LocalString("正在加载...")
    }
    
    override func refreshAnimationEnd(view: ESRefreshComponent) {
        super.refreshAnimationEnd(view: view)
        indicatorView.stopAnimating()
        statusLabel.text = LocalString("上拉可以加载")
    }
}

// MARK: - UIScrollView Extension

extension UIScrollView {
    
    /// 添加下拉刷新（已国际化）
    /// - Parameter handler: 刷新回调
    func es_addPullToRefresh(handler: @escaping () -> Void) {
        // 先移除已存在的刷新组件，避免重复添加
        if self.header != nil {
            self.es.removeRefreshHeader()
        }
        
        let animator = ESPullToRefreshHelper.headerWithRefreshingBlock()
        // 设置 animator 的高度，确保有足够空间显示内容
        animator.trigger = 60
        animator.executeIncremental = 60
        self.es.addPullToRefresh(animator: animator) {
            handler()
        }
    }
    
    /// 添加上拉加载（已国际化）
    /// - Parameter handler: 加载回调
    func es_addInfiniteScrolling(handler: @escaping () -> Void) {
        // 先移除已存在的加载组件，避免重复添加
        if self.footer != nil {
            self.es.removeRefreshFooter()
        }
        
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

