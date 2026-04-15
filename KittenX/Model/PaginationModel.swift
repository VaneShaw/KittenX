//
//  PaginationModel.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import Foundation

/// 分页模型
/// 用于处理分页相关的数据
struct PaginationModel: Codable, BaseModelProtocol {
    /// 当前页码
    var currentPage: Int
    
    /// 每页数量
    var pageSize: Int
    
    /// 总页数
    var totalPages: Int
    
    /// 总记录数
    var totalCount: Int
    
    /// 是否有下一页
    var hasNextPage: Bool
    
    /// 是否有上一页
    var hasPreviousPage: Bool
    
    /// 下一页页码
    var nextPage: Int
    
    /// 上一页页码
    var previousPage: Int
    
    // MARK: - 便利方法
    
    /// 检查是否为第一页
    var isFirstPage: Bool {
        return currentPage <= 1
    }
    
    /// 检查是否为最后一页
    var isLastPage: Bool {
        return currentPage >= totalPages
    }
    
    /// 获取下一页页码
    /// - Returns: 下一页页码，如果没有下一页返回-1
    func getNextPageNumber() -> Int {
        return hasNextPage ? (currentPage + 1) : -1
    }
    
    /// 获取上一页页码
    /// - Returns: 上一页页码，如果没有上一页返回-1
    func getPreviousPageNumber() -> Int {
        return hasPreviousPage ? (currentPage - 1) : -1
    }
    
    /// 获取分页描述信息
    var paginationDescription: String {
        return "第 \(currentPage)/\(totalPages) 页，共 \(totalCount) 条记录"
    }
    
    /// 验证方法
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if currentPage < 1 {
            errors.append("当前页码必须大于0")
        }
        
        if pageSize < 1 {
            errors.append("每页数量必须大于0")
        } else if pageSize > 1000 { // 最大分页大小限制
            errors.append("每页数量不能超过1000")
        }
        
        if totalPages < 0 {
            errors.append("总页数不能为负数")
        }
        
        if totalCount < 0 {
            errors.append("总记录数不能为负数")
        }
        
        if currentPage > totalPages && totalPages > 0 {
            errors.append("当前页码不能大于总页数")
        }
        
        return errors
    }
}

