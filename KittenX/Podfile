# Swift 版本 Podfile - 使用纯 Swift 库替代 OC 库
# 使用 Gitee 镜像源（国内访问稳定）
source 'https://gitee.com/mirrors/CocoaPods-Specs.git'

platform :ios, '12.0'
use_frameworks! :linkage => :static

# 优化安装设置
install! 'cocoapods',
  :disable_input_output_paths => true,
  :integrate_targets => true,
  :preserve_pod_file_structure => true

target 'KittenX' do
  # MARK: - 网络请求（Swift 版本）
  pod 'Alamofire', '~> 5.8'  # 替代 AFNetworking
  
  # MARK: - 图片加载和缓存（已支持 Swift）
  pod 'SDWebImage', '5.19.2'
  pod 'SDWebImageWebPCoder', '~> 0.9.0'  # 支持WebP格式图片
  
  # MARK: - 自动布局（Swift 版本）
  pod 'SnapKit', '~> 5.6'  # 替代 Masonry
  
  # MARK: - 下拉刷新（Swift 版本）
  pod 'ESPullToRefresh', '~> 2.9'  # 替代 MJRefresh
  
  # MARK: - 响应式编程（可选：使用系统 Combine 或保留）
  # 如果需要 ReactiveObjC 的功能，可以考虑：
  # pod 'RxSwift', '~> 6.6'  # 或者使用系统 Combine（iOS 13+）
  # 暂时注释掉，建议使用系统 Combine
  # pod 'ReactiveObjC'
  
  # MARK: - UI 组件（Swift 版本）
  pod 'IQKeyboardManagerSwift', '~> 6.5'  # 替代 IQKeyboardManager
  pod 'Toast-Swift', '~> 5.0'  # 替代 Toast
  pod 'DZNEmptyDataSet', '~> 1.8'  # 已支持 Swift
  
  # MARK: - 加载提示（可选：保留或使用系统方案）
  # SVProgressHUD 可以保留（已支持 Swift），或者使用系统 ActivityIndicator
  pod 'SVProgressHUD', '~> 2.2'
  
  # MARK: - 图片选择器（Swift 版本）
  pod 'DKImagePickerController', '~> 4.0'  # 纯 Swift 图片选择器，替代 TZImagePickerController
  
  # MARK: - 数据库（Swift 版本）
  pod 'SQLite.swift', '~> 0.15'  # 替代 FMDB
  
  # MARK: - 缓存（Swift 版本，可选）
  # 如果需要缓存功能，可以使用以下之一：
  pod 'Cache', '~> 6.0'  # 替代 YYCache（纯 Swift）
  # 或者使用系统 NSCache（无需第三方库）
  
  # MARK: - 分页视图（Swift 版本）
  pod 'JXPagingView/Paging'  # 分页视图组件
  
  # MARK: - 富文本（可选：使用系统 TextKit 或保留）
  # 如果 YYText 功能复杂，可以保留；否则使用系统 TextKit
  # pod 'YYText', '~> 1.0'  # 如需保留，取消注释并添加到桥接文件
  
  # MARK: - 日志（Swift 版本）
  pod 'CocoaLumberjack/Swift'
  
  # MARK: - Firebase 基础能力（官方 Swift 支持）
  pod 'Firebase/Analytics'
  pod 'Firebase/Crashlytics'
  
  # MARK: - AWS SDK for iOS - 用于S3上传（官方 Swift 支持）
  pod 'AWSCore'
  pod 'AWSS3'
  
  # MARK: - Adjust SDK - 用于归因和事件追踪（官方 Swift 支持）
  pod 'Adjust', '~> 4.38'
  
  # MARK: - Facebook Audience Network SDK - 用于广告（必须桥接）
  pod 'FBAudienceNetwork'
  
  # MARK: - Google AdMob SDK - 用于广告（官方 Swift 支持）
  pod 'Google-Mobile-Ads-SDK'
end

target 'KittenXTests' do
  inherit! :search_paths
end

target 'KittenXUITests' do
  inherit! :search_paths
end

# 后安装脚本 - 解决权限问题和资源复制
post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      # 禁用 Bitcode
      config.build_settings['ENABLE_BITCODE'] = 'NO'
      # 统一最低部署版本到 iOS 12
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
      
      # 解决权限问题 - 关键：禁用用户脚本沙盒
      config.build_settings['ENABLE_USER_SCRIPT_SANDBOXING'] = 'NO'
      config.build_settings['CODE_SIGNING_ALLOWED'] = 'NO'
      config.build_settings['CODE_SIGNING_REQUIRED'] = 'NO'
      
      # 优化构建
      if config.name == 'Debug'
        config.build_settings['ONLY_ACTIVE_ARCH'] = 'YES'
        # 设置Debug模式的调试信息格式，使用dwarf-with-dsym可以避免DWARF错误
        config.build_settings['DEBUG_INFORMATION_FORMAT'] = 'dwarf-with-dsym'
      else
        # Release模式使用dwarf-with-dsym
        config.build_settings['DEBUG_INFORMATION_FORMAT'] = 'dwarf-with-dsym'
      end
      config.build_settings['VALIDATE_PRODUCT'] = 'NO'
      config.build_settings['SKIP_INSTALL'] = 'YES'
      
      # 解决警告
      config.build_settings['GCC_WARN_INHIBIT_ALL_WARNINGS'] = 'YES'
      config.build_settings['CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER'] = 'NO'
      
      # Swift 版本设置
      config.build_settings['SWIFT_VERSION'] = '5.0'
      
      # 修复DWARF调试信息错误 - 使用更稳定的调试信息格式
      if config.name == 'Debug'
        config.build_settings['SWIFT_DEBUG_INFO_LEVEL'] = 'line-tables+dwarf'
        # 禁用模块验证可以避免一些DWARF错误
        config.build_settings['SWIFT_DISABLE_SAFETY_CHECKS'] = 'NO'
        # 确保调试信息正确生成
        config.build_settings['SWIFT_OPTIMIZATION_LEVEL'] = '-Onone'
      end
    end
  end

  # 在主应用 target 中禁用用户脚本沙盒（最关键）
  installer.aggregate_targets.each do |aggregate_target|
    aggregate_target.user_targets.each do |user_target|
      user_target.build_configurations.each do |config|
        # 禁用沙盒，允许脚本访问 Pods 目录
        config.build_settings['ENABLE_USER_SCRIPT_SANDBOXING'] = 'NO'
      end
      
      # 确保资源复制脚本能正常工作
      user_target.build_phases.each do |phase|
        if phase.is_a?(Xcodeproj::Project::Object::PBXShellScriptBuildPhase) && phase.name && phase.name.include?('Copy Pods Resources')
          puts "✅ 主应用目标 '#{user_target.name}' 的资源复制脚本已配置"
        end
      end
    end
  end
end

