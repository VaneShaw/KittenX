//
//  VectorImageHelper.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit

/// Vector图片辅助类：用于将vector drawable转换为iOS图片
class VectorImageHelper {
    
    private static var _defaultLoadingImage: UIImage?
    
    /// 获取默认的loading图片（带缓存，用于替换image_loading_ic）
    /// - Returns: 缓存的UIImage
    static func defaultLoadingImage() -> UIImage {
        if _defaultLoadingImage == nil {
            // 生成默认大小的loading图片并缓存
            _defaultLoadingImage = generateVectorImageWithSize(.zero)
        }
        return _defaultLoadingImage!
    }
    
    /// 生成特定的vector图片（vector drawable）
    /// - Parameter size: 图片大小（默认180x180）
    /// - Returns: 生成的UIImage
    static func generateVectorImageWithSize(_ size: CGSize) -> UIImage {
        // 默认大小180x180（dp_180）
        var finalSize = size
        if size == .zero {
            finalSize = CGSize(width: 90, height: 90)
        }
        
        // 创建图形上下文
        UIGraphicsBeginImageContextWithOptions(finalSize, false, UIScreen.main.scale)
        guard let context = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return UIImage()  // 如果无法创建上下文，返回空UIImage
        }
        
        // 设置填充颜色：黑色，透明度0.18（fillAlpha="0.18"）
        let fillColor = UIColor.black.withAlphaComponent(0.18)
        
        // 计算缩放比例（viewport是180x180）
        let scaleX = finalSize.width / 180.0
        let scaleY = finalSize.height / 180.0
        
        // Path 1: M116.69,42.5 C118.34,42.3,120.68,41.43,121.74,43.27 C122.94,46.03,123.19,49.07,123.84,51.98 C124.39,55.2,125.59,58.45,124.77,61.74 C110.83,60.27,96.93,58.41,83.01,56.68 C79.82,56.36,76.64,55.92,73.55,55.04 C74.11,53.54,74.86,51.92,76.67,51.72 C89.99,48.59,103.36,45.63,116.69,42.5 Z
        let path1 = UIBezierPath()
        path1.move(to: CGPoint(x: 116.69 * scaleX, y: 42.5 * scaleY))
        // C118.34,42.3,120.68,41.43,121.74,43.27
        path1.addCurve(to: CGPoint(x: 121.74 * scaleX, y: 43.27 * scaleY),
                       controlPoint1: CGPoint(x: 118.34 * scaleX, y: 42.3 * scaleY),
                       controlPoint2: CGPoint(x: 120.68 * scaleX, y: 41.43 * scaleY))
        // C122.94,46.03,123.19,49.07,123.84,51.98
        path1.addCurve(to: CGPoint(x: 123.84 * scaleX, y: 51.98 * scaleY),
                       controlPoint1: CGPoint(x: 122.94 * scaleX, y: 46.03 * scaleY),
                       controlPoint2: CGPoint(x: 123.19 * scaleX, y: 49.07 * scaleY))
        // C124.39,55.2,125.59,58.45,124.77,61.74
        path1.addCurve(to: CGPoint(x: 124.77 * scaleX, y: 61.74 * scaleY),
                       controlPoint1: CGPoint(x: 124.39 * scaleX, y: 55.2 * scaleY),
                       controlPoint2: CGPoint(x: 125.59 * scaleX, y: 58.45 * scaleY))
        // C110.83,60.27,96.93,58.41,83.01,56.68
        path1.addCurve(to: CGPoint(x: 83.01 * scaleX, y: 56.68 * scaleY),
                       controlPoint1: CGPoint(x: 110.83 * scaleX, y: 60.27 * scaleY),
                       controlPoint2: CGPoint(x: 96.93 * scaleX, y: 58.41 * scaleY))
        // C79.82,56.36,76.64,55.92,73.55,55.04
        path1.addCurve(to: CGPoint(x: 73.55 * scaleX, y: 55.04 * scaleY),
                       controlPoint1: CGPoint(x: 79.82 * scaleX, y: 56.36 * scaleY),
                       controlPoint2: CGPoint(x: 76.64 * scaleX, y: 55.92 * scaleY))
        // C74.11,53.54,74.86,51.92,76.67,51.72
        path1.addCurve(to: CGPoint(x: 76.67 * scaleX, y: 51.72 * scaleY),
                       controlPoint1: CGPoint(x: 74.11 * scaleX, y: 53.54 * scaleY),
                       controlPoint2: CGPoint(x: 74.86 * scaleX, y: 51.92 * scaleY))
        // C89.99,48.59,103.36,45.63,116.69,42.5
        path1.addCurve(to: CGPoint(x: 116.69 * scaleX, y: 42.5 * scaleY),
                       controlPoint1: CGPoint(x: 89.99 * scaleX, y: 48.59 * scaleY),
                       controlPoint2: CGPoint(x: 103.36 * scaleX, y: 45.63 * scaleY))
        path1.close()
        
