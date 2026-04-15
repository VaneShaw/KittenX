//
//  AWSUploader.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation
import UIKit
import Alamofire
import AWSCore
import AWSS3

/// AWS S3 上传回调协议
protocol AWSUploaderDelegate: AnyObject {
    /// 上传进度
    func awsUploaderDidUpdateProgress(_ percent: Int)
    
    /// 上传成功
    func awsUploaderDidUploadSuccess(fullUrl: String, relativePath: String)
    
    /// 上传失败
    func awsUploaderDidUploadFail(error: Error)
}

/// AWS S3 上传工具类
/// 适配 iOS，通过 Cognito 身份池授权上传
class AWSUploader {
    
    /// 上传代理
    weak var delegate: AWSUploaderDelegate?
    
    /// 单例
    static let shared = AWSUploader()
    
    /// Session Manager（用于预签名URL上传）
    private var sessionManager: Session
    
    /// 私有初始化方法
    private init() {
        let configuration = URLSessionConfiguration.default
        self.sessionManager = Session(configuration: configuration)
    }
    
    // MARK: - Presigned URL Upload (推荐方式)
    
    /// 上传图片到 AWS S3（使用预签名URL，推荐）
    /// - Parameters:
    ///   - imageData: 图片数据
    ///   - presignedUrl: 后端提供的预签名上传URL
    ///   - progress: 进度回调
    ///   - success: 成功回调（relativePath: 相对路径）
    ///   - failure: 失败回调
    func uploadImageData(_ imageData: Data, presignedUrl: String, progress: ((Int) -> Void)?, success: @escaping (String) -> Void, failure: @escaping (Error) -> Void) {
        guard !imageData.isEmpty else {
            let error = NSError(domain: "AWSUploader", code: -1001, userInfo: [NSLocalizedDescriptionKey: "图片数据为空"])
            failure(error)
            return
        }
        
        guard !presignedUrl.isEmpty else {
            let error = NSError(domain: "AWSUploader", code: -1002, userInfo: [NSLocalizedDescriptionKey: "预签名URL为空"])
            failure(error)
            return
        }
        
        KittenXLog("使用预签名URL上传图片，大小：\(imageData.count) 字节")
        
        guard let url = URL(string: presignedUrl) else {
            let error = NSError(domain: "AWSUploader", code: -1003, userInfo: [NSLocalizedDescriptionKey: "预签名URL格式错误"])
            failure(error)
            return
        }
        
        // 创建 PUT 请求
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("image/jpeg", forHTTPHeaderField: "Content-Type")
        request.setValue("\(imageData.count)", forHTTPHeaderField: "Content-Length")
        
        // 创建上传任务
        let uploadTask = sessionManager.upload(imageData, with: request).uploadProgress { uploadProgress in
            if uploadProgress.totalUnitCount > 0 {
                let percent = Int((uploadProgress.completedUnitCount * 100) / uploadProgress.totalUnitCount)
                
                DispatchQueue.main.async {
                    progress?(percent)
                    self.delegate?.awsUploaderDidUpdateProgress(percent)
                }
            }
        }.response { response in
            if let error = response.error {
                KittenXError("AWS S3 上传失败: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    failure(error)
                    self.delegate?.awsUploaderDidUploadFail(error: error)
                }
            } else if let httpResponse = response.response {
                if httpResponse.statusCode == 200 || httpResponse.statusCode == 201 {
                    // 从 URL 中提取相对路径
                    let relativePath = self.extractRelativePathFromURL(presignedUrl)
                    
                    KittenXLog("AWS S3 上传成功，相对路径: \(relativePath)")
                    
                    DispatchQueue.main.async {
                        success(relativePath)
                        self.delegate?.awsUploaderDidUploadSuccess(fullUrl: presignedUrl, relativePath: relativePath)
                    }
                } else {
                    let httpError = NSError(domain: "AWSUploader", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "上传失败，HTTP状态码：\(httpResponse.statusCode)"])
                    DispatchQueue.main.async {
                        failure(httpError)
                        self.delegate?.awsUploaderDidUploadFail(error: httpError)
                    }
                }
            }
        }
        
