//
//  ImageUploadManager.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation
import UIKit
import AWSCore
import AWSS3

/// 图片上传成功回调
typealias ImageUploadSuccessBlock = (String, String) -> Void  // (initImage, fullUrl)

/// 图片上传失败回调
typealias ImageUploadFailureBlock = (Error) -> Void

/// 图片上传进度回调
typealias ImageUploadProgressBlock = (CGFloat, String) -> Void  // (progress, status)

/// 图片上传管理器
/// 封装图片上传到AWS S3的完整流程
class ImageUploadManager {
    
    /// 单例实例
    static let shared = ImageUploadManager()
    
    private init() {}
    
    /// 上传图片（完整流程：压缩 -> 获取配置 -> 上传 -> 返回路径）
    /// - Parameters:
    ///   - materialId: 素材ID
    ///   - image: 要上传的图片
    ///   - progress: 进度回调（可选）
    ///   - success: 成功回调（返回initImage路径和fullUrl）
    ///   - failure: 失败回调
    func uploadImage(materialId: Int, image: UIImage, progress: ImageUploadProgressBlock?, success: @escaping ImageUploadSuccessBlock, failure: @escaping ImageUploadFailureBlock) {
        guard image != nil else {
            let error = NSError(domain: "ImageUploadManager", code: -1001, userInfo: [NSLocalizedDescriptionKey: "图片为空"])
            failure(error)
            return
        }
        
        KittenXLog("开始上传图片，materialId: \(materialId)")
        
        // Step 1: 压缩图片
        progress?(0.1, LocalString("正在压缩图片..."))
        
        // 使用ImageCompressor压缩图片到最大2MB
        let maxBytes = 2 * 1024 * 1024 // 2MB
        guard let imageData = ImageCompressor.compressImage(image, toMaxBytes: maxBytes) else {
            let error = NSError(domain: "ImageUploadManager", code: -1002, userInfo: [NSLocalizedDescriptionKey: LocalString("图片压缩失败")])
            failure(error)
            return
        }
        
        KittenXLog("图片压缩完成，大小：\(imageData.count) 字节")
        
        // Step 2: 获取AWS上传配置
        progress?(0.3, LocalString("正在获取上传配置..."))
        
        getAWSConfig(materialId: materialId, imageData: imageData, progress: progress, success: { poolId, region, bucket, filePathName in
            // Step 3: 上传到AWS S3
            progress?(0.4, LocalString("正在上传图片..."))
            
            self.uploadToS3(image: image, poolId: poolId, region: region, bucket: bucket, filePathName: filePathName, progress: progress, success: { relativePath, fullUrl in
                // Step 4: 返回上传后的图片路径
                KittenXLog("图片上传成功，路径: \(relativePath)")
                success(relativePath, fullUrl)
            }, failure: failure)
        }, failure: failure)
    }
    
    /// 获取AWS配置
    private func getAWSConfig(materialId: Int, imageData: Data, progress: ImageUploadProgressBlock?, success: @escaping (String, String, String, String) -> Void, failure: @escaping ImageUploadFailureBlock) {
        getAWSConfig(materialId: materialId, imageData: imageData, progress: progress, success: success, failure: failure, retryCount: 0)
    }
    
