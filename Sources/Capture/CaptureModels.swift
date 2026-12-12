import AppKit
import ScreenCaptureKit

enum CaptureMode: String, CaseIterable {
    case display = "Screen"
    case window = "Window"
    case region = "Area"
}

enum CaptureTarget: Equatable {
    case display(CGDirectDisplayID)
    case window(CGWindowID)
    case region(displayID: CGDirectDisplayID, rect: CGRect)
}

struct CaptureSelection {
    var displayID: CGDirectDisplayID? {
        didSet {
            // A crop is local to one screen's coordinate system.
            if oldValue != displayID { region = nil }
        }
    }
    var windowID: CGWindowID?
    var region: CGRect?

    mutating func refresh(displays: [CGDirectDisplayID], windows: [CGWindowID]) {
        if let displayID, !displays.contains(displayID) { self.displayID = nil }
        if let windowID, !windows.contains(windowID) { self.windowID = nil }
    }

    func target(for mode: CaptureMode) throws -> CaptureTarget {
        switch mode {
        case .display:
            guard let displayID else { throw UserError("Choose a connected display first.") }
            return .display(displayID)
        case .window:
            guard let windowID else { throw UserError("Choose an open window first.") }
            return .window(windowID)
        case .region:
            guard let displayID, let region else { throw UserError("Choose an area first.") }
            return .region(displayID: displayID, rect: region)
        }
    }
}

enum AudioSource: Hashable {
    case none
    case system
    case microphone
    case application(Int32)
}

enum CaptureQuality: String, CaseIterable, Codable {
    case compatible = "Compatible"
    case original = "High quality"
}

struct CaptureOptions {
    var quality: CaptureQuality = .original
    var showsCursor = true
    var showsClicks = false
    var microphoneDeviceID: String?
    var microphoneEnabled = false
    var includesCaptureUI = false
}
