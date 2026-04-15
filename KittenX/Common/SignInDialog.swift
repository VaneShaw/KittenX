//
//  SignInDialog.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit
import SnapKit
import SVProgressHUD

/// 签到数据模型
struct SignInData {
    /// 连续签到天数
    var consecutiveDay: Int = 0
    
    /// 当天是否已签到
    var signIn: Bool = false
    
    /// 未来7天签到奖励列表
    var result: [[String: Any]] = []
    
    /// 连续签到奖励列表
    var signRewards: [[String: Any]] = []
    
    init?(dict: [String: Any]) {
        guard let consecutiveDay = dict["consecutiveDay"] as? Int,
              let signIn = dict["signIn"] as? Bool else {
            return nil
        }
        
        self.consecutiveDay = consecutiveDay
        self.signIn = signIn
        self.result = dict["result"] as? [[String: Any]] ?? []
        self.signRewards = dict["signRewards"] as? [[String: Any]] ?? []
    }
}

/// 签到弹窗
class SignInDialog: UIView {
    
    // MARK: - UI Components
    
    private lazy var backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 0, alpha: 0.5)
        return view
    }()
    
    private lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "bg_sign_topup")
        imageView.contentMode = .scaleToFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 20
        imageView.layer.masksToBounds = true
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("sign_title")
        label.textColor = UIColor.hex(0x333333)
        label.font = UIFont.bold(23)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = LocalString("sign_subtitle")
        label.textColor = UIColor.hex(0x333333)
        label.font = UIFont.regular(14)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var daysContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.clipsToBounds = true
        return view
    }()
    
    /// 天列表左侧渐变遮罩
    private lazy var daysLeftGradientView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
        view.clipsToBounds = true
        return view
    }()
    
    /// 天列表右侧渐变遮罩
    private lazy var daysRightGradientView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
        view.clipsToBounds = true
        return view
    }()
    
    private lazy var daysCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 6
        layout.minimumLineSpacing = 6
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.alwaysBounceHorizontal = true
        collectionView.register(SignDayCell.self, forCellWithReuseIdentifier: "SignDayCell")
        return collectionView
    }()
    
    private lazy var daysDescLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.hex(0x333333)
        label.font = UIFont.regular(14)
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()
    
    private lazy var rewardsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.clipsToBounds = true
        return view
    }()
    
    /// 奖励列表左侧渐变遮罩
    private lazy var rewardsLeftGradientView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
        view.clipsToBounds = true
        return view
    }()
    
    /// 奖励列表右侧渐变遮罩
    private lazy var rewardsRightGradientView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
        view.clipsToBounds = true
        return view
    }()
    
    private lazy var rewardsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 6
        layout.minimumLineSpacing = 6
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.alwaysBounceHorizontal = true
        collectionView.register(SignRewardCell.self, forCellWithReuseIdentifier: "SignRewardCell")
        return collectionView
    }()
    
    private lazy var signButton: GradientButton = {
        let button = GradientButton.button(title: LocalString("sign_button"))
        button.cornerRadius = 25
        button.buttonHeight = 50
        button.setTitleColor(UIColor.white, for: .normal)
        button.titleLabel?.font = UIFont.regular(16)
        button.addTarget(self, action: #selector(signButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_home_pop_up_close_default"), for: .normal)
        button.addTarget(self, action: #selector(dismiss), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Properties
    
    private var signData: SignInData?
    private var daysData: [[String: String]] = []
    private var rewardsData: [[String: String]] = []
    
    // MARK: - Class Methods
    
    /// 显示签到弹窗
    static func show() {
        requestSignDataAndShow()
    }
    
    /// 显示签到弹窗，并设置数据
    /// - Parameter data: 签到数据
    static func show(data: SignInData) {
        let dialog = SignInDialog()
        dialog.signData = data
        dialog.setupUI()
        dialog.loadData()
    }
    
    /// 请求签到数据并显示弹窗
    private static func requestSignDataAndShow() {
        NetworkManager.shared.GET(UserAPI.getUserSignList, parameters: nil, success: { responseObject in
            guard let response = responseObject as? [String: Any],
                  let code = response["code"] as? Int,
                  code == 0,
                  let dataDict = response["data"] as? [String: Any],
                  let signData = SignInData(dict: dataDict) else {
                return
            }
            
            // 如果当天未签到，显示签到弹窗
            if !signData.signIn {
                show(data: signData)
            }
        }, failure: { error in
            KittenXError("获取签到数据失败: \(error.localizedDescription)")
            // 请求失败时不显示弹窗
        })
    }
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        daysData = []
        rewardsData = []
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        guard let window = UIApplication.shared.keyWindow else {
            return
        }
        
        frame = window.bounds
        window.addSubview(self)
        
        // 背景遮罩
        addSubview(backgroundView)
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismiss))
        backgroundView.addGestureRecognizer(tap)
        
        // 内容容器
        addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(335)
            make.height.equalTo(445)
        }
        
        // 背景图片
        containerView.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
        }
        
        // 创建辅助视图用于百分比定位
        let sideStartGuide = UIView()
        sideStartGuide.backgroundColor = .clear
        containerView.addSubview(sideStartGuide)
        
        let sideEndGuide = UIView()
        sideEndGuide.backgroundColor = .clear
        containerView.addSubview(sideEndGuide)
        
        sideStartGuide.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0.06)
            make.top.bottom.equalToSuperview()
        }
        
        sideEndGuide.snp.makeConstraints { make in
            make.right.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0.06)
            make.top.bottom.equalToSuperview()
        }
        
        // 标题
        containerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(28)
            make.top.equalToSuperview().offset(40)
            make.height.equalTo(22)
        }
        
        // 副标题
        containerView.addSubview(subtitleLabel)
        subtitleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(44)
            make.height.equalTo(15)
        }
        
        // 天列表容器
        containerView.addSubview(daysContainerView)
        daysContainerView.snp.makeConstraints { make in
            make.left.equalTo(sideStartGuide.snp.right)
            make.right.equalTo(sideEndGuide.snp.left)
            make.top.equalTo(subtitleLabel.snp.bottom).offset(16)
            make.height.equalTo(72)
        }
        
        // 天列表CollectionView
        daysContainerView.addSubview(daysCollectionView)
        daysCollectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 天数描述
        containerView.addSubview(daysDescLabel)
        daysDescLabel.snp.makeConstraints { make in
            make.left.equalTo(sideStartGuide.snp.right)
            make.right.equalTo(sideEndGuide.snp.left)
            make.top.equalTo(daysContainerView.snp.bottom).offset(18)
            make.height.equalTo(36)
        }
        
        // 奖励列表容器
        containerView.addSubview(rewardsContainerView)
        rewardsContainerView.snp.makeConstraints { make in
            make.left.equalTo(sideStartGuide.snp.right)
            make.right.equalTo(sideEndGuide.snp.left)
            make.top.equalTo(daysDescLabel.snp.bottom).offset(11)
            make.height.equalTo(70)
        }
        
        // 奖励列表CollectionView
        rewardsContainerView.addSubview(rewardsCollectionView)
        rewardsCollectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 签到按钮
        containerView.addSubview(signButton)
        signButton.snp.makeConstraints { make in
            make.left.equalTo(sideStartGuide.snp.right)
            make.right.equalTo(sideEndGuide.snp.left)
            make.top.equalTo(rewardsContainerView.snp.bottom).offset(28)
            make.height.equalTo(50)
        }
        
        // 背景底部占位视图
        let spacerBottom = UIView()
        spacerBottom.backgroundColor = .clear
        containerView.addSubview(spacerBottom)
        spacerBottom.snp.makeConstraints { make in
            make.left.equalTo(sideStartGuide.snp.right)
            make.right.equalTo(sideEndGuide.snp.left)
            make.top.equalTo(signButton.snp.bottom)
            make.height.equalTo(18)
            make.bottom.equalToSuperview()
        }
        
        // 设置背景图的底部约束
        backgroundImageView.snp.makeConstraints { make in
            make.bottom.equalTo(spacerBottom.snp.bottom)
        }
        
        // 关闭按钮 - 位于背景图的右上角
        containerView.addSubview(closeButton)
        closeButton.snp.makeConstraints { make in
            make.bottom.equalTo(backgroundImageView.snp.top)
            make.right.equalTo(backgroundImageView.snp.right)
            make.width.height.equalTo(30)
        }
    }
    
    // MARK: - Gradient Masks
    
    /// 设置渐变遮罩
    private func setupGradientMasks() {
        setupGradientMask(for: daysLeftGradientView, isLeft: true)
        setupGradientMask(for: daysRightGradientView, isLeft: false)
        setupGradientMask(for: rewardsLeftGradientView, isLeft: true)
        setupGradientMask(for: rewardsRightGradientView, isLeft: false)
    }
    
    /// 为渐变视图设置渐变层
    /// - Parameters:
    ///   - view: 渐变视图
    ///   - isLeft: 是否为左侧渐变
    private func setupGradientMask(for view: UIView, isLeft: Bool) {
        // 移除旧的渐变层
        view.layer.sublayers?.forEach { layer in
            if layer is CAGradientLayer {
                layer.removeFromSuperlayer()
            }
        }
        
        let gradientLayer = CAGradientLayer()
        let gradientColor = UIColor.hex(0xD1DEF2)
        
        if isLeft {
            // 左侧渐变：从不透明到透明（从左到右）
            gradientLayer.colors = [
                gradientColor.cgColor,
                gradientColor.withAlphaComponent(0).cgColor
            ]
            gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
            gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        } else {
            // 右侧渐变：从透明到不透明（从左到右）
            gradientLayer.colors = [
                gradientColor.withAlphaComponent(0).cgColor,
                gradientColor.cgColor
            ]
            gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
            gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        }
        
        gradientLayer.locations = [0.0, 1.0]
        
        // 使用name来标识渐变层，方便后续更新
        gradientLayer.name = "gradientMask"
        
        view.layer.insertSublayer(gradientLayer, at: 0)
        
        // 立即设置frame（如果view已经有bounds）
        if !view.bounds.isEmpty {
            gradientLayer.frame = view.bounds
        }
    }
    
    
    /// 更新渐变遮罩的frame
    private func updateGradientMasks() {
        updateGradientMaskFrame(for: daysLeftGradientView)
        updateGradientMaskFrame(for: daysRightGradientView)
        updateGradientMaskFrame(for: rewardsLeftGradientView)
        updateGradientMaskFrame(for: rewardsRightGradientView)
    }
    
    /// 更新单个渐变遮罩的frame
    private func updateGradientMaskFrame(for view: UIView) {
        guard !view.bounds.isEmpty else { return }
        if let gradientLayer = view.layer.sublayers?.first(where: { $0.name == "gradientMask" }) as? CAGradientLayer {
            gradientLayer.frame = view.bounds
        }
    }
    
    // MARK: - Load Data
    
    private func loadData() {
        if let signData = signData {
            updateUIWithData(signData)
        } else {
            setupDefaultData()
        }
    }
    
    private func setupDefaultData() {
        // 默认填充占位项
        var days: [[String: String]] = []
        days.append(["coinText": "+2", "dateText": "24/10"])
        days.append(["coinText": "+2", "dateText": "25/10"])
        days.append(["coinText": "+2", "dateText": "26/10"])
        days.append(["coinText": "+2", "dateText": "27/10"])
        daysData = days
        
        var rewards: [[String: String]] = []
        rewards.append(["coinText": "+10", "daysText": LocalString("sign_7_days")])
        rewards.append(["coinText": "+30", "daysText": LocalString("sign_30_days")])
        rewards.append(["coinText": "+200", "daysText": LocalString("sign_90_days")])
        rewards.append(["coinText": "+120", "daysText": LocalString("sign_120_days")])
        rewardsData = rewards
        
        daysCollectionView.reloadData()
        rewardsCollectionView.reloadData()
    }
    
    private func updateUIWithData(_ data: SignInData) {
        // 顶部描述
        let desc = String(format: LocalString("sign_days_desc"), data.consecutiveDay)
        daysDescLabel.text = desc
        
        // 上方天列表
        var days: [[String: String]] = []
        if !data.result.isEmpty {
            for item in data.result {
                if let signDate = item["signDate"] as? Int,
                   let rewardNum = item["rewardNum"] as? Int {
                    let md = formatMonthDay(signDate)
                    days.append(["coinText": "+\(rewardNum)", "dateText": md])
                }
            }
        }
        if !days.isEmpty {
            daysData = days
            daysCollectionView.reloadData()
        }
        
        // 下方奖励列表
        var rewards: [[String: String]] = []
        if !data.signRewards.isEmpty {
            for sr in data.signRewards {
                if let needDay = sr["needDay"] as? Int,
                   let rewardNum = sr["rewardNum"] as? Int {
                    let daysText = String(format: LocalString("sign_days_format"), needDay)
                    rewards.append(["coinText": "+\(rewardNum)", "daysText": daysText])
                }
            }
        }
        if !rewards.isEmpty {
            rewardsData = rewards
            rewardsCollectionView.reloadData()
        }
    }
    
    private func formatMonthDay(_ yyyymmdd: Int) -> String {
        // yyyymmdd -> MM/dd
        let month = (yyyymmdd / 100) % 100
        let day = yyyymmdd % 100
        return String(format: "%d/%02d", month, day)
    }
    
    // MARK: - Actions
    
    @objc private func signButtonTapped() {
        performSignIn()
    }
    
    private func performSignIn() {
        KittenXLog("执行签到")
        
        SVProgressHUD.show(withStatus: LocalString("signing"))
        
        NetworkManager.shared.POST(UserAPI.everydaySignIn, parameters: nil, success: { [weak self] responseObject in
            SVProgressHUD.dismiss()
            
            guard let response = responseObject as? [String: Any],
                  let code = response["code"] as? Int else {
                SVProgressHUD.showError(withStatus: LocalString("sign_failed"))
                return
            }
            
            if code == 0 {
                // 签到成功
                let data = response["data"] as? [String: Any]
                let reward = data?["signReward"] as? Int ?? 0
                // 先关闭当前弹窗，再显示成功弹窗
                self?.dismiss()
                SignSuccessDialog.show(reward: reward)
            } else {
                // 签到失败
                let message = response["message"] as? String ?? LocalString("sign_failed")
                SVProgressHUD.showError(withStatus: message)
            }
        }, failure: { error in
            KittenXError("签到失败: \(error.localizedDescription)")
            SVProgressHUD.dismiss()
        })
    }
    
    @objc private func dismiss() {
        removeFromSuperview()
    }
}

