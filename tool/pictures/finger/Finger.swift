import XCTest

final class Finger: XCTestCase {
  private let app = XCUIApplication(bundleIdentifier: "com.sannidhya.freelexity")

  func testTouches() async throws {
    let address = try XCTUnwrap(URL(string: "http://127.0.0.1:52052/next-touch"))
    var request = URLRequest(url: address)
    request.timeoutInterval = 3600
    await app.activate()
    while true {
      let (data, _) = try await URLSession.shared.data(for: request)
      let words = String(decoding: data, as: UTF8.self).split(separator: " ").map(String.init)
      if words.first == "stop" { return }
      await touch(words.first ?? "", at: words.dropFirst().compactMap(Double.init))
    }
  }

  @MainActor
  private func touch(_ kind: String, at places: [Double]) {
    if kind == "answer" { return app.alerts.buttons.element(boundBy: Int(places[0])).tap() }
    let start = point(places[0], places[1])
    switch kind {
    case "tap":
      start.tap()
    case "hold":
      start.press(forDuration: places[2])
    default:
      start.press(
        forDuration: 0, thenDragTo: point(places[2], places[3]),
        withVelocity: XCUIGestureVelocity(places.count > 4 ? places[4] : 300), thenHoldForDuration: 0.2)
    }
  }

  @MainActor
  private func point(_ x: Double, _ y: Double) -> XCUICoordinate {
    app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y))
  }
}
