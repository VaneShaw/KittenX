//
//  KittenXMacros.swift
//  KittenX
//
//  Created by Assistant on 2025/12/17.
//

import UIKit

// MARK: - 屏幕尺寸相关
struct Screen {
    static let width = UIScreen.main.bounds.width
    static let height = UIScreen.main.bounds.height
    static let bounds = UIScreen.main.bounds
}

// MARK: - 设备判断
struct Device {
    static let isiPhone = UIDevice.current.userInterfaceIdiom == .phone
    static let isiPad = UIDevice.current.userInterfaceIdiom == .pad
    static let isiPhoneX = isiPhone && Screen.height >= 812.0
    static let isiPhoneXS = isiPhone && Screen.height == 812.0
    static let isiPhoneXR = isiPhone && Screen.height == 896.0
    static let isiPhoneXSMax = isiPhone && Screen.height == 896.0
}

// MARK: - 安全区域相关
struct SafeArea {
    static let top: CGFloat = Device.isiPhoneX ? 44.0 : 20.0
    static let bottom: CGFloat = Device.isiPhoneX ? 34.0 : 0.0
    static let statusBarHeight: CGFloat = Device.isiPhoneX ? 44.0 : 20.0
    static let navigationBarHeight: CGFloat = 44.0
    /// TabBar 高度（硬编码值，用于兼容旧代码）
    static let tabBarHeight: CGFloat = Device.isiPhoneX ? 83.0 : 49.0
    
    /// 动态获取 TabBar 高度（推荐使用此方法，适配不同 iOS 版本和模拟器/真机差异）
    /// - Parameter viewController: 当前视图控制器，如果为 nil 则返回硬编码值
    /// - Returns: TabBar 的实际高度
    static func getTabBarHeight(from viewController: UIViewController?) -> CGFloat {
        // 优先从 tabBarController 获取实际高度
        if let tabBarController = viewController?.tabBarController {
            let tabBarHeight = tabBarController.tabBar.frame.height
            // 如果获取到有效高度，直接返回
            if tabBarHeight > 0 {
                return tabBarHeight
            }
        }
        
        // 如果无法获取，使用硬编码值作为后备
        return tabBarHeight
    }
    
    /// 动态获取当前窗口的底部安全区域高度（适配 iOS 26 等新版本）
    /// - Parameter view: 视图，如果为 nil 则返回硬编码值
    /// - Returns: 底部安全区域的实际高度
    static func getBottomSafeArea(from view: UIView?) -> CGFloat {
        if let view = view {
            return view.safeAreaInsets.bottom
        }
        return bottom
    }
}

// MARK: - 颜色相关
extension UIColor {
    static func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> UIColor {
        return UIColor(red: r/255.0, green: g/255.0, blue: b/255.0, alpha: 1.0)
    }
    
    static func rgba(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat) -> UIColor {
        return UIColor(red: r/255.0, green: g/255.0, blue: b/255.0, alpha: a)
    }
    
    static func hex(_ hex: UInt32) -> UIColor {
        let r = CGFloat((hex & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((hex & 0xFF00) >> 8) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: 1.0)
    }
}

// MARK: - 常用颜色
extension UIColor {
    static let kittenXMainColor = UIColor.hex(0x007AFF)
    static let kittenXBackgroundColor = UIColor.hex(0xF5F5F5)
    static let kittenXTextColor = UIColor.hex(0x333333)
    static let kittenXLightTextColor = UIColor.hex(0x999999)
    static let kittenXLineColor = UIColor.hex(0xE5E5E5)
}

// MARK: - 字体相关
extension UIFont {
    static func regular(_ size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size)
    }
    
    static func bold(_ size: CGFloat) -> UIFont {
        return UIFont.boldSystemFont(ofSize: size)
    }
    
    static func medium(_ size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .medium)
    }
}

// MARK: - 常用字体大小
struct FontSize {
    static let size10: CGFloat = 10.0
    static let size12: CGFloat = 12.0
    static let size14: CGFloat = 14.0
    static let size16: CGFloat = 16.0
    static let size18: CGFloat = 18.0
    static let size20: CGFloat = 20.0
    static let size24: CGFloat = 24.0
    static let size32: CGFloat = 32.0
}

// MARK: - 间距相关
struct Margin {
    static let margin5: CGFloat = 5.0
    static let margin10: CGFloat = 10.0
    static let margin15: CGFloat = 15.0
    static let margin20: CGFloat = 20.0
    static let margin30: CGFloat = 30.0
}

// MARK: - 圆角相关
struct CornerRadius {
    static let radius4: CGFloat = 4.0
    static let radius8: CGFloat = 8.0
    static let radius12: CGFloat = 12.0
    static let radius16: CGFloat = 16.0
}

// MARK: - 国际化相关
func LocalString(_ key: String) -> String {
    return KXLocalizedString(key)
}

