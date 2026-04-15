//
//  BottomAlignedCollectionViewFlowLayout.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit

/**
 * 底部对齐的FlowLayout（用于热门页面图片列表）
 */
class BottomAlignedCollectionViewFlowLayout: UICollectionViewFlowLayout {
    
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let attributes = super.layoutAttributesForElements(in: rect) else {
            return nil
        }
        
        if scrollDirection == .horizontal {
            // 对于水平滚动，找到所有items中最大的高度
            var maxHeight: CGFloat = 0
            var cellAttributes: [UICollectionViewLayoutAttributes] = []
            
            // 找到所有cell的attributes
            for attr in attributes {
                if attr.representedElementCategory == .cell {
                    cellAttributes.append(attr)
                    maxHeight = max(maxHeight, attr.frame.height)
                }
            }
            
            // 计算底部对齐的基准y坐标（使用CollectionView的高度减去最大高度）
            let collectionViewHeight = collectionView?.bounds.height ?? 0
            let bottomY = collectionViewHeight - maxHeight
            
            // 调整每个item的origin.y，使它们底部对齐
            for attr in cellAttributes {
                let itemHeight = attr.frame.height
                let newY = bottomY + (maxHeight - itemHeight)
                attr.frame = CGRect(x: attr.frame.minX,
                                   y: newY,
                                   width: attr.frame.width,
                                   height: itemHeight)
            }
        }
        
        return attributes
    }
    
    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        guard let attributes = super.layoutAttributesForItem(at: indexPath) else {
            return nil
        }
        
        if scrollDirection == .horizontal {
            // 对于水平滚动，计算当前section中所有items的最大高度
            let section = indexPath.section
            let itemCount = collectionView?.numberOfItems(inSection: section) ?? 0
            
            var maxHeight: CGFloat = 0
            for i in 0..<itemCount {
                let itemPath = IndexPath(item: i, section: section)
                if let itemAttr = super.layoutAttributesForItem(at: itemPath) {
                    maxHeight = max(maxHeight, itemAttr.frame.height)
                }
            }
            
            // 计算底部对齐的基准y坐标
            let collectionViewHeight = collectionView?.bounds.height ?? 0
            let bottomY = collectionViewHeight - maxHeight
            
            // 调整当前item的origin.y，使其底部对齐
            let itemHeight = attributes.frame.height
            let newY = bottomY + (maxHeight - itemHeight)
            attributes.frame = CGRect(x: attributes.frame.minX,
                                     y: newY,
                                     width: attributes.frame.width,
                                     height: itemHeight)
        }
        
        return attributes
    }
}

