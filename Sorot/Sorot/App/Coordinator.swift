import AppKit
import Foundation

@MainActor
final class Coordinator {
    private let modifierMonitor = ModifierMonitor()
    private let cursorTracker = CursorTracker()
    private let ringOverlay = RingOverlay()
    private let previewOverlay = PreviewOverlay()
    private let toastOverlay = ToastOverlay()
    private let dragTracker = DragRegionTracker()
    private var ringMachine = RingMachine()
    private var committedIndex: Int?
    private var registry: ToolRegistry
    private var activeTools: [any Tool] = []
    private var lastUndo: (original: String, toolID: String)?
    private var undoMonitor: Any?
    private var dragRect: CGRect?
    private var selectionSnapshot = ""
    private var ringAnchor: CGPoint?
    private var now: TimeInterval { Date().timeIntervalSinceReferenceDate }

    init() {
        AppSettings.registerDefaults()
        let enabled = SorotTools.all().filter { AppSettings.isToolEnabled($0.id) }
        registry = ToolRegistry(tools: enabled)
    }

    func start() {
        guard modifierMonitor.start() else { return }
        modifierMonitor.onEvent = { [weak self] event in
            Task { @MainActor in self?.handleModifier(event) }
        }
    }

    func refreshTools() {
        let enabled = SorotTools.all().filter { AppSettings.isToolEnabled($0.id) }
        registry = ToolRegistry(tools: enabled)
    }

    func printSelection() {
        if let text = AccessibilityBridge.selectedText() {
            Logger.info("Selection: \(text.prefix(80))")
        }
    }

    private func handleModifier(_ event: ModifierMonitor.Event) {
        switch event {
        case .armed:
            committedIndex = nil
            ringMachine.modifierDown(now: now)
            ringAnchor = NSEvent.mouseLocation
            let context = SelectionReader.snapshot(plainPress: AppSettings.plainPressEnabled)
            if case .dragRegion = context.kind {} else if dragRect != nil {
                activeTools = registry.tools(for: ContextSnapshot(kind: .dragRegion, preview: ""))
            } else {
                activeTools = registry.tools(for: context)
                selectionSnapshot = context.preview
            }
            beginTracking()
        case .disarmed:
            if case .hovering = ringMachine.phase {
                runHighlightedTool()
            }
            ringMachine.modifierUp(now: now)
            stopTracking()
            previewOverlay.hide()
            let ringWasRunning = committedIndex != nil
            DispatchQueue.main.asyncAfter(
                deadline: .now() + (ringWasRunning ? RingCommit.dismissedDelay : 0)
            ) { [weak self] in
                guard let self else { return }
                self.ringAnchor = nil
                self.ringOverlay.hide()
                self.committedIndex = nil
            }
        case .dragBegan:
            dragTracker.begin(at: NSEvent.mouseLocation)
        case .dragEnded:
            dragRect = dragTracker.end()
            if let dragRect {
                Task { await captureRegion(dragRect) }
            }
        }
    }

    private func beginTracking() {
        cursorTracker.start { [weak self] point in
            Task { @MainActor in self?.pointerMoved(point) }
        }
    }

    private func stopTracking() {
        cursorTracker.stop()
        dragRect = nil
    }

    private func pointerMoved(_ screenPoint: CGPoint) {
        guard let screen = ScreenCoordinates.screen(for: screenPoint),
              let anchor = ringAnchor else { return }
        let pointer = ScreenCoordinates.viewPoint(screenPoint, in: screen)
        let center = ScreenCoordinates.viewPoint(anchor, in: screen)
        let hit = RingGeometry.hitTest(point: pointer, center: center, count: activeTools.count)
        ringMachine.pointerMoved(hit: hit, now: now)
        if ringMachine.isVisible(at: now) {
            ringOverlay.show(tools: activeTools, at: anchor, on: screen)
        }
        let runningIndex: Int? = {
            if case .running = ringMachine.phase { return ringMachine.highlightedIndex }
            return nil
        }()
        let chosenIndex: Int? = {
            if case .done = ringMachine.phase { return committedIndex }
            return nil
        }()
        ringOverlay.update(
            phase: ringMachine.phase,
            cursor: anchor,
            pointer: screenPoint,
            tools: activeTools,
            highlighted: ringMachine.highlightedIndex,
            running: runningIndex,
            chosen: chosenIndex,
            visible: ringMachine.isVisible(at: now)
        )
        updatePreview(hit: hit)
        dragTracker.track(to: screenPoint)
    }

    private func updatePreview(hit: Int?) {
        guard let hit, hit < activeTools.count else {
            previewOverlay.hide()
            return
        }
        let tool = activeTools[hit]
        guard let result = tool.run(on: selectionSnapshot) else { return }
        let text: String = {
            switch result {
            case let .text(value), let .clipboard(value), let .preview(value):
                return value
            }
        }()
        guard let screen = ScreenCoordinates.screen(for: NSEvent.mouseLocation) else { return }
        previewOverlay.show(text: text, at: NSEvent.mouseLocation, on: screen)
    }

    private func runHighlightedTool() {
        guard let index = ringMachine.highlightedIndex, index < activeTools.count else { return }
        committedIndex = index
        let tool = activeTools[index]
        ringMachine.started(toolID: tool.id)
        guard let result = tool.run(on: selectionSnapshot) else {
            ringMachine.failed(String(localized: "toast.failed"))
            return
        }
        apply(result: result, toolID: tool.id)
        ringMachine.finished(toolID: tool.id, now: now)
    }

    private func apply(result: ToolResult, toolID: String) {
        let output: String = {
            switch result {
            case let .text(value), let .clipboard(value), let .preview(value):
                return value
            }
        }()
        if AccessibilityBridge.replaceSelection(with: output) {
            lastUndo = (selectionSnapshot, toolID)
            toastOverlay.show(
                String(localized: "toast.applied"),
                hint: String(localized: "toast.applied.hint"),
                duration: RingGeometry.undoWindow
            )
            registerUndoMonitor()
        } else {
            ClipboardService.write(output)
            toastOverlay.show(
                String(localized: "toast.copied"),
                hint: String(localized: "toast.copied.hint"),
                duration: RingGeometry.undoWindow
            )
        }
    }

    private func registerUndoMonitor() {
        undoMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            if event.modifierFlags.contains(.command), event.charactersIgnoringModifiers == "z" {
                if let lastUndo {
                    AccessibilityBridge.replaceSelection(with: lastUndo.original)
                    self.lastUndo = nil
                }
                return nil
            }
            return event
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + RingGeometry.undoWindow) { [weak self] in
            if let monitor = self?.undoMonitor {
                NSEvent.removeMonitor(monitor)
                self?.undoMonitor = nil
            }
        }
    }

    private func captureRegion(_ rect: CGRect) async {
        guard let screen = ScreenCoordinates.screen(for: NSEvent.mouseLocation) else { return }
        do {
            let image = try await RegionCapturer.capture(rect: rect, on: screen)
            let observations = try await TextRecognizer.recognise(image)
            let tsv = TableTools.tsv(from: observations)
            ClipboardService.write(tsv)
            previewOverlay.show(text: tsv, at: NSEvent.mouseLocation, on: screen)
            toastOverlay.show(
                String(localized: "toast.copied"),
                hint: String(localized: "toast.copied.hint"),
                duration: RingGeometry.undoWindow
            )
        } catch {
            ringMachine.failed(String(localized: "toast.failed"))
        }
    }
}