        // Path 2: M39.17,62.06 C39.85,59.59,42.92,59.71,44.91,59.02 C45.75,64.24,44.56,69.47,43.63,74.6 C43.05,74.66,41.91,74.77,41.34,74.83 C40.41,70.62,39.1,66.41,39.17,62.06 Z
        let path2 = UIBezierPath()
        path2.move(to: CGPoint(x: 39.17 * scaleX, y: 62.06 * scaleY))
        // C39.85,59.59,42.92,59.71,44.91,59.02
        path2.addCurve(to: CGPoint(x: 44.91 * scaleX, y: 59.02 * scaleY),
                       controlPoint1: CGPoint(x: 39.85 * scaleX, y: 59.59 * scaleY),
                       controlPoint2: CGPoint(x: 42.92 * scaleX, y: 59.71 * scaleY))
        // C45.75,64.24,44.56,69.47,43.63,74.6
        path2.addCurve(to: CGPoint(x: 43.63 * scaleX, y: 74.6 * scaleY),
                       controlPoint1: CGPoint(x: 45.75 * scaleX, y: 64.24 * scaleY),
                       controlPoint2: CGPoint(x: 44.56 * scaleX, y: 69.47 * scaleY))
        // C43.05,74.66,41.91,74.77,41.34,74.83
        path2.addCurve(to: CGPoint(x: 41.34 * scaleX, y: 74.83 * scaleY),
                       controlPoint1: CGPoint(x: 43.05 * scaleX, y: 74.66 * scaleY),
                       controlPoint2: CGPoint(x: 41.91 * scaleX, y: 74.77 * scaleY))
        // C40.41,70.62,39.1,66.41,39.17,62.06
        path2.addCurve(to: CGPoint(x: 39.17 * scaleX, y: 62.06 * scaleY),
                       controlPoint1: CGPoint(x: 40.41 * scaleX, y: 70.62 * scaleY),
                       controlPoint2: CGPoint(x: 39.1 * scaleX, y: 66.41 * scaleY))
        path2.close()
        
        // Path 3: 复杂的路径，包含多个子路径
        // M55.17,63.02 C56.68,62.27,58.44,62.9,60.04,62.93 C85.05,66.1,110.07,69.09,135.08,72.19 C138.1,72.15,139.04,75.49,138.56,77.95 C136.78,94.98,134.69,111.99,132.7,129 C132.23,132.41,132.31,135.96,131.14,139.24 C129.69,141.09,127.08,140.18,125.09,140.15 C102.51,137.22,79.9,134.5,57.32,131.53 C54.25,131.04,51,131.11,48.08,129.93 C46.39,128.87,46.92,126.63,46.99,124.98 C49.21,106.65,51.23,88.31,53.18,69.95 C53.69,67.69,53.14,64.57,55.17,63.02
        let path3 = UIBezierPath()
        
