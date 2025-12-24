//
//  CreateTaskModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 生成任务模型
/// 状态: 0:等待进入队列 1:排队中 2:生成中 3:生成成功 4:生成失败 5:生成不存在
struct CreateTaskModel: Codable, BaseModelProtocol {
    var createId: String
    var userId: Int
    var materialId: Int
    var initialImage: String // 用户上传图片URL (对应API的initImage字段)
    var addDate: String
    var completeDate: String
    var status: Int // 0:等待进入队列 1:排队中 2:生成中 3:生成成功 4:生成失败 5:生成不存在
    var position: Int? // 排队位置（排队中状态返回）
    var imageUrl: String // 图片URL或视频封面URL（生成成功状态返回）
    var videoUrl: String // 视频URL（视频类型，生成成功状态返回）
    var executionDuration: String // 生成时间（秒，生成成功状态返回）
    var error: String // 错误信息（生成失败状态返回）
    var progress: Int // 进度，1为100%
    var typeRemark: String // 生成列表的标题
    var statusRemark: String // 生成列表的状态标签
    var positionRemark: String // 生成列表的排队进度
    var onlyVip: Int // 是否仅VIP可用 1为仅VIP可用
    
    /// 任务状态枚举
    enum TaskStatus: Int {
        case waitingQueue = 0      // 等待进入队列
        case queuing = 1           // 排队中
        case generating = 2       // 生成中
        case success = 3          // 生成成功
        case failed = 4           // 生成失败
        case notExist = 5         // 生成不存在
    }
    
    /// 任务状态
    var taskStatus: TaskStatus {
        return TaskStatus(rawValue: status) ?? .waitingQueue
    }
    
    /// 是否仅VIP可用
    var isOnlyVip: Bool {
        return onlyVip == 1
    }
    
    /// 是否已完成（成功或失败）
    var isCompleted: Bool {
        return status == TaskStatus.success.rawValue || status == TaskStatus.failed.rawValue
    }
    
    /// 是否成功
    var isSuccess: Bool {
        return status == TaskStatus.success.rawValue
    }
    
    /// 是否失败
    var isFailed: Bool {
        return status == TaskStatus.failed.rawValue
    }
    
    /// 进度百分比（0-100）
    var progressPercentage: Int {
        return min(max(progress, 0), 100)
    }
    
    /// 从API响应数组创建Model数组
    static func modelsFromResponse(_ array: [[String: Any]]) -> [CreateTaskModel] {
        return array.compactMap { dict in
            guard let createId = dict["createId"] as? String,
                  let userId = dict["userId"] as? Int,
                  let materialId = dict["materialId"] as? Int else {
                return nil
            }
            
            return CreateTaskModel(
                createId: createId,
                userId: userId,
                materialId: materialId,
                initialImage: dict["initImage"] as? String ?? "",
                addDate: dict["addDate"] as? String ?? "",
                completeDate: dict["completeDate"] as? String ?? "",
                status: dict["status"] as? Int ?? 0,
                position: dict["position"] as? Int,
                imageUrl: dict["imageUrl"] as? String ?? "",
                videoUrl: dict["videoUrl"] as? String ?? "",
                executionDuration: dict["executionDuration"] as? String ?? "",
                error: dict["error"] as? String ?? "",
                progress: dict["progress"] as? Int ?? 0,
                typeRemark: dict["typeRemark"] as? String ?? "",
                statusRemark: dict["statusRemark"] as? String ?? "",
                positionRemark: dict["positionRemark"] as? String ?? "",
                onlyVip: dict["onlyVip"] as? Int ?? 0
            )
        }
    }
    
    /// 验证方法
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if createId.isEmpty {
            errors.append("创建ID为空")
        }
        
        if userId <= 0 {
            errors.append("用户ID无效")
        }
        
        if materialId <= 0 {
            errors.append("素材ID无效")
        }
        
        return errors
    }
}

