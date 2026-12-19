import Foundation

/// The app's name as set in Xcode (Target → General → Display Name), so screens
/// never hard-code it. Uses the localized name when InfoPlist strings provide one.
public enum AppInfo {
    public static var displayName: String {
        let localized = Bundle.main.localizedInfoDictionary
        let info = Bundle.main.infoDictionary
        return (localized?["CFBundleDisplayName"] as? String)
            ?? (info?["CFBundleDisplayName"] as? String)
            ?? (info?["CFBundleName"] as? String)
            ?? ""
    }
}