        // 主路径
        path3.move(to: CGPoint(x: 55.17 * scaleX, y: 63.02 * scaleY))
        // C56.68,62.27,58.44,62.9,60.04,62.93
        path3.addCurve(to: CGPoint(x: 60.04 * scaleX, y: 62.93 * scaleY),
                       controlPoint1: CGPoint(x: 56.68 * scaleX, y: 62.27 * scaleY),
                       controlPoint2: CGPoint(x: 58.44 * scaleX, y: 62.9 * scaleY))
        // C85.05,66.1,110.07,69.09,135.08,72.19
        path3.addCurve(to: CGPoint(x: 135.08 * scaleX, y: 72.19 * scaleY),
                       controlPoint1: CGPoint(x: 85.05 * scaleX, y: 66.1 * scaleY),
                       controlPoint2: CGPoint(x: 110.07 * scaleX, y: 69.09 * scaleY))
        // C138.1,72.15,139.04,75.49,138.56,77.95
        path3.addCurve(to: CGPoint(x: 138.56 * scaleX, y: 77.95 * scaleY),
                       controlPoint1: CGPoint(x: 138.1 * scaleX, y: 72.15 * scaleY),
                       controlPoint2: CGPoint(x: 139.04 * scaleX, y: 75.49 * scaleY))
        // C136.78,94.98,134.69,111.99,132.7,129
        path3.addCurve(to: CGPoint(x: 132.7 * scaleX, y: 129 * scaleY),
                       controlPoint1: CGPoint(x: 136.78 * scaleX, y: 94.98 * scaleY),
                       controlPoint2: CGPoint(x: 134.69 * scaleX, y: 111.99 * scaleY))
        // C132.23,132.41,132.31,135.96,131.14,139.24
        path3.addCurve(to: CGPoint(x: 131.14 * scaleX, y: 139.24 * scaleY),
                       controlPoint1: CGPoint(x: 132.23 * scaleX, y: 132.41 * scaleY),
                       controlPoint2: CGPoint(x: 132.31 * scaleX, y: 135.96 * scaleY))
        // C129.69,141.09,127.08,140.18,125.09,140.15
        path3.addCurve(to: CGPoint(x: 125.09 * scaleX, y: 140.15 * scaleY),
                       controlPoint1: CGPoint(x: 129.69 * scaleX, y: 141.09 * scaleY),
                       controlPoint2: CGPoint(x: 127.08 * scaleX, y: 140.18 * scaleY))
        // C102.51,137.22,79.9,134.5,57.32,131.53
        path3.addCurve(to: CGPoint(x: 57.32 * scaleX, y: 131.53 * scaleY),
                       controlPoint1: CGPoint(x: 102.51 * scaleX, y: 137.22 * scaleY),
                       controlPoint2: CGPoint(x: 79.9 * scaleX, y: 134.5 * scaleY))
        // C54.25,131.04,51,131.11,48.08,129.93
        path3.addCurve(to: CGPoint(x: 48.08 * scaleX, y: 129.93 * scaleY),
                       controlPoint1: CGPoint(x: 54.25 * scaleX, y: 131.04 * scaleY),
                       controlPoint2: CGPoint(x: 51 * scaleX, y: 131.11 * scaleY))
        // C46.39,128.87,46.92,126.63,46.99,124.98
        path3.addCurve(to: CGPoint(x: 46.99 * scaleX, y: 124.98 * scaleY),
                       controlPoint1: CGPoint(x: 46.39 * scaleX, y: 128.87 * scaleY),
                       controlPoint2: CGPoint(x: 46.92 * scaleX, y: 126.63 * scaleY))
        // C49.21,106.65,51.23,88.31,53.18,69.95
        path3.addCurve(to: CGPoint(x: 53.18 * scaleX, y: 69.95 * scaleY),
                       controlPoint1: CGPoint(x: 49.21 * scaleX, y: 106.65 * scaleY),
                       controlPoint2: CGPoint(x: 51.23 * scaleX, y: 88.31 * scaleY))
        // C53.69,67.69,53.14,64.57,55.17,63.02
        path3.addCurve(to: CGPoint(x: 55.17 * scaleX, y: 63.02 * scaleY),
                       controlPoint1: CGPoint(x: 53.69 * scaleX, y: 67.69 * scaleY),
                       controlPoint2: CGPoint(x: 53.14 * scaleX, y: 64.57 * scaleY))
        path3.close()
        
        // 子路径1: M118.3,81.47 C114.1,83.2,112.65,88.96,115.62,92.43...
        path3.move(to: CGPoint(x: 118.3 * scaleX, y: 81.47 * scaleY))
        path3.addCurve(to: CGPoint(x: 115.62 * scaleX, y: 92.43 * scaleY),
                       controlPoint1: CGPoint(x: 114.1 * scaleX, y: 83.2 * scaleY),
                       controlPoint2: CGPoint(x: 112.65 * scaleX, y: 88.96 * scaleY))
        path3.addCurve(to: CGPoint(x: 126.76 * scaleX, y: 90.86 * scaleY),
                       controlPoint1: CGPoint(x: 118.38 * scaleX, y: 96.38 * scaleY),
                       controlPoint2: CGPoint(x: 125.14 * scaleX, y: 95.34 * scaleY))
        path3.addCurve(to: CGPoint(x: 118.3 * scaleX, y: 81.47 * scaleY),
                       controlPoint1: CGPoint(x: 128.97 * scaleX, y: 85.83 * scaleY),
                       controlPoint2: CGPoint(x: 123.8 * scaleX, y: 79.05 * scaleY))
        path3.close()
        