func LocalStringWithDefault(_ key: String, defaultValue: String) -> String {
    return LanguageManager.shared.localizedString(forKey: key, defaultValue: defaultValue)
}

// MARK: - 日志相关
#if DEBUG
func KittenXLog(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
    let fileName = (file as NSString).lastPathComponent
    print("[KittenX] \(fileName) [\(function)] [Line \(line)] \(message)")
}

func KittenXError(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
    let fileName = (file as NSString).lastPathComponent
    print("[KittenX ERROR] \(fileName) [\(function)] [Line \(line)] \(message)")
}
#else
func KittenXLog(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {}
func KittenXError(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {}
#endif

// MARK: - 通知相关
extension NotificationCenter {
    static let kittenX = NotificationCenter.default
    
    static func kittenXPost(_ name: Notification.Name, object: Any? = nil, userInfo: [AnyHashable: Any]? = nil) {
        NotificationCenter.default.post(name: name, object: object, userInfo: userInfo)
    }
    
    static func kittenXAddObserver(_ observer: Any, selector: Selector, name: Notification.Name, object: Any? = nil) {
        NotificationCenter.default.addObserver(observer, selector: selector, name: name, object: object)
    }
    
    static func kittenXRemoveObserver(_ observer: Any) {
        NotificationCenter.default.removeObserver(observer)
    }
}

// MARK: - 用户偏好设置相关
extension UserDefaults {
    static let kittenX = UserDefaults.standard
    
    static func kittenXSetObject(_ value: Any?, forKey key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }
    
    static func kittenXGetObject(forKey key: String) -> Any? {
        return UserDefaults.standard.object(forKey: key)
    }
    
    static func kittenXSetBool(_ value: Bool, forKey key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }
    
    static func kittenXGetBool(forKey key: String) -> Bool {
        return UserDefaults.standard.bool(forKey: key)
    }
}

// MARK: - 文件路径相关
struct FilePath {
    static let documents: String = {
        return NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first ?? ""
    }()
    
    static let caches: String = {
        return NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true).first ?? ""
    }()
    
    static let temp: String = {
        return NSTemporaryDirectory()
    }()
}

// MARK: - 版本相关
struct AppVersion {
    static let version: String = {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }()
    
    static let build: String = {
        return Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
    }()
    
    static let systemVersion: String = {
        return UIDevice.current.systemVersion
    }()
}

// MARK: - 线程相关
extension DispatchQueue {
    static let kittenXMain = DispatchQueue.main
    static let kittenXBackground = DispatchQueue.global(qos: .default)
    
    static func kittenXAsyncMain(_ block: @escaping () -> Void) {
        DispatchQueue.main.async(execute: block)
    }
    
    static func kittenXAsyncBackground(_ block: @escaping () -> Void) {
        DispatchQueue.global(qos: .default).async(execute: block)
    }
}

// MARK: - 动画相关
struct Animation {
    static let duration: TimeInterval = 0.3
    static let options: UIView.AnimationOptions = .curveEaseInOut
}

// MARK: - 网络相关
struct Network {
    static let timeout: TimeInterval = 30.0
}

// MARK: - AdMob相关
struct AdMob {
    /// 从Info.plist读取AdMob应用ID，如果没有配置则返回正式App ID（避免误用测试ID）
    static var appId: String {
        if let appId = Bundle.main.infoDictionary?["GADApplicationIdentifier"] as? String,
           !appId.isEmpty,
           appId != "YOUR_ADMOB_APP_ID" {
            return appId
        }
        // 兜底返回正式App ID，避免线上环境误用测试ID
        return "ca-app-pub-4370817004487731~6241090501"
    }
}

// MARK: - 分页相关
struct Pagination {
    static let pageSize = 20
    static let defaultPage = 1
}

// MARK: - 字符串相关
extension String {
    var isEmptyString: Bool {
        return self.isEmpty
    }
    
    static func safe(_ str: String?) -> String {
        return str ?? ""
    }
}

// MARK: - 数组相关
extension Array {
    var isEmptyArray: Bool {
        return self.isEmpty
    }
    
    static func safe<T>(_ arr: [T]?) -> [T] {
        return arr ?? []
    }
}

// MARK: - 字典相关
extension Dictionary {
    var isEmptyDictionary: Bool {
        return self.isEmpty
    }
    
    static func safe<K, V>(_ dict: [K: V]?) -> [K: V] {
        return dict ?? [:]
    }
}

// MARK: - 设备标识相关
struct DeviceIdentifier {
    static let uuidKey = "KittenXDeviceUUID"
    // UUID获取需要通过DeviceIdentifierManager实现
}

// MARK: - 国际化字符串获取函数
// 注意：此函数在LanguageManager.swift中实现，避免循环依赖
// 实际实现在LanguageManager.swift中