        uploadTask.resume()
    }
    
    /// 从URL中提取相对路径
    /// - Parameter urlString: URL字符串
    /// - Returns: 相对路径
    private func extractRelativePathFromURL(_ urlString: String) -> String {
        // 从 URL 中提取相对路径
        // 例如：https://bucket.s3.region.amazonaws.com/avatar/2024/04/30/xxx.jpg
        // 返回：avatar/2024/04/30/xxx.jpg
        
        guard let url = URL(string: urlString) else {
            return ""
        }
        
        var path = url.path
        if !path.isEmpty {
            // 去掉开头的 "/"
            if path.hasPrefix("/") {
                path = String(path.dropFirst())
            }
            return path
        }
        
        return ""
    }
    
    // MARK: - Direct Upload (直接上传)
    
    /// 上传图片到 AWS S3（直接上传，需要 AWS SDK 支持签名）
    /// - Parameters:
    ///   - image: 要上传的图片
    ///   - poolId: Cognito 身份池 ID（从后端获取）
    ///   - region: AWS 区域（例如：ap-northeast-1）
    ///   - bucket: S3 存储桶名称
    ///   - filePathName: 上传后 S3 路径（例如：avatar/2024/04/30/xxx.png）
    func uploadImage(_ image: UIImage, poolId: String, region: String, bucket: String, filePathName: String) {
        uploadImage(image, poolId: poolId, region: region, bucket: bucket, filePathName: filePathName, progress: nil, success: nil, failure: nil)
    }
    
    /// 上传图片到 AWS S3（Block 回调方式）
    /// - Parameters:
    ///   - image: 要上传的图片
    ///   - poolId: Cognito 身份池 ID
    ///   - region: AWS 区域
    ///   - bucket: S3 存储桶名称
    ///   - filePathName: 上传后 S3 路径
    ///   - progress: 进度回调
    ///   - success: 成功回调（fullUrl: 完整URL, relativePath: 相对路径）
    ///   - failure: 失败回调
    func uploadImage(_ image: UIImage, poolId: String, region: String, bucket: String, filePathName: String, progress: ((Int) -> Void)?, success: ((String, String) -> Void)?, failure: ((Error) -> Void)?) {
        KittenXLog("开始上传图片到 AWS S3: bucket=\(bucket), region=\(region), path=\(filePathName)")
        
        // 参数验证
        guard image != nil else {
            let error = NSError(domain: "AWSUploader", code: -1001, userInfo: [NSLocalizedDescriptionKey: "图片为空"])
            DispatchQueue.main.async {
                failure?(error)
                self.delegate?.awsUploaderDidUploadFail(error: error)
            }
            return
        }
        
        guard !poolId.isEmpty && !region.isEmpty && !bucket.isEmpty && !filePathName.isEmpty else {
            let error = NSError(domain: "AWSUploader", code: -1002, userInfo: [NSLocalizedDescriptionKey: "AWS配置参数不完整"])
            DispatchQueue.main.async {
                failure?(error)
                self.delegate?.awsUploaderDidUploadFail(error: error)
            }
            return
        }
        
        // 在后台线程执行上传（与安卓版一致）
        DispatchQueue.global(qos: .default).async {
            do {
                // 1. 将图片转换为临时文件（与安卓版逻辑一致）
                guard let imageData = image.jpegData(compressionQuality: 0.8) else {
                    let error = NSError(domain: "AWSUploader", code: -1003, userInfo: [NSLocalizedDescriptionKey: "图片数据转换失败"])
                    DispatchQueue.main.async {
                        failure?(error)
                        self.delegate?.awsUploaderDidUploadFail(error: error)
                    }
                    return
                }
                
                // 创建临时文件路径
                let tempFileName = "upload_temp_\(Int(Date().timeIntervalSince1970)).jpg"
                let tempDir = NSTemporaryDirectory()
                let tempFilePath = (tempDir as NSString).appendingPathComponent(tempFileName)
                
                // 将图片数据写入临时文件
                do {
                    try imageData.write(to: URL(fileURLWithPath: tempFilePath), options: .atomic)
                } catch let writeError {
                    let error = NSError(domain: "AWSUploader", code: -1004, userInfo: [NSLocalizedDescriptionKey: "临时文件创建失败", NSUnderlyingErrorKey: writeError])
                    DispatchQueue.main.async {
                        failure?(error)
                        self.delegate?.awsUploaderDidUploadFail(error: error)
                    }
                    return
                }
                
                let tempFileURL = URL(fileURLWithPath: tempFilePath)
                
                // 2. 配置 AWS 服务（使用 Cognito 凭证提供者，与安卓版一致）
                guard let awsRegion = self.regionTypeFromString(region) else {
                    let error = NSError(domain: "AWSUploader", code: -1005, userInfo: [NSLocalizedDescriptionKey: "不支持的AWS区域: \(region)"])
                    DispatchQueue.main.async {
                        failure?(error)
                        self.delegate?.awsUploaderDidUploadFail(error: error)
                    }
                    return
                }
                
                // 创建 Cognito 凭证提供者（与安卓版 CognitoCachingCredentialsProvider 一致）
                let credentialsProvider = AWSCognitoCredentialsProvider(regionType: awsRegion, identityPoolId: poolId)
                
                // 配置 AWS 服务配置
                let configuration = AWSServiceConfiguration(region: awsRegion, credentialsProvider: credentialsProvider)
                
                // 3. 创建 S3 Transfer Utility（与安卓版 TransferUtility 一致）
                // 配置S3 TransferUtility
                let transferUtilityConfiguration = AWSS3TransferUtilityConfiguration()
                transferUtilityConfiguration.isAccelerateModeEnabled = false
                transferUtilityConfiguration.retryLimit = 3
                transferUtilityConfiguration.timeoutIntervalForResource = 60 * 60 // 1小时超时
                
                // 注册TransferUtility（使用唯一key避免冲突）
                let utilityKey = "AWSUploader_\(UUID().uuidString)"
                AWSS3TransferUtility.register(
                    with: configuration!,
                    transferUtilityConfiguration: transferUtilityConfiguration,
                    forKey: utilityKey
                )
                
                // 获取TransferUtility实例
                guard let transferUtility = AWSS3TransferUtility.s3TransferUtility(forKey: utilityKey) else {
                    // 删除临时文件
                    try? FileManager.default.removeItem(at: tempFileURL)
                    let error = NSError(domain: "AWSUploader", code: -1007, userInfo: [NSLocalizedDescriptionKey: "AWS S3 TransferUtility初始化失败"])
                    DispatchQueue.main.async {
                        failure?(error)
                        self.delegate?.awsUploaderDidUploadFail(error: error)
                    }
                    return
                }
                
                // 4. 开始上传（与安卓版 TransferUtility.upload() 一致）
                let expression = AWSS3TransferUtilityUploadExpression()
                expression.progressBlock = { task, uploadProgress in
                    if uploadProgress.totalUnitCount > 0 {
                        let percent = Int((uploadProgress.completedUnitCount * 100) / uploadProgress.totalUnitCount)
                        DispatchQueue.main.async {
                            progress?(percent)
                            self.delegate?.awsUploaderDidUpdateProgress(percent)
                        }
                    }
                }
                
                // 设置Content-Type
                expression.setValue("image/jpeg", forRequestHeader: "Content-Type")
                
                // 使用 uploadFile 方法上传
                transferUtility.uploadFile(tempFileURL, bucket: bucket, key: filePathName, contentType: "image/jpeg", expression: expression) { task, error in
                    // 删除临时文件
                    try? FileManager.default.removeItem(at: tempFileURL)
                    
                    if let error = error {
                        KittenXError("AWS S3 上传失败: \(error.localizedDescription)")
                        DispatchQueue.main.async {
                            failure?(error)
                            self.delegate?.awsUploaderDidUploadFail(error: error)
                        }
                    } else {
                        // 构建完整URL（与安卓版一致）
                        let fullUrl = "https://\(bucket).s3.\(region).amazonaws.com/\(filePathName)"
                        let relativePath = filePathName
                        
                        KittenXLog("AWS S3 上传成功: \(fullUrl)")
                        
                        DispatchQueue.main.async {
                            success?(fullUrl, relativePath)
                            self.delegate?.awsUploaderDidUploadSuccess(fullUrl: fullUrl, relativePath: relativePath)
                        }
                    }
                }
            } catch {
                let error = NSError(domain: "AWSUploader", code: -1006, userInfo: [NSLocalizedDescriptionKey: "上传过程发生异常: \(error.localizedDescription)"])
                DispatchQueue.main.async {
                    failure?(error)
                    self.delegate?.awsUploaderDidUploadFail(error: error)
                }
            }
        }
    }
    
    /// 将字符串区域转换为 AWSRegionType
    /// - Parameter regionString: 区域字符串
    /// - Returns: AWSRegionType，如果不支持返回nil
    private func regionTypeFromString(_ regionString: String) -> AWSRegionType? {
        let regionMap: [String: AWSRegionType] = [
            "us-east-1": .USEast1,
            "us-east-2": .USEast2,
            "us-west-1": .USWest1,
            "us-west-2": .USWest2,
            "ap-northeast-1": .APNortheast1,
            "ap-northeast-2": .APNortheast2,
            "ap-southeast-1": .APSoutheast1,
            "ap-southeast-2": .APSoutheast2,
            "ap-south-1": .APSouth1,
            "eu-west-1": .EUWest1,
            "eu-west-2": .EUWest2,
            "eu-central-1": .EUCentral1,
            "sa-east-1": .SAEast1,
            "cn-north-1": .CNNorth1,
            "ca-central-1": .CACentral1
        ]
        
        return regionMap[regionString.lowercased()]
    }
}