// MARK: - UICollectionViewDataSource

extension SignInDialog: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == daysCollectionView {
            return daysData.count
        } else if collectionView == rewardsCollectionView {
            return rewardsData.count
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == daysCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SignDayCell", for: indexPath) as! SignDayCell
            let item = daysData[indexPath.item]
            cell.configureWithCoinText(item["coinText"] ?? "", dateText: item["dateText"] ?? "")
            return cell
        } else if collectionView == rewardsCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SignRewardCell", for: indexPath) as! SignRewardCell
            let item = rewardsData[indexPath.item]
            cell.configureWithCoinText(item["coinText"] ?? "", daysText: item["daysText"] ?? "")
            return cell
        }
        return UICollectionViewCell()
    }
}

// MARK: - UICollectionViewDelegate

extension SignInDialog: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        // 在cell即将显示时，确保渐变层frame正确
        if let signDayCell = cell as? SignDayCell {
            signDayCell.setNeedsLayout()
            signDayCell.layoutIfNeeded()
        } else if let signRewardCell = cell as? SignRewardCell {
            signRewardCell.setNeedsLayout()
            signRewardCell.layoutIfNeeded()
        }
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension SignInDialog: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // cell宽度固定为66
        let cellWidth: CGFloat = 66
        
        // collection view高度为70，sectionInset上下为0，所以cell高度固定为70
        let cellHeight: CGFloat = 70
        
        return CGSize(width: cellWidth, height: cellHeight)
    }
}

