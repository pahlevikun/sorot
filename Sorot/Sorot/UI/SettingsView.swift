import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @AppStorage(SettingsKey.hotkeyUsesControl) private var hotkeyUsesControl = false
    @AppStorage(SettingsKey.plainPressEnabled) private var plainPressEnabled = false
    @State private var permissionGranted = ModifierMonitor.hasAccessibilityPermission()

    var body: some View {
        TabView {
            generalTab
                .tabItem { Text(String(localized: "settings.tab.general")) }
            toolsTab
                .tabItem { Text(String(localized: "settings.tab.tools")) }
            aboutTab
                .tabItem { Text(String(localized: "settings.tab.about")) }
        }
        .frame(width: 520, height: 460)
        .padding()
        .background(DesignTokens.surface)
    }

    private var generalTab: some View {
        Form {
            Toggle(String(localized: "settings.hotkey.control"), isOn: $hotkeyUsesControl)
            Toggle(String(localized: "settings.plainPress"), isOn: $plainPressEnabled)
            Button(String(localized: "settings.launchAtLogin")) {
                try? SMAppService.mainApp.register()
            }
            Button(String(localized: "settings.reset")) {
                AppSettings.resetToDefaults()
            }
        }
    }

    private var toolsTab: some View {
        List {
            ForEach(SorotTools.all(), id: \.id) { tool in
                Toggle(isOn: toolBinding(tool.id)) {
                    Text(tool.title)
                }
            }
        }
    }

    private var aboutTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "settings.about.version"))
                .font(.title2)
            Text(String(localized: "settings.about.blurb"))
                .foregroundStyle(DesignTokens.textMuted)
            Link(String(localized: "settings.about.repo"), destination: URL(string: "https://github.com/pahlevikun/sorot")!)
            Button(permissionGranted
                ? String(localized: "settings.accessibility.granted")
                : String(localized: "settings.accessibility.request")) {
                permissionGranted = ModifierMonitor.requestAccessibility()
            }
            .disabled(permissionGranted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func toolBinding(_ id: String) -> Binding<Bool> {
        Binding(
            get: { AppSettings.isToolEnabled(id) },
            set: { AppSettings.setToolEnabled(id, enabled: $0) }
        )
    }
}
