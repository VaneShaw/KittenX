//
//  ImageCompressor.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit

/// 图片压缩工具类
class ImageCompressor {
    
    /// 压缩图片到指定大小（字节）
    /// - Parameters:
    ///   - image: 原始图片
    ///   - maxBytes: 最大字节数（例如：1024 * 1024 = 1MB）
    /// - Returns: 压缩后的图片数据，如果失败返回nil
    static func compressImage(_ image: UIImage, toMaxBytes maxBytes: Int) -> Data? {
        // 检查image是否有效（与OC版本一致）
        // 注意：Swift中UIImage不能为nil，但可以检查size是否有效
        guard image.size.width > 0 && image.size.height > 0 else {
            return nil
        }
        
        // 先尝试不同质量，逐步降低直到符合大小要求
        var compression: CGFloat = 0.9
        guard var imageData = image.jpegData(compressionQuality: compression) else {
            return nil
        }
        
        // 如果原始大小已经满足要求，直接返回
        if imageData.count <= maxBytes {
            return imageData
        }
        
        // 二分法查找合适的压缩质量
        var minCompression: CGFloat = 0.1
        var maxCompression: CGFloat = 0.9
        
        while maxCompression - minCompression > 0.05 {
            compression = (minCompression + maxCompression) / 2.0
            guard let data = image.jpegData(compressionQuality: compression) else {
                break
            }
            imageData = data
            
            if imageData.count <= maxBytes {
                // 压缩后大小符合要求，尝试提高质量
                maxCompression = compression
            } else {
                // 压缩后仍然太大，需要降低质量
                minCompression = compression
            }
        }
        
        // 如果还是太大，尝试缩小尺寸
        if imageData.count > maxBytes {
            let scale = sqrt(CGFloat(maxBytes) / CGFloat(imageData.count))
            let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            
            UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
            image.draw(in: CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height))
            guard let resizedImage = UIGraphicsGetImageFromCurrentImageContext() else {
                UIGraphicsEndImageContext()
                return imageData
            }
            UIGraphicsEndImageContext()
            
            // 再次压缩
            compression = 0.8
            guard let resizedData = resizedImage.jpegData(compressionQuality: compression) else {
                return imageData
            }
            imageData = resizedData
            
            // 如果还是太大，继续降低质量
            if imageData.count > maxBytes {
                compression = 0.5
                while imageData.count > maxBytes && compression > 0.1 {
                    compression -= 0.1
                    if let data = resizedImage.jpegData(compressionQuality: compression) {
                        imageData = data
                    } else {
                        break
                    }
                }
            }
        }
        
        KittenXLog("图片压缩完成：压缩后大小：\(imageData.count) 字节（目标：\(maxBytes) 字节）")
        
        return imageData
    }
    
    /// 压缩图片到指定大小，返回 UIImage
    /// - Parameters:
    ///   - image: 原始图片
    ///   - maxBytes: 最大字节数
    /// - Returns: 压缩后的图片
    static func compressImageToUIImage(_ image: UIImage, toMaxBytes maxBytes: Int) -> UIImage? {
        guard let imageData = compressImage(image, toMaxBytes: maxBytes) else {
            return nil
        }
        return UIImage(data: imageData)
    }
    
    /// 压缩图片到指定大小（带进度回调）
    /// - Parameters:
    ///   - image: 原始图片
    ///   - maxBytes: 最大字节数
    ///   - progressBlock: 进度回调（可选）
    ///   - completionBlock: 完成回调
    static func compressImage(_ image: UIImage,
                            toMaxBytes maxBytes: Int,
                            progress progressBlock: ((CGFloat) -> Void)?,
                            completion completionBlock: @escaping (Data?, UIImage?) -> Void) {
        DispatchQueue.kittenXAsyncBackground {
            if let progressBlock = progressBlock {
                DispatchQueue.kittenXAsyncMain {
                    progressBlock(0.3)
                }
            }
            
            let imageData = compressImage(image, toMaxBytes: maxBytes)
            
            if let progressBlock = progressBlock {
                DispatchQueue.kittenXAsyncMain {
                    progressBlock(0.8)
                }
            }
            
            var compressedImage: UIImage?
            if let imageData = imageData {
                compressedImage = UIImage(data: imageData)
            }
            
            if let progressBlock = progressBlock {
                DispatchQueue.kittenXAsyncMain {
                    progressBlock(1.0)
                }
            }
            
            DispatchQueue.kittenXAsyncMain {
                completionBlock(imageData, compressedImage)
            }
        }
    }
}

