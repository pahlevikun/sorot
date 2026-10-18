import Foundation
import SwiftUI

enum SettingsKey {
    static let hotkeyUsesControl = "settings.hotkeyUsesControl"
    static let plainPressEnabled = "settings.plainPressEnabled"
    static let toolEnabledPrefix = "settings.tool."
}

enum AppSettings {
    static var hotkeyUsesControl: Bool {
        UserDefaults.standard.bool(forKey: SettingsKey.hotkeyUsesControl)
    }

    static var plainPressEnabled: Bool {
        UserDefaults.standard.bool(forKey: SettingsKey.plainPressEnabled)
    }

    static func isToolEnabled(_ id: String) -> Bool {
        let key = SettingsKey.toolEnabledPrefix + id
        if UserDefaults.standard.object(forKey: key) == nil {
            return defaultEnabled(id)
        }
        return UserDefaults.standard.bool(forKey: key)
    }

    static func setToolEnabled(_ id: String, enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: SettingsKey.toolEnabledPrefix + id)
    }

    static func registerDefaults() {
        var defaults: [String: Any] = [
            SettingsKey.hotkeyUsesControl: false,
            SettingsKey.plainPressEnabled: false,
        ]
        for tool in SorotTools.all() {
            defaults[SettingsKey.toolEnabledPrefix + tool.id] = defaultEnabled(tool.id)
        }
        UserDefaults.standard.register(defaults: defaults)
    }

    private static func defaultEnabled(_ id: String) -> Bool {
        id != "md5" && id != "minifyjson"
    }

    static func resetToDefaults() {
        for key in UserDefaults.standard.dictionaryRepresentation().keys where key.hasPrefix("settings.") {
            UserDefaults.standard.removeObject(forKey: key)
        }
        registerDefaults()
    }
}