        // 子路径2: M84.19,87.31 C82.76,88.13,81.59,89.33,80.43,90.49 C73.1,98.12,65.54,105.54,58.11,113.07 C56.74,114.2,56.52,116.68,58.35,117.48 C61.47,118.46,64.76,118.66,67.99,119.05 C79.67,120.21,91.26,122.13,102.94,123.32 C108.96,123.91,114.94,125.48,121,125.15 C122.17,125.26,123.01,123.61,122.26,122.73 C118.02,115.66,113.63,108.67,109.28,101.66 C108.33,100.31,107.51,98.68,105.95,97.94 C102.43,97.99,100.63,103.03,97.03,101.9 C93.15,97.93,91.6,92.26,87.88,88.14 C86.97,87.13,85.45,86.64,84.19,87.31 Z
        path3.move(to: CGPoint(x: 84.19 * scaleX, y: 87.31 * scaleY))
        // C82.76,88.13,81.59,89.33,80.43,90.49
        path3.addCurve(to: CGPoint(x: 80.43 * scaleX, y: 90.49 * scaleY),
                       controlPoint1: CGPoint(x: 82.76 * scaleX, y: 88.13 * scaleY),
                       controlPoint2: CGPoint(x: 81.59 * scaleX, y: 89.33 * scaleY))
        // C73.1,98.12,65.54,105.54,58.11,113.07
        path3.addCurve(to: CGPoint(x: 58.11 * scaleX, y: 113.07 * scaleY),
                       controlPoint1: CGPoint(x: 73.1 * scaleX, y: 98.12 * scaleY),
                       controlPoint2: CGPoint(x: 65.54 * scaleX, y: 105.54 * scaleY))
        // C56.74,114.2,56.52,116.68,58.35,117.48
        path3.addCurve(to: CGPoint(x: 58.35 * scaleX, y: 117.48 * scaleY),
                       controlPoint1: CGPoint(x: 56.74 * scaleX, y: 114.2 * scaleY),
                       controlPoint2: CGPoint(x: 56.52 * scaleX, y: 116.68 * scaleY))
        // C61.47,118.46,64.76,118.66,67.99,119.05
        path3.addCurve(to: CGPoint(x: 67.99 * scaleX, y: 119.05 * scaleY),
                       controlPoint1: CGPoint(x: 61.47 * scaleX, y: 118.46 * scaleY),
                       controlPoint2: CGPoint(x: 64.76 * scaleX, y: 118.66 * scaleY))
        // C79.67,120.21,91.26,122.13,102.94,123.32
        path3.addCurve(to: CGPoint(x: 102.94 * scaleX, y: 123.32 * scaleY),
                       controlPoint1: CGPoint(x: 79.67 * scaleX, y: 120.21 * scaleY),
                       controlPoint2: CGPoint(x: 91.26 * scaleX, y: 122.13 * scaleY))
        // C108.96,123.91,114.94,125.48,121,125.15
        path3.addCurve(to: CGPoint(x: 121 * scaleX, y: 125.15 * scaleY),
                       controlPoint1: CGPoint(x: 108.96 * scaleX, y: 123.91 * scaleY),
                       controlPoint2: CGPoint(x: 114.94 * scaleX, y: 125.48 * scaleY))
        // C122.17,125.26,123.01,123.61,122.26,122.73
        path3.addCurve(to: CGPoint(x: 122.26 * scaleX, y: 122.73 * scaleY),
                       controlPoint1: CGPoint(x: 122.17 * scaleX, y: 125.26 * scaleY),
                       controlPoint2: CGPoint(x: 123.01 * scaleX, y: 123.61 * scaleY))
        // C118.02,115.66,113.63,108.67,109.28,101.66
        path3.addCurve(to: CGPoint(x: 109.28 * scaleX, y: 101.66 * scaleY),
                       controlPoint1: CGPoint(x: 118.02 * scaleX, y: 115.66 * scaleY),
                       controlPoint2: CGPoint(x: 113.63 * scaleX, y: 108.67 * scaleY))
        // C108.33,100.31,107.51,98.68,105.95,97.94
        path3.addCurve(to: CGPoint(x: 105.95 * scaleX, y: 97.94 * scaleY),
                       controlPoint1: CGPoint(x: 108.33 * scaleX, y: 100.31 * scaleY),
                       controlPoint2: CGPoint(x: 107.51 * scaleX, y: 98.68 * scaleY))
        // C102.43,97.99,100.63,103.03,97.03,101.9
        path3.addCurve(to: CGPoint(x: 97.03 * scaleX, y: 101.9 * scaleY),
                       controlPoint1: CGPoint(x: 102.43 * scaleX, y: 97.99 * scaleY),
                       controlPoint2: CGPoint(x: 100.63 * scaleX, y: 103.03 * scaleY))
        // C93.15,97.93,91.6,92.26,87.88,88.14
        path3.addCurve(to: CGPoint(x: 87.88 * scaleX, y: 88.14 * scaleY),
                       controlPoint1: CGPoint(x: 93.15 * scaleX, y: 97.93 * scaleY),
                       controlPoint2: CGPoint(x: 91.6 * scaleX, y: 92.26 * scaleY))
        // C86.97,87.13,85.45,86.64,84.19,87.31
        path3.addCurve(to: CGPoint(x: 84.19 * scaleX, y: 87.31 * scaleY),
                       controlPoint1: CGPoint(x: 86.97 * scaleX, y: 87.13 * scaleY),
                       controlPoint2: CGPoint(x: 85.45 * scaleX, y: 86.64 * scaleY))
        path3.close()
        
        // 绘制所有路径
        fillColor.setFill()
        path1.fill()
        path2.fill()
        path3.fill()
        
        // 获取图片
        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        
        return image
    }
}

