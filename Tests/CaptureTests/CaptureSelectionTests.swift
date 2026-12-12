import CoreGraphics
import Testing
@testable import Capture

@Test func closedWindowNeverSelectsAnotherWindow() {
    var selection = CaptureSelection(displayID: 1, windowID: 17)
    selection.refresh(displays: [1], windows: [23])
    #expect(throws: UserError.self) { try selection.target(for: .window) }
}

@Test func openingWindowModeRequiresAnExplicitChoice() {
    var selection = CaptureSelection(displayID: 1)
    selection.refresh(displays: [1], windows: [17, 23])
    #expect(throws: UserError.self) { try selection.target(for: .window) }
}

@Test func disconnectedDisplayNeverSelectsAnotherDisplay() {
    let area = CGRect(x: 30, y: 25, width: 800, height: 600)
    var selection = CaptureSelection(displayID: 2, region: area)
    selection.refresh(displays: [1], windows: [])
    #expect(throws: UserError.self) { try selection.target(for: .display) }
    #expect(throws: UserError.self) { try selection.target(for: .region) }
}

@Test func switchingScreensDropsThePreviousArea() {
    var selection = CaptureSelection(displayID: 1, region: CGRect(x: 10, y: 15, width: 500, height: 420))
    selection.displayID = 2
    #expect(throws: UserError.self) { try selection.target(for: .region) }
}

@Test func reorderingTheCatalogPreservesValidTargets() throws {
    let area = CGRect(x: 10, y: 15, width: 500, height: 420)
    var selection = CaptureSelection(displayID: 1, windowID: 17, region: area)
    selection.refresh(displays: [2, 1], windows: [23, 17])
    #expect(try selection.target(for: .display) == .display(1))
    #expect(try selection.target(for: .window) == .window(17))
    #expect(try selection.target(for: .region) == .region(displayID: 1, rect: area))
}
