//
//  UploadHistoryManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 上传历史记录数据模型
class UploadHistoryItem: NSObject, NSCoding {
    /// 图片Uri或本地路径
    var imageUri: String
    /// AWS相对路径
    var awsRelativePath: String
    /// AWS完整路径
    var awsFullPath: String
    /// 上传时间戳
    var uploadTime: TimeInterval
    
    /// 初始化方法
    /// - Parameters:
    ///   - imageUri: 图片Uri或本地路径
    ///   - awsRelativePath: AWS相对路径
    ///   - awsFullPath: AWS完整路径
    init(imageUri: String, awsRelativePath: String, awsFullPath: String) {
        self.imageUri = imageUri
        self.awsRelativePath = awsRelativePath
        self.awsFullPath = awsFullPath
        self.uploadTime = Date().timeIntervalSince1970
        super.init()
    }
    
    /// NSCoding 初始化
    required init?(coder: NSCoder) {
        self.imageUri = coder.decodeObject(forKey: "imageUri") as? String ?? ""
        self.awsRelativePath = coder.decodeObject(forKey: "awsRelativePath") as? String ?? ""
        self.awsFullPath = coder.decodeObject(forKey: "awsFullPath") as? String ?? ""
        self.uploadTime = coder.decodeDouble(forKey: "uploadTime")
        super.init()
    }
    
    /// NSCoding 编码
    func encode(with coder: NSCoder) {
        coder.encode(imageUri, forKey: "imageUri")
        coder.encode(awsRelativePath, forKey: "awsRelativePath")
        coder.encode(awsFullPath, forKey: "awsFullPath")
        coder.encode(uploadTime, forKey: "uploadTime")
    }
}

/// 上传历史记录管理器
/// 用于管理用户上传图片的历史记录缓存（本地存储，最多3条）
class UploadHistoryManager {
    
    /// 单例实例
    static let shared = UploadHistoryManager()
    
    /// UserDefaults Key
    private let kUploadHistoryCacheKey = "KittenXUploadHistoryCache"
    /// 最多保存3条历史记录
    private let kMaxHistoryCount = 3
    
    private init() {}
    
    /// 添加新的上传记录
    /// - Parameters:
    ///   - imageUri: 图片Uri或本地路径
    ///   - awsRelativePath: AWS相对路径
    ///   - awsFullPath: AWS完整路径
    func addUploadHistory(imageUri: String, awsRelativePath: String, awsFullPath: String) {
        guard !imageUri.isEmpty, !awsRelativePath.isEmpty, !awsFullPath.isEmpty else {
            return
        }
        
        var historyList = getUploadHistoryList()
        
        // 检查是否已存在相同的记录（根据Uri判断）
        historyList.removeAll { $0.imageUri == imageUri }
        
        // 添加新记录到列表开头
        let newItem = UploadHistoryItem(
            imageUri: imageUri,
            awsRelativePath: awsRelativePath,
            awsFullPath: awsFullPath
        )
        historyList.insert(newItem, at: 0)
        
        // 保持最多3条记录
        if historyList.count > kMaxHistoryCount {
            historyList = Array(historyList.prefix(kMaxHistoryCount))
        }
        
        // 保存到本地
        saveHistoryList(historyList)
    }
    
    /// 删除指定的上传记录
    /// - Parameter imageUri: 要删除的图片Uri
    func removeUploadHistory(_ imageUri: String) {
        guard !imageUri.isEmpty else {
            return
        }
        
        var historyList = getUploadHistoryList()
        historyList.removeAll { $0.imageUri == imageUri }
        
        saveHistoryList(historyList)
    }
    
    /// 获取上传历史记录列表
    /// - Returns: 历史记录列表
    func getUploadHistoryList() -> [UploadHistoryItem] {
        guard let historyData = UserDefaults.standard.data(forKey: kUploadHistoryCacheKey) else {
            return []
        }
        
        // 使用 NSKeyedUnarchiver 解档
        guard let historyArray = try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(historyData) as? [UploadHistoryItem] else {
            // 兼容旧格式（字典数组）
            if let dictArray = try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(historyData) as? [[String: Any]] {
                var result: [UploadHistoryItem] = []
                for dict in dictArray {
                    let item = UploadHistoryItem(
                        imageUri: dict["imageUri"] as? String ?? "",
                        awsRelativePath: dict["awsRelativePath"] as? String ?? "",
                        awsFullPath: dict["awsFullPath"] as? String ?? ""
                    )
                    if let uploadTime = dict["uploadTime"] as? TimeInterval {
                        item.uploadTime = uploadTime
                    }
                    result.append(item)
                }
                return result
            }
            return []
        }
        
        return historyArray
    }
    
    /// 获取最新的历史记录
    /// - Returns: 最新的历史记录，如果没有则返回nil
    func getLatestHistoryItem() -> UploadHistoryItem? {
        let historyList = getUploadHistoryList()
        // 由于addUploadHistory将新记录添加到列表开头，所以第一个就是最新的
        return historyList.first
    }
    
    /// 检查是否有历史记录
    /// - Returns: 是否有历史记录
    func hasHistory() -> Bool {
        return getUploadHistoryList().count > 0
    }
    
    /// 清空所有历史记录
    func clearAllHistory() {
        UserDefaults.standard.removeObject(forKey: kUploadHistoryCacheKey)
        UserDefaults.standard.synchronize()
    }
    
    // MARK: - Private Methods
    
    /// 保存历史记录列表
    /// - Parameter historyList: 历史记录列表
    private func saveHistoryList(_ historyList: [UploadHistoryItem]) {
        // 使用 NSKeyedArchiver 归档
        let historyData = try? NSKeyedArchiver.archivedData(withRootObject: historyList, requiringSecureCoding: false)
        UserDefaults.standard.set(historyData, forKey: kUploadHistoryCacheKey)
        UserDefaults.standard.synchronize()
        
        KittenXLog("保存历史记录成功，数量: \(historyList.count)")
    }
}

