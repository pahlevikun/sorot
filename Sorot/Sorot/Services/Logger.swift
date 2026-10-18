import Foundation
import os

enum Logger {
    private static let log = os.Logger(subsystem: "id.pahlevikun.levidevstudio.sorot", category: "app")

    static func info(_ message: String) {
        log.info("\(message, privacy: .public)")
    }

    static func error(_ message: String) {
        log.error("\(message, privacy: .public)")
    }
}