    /// 获取AWS配置（带重试）
    private func getAWSConfig(materialId: Int, imageData: Data, progress: ImageUploadProgressBlock?, success: @escaping (String, String, String, String) -> Void, failure: @escaping ImageUploadFailureBlock, retryCount: Int) {
        // 文件后缀（iOS压缩后都是JPEG格式，所以固定为jpg）
        let suffix = "jpg"
        
        // 请求参数
        let params = [
            "typeCode": "aiupload",
            "suffix": suffix
        ]
        
        // 使用POST请求
        NetworkManager.shared.POST(MaterialAPI.awsUpload, parameters: params, success: { responseObject in
            guard let dict = responseObject as? [String: Any],
                  let code = dict["code"] as? Int,
                  code == 0,
                  let data = dict["data"] as? [String: Any],
                  let poolId = data["poolId"] as? String,
                  let region = data["region"] as? String,
                  let bucket = data["bucket"] as? String,
                  let filePathName = data["filePathName"] as? String else {
                // 配置信息不完整或格式错误，进行重试
                self.handleAWSConfigRetry(materialId: materialId, imageData: imageData, progress: progress, success: success, failure: failure, retryCount: retryCount, errorMessage: LocalString("AWS配置信息不完整"))
                return
            }
            
            success(poolId, region, bucket, filePathName)
        }, failure: { error in
            // 请求失败，进行重试
            let errorMessage = "\(LocalString("获取上传配置失败"))：\(error.localizedDescription)"
            self.handleAWSConfigRetry(materialId: materialId, imageData: imageData, progress: progress, success: success, failure: failure, retryCount: retryCount, errorMessage: errorMessage)
        })
    }
    
    /// 处理AWS配置重试
    private func handleAWSConfigRetry(materialId: Int, imageData: Data, progress: ImageUploadProgressBlock?, success: @escaping (String, String, String, String) -> Void, failure: @escaping ImageUploadFailureBlock, retryCount: Int, errorMessage: String) {
        // 最多重试3次
        if retryCount < 3 {
            KittenXLog("获取AWS配置失败，准备重试第\(retryCount + 1)次: \(errorMessage)")
            
            // 延迟1秒后重试
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.getAWSConfig(materialId: materialId, imageData: imageData, progress: progress, success: success, failure: failure, retryCount: retryCount + 1)
            }
        } else {
            // 重试次数用完，显示最终错误
            KittenXError("获取AWS配置重试3次后仍然失败: \(errorMessage)")
            let error = NSError(domain: "ImageUploadManager", code: -1006, userInfo: [NSLocalizedDescriptionKey: errorMessage])
            failure(error)
        }
    }
    
    /// 上传到AWS S3（公开方法，用于直接上传，类似AWSUploader）
    /// - Parameters:
    ///   - image: 要上传的图片
    ///   - poolId: Cognito身份池ID
    ///   - region: AWS区域
    ///   - bucket: S3存储桶名称
    ///   - filePathName: 上传后S3路径
    ///   - progress: 进度回调（可选）
    ///   - success: 成功回调（fullUrl, relativePath）
    ///   - failure: 失败回调
    func uploadImageToS3(image: UIImage, poolId: String, region: String, bucket: String, filePathName: String, progress: ((Int) -> Void)?, success: @escaping (String, String) -> Void, failure: @escaping ImageUploadFailureBlock) {
        uploadToS3(image: image, poolId: poolId, region: region, bucket: bucket, filePathName: filePathName, progress: { progressValue, _ in
            progress?(Int(progressValue * 100))
        }, success: success, failure: failure)
    }
    
    /// 上传到AWS S3（内部方法）
    private func uploadToS3(image: UIImage, poolId: String, region: String, bucket: String, filePathName: String, progress: ImageUploadProgressBlock?, success: @escaping (String, String) -> Void, failure: @escaping ImageUploadFailureBlock) {
        let uploader = AWSUploader.shared
        uploader.uploadImage(
            image,
            poolId: poolId,
            region: region,
            bucket: bucket,
            filePathName: filePathName,
            progress: { percent in
                if let progress = progress {
                    let totalProgress = 0.4 + (Double(percent) / 100.0) * 0.4 // 40%-80%
                    progress(totalProgress, LocalString("正在上传图片..."))
                }
            },
            success: { fullUrl, relativePath in
                // 传递relativePath和fullUrl（用于历史记录显示）
                success(relativePath.isEmpty ? filePathName : relativePath, fullUrl)
            },
            failure: { error in
                KittenXError("AWS S3 上传失败: \(error.localizedDescription)")
                let uploadError = NSError(domain: "ImageUploadManager", code: -1005, userInfo: [NSLocalizedDescriptionKey: LocalString("图片上传失败"), NSUnderlyingErrorKey: error])
                failure(uploadError)
            }
        )
    }
}

