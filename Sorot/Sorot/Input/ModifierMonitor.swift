import AppKit
import ApplicationServices
import Foundation

final class ModifierMonitor {
    enum Event {
        case armed
        case disarmed
        case dragBegan
        case dragEnded
    }

    var onEvent: ((Event) -> Void)?
    private(set) var isArmed = false
    private var eventTap: CFMachPort?
    private var isDragging = false

    @discardableResult
    func start() -> Bool {
        let mask = (1 << CGEventType.flagsChanged.rawValue)
            | (1 << CGEventType.leftMouseDragged.rawValue)
            | (1 << CGEventType.leftMouseUp.rawValue)
        let callback: CGEventTapCallBack = { _, type, event, userInfo in
            guard let monitor = Unmanaged<ModifierMonitor>.fromOpaque(userInfo!).takeUnretainedValue() as ModifierMonitor? else {
                return Unmanaged.passUnretained(event)
            }
            return monitor.handle(type: type, event: event)
        }
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: CGEventMask(mask),
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }

        eventTap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        return true
    }

    func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            eventTap = nil
        }
    }

    private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }

        switch type {
        case .flagsChanged:
            let armed = event.flags.contains(.maskAlternate)
            if armed != isArmed {
                isArmed = armed
                onEvent?(armed ? .armed : .disarmed)
            }
        case .leftMouseDragged:
            if isArmed, !isDragging {
                isDragging = true
                onEvent?(.dragBegan)
            }
        case .leftMouseUp:
            if isDragging {
                isDragging = false
                onEvent?(.dragEnded)
            }
        default:
            break
        }
        return Unmanaged.passUnretained(event)
    }

    static func hasAccessibilityPermission() -> Bool {
        AXIsProcessTrusted()
    }

    @discardableResult
    static func requestAccessibility() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }
}
